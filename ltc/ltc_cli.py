#!/usr/bin/env python3
"""Local Trusted Core (LTC) v0 — CLI client (Python stdlib only)."""

import argparse
import json
import os
import signal
import sys
import time
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ltc_core as core  # noqa: E402

DEFAULT_URL = "http://" + core.DEFAULT_LISTEN


def _base_url(args):
    return (getattr(args, "url", None) or os.environ.get("LTC_URL") or DEFAULT_URL).rstrip("/")


def _token():
    env = os.environ.get("LTC_TOKEN")
    if env:
        return env.strip()
    return core.load_token()


def _request(args, method, path, payload=None, auth=True, token=None):
    url = _base_url(args) + path
    data = None
    headers = {"Accept": "application/json"}
    if payload is not None:
        data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        headers["Content-Type"] = "application/json"
    if auth:
        headers["Authorization"] = "Bearer " + (token or _token())
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            return resp.status, json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", "replace")
        try:
            return exc.code, json.loads(raw)
        except ValueError:
            return exc.code, {"error": "http_%d" % exc.code, "message": raw[:300]}
    except urllib.error.URLError as exc:
        return 0, {"error": "connection_failed", "message": "cannot reach ltc at %s: %s" % (url, exc.reason)}


def _read_text(args):
    if getattr(args, "text", None) is not None:
        return args.text
    if getattr(args, "file", None):
        if args.file == "-":
            return sys.stdin.read()
        with open(args.file, "r", encoding="utf-8") as f:
            return f.read()
    if not sys.stdin.isatty():
        return sys.stdin.read()
    raise SystemExit("error: provide --text, --file PATH, --file -, or pipe text on stdin")


def _print(obj):
    print(json.dumps(obj, ensure_ascii=False, indent=2, sort_keys=True))


def _die(obj, code=2):
    _print(obj)
    raise SystemExit(code)


def cmd_health(args):
    code, obj = _request(args, "GET", "/healthz", auth=False)
    _print(obj)
    if code != 200 or not obj.get("ok"):
        raise SystemExit(1)


def cmd_classify(args):
    text = _read_text(args)
    if args.local:
        _print(core.classify(text))
        return
    code, obj = _request(args, "POST", "/v1/classify", {"text": text})
    _print(obj)
    if code != 200:
        raise SystemExit(2)


def cmd_redact(args):
    text = _read_text(args)
    if args.local:
        red, counts = core.redact(text)
        _print({"redacted": red, "counts": counts, "total_redactions": sum(counts.values())})
        return
    code, obj = _request(args, "POST", "/v1/redact", {"text": text})
    _print(obj)
    if code != 200:
        raise SystemExit(2)


def cmd_hash(args):
    if args.local:
        _print({"alg": "sha256", "sha256": core.sha256_hex(_read_text(args))})
        return
    code, obj = _request(args, "POST", "/v1/hash", {"text": _read_text(args)})
    _print(obj)
    if code != 200:
        raise SystemExit(2)


def cmd_policy(args):
    if args.local:
        try:
            obj = core.policy_check(args.cls, args.zone, derivative=args.derivative, profile=args.profile)
        except ValueError as exc:
            _die({"error": "bad_request", "message": str(exc)})
    else:
        payload = {"class": args.cls, "zone": args.zone, "derivative": args.derivative}
        if args.profile:
            payload["profile"] = args.profile
        code, obj = _request(args, "POST", "/v1/policy/check", payload)
        if code != 200:
            _die(obj)
    _print(obj)
    if not obj.get("allowed"):
        raise SystemExit(3)


def cmd_process(args):
    text = _read_text(args)
    payload = {"text": text}
    if args.zone:
        payload["zone"] = args.zone
    if args.profile:
        payload["profile"] = args.profile
    if args.local:
        try:
            _print(core.process_payload(text, zone=args.zone, profile=args.profile))
        except ValueError as exc:
            _die({"error": "bad_request", "message": str(exc)})
        return
    code, obj = _request(args, "POST", "/v1/process", payload)
    _print(obj)
    if code != 200:
        raise SystemExit(2)


def cmd_audit_tail(args):
    code, obj = _request(args, "GET", "/v1/audit?limit=%d" % args.limit)
    _print(obj)
    if code != 200:
        raise SystemExit(2)


def cmd_audit_verify(args):
    code, obj = _request(args, "GET", "/v1/audit/verify")
    _print(obj)
    if code != 200 or not obj.get("ok"):
        raise SystemExit(1)


def cmd_selfcheck_egress(args):
    code, obj = _request(args, "GET", "/v1/selfcheck/egress")
    _print(obj)
    if code != 200 or not obj.get("blocked"):
        raise SystemExit(1)


