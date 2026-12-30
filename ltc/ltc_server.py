#!/usr/bin/env python3
"""Local Trusted Core (LTC) v0 — localhost HTTP data-plane service (Python stdlib only)."""

import ctypes
import hmac
import json
import os
import platform
import signal
import socket
import struct
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ltc_core as core  # noqa: E402

MAX_BODY = 1024 * 1024
START_TIME = time.time()

# ---------------------------------------------------------------------------
# Egress guard: seccomp-bpf filter installed in-process after the listener is
# up. Blocks socket()/connect() so the process cannot open outbound
# connections even if systemd IPAddressDeny is unavailable.
# ---------------------------------------------------------------------------

_PR_SET_NO_NEW_PRIVS = 38
_PR_SET_SECCOMP = 22
_SECCOMP_MODE_FILTER = 2
_BPF_LD_W_ABS = 0x20
_BPF_JMP_JEQ_K = 0x15
_BPF_RET_K = 0x06
_SECCOMP_RET_ALLOW = 0x7FFF0000
_SECCOMP_RET_ERRNO = 0x00050000
_EPERM = 1

_X86_64_DENY = [41, 42]  # socket, connect (blocks creating outbound sockets / connecting)


class _SockFilter(ctypes.Structure):
    _fields_ = [("code", ctypes.c_uint16), ("jt", ctypes.c_uint8), ("jf", ctypes.c_uint8), ("k", ctypes.c_uint32)]


class _SockFprog(ctypes.Structure):
    _fields_ = [("len", ctypes.c_ushort), ("filter", ctypes.POINTER(_SockFilter))]


def install_egress_guard():
    """Install seccomp filter denying outbound socket creation/connect/sendto."""
    if platform.machine() not in ("x86_64", "AMD64"):
        return {"active": False, "reason": "unsupported_arch:%s" % platform.machine()}
    try:
        libc = ctypes.CDLL(None, use_errno=True)
        filters = [_SockFilter(_BPF_LD_W_ABS, 0, 0, 0)]
        for nr in _X86_64_DENY:
            filters.append(_SockFilter(_BPF_JMP_JEQ_K, 0, 1, nr))
            filters.append(_SockFilter(_BPF_RET_K, 0, 0, _SECCOMP_RET_ERRNO | _EPERM))
        filters.append(_SockFilter(_BPF_RET_K, 0, 0, _SECCOMP_RET_ALLOW))
        arr = (_SockFilter * len(filters))(*filters)
        prog = _SockFprog(len(filters), arr)
        if libc.prctl(_PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) != 0:
            return {"active": False, "reason": "prctl_no_new_privs_failed:%d" % ctypes.get_errno()}
        if libc.prctl(_PR_SET_SECCOMP, _SECCOMP_MODE_FILTER, ctypes.byref(prog), 0, 0) != 0:
            return {"active": False, "reason": "prctl_seccomp_failed:%d" % ctypes.get_errno()}
        return {"active": True, "denied_syscalls": _X86_64_DENY, "mode": "seccomp-bpf-errno"}
    except Exception as exc:  # pragma: no cover
        return {"active": False, "reason": "%s:%s" % (type(exc).__name__, exc)}


def rss_kb():
    try:
        with open("/proc/self/status", "r", encoding="utf-8") as f:
            for line in f:
                if line.startswith("VmRSS:"):
                    return int(line.split()[1])
    except OSError:
        pass
    return None


def parse_listen(value):
    host, _, port = value.rpartition(":")
    host = host.strip("[]") or "127.0.0.1"
    if host not in ("127.0.0.1", "localhost", "::1"):
        raise ValueError("refusing non-loopback listen host: %r" % host)
    port = int(port)
    if not (1 <= port <= 65535):
        raise ValueError("invalid port: %r" % port)
    return host, port


