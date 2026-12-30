#!/usr/bin/env python3
"""Acceptance tests (a)-(e) + token rotation for LTC against a live service.

Two modes:
  - systemd mode (default): ltc.service on 127.0.0.1:8795; checks unit hardening props,
    kernel IPAddressDeny probe, journal scan.
  - standalone mode (LTC_TEST_STANDALONE=1, used by tests/ci_acceptance.sh on CI runners):
    service started directly (no systemd); systemd-only checks are skipped, egress is
    proven via the in-process seccomp guard + /v1/selfcheck/egress, logs scanned from
    $LTC_SERVER_LOG instead of journal.

Run: python3 tests/test_acceptance.py -v
"""

import glob
import hashlib
import json
import os
import secrets
import signal
import stat
import subprocess
import sys
import time
import unittest
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, ROOT)
sys.path.insert(0, HERE)
import ltc_core as core  # noqa: E402
from test_unit import REDACTION_SAMPLES  # noqa: E402

BASE_URL = os.environ.get("LTC_URL", "http://127.0.0.1:8795")
STANDALONE = os.environ.get("LTC_TEST_STANDALONE") == "1"
UNIT = "ltc.service"


def _token():
    env = os.environ.get("LTC_TOKEN")
    if env:
        return env.strip()
    return core.load_token()


def api(method, path, payload=None, auth=True, token=None):
    url = BASE_URL + path
    data = None
    headers = {"Accept": "application/json"}
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
        headers["Content-Type"] = "application/json"
    if auth:
        headers["Authorization"] = "Bearer " + (token or _token())
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            raw = resp.read().decode("utf-8")
            return resp.status, json.loads(raw), raw
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", "replace")
        return exc.code, json.loads(raw) if raw.startswith("{") else {"raw": raw}, raw


def systemctl_show(*props):
    cmd = ["systemctl", "--user", "show", UNIT]
    for p in props:
        cmd += ["-p", p]
    out = subprocess.run(cmd, capture_output=True, text=True, timeout=10).stdout
    d = {}
    for line in out.splitlines():
        if "=" in line:
            k, v = line.split("=", 1)
            d[k] = v
    return d


def read_text_file(path):
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


class TestA_Redaction(unittest.TestCase):
    def test_a_redaction_at_least_20_patterns_clean(self):
        seen = set()
        for name, text, raw in REDACTION_SAMPLES:
            with self.subTest(pattern=name):
                code, res, raw_body = api("POST", "/v1/redact", {"text": text})
                self.assertEqual(code, 200, res)
                placeholder = "[REDACTED:%s]" % name.upper()
                self.assertIn(placeholder, res["redacted"])
                self.assertNotIn(raw, res["redacted"])
                self.assertNotIn(raw, raw_body, "raw leaked in HTTP response")
                self.assertGreaterEqual(res["counts"].get(name, 0), 1, res["counts"])
                self.assertEqual(res["class"], "K3")
                seen.add(name)
        self.assertGreaterEqual(len(seen), 20, "tested patterns: %d" % len(seen))
        self.assertEqual(len(seen), len(REDACTION_SAMPLES))


class TestB_NoOutboundNetwork(unittest.TestCase):
    def test_b_unit_hardening_directives(self):
        if STANDALONE:
            self.skipTest("systemd unit check skipped in standalone CI mode")
        props = systemctl_show("IPAddressDeny", "IPAddressAllow", "ProtectSystem", "NoNewPrivileges",
                               "Restart", "ReadWritePaths", "UMask", "ActiveState",
                               "ProtectProc", "ProcSubset", "SystemCallFilter", "CapabilityBoundingSet")
        self.assertEqual(props.get("ActiveState"), "active", props)
        self.assertIn("0.0.0.0/0", props.get("IPAddressDeny", ""), props)
        self.assertIn("::/0", props.get("IPAddressDeny", ""), props)
        self.assertIn("127.0.0.0/8", props.get("IPAddressAllow", ""), props)
        self.assertEqual(props.get("ProtectSystem"), "strict", props)
        self.assertEqual(props.get("NoNewPrivileges"), "yes", props)
        self.assertEqual(props.get("Restart"), "always", props)
        self.assertEqual(props.get("UMask"), "0077", props)
        self.assertIn("/.capy/ltc", props.get("ReadWritePaths", ""), props)
        self.assertEqual(props.get("ProtectProc"), "invisible", props)
        self.assertEqual(props.get("ProcSubset"), "pid", props)
        scf = props.get("SystemCallFilter", "")
        self.assertIn("execve", scf, props)
        self.assertIn("read", scf, props)
        self.assertIn("write", scf, props)

    def test_b_service_cannot_open_outbound(self):
        code, res, _ = api("GET", "/v1/selfcheck/egress")
        self.assertEqual(code, 200, res)
        self.assertTrue(res["blocked"], res)
        for d in res["details"]:
            self.assertTrue(d["blocked"], d)
        self.assertTrue(res["egress_guard"]["active"], res)

    def test_b_kernel_probe_ipaddressdeny(self):
        if STANDALONE:
            self.skipTest("kernel IPAddressDeny probe skipped in standalone CI mode (no systemd)")
        unit = "ltc-accept-probe-%d" % os.getpid()
        probe = "import socket; s=socket.socket(); s.settimeout(1); s.connect(('1.1.1.1', 443)); print('CONN'+'ECTED')"
        proc = subprocess.run(
            ["systemd-run", "--user", "--wait", "--pipe", "--unit=" + unit,
             "-p", "IPAddressDeny=any", "-p", "IPAddressAllow=localhost",
             "/usr/bin/python3", "-c", probe],
            capture_output=True, text=True, timeout=15)
        combined = (proc.stdout or "") + (proc.stderr or "")
        self.assertNotIn("CONNECTED", combined, combined)
        self.assertNotEqual(proc.returncode, 0, combined)