def cmd_token_rotate(args):
    code, h = _request(args, "GET", "/healthz", auth=False)
    if code != 200 or not h.get("ok"):
        _die({"error": "service_unreachable", "message": "cannot rotate token: service health failed"})
    pid = int(h["pid"])
    old_token = _token()
    new_token = core.generate_token()
    core.write_token_atomic(new_token)
    try:
        os.kill(pid, signal.SIGHUP)
    except OSError as exc:
        core.write_token_atomic(old_token)
        _die({"error": "signal_failed", "message": "cannot signal service pid %d: %s" % (pid, exc)})
    ok_new = False
    for _ in range(50):
        time.sleep(0.1)
        c, _o = _request(args, "GET", "/v1/audit/verify", token=new_token)
        if c == 200:
            ok_new = True
            break
    c_old, _o = _request(args, "GET", "/v1/audit/verify", token=old_token)
    if not ok_new or c_old != 401:
        core.write_token_atomic(old_token)
        try:
            os.kill(pid, signal.SIGHUP)
        except OSError:
            pass
        _die({"error": "token_rotate_failed", "message": "reload verification failed; old token restored",
              "new_token_ok": ok_new, "old_token_status": c_old})
    code, h2 = _request(args, "GET", "/healthz", auth=False)
    _print({"rotated": True, "pid": pid, "token_file": core.token_path(),
            "reload_count": h2.get("token_reload_count"), "token_updated_at": h2.get("token_updated_at"),
            "old_token_status": c_old})


def build_parser():
    p = argparse.ArgumentParser(prog="ltc", description="Local Trusted Core (LTC) v0 CLI")
    p.add_argument("--version", action="version", version="ltc " + core.VERSION)
    p.add_argument("--url", default=None, help="service base URL (default env LTC_URL or %s)" % DEFAULT_URL)
    sub = p.add_subparsers(dest="cmd", required=True)

    sp = sub.add_parser("health", help="check service health")
    sp.set_defaults(func=cmd_health)

    def add_input(sp):
        g = sp.add_mutually_exclusive_group()
        g.add_argument("--text", default=None)
        g.add_argument("--file", default=None)
        sp.add_argument("--local", action="store_true", help="run in-process (no audit, no service)")

    sp = sub.add_parser("classify", help="classify text K1/K2/K3")
    add_input(sp)
    sp.set_defaults(func=cmd_classify)

    sp = sub.add_parser("redact", help="redact sensitive patterns")
    add_input(sp)
    sp.set_defaults(func=cmd_redact)

    sp = sub.add_parser("hash", help="sha256 hash text")
    add_input(sp)
    sp.set_defaults(func=cmd_hash)

    sp = sub.add_parser("process", help="classify + redact + optional policy check")
    add_input(sp)
    sp.add_argument("--zone", default=None, help="zone to check: A, B, C, freepi")
    sp.add_argument("--profile", default=None, help="policy profile (mis. red-bean: freepi dilarang permanen)")
    sp.set_defaults(func=cmd_process)

    pol = sub.add_parser("policy", help="policy checks")
    polsub = pol.add_subparsers(dest="policy_cmd", required=True)
    sp = polsub.add_parser("check", help="check if class may go to zone")
    sp.add_argument("--class", dest="cls", required=True)
    sp.add_argument("--zone", required=True)
    sp.add_argument("--derivative", action="store_true")
    sp.add_argument("--profile", default=None, help="policy profile (mis. red-bean: freepi dilarang permanen)")
    sp.add_argument("--local", action="store_true")
    sp.set_defaults(func=cmd_policy)

    aud = sub.add_parser("audit", help="audit log")
    audsub = aud.add_subparsers(dest="audit_cmd", required=True)
    sp = audsub.add_parser("tail", help="show recent audit entries")
    sp.add_argument("--limit", type=int, default=20)
    sp.set_defaults(func=cmd_audit_tail)
    sp = audsub.add_parser("verify", help="verify hash chain")
    sp.set_defaults(func=cmd_audit_verify)

    sc = sub.add_parser("selfcheck", help="service self checks")
    scsub = sc.add_subparsers(dest="selfcheck_cmd", required=True)
    sp = scsub.add_parser("egress", help="verify outbound network is blocked")
    sp.set_defaults(func=cmd_selfcheck_egress)

    tok = sub.add_parser("token", help="token management")
    toksub = tok.add_subparsers(dest="token_cmd", required=True)
    sp = toksub.add_parser("rotate", help="generate new token 0600 and reload service via SIGHUP")
    sp.set_defaults(func=cmd_token_rotate)

    return p


def main(argv=None):
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        args.func(args)
    except FileNotFoundError as exc:
        _die({"error": "token_missing", "message": str(exc)})
    except PermissionError as exc:
        _die({"error": "token_permission", "message": str(exc)})
    except SystemExit:
        raise
    except Exception as exc:
        _die({"error": type(exc).__name__, "message": str(exc)})


if __name__ == "__main__":
    main()