class LTCServer(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True

    def __init__(self, addr, handler, token, audit, egress_guard, listen_label):
        self.token = token
        self.token_reload_count = 0
        self.token_updated_at = None
        self.audit = audit
        self.egress_guard = egress_guard
        self.listen_label = listen_label
        super().__init__(addr, handler)

    def handle_error(self, request, client_address):
        exc = sys.exc_info()[1]
        if isinstance(exc, (BrokenPipeError, ConnectionResetError)):
            return
        sys.stderr.write("ltc: request error from %s: %s: %s\n" % (client_address[0], type(exc).__name__, exc))


class LTCHandler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    server_version = "ltc/" + core.VERSION
    sys_version = ""

    def log_message(self, fmt, *args):
        sys.stderr.write("ltc %s %s\n" % (time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), (fmt % args).replace('"', "")))

    # -- helpers ----------------------------------------------------------
    def _send_json(self, code, obj):
        body = json.dumps(obj, ensure_ascii=False, sort_keys=True).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _error(self, code, err, message):
        self._send_json(code, {"error": err, "message": message})

    def _authorized(self):
        auth = self.headers.get("Authorization", "")
        if not auth.startswith("Bearer "):
            return False
        provided = auth[len("Bearer "):].strip()
        return core.token_matches(provided, self.server.token)

    def _require_auth(self):
        if not self._authorized():
            self._error(401, "unauthorized", "missing or invalid bearer token")
            return False
        return True

    def _read_json(self):
        ctype = self.headers.get("Content-Length")
        if ctype is None:
            self._error(411, "length_required", "Content-Length required")
            return None
        try:
            n = int(ctype)
        except ValueError:
            self._error(400, "bad_length", "invalid Content-Length")
            return None
        if n < 0 or n > MAX_BODY:
            self._error(413, "payload_too_large", "max body is %d bytes" % MAX_BODY)
            return None
        raw = self.rfile.read(n)
        if not raw:
            self._error(400, "empty_body", "empty request body")
            return None
        try:
            obj = json.loads(raw.decode("utf-8"))
        except (ValueError, UnicodeDecodeError):
            self._error(400, "invalid_json", "body must be valid UTF-8 JSON")
            return None
        if not isinstance(obj, dict):
            self._error(400, "invalid_body", "body must be a JSON object")
            return None
        return obj

    @staticmethod
    def _get_text(body):
        if "text" not in body:
            return None, "missing field: text"
        text = body["text"]
        if not isinstance(text, str):
            return None, "field text must be string"
        return text, None

    # -- GET --------------------------------------------------------------
    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path
        if path == "/healthz":
            chain = self.server.audit.verify()
            self._send_json(200, {
                "ok": True,
                "service": core.SERVICE_NAME,
                "version": core.VERSION,
                "pid": os.getpid(),
                "uptime_s": round(time.time() - START_TIME, 3),
                "listen": self.server.listen_label,
                "audit_entries": self.server.audit.count(),
                "audit_chain_ok": bool(chain.get("ok")),
                "rss_kb": rss_kb(),
                "egress_guard": self.server.egress_guard,
                "token_reload_count": self.server.token_reload_count,
                "token_updated_at": self.server.token_updated_at,
            })
            return
        if not self._require_auth():
            return
        if path == "/v1/audit":
            qs = parse_qs(parsed.query)
            try:
                limit = int(qs.get("limit", ["20"])[0])
            except ValueError:
                self._error(400, "bad_limit", "limit must be integer")
                return
            self._send_json(200, {"entries": self.server.audit.tail(limit), "count": self.server.audit.count()})
            return
        if path == "/v1/audit/verify":
            self._send_json(200, self.server.audit.verify())
            return
        if path == "/v1/selfcheck/egress":
            details = []
            targets = [("tcp", "1.1.1.1", 443), ("tcp", "8.8.8.8", 53), ("udp", "1.1.1.1", 53)]
            for proto, host, port in targets:
                blocked = True
                err = ""
                try:
                    if proto == "tcp":
                        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                        s.settimeout(0.5)
                        try:
                            s.connect((host, port))
                            blocked = False
                        finally:
                            s.close()
                    else:
                        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
                        try:
                            s.sendto(b"ltc-egress-probe", (host, port))
                            blocked = False
                        finally:
                            s.close()
                except OSError as exc:
                    err = "%s(errno=%s)" % (type(exc).__name__, exc.errno)
                except Exception as exc:  # pragma: no cover
                    err = type(exc).__name__
                details.append({"proto": proto, "target": "%s:%d" % (host, port), "blocked": blocked, "error": err})
            all_blocked = all(d["blocked"] for d in details)
            entry = self.server.audit.append("selfcheck_egress", {"blocked": all_blocked}, cls=None)
            self._send_json(200, {"blocked": all_blocked, "details": details, "audit_seq": entry["seq"],
                                  "egress_guard": self.server.egress_guard})
            return
        self._error(404, "not_found", "unknown endpoint")

    # -- POST -------------------------------------------------------------
    def do_POST(self):
        parsed = urlparse(self.path)
        path = parsed.path
        if not self._require_auth():
            return
        if path not in ("/v1/classify", "/v1/redact", "/v1/hash", "/v1/policy/check", "/v1/process"):
            self._error(404, "not_found", "unknown endpoint")
            return
        body = self._read_json()
        if body is None:
            return
        audit = self.server.audit
        if path == "/v1/classify":
            text, err = self._get_text(body)
            if err:
                self._error(400, "bad_request", err)
                return
            res = core.classify(text)
            audit.append("classify", {"class": res["class"], "reasons": res["reasons"]},
                         cls=res["class"], input_sha256=res["sha256"], input_len=res["length"])
            self._send_json(200, res)
            return
        if path == "/v1/redact":
            text, err = self._get_text(body)
            if err:
                self._error(400, "bad_request", err)
                return
            cls = core.classify(text)
            red, counts = core.redact(text)
            out_hash = core.sha256_hex(red)
            audit.append("redact", {"class": cls["class"], "counts": counts,
                                    "total_redactions": sum(counts.values()), "sha256_out": out_hash},
                         cls=cls["class"], input_sha256=cls["sha256"], input_len=len(text))
            self._send_json(200, {"redacted": red, "counts": counts, "total_redactions": sum(counts.values()),
                                  "sha256_in": cls["sha256"], "sha256_out": out_hash,
                                  "class": cls["class"], "reasons": cls["reasons"]})
            return
        if path == "/v1/hash":
            if "text" in body:
                text, err = self._get_text(body)
                if err:
                    self._error(400, "bad_request", err)
                    return
                digest = core.sha256_hex(text)
                length = len(text.encode("utf-8"))
            elif "hex" in body:
                if not isinstance(body["hex"], str):
                    self._error(400, "bad_request", "field hex must be string")
                    return
                try:
                    data = bytes.fromhex(body["hex"])
                except ValueError:
                    self._error(400, "bad_hex", "invalid hex string")
                    return
                digest = core.sha256_bytes(data)
                length = len(data)
            else:
                self._error(400, "bad_request", "missing field: text or hex")
                return
            audit.append("hash", {"sha256": digest, "length": length}, cls=None, input_sha256=digest, input_len=length)
            self._send_json(200, {"alg": "sha256", "sha256": digest, "length": length})
            return
        if path == "/v1/policy/check":
            try:
                res = core.policy_check(body.get("class"), body.get("zone"),
                                        derivative=bool(body.get("derivative", False)),
                                        profile=body.get("profile"))
            except ValueError as exc:
                self._error(400, "bad_request", str(exc))
                return
            audit.append("policy_check", {"allowed": res["allowed"], "code": res["code"], "zone": res["zone"],
                                          "profile": res.get("profile")},
                         cls=res["class"], input_sha256=None, input_len=None)
            self._send_json(200, res)
            return
        if path == "/v1/process":
            text, err = self._get_text(body)
            if err:
                self._error(400, "bad_request", err)
                return
            zone = body.get("zone")
            try:
                res = core.process_payload(text, zone=zone, profile=body.get("profile"))
            except ValueError as exc:
                self._error(400, "bad_request", str(exc))
                return
            result_summary = {"class": res["class"], "reasons": res["reasons"], "counts": res["counts"],
                              "sha256_out": res["sha256_out"], "zone": res.get("policy", {}).get("zone"),
                              "allowed": res.get("policy", {}).get("allowed"),
                              "profile": res.get("policy", {}).get("profile")}
            audit.append("process", result_summary, cls=res["class"], input_sha256=res["sha256_in"], input_len=res["length_in"])
            self._send_json(200, res)
            return

    def do_PUT(self):
        self._error(405, "method_not_allowed", "only GET and POST are supported")

    do_DELETE = do_PUT
    do_PATCH = do_PUT