class TestC_Permissions(unittest.TestCase):
    def test_c_data_dir_and_secret_file_modes(self):
        home = core.ltc_home()
        checks = [
            (home, 0o700),
            (core.data_dir(), 0o700),
            (core.audit_dir(), 0o700),
            (core.token_path(), 0o600),
            (core.audit_log_path(), 0o600),
        ]
        for path, expected in checks:
            self.assertTrue(os.path.exists(path), "missing: " + path)
            mode = stat.S_IMODE(os.stat(path).st_mode)
            self.assertEqual(mode, expected, "%s mode %04o != %04o" % (path, mode, expected))
        self.assertEqual(os.stat(core.token_path()).st_uid, os.getuid())

    def test_c_service_runs_as_user_without_sudo(self):
        code, h, _ = api("GET", "/healthz", auth=False)
        self.assertEqual(code, 200, h)
        pid = int(h["pid"])
        with open("/proc/%d/status" % pid, "r", encoding="utf-8") as f:
            status = f.read()
        uid_line = [l for l in status.splitlines() if l.startswith("Uid:")][0]
        uids = [int(x) for x in uid_line.split()[1:]]
        self.assertEqual(set(uids), {os.getuid()}, uid_line)
        cmdline = read_text_file("/proc/%d/cmdline" % pid).replace("\x00", " ")
        self.assertIn("ltc_server.py", cmdline)
        if not STANDALONE:
            props = systemctl_show("MainPID", "UID")
            self.assertEqual(int(props.get("MainPID", "0")), pid, props)


class TestD_AuditLog(unittest.TestCase):
    def test_d_k3_actions_audited_without_raw_data(self):
        nonce = secrets.token_hex(8)
        email = "audit-canary-%s@example-secret.test" % nonce
        secret_tok = "sk-proj-AUDITCANARY" + nonce.upper()
        nik = "327301010199" + ("%04d" % (int(nonce[:4], 16) % 10000))
        payload = "Hubungi %s, token %s, NIK %s, password: CanaryPass%s" % (email, secret_tok, nik, nonce)
        canaries = [email, secret_tok, nik, "CanaryPass" + nonce]

        code, before, _ = api("GET", "/v1/audit?limit=1")
        self.assertEqual(code, 200)
        seq_before = before["count"]

        code1, r1, raw1 = api("POST", "/v1/classify", {"text": payload})
        code2, r2, raw2 = api("POST", "/v1/redact", {"text": payload})
        code3, r3, raw3 = api("POST", "/v1/process", {"text": payload, "zone": "B"})
        self.assertEqual((code1, code2, code3), (200, 200, 200))
        for raw in (raw1, raw2, raw3):
            for c in canaries:
                self.assertNotIn(c, raw, "raw canary leaked in API response")

        code, after, raw_after = api("GET", "/v1/audit?limit=10")
        self.assertEqual(code, 200)
        self.assertGreaterEqual(after["count"], seq_before + 3)
        entries = [e for e in after["entries"] if e.get("seq", 0) > seq_before]
        actions = [e.get("action") for e in entries]
        for act in ("classify", "redact", "process"):
            self.assertIn(act, actions, actions)
        for e in entries:
            if e.get("action") in ("classify", "redact", "process"):
                self.assertEqual(e.get("class"), "K3", e)
                self.assertIn("input_sha256", e)
                self.assertNotIn("text", e)
                self.assertNotIn("raw", e)
                self.assertNotIn("redacted", e)
        expected_hash = hashlib.sha256(payload.encode("utf-8")).hexdigest()
        self.assertTrue(any(e.get("input_sha256") == expected_hash for e in entries), entries)

        audit_text = read_text_file(core.audit_log_path())
        for c in canaries:
            self.assertNotIn(c, audit_text, "raw canary in audit.log")
        for raw in (raw_after,):
            for c in canaries:
                self.assertNotIn(c, raw)

        code, verify, _ = api("GET", "/v1/audit/verify")
        self.assertEqual(code, 200)
        self.assertTrue(verify["ok"], verify)