def main():
    listen_label = os.environ.get("LTC_LISTEN", core.DEFAULT_LISTEN)
    host, port = parse_listen(listen_label)
    os.makedirs(core.data_dir(), mode=0o700, exist_ok=True)
    os.chmod(core.data_dir(), 0o700)
    os.makedirs(core.audit_dir(), mode=0o700, exist_ok=True)
    os.chmod(core.audit_dir(), 0o700)
    os.chmod(core.ltc_home(), 0o700)
    token = core.load_token()
    fsync = os.environ.get("LTC_FSYNC", "0") not in ("0", "false", "no")
    audit = core.AuditLog(fsync=fsync)
    server = LTCServer((host, port), LTCHandler, token, audit, {"active": False, "reason": "not_installed"}, listen_label)
    guard = {"active": False, "reason": "disabled_by_env"}
    if os.environ.get("LTC_EGRESS_GUARD", "1") not in ("0", "false", "no"):
        guard = install_egress_guard()
    server.egress_guard = guard
    sys.stderr.write("ltc %s listening on %s:%d pid=%d version=%s egress_guard=%s audit=%s\n" % (
        time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), host, port, os.getpid(), core.VERSION,
        json.dumps(guard), audit.path))
    sys.stderr.flush()

    def _reload_token():
        try:
            new_token = core.load_token()
        except Exception as exc:
            sys.stderr.write("ltc %s token reload failed: %s: %s\n" % (
                time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), type(exc).__name__, exc))
            sys.stderr.flush()
            try:
                audit.append("token_reload", {"ok": False, "reason": type(exc).__name__}, cls=None)
            except Exception:
                pass
            return
        server.token = new_token
        server.token_reload_count += 1
        server.token_updated_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
        audit.append("token_reload", {"ok": True, "count": server.token_reload_count}, cls=None)
        sys.stderr.write("ltc %s token reloaded (count=%d)\n" % (server.token_updated_at, server.token_reload_count))
        sys.stderr.flush()

    def _sighup(_signum, _frame):
        threading.Thread(target=_reload_token, daemon=True).start()

    def _shutdown(_signum, _frame):
        threading.Thread(target=server.shutdown, daemon=True).start()

    signal.signal(signal.SIGTERM, _shutdown)
    signal.signal(signal.SIGINT, _shutdown)
    signal.signal(signal.SIGHUP, _sighup)
    try:
        server.serve_forever(poll_interval=0.25)
    finally:
        server.server_close()
        sys.stderr.write("ltc stopped pid=%d\n" % os.getpid())
        sys.stderr.flush()


if __name__ == "__main__":
    main()