class TestE_ScanLogs(unittest.TestCase):
    def test_e_no_k3_canary_in_logs(self):
        nonce = secrets.token_hex(10)
        canaries = [
            "scan-canary-%s@example-secret.test" % nonce,
            "ghp_" + ("SCAN" + nonce).ljust(30, "X"),
            "327301010199" + ("%04d" % (int(nonce[:4], 16) % 10000)),
            "Jl. Rahasia Canary No. %d" % (int(nonce[:3], 16) % 900 + 10),
        ]
        text = (
            "Dengan hormat,\n"
            "Mohon proses data berikut: email %s, token %s, NIK %s, alamat %s.\n"
            "Hormat kami,\nTim Canary %s\n" % (canaries[0], canaries[1], canaries[2], canaries[3], nonce)
        )
        code, res, raw_body = api("POST", "/v1/process", {"text": text, "zone": "B"})
        self.assertEqual(code, 200, res)
        self.assertEqual(res["class"], "K3")
        self.assertEqual(res["policy"]["allowed"], True)
        self.assertEqual(res["policy"]["code"], "K3_DERIVATIVE_ONLY")
        for c in canaries:
            self.assertNotIn(c, raw_body, "raw canary leaked in process response")
            self.assertNotIn(c, res["redacted"], "raw canary survived redaction")

        scanned_files = 0
        for dirpath, _dirs, files in os.walk(core.data_dir()):
            for fn in files:
                p = os.path.join(dirpath, fn)
                if os.path.abspath(p) == os.path.abspath(core.token_path()):
                    continue
                scanned_files += 1
                content = read_text_file(p)
                for c in canaries:
                    self.assertNotIn(c, content, "canary in %s" % p)
        self.assertGreaterEqual(scanned_files, 1)

        if STANDALONE:
            server_log = os.environ.get("LTC_SERVER_LOG")
            if server_log and os.path.exists(server_log):
                journal_text = read_text_file(server_log)
            else:
                journal_text = ""
        else:
            j = subprocess.run(["journalctl", "--user", "-u", UNIT, "--no-pager", "-o", "cat", "-n", "2000"],
                               capture_output=True, text=True, timeout=15)
            journal_text = (j.stdout or "") + (j.stderr or "")
        for c in canaries:
            self.assertNotIn(c, journal_text, "canary in service logs")

        for p in glob.glob(os.path.join(core.ltc_home(), "results", "*.log")):
            content = read_text_file(p)
            for c in canaries:
                self.assertNotIn(c, content, "canary in %s" % p)

        audit_text = read_text_file(core.audit_log_path())
        for label, blob in (("audit", audit_text), ("service_log", journal_text)):
            for name in ("github_token", "openai_key", "email", "phone_id", "nik_context"):
                rx = dict((n, r) for n, r, _c in core.PATTERNS)[name]
                self.assertIsNone(rx.search(blob), "raw %s pattern found in %s" % (name, label))


class TestF_TokenRotation(unittest.TestCase):
    def test_token_rotation_reload_without_restart(self):
        old = _token()
        code, h, _ = api("GET", "/healthz", auth=False)
        self.assertEqual(code, 200, h)
        pid = int(h["pid"])
        reloads_before = h.get("token_reload_count", 0)
        new = secrets.token_hex(32)
        core.write_token_atomic(new)
        try:
            os.kill(pid, signal.SIGHUP)
            ok_new = False
            for _ in range(60):
                time.sleep(0.1)
                c, _r, _raw = api("GET", "/v1/audit/verify", token=new)
                if c == 200:
                    ok_new = True
                    break
            self.assertTrue(ok_new, "new token not accepted after SIGHUP")
            c_old, _r, _raw = api("GET", "/v1/audit/verify", token=old)
            self.assertEqual(c_old, 401, "old token still accepted after rotation")
            code, h2, _ = api("GET", "/healthz", auth=False)
            self.assertEqual(int(h2["pid"]), pid, "service restarted instead of reloading token")
            self.assertGreaterEqual(h2.get("token_reload_count", 0), reloads_before + 1, h2)
            self.assertIsNotNone(h2.get("token_updated_at"), h2)
            code, aud, _ = api("GET", "/v1/audit?limit=10", token=new)
            self.assertTrue(any(e.get("action") == "token_reload" and e.get("result", {}).get("ok")
                                for e in aud["entries"]), aud)
            self.assertEqual(stat.S_IMODE(os.stat(core.token_path()).st_mode), 0o600)
        except Exception:
            core.write_token_atomic(old)
            try:
                os.kill(pid, signal.SIGHUP)
            except OSError:
                pass
            raise


if __name__ == "__main__":
    unittest.main(verbosity=2)
