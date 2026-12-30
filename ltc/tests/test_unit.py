#!/usr/bin/env python3
"""Unit tests for LTC v0 core (stdlib unittest, no service required)."""

import hashlib
import json
import os
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
import ltc_core as core  # noqa: E402

# (pattern name, sample text, raw substring that must not survive)
REDACTION_SAMPLES = [
    ("private_key_block", "-----BEGIN RSA PRIVATE KEY-----\nMIIEowIBAAKCAQEA1234567890abcdef\n-----END RSA PRIVATE KEY-----", "MIIEowIBAAKCAQEA"),
    ("env_secret_line", "export MY_APP_SECRET=supersecretvalue123", "supersecretvalue123"),
    ("aws_access_key", "kunci AKIAIOSFODNN7EXAMPLE dipakai", "AKIAIOSFODNN7EXAMPLE"),
    ("aws_secret_key", "aws_secret_access_key = wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY", "wJalrXUtnFEMI"),
    ("github_token", "token ghp_1234567890abcdefghijklmnopqrstuvwxyz", "ghp_1234567890"),
    ("gitlab_token", "glpat-abcdefghijklmnop1234", "glpat-abcdef"),
    ("slack_token", "xoxb-123456789012-abcdefghijkl", "xoxb-123456789012"),
    ("npm_token", "npm_1234567890abcdefghijklmnopqrstuvwx", "npm_1234567890"),
    ("stripe_key", "sk_" + "live_" + "1234567890abcdefghijklmn", "sk_" + "live_" + "1234567890"),
    ("openai_key", "sk-proj-1234567890abcdefghijklmnop", "sk-proj-1234567890"),
    ("google_api_key", "AIza" + "A" * 35, "AIzaAAAAAAAAAA"),
    ("telegram_bot_token", "123456789:ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghi", "123456789:ABCDEF"),
    ("jwt", "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dozjgNryP4J3jVmNHl0w5N_XgL0n3I9PlFUP0THsR8U", "eyJhbGciOiJIUzI1NiJ9"),
    ("bearer_token", "Authorization: Bearer abcdef1234567890XYZ", "abcdef1234567890XYZ"),
    ("basic_auth", "Authorization: Basic dXNlcjpwYXNzd29yZA==", "dXNlcjpwYXNzd29yZA=="),
    ("url_credentials", "postgres://admin:hunter2secret@db.example.com:5432/app", "hunter2secret"),
    ("password_assignment", "password: rahasiaSekali123", "rahasiaSekali123"),
    ("api_key_assignment", "api_key = mySecretKeyValue12345", "mySecretKeyValue12345"),
    ("cookie_header", "Cookie: sessionid=abcdef1234567890; csrftoken=xyz987", "sessionid=abcdef1234567890"),
    ("otp_code", "Kode OTP Anda: 482913", "482913"),
    ("email", "Hubungi budi.santoso@example.co.id untuk detail", "budi.santoso@example.co.id"),
    ("phone_id", "Telepon 0812-3456-7890 sekarang", "0812-3456-7890"),
    ("phone_intl", "Call +1 415 555 2671 today", "+1 415 555 2671"),
    ("nik_context", "NIK: 3201010101900001", "3201010101900001"),
    ("credit_card", "Kartu kredit 4111 1111 1111 1111", "4111 1111 1111 1111"),
    ("nik_grouped", "Nomor 3201-0101-0190-0001 terdaftar", "3201-0101-0190-0001"),
    ("nik_bare16", "ID 3201010101900001", "3201010101900001"),
    ("npwp", "NPWP 01.234.567.8-901.000", "01.234.567.8-901.000"),
    ("npwp_context", "NPWP: 0123456789012345", "0123456789012345"),
    ("bank_account", "No. rekening: 1234567890", "1234567890"),
    ("passport", "Paspor: A1234567", "A1234567"),
    ("address_street", "Jl. Merdeka No. 10, Bandung", "Merdeka No. 10"),
    ("address_block", "Blok A12, perumahan", "Blok A12"),
    ("address_rt_rw", "RT 01/RW 02", "RT 01/RW 02"),
    ("address_admin", "Kec. Cibeunying, Bandung", "Cibeunying"),
    ("date_of_birth", "Tanggal lahir: 17-08-1990", "17-08-1990"),
    ("letter_body", "Dengan hormat,\nKami sampaikan penawaran harga khusus untuk proyek Anda.\nHormat kami,\nBudi Santoso\nDirektur", "penawaran harga khusus"),
]


class TestRedaction(unittest.TestCase):
    def test_pattern_count_at_least_20(self):
        self.assertGreaterEqual(len(core.PATTERNS), 20)
        self.assertGreaterEqual(len(set(core.PATTERN_NAMES)), 20)

    def test_each_pattern_redacts_and_is_idempotent(self):
        seen = set()
        for name, text, raw in REDACTION_SAMPLES:
            with self.subTest(pattern=name):
                red, counts = core.redact(text)
                placeholder = "[REDACTED:%s]" % name.upper()
                self.assertIn(placeholder, red, "missing placeholder for %s: %r" % (name, red))
                self.assertNotIn(raw, red, "raw value leaked for %s" % name)
                self.assertGreaterEqual(counts.get(name, 0), 1, "count missing for %s: %r" % (name, counts))
                red2, counts2 = core.redact(red)
                self.assertEqual(red2, red, "redaction not idempotent for %s" % name)
                self.assertEqual(counts2, {}, "re-redaction matched for %s: %r" % (name, counts2))
                seen.add(name)
        self.assertGreaterEqual(len(seen), 20)

    def test_clean_text_unchanged(self):
        text = "Halo dunia, ini teks biasa tanpa data sensitif."
        red, counts = core.redact(text)
        self.assertEqual(red, text)
        self.assertEqual(counts, {})

    def test_multiple_patterns_single_text(self):
        text = "Email a@b.co, telepon 081234567890, token ghp_1234567890abcdefghijklmnopqrstuvwxyz"
        red, counts = core.redact(text)
        for raw in ("a@b.co", "081234567890", "ghp_1234567890"):
            self.assertNotIn(raw, red)
        self.assertEqual(counts.get("email"), 1)
        self.assertEqual(counts.get("phone_id"), 1)
        self.assertEqual(counts.get("github_token"), 1)


class TestClassify(unittest.TestCase):
    def test_k1_public_docs(self):
        res = core.classify("README repo publik tonhabits/red-bean-1: dokumentasi open source dengan lisensi Apache-2.0 dan changelog.")
        self.assertEqual(res["class"], "K1", res)
        self.assertEqual(res["sha256"], hashlib.sha256("README repo publik tonhabits/red-bean-1: dokumentasi open source dengan lisensi Apache-2.0 dan changelog.".encode()).hexdigest())

    def test_k2_internal_plan(self):
        res = core.classify("Rencana koordinasi internal: catatan rapat sprint membahas roadmap dan backlog.")
        self.assertEqual(res["class"], "K2", res)

    def test_k3_secret_pattern(self):
        res = core.classify("api_key = mySecretKeyValue12345")
        self.assertEqual(res["class"], "K3", res)
        self.assertTrue(any(r.startswith("pattern:") for r in res["reasons"]), res)

    def test_k3_personal_data(self):
        for text in ("Hubungi budi@example.com", "NIK: 3201010101900001", "Telepon 0812-3456-7890"):
            res = core.classify(text)
            self.assertEqual(res["class"], "K3", (text, res))

    def test_k3_keyword(self):
        res = core.classify("Dokumen kontrak ini rahasia dan belum publik.")
        self.assertEqual(res["class"], "K3", res)

    def test_default_fail_closed_k2(self):
        res = core.classify("halo dunia apa kabar")
        self.assertEqual(res["class"], "K2", res)
        self.assertEqual(res["reasons"], ["default_fail_closed"])

    def test_public_text_with_secret_is_k3(self):
        res = core.classify("README publik tapi ada token ghp_1234567890abcdefghijklmnopqrstuvwxyz")
        self.assertEqual(res["class"], "K3", res)

    def test_reasons_do_not_echo_raw(self):
        res = core.classify("NIK: 3201010101900001 rahasia")
        blob = json.dumps(res)
        self.assertNotIn("3201010101900001", blob)


class TestHash(unittest.TestCase):
    def test_sha256_vector(self):
        self.assertEqual(core.sha256_hex("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")

    def test_sha256_empty(self):
        self.assertEqual(core.sha256_hex(""), hashlib.sha256(b"").hexdigest())


class TestPolicy(unittest.TestCase):
    def test_matrix(self):
        cases = [
            ("K1", "A", False, True),
            ("K2", "A", False, True),
            ("K3", "A", False, True),
            ("K1", "B", False, True),
            ("K2", "B", False, True),
            ("K3", "B", False, False),
            ("K3", "B", True, True),
            ("K1", "C", False, True),
            ("K2", "C", False, True),
            ("K3", "C", False, True),
            ("K1", "freepi", False, True),
            ("K2", "freepi", False, False),
            ("K2", "freepi", True, False),
            ("K3", "freepi", False, False),
            ("K3", "freepi", True, False),
        ]
        for cls, zone, deriv, expected in cases:
            with self.subTest(cls=cls, zone=zone, derivative=deriv):
                res = core.policy_check(cls, zone, derivative=deriv)
                self.assertEqual(res["allowed"], expected, res)

    def test_k3_zone_b_code(self):
        res = core.policy_check("K3", "B")
        self.assertEqual(res["code"], "K3_ONLY_ZONE_A")
        res2 = core.policy_check("K3", "B", derivative=True)
        self.assertEqual(res2["code"], "K3_DERIVATIVE_ONLY")

    def test_aliases_and_invalid(self):
        self.assertEqual(core.policy_check("k3", "local")["zone"], "A")
        self.assertEqual(core.policy_check("K2", "capy-ads")["zone"], "B")
        with self.assertRaises(ValueError):
            core.policy_check("K3", "mars")
        with self.assertRaises(ValueError):
            core.policy_check("K9", "A")

    def test_redbean_profile_freepi_forbidden(self):
        for cls in ("K1", "K2", "K3"):
            for deriv in (False, True):
                res = core.policy_check(cls, "freepi", derivative=deriv, profile="red-bean")
                self.assertFalse(res["allowed"], res)
                self.assertEqual(res["code"], "REDBEAN_FREEPI_FORBIDDEN")
                self.assertEqual(res["profile"], "red-bean")
        self.assertEqual(core.policy_check("K1", "freepi", profile="redbean")["code"], "REDBEAN_FREEPI_FORBIDDEN")
        self.assertTrue(core.policy_check("K1", "freepi")["allowed"])
        self.assertTrue(core.policy_check("K3", "A", profile="red-bean")["allowed"])
        self.assertTrue(core.policy_check("K3", "B", derivative=True, profile="red-bean")["allowed"])
        self.assertFalse(core.policy_check("K3", "B", profile="red-bean")["allowed"])
        with self.assertRaises(ValueError):
            core.policy_check("K1", "B", profile="unknown")

    def test_process_payload_redbean_profile(self):
        res = core.process_payload("Dokumen proprietary red-bean: email a@b.co", zone="B", profile="red-bean")
        self.assertEqual(res["class"], "K3")
        self.assertEqual(res["policy"]["profile"], "red-bean")
        self.assertTrue(res["policy"]["allowed"])
        self.assertEqual(res["policy"]["code"], "K3_DERIVATIVE_ONLY")

    def test_proprietary_keyword_k3(self):
        res = core.classify("Kode proprietary red-bean engine v9 belum publik")
        self.assertEqual(res["class"], "K3", res)


class TestAudit(unittest.TestCase):
    def test_append_chain_verify_and_tamper(self):
        with tempfile.TemporaryDirectory() as td:
            path = os.path.join(td, "audit.log")
            log = core.AuditLog(path=path, fsync=False)
            e1 = log.append("classify", {"class": "K1"}, cls="K1", input_sha256="a" * 64, input_len=10)
            e2 = log.append("redact", {"counts": {"email": 1}}, cls="K3", input_sha256="b" * 64, input_len=20)
            self.assertEqual(e1["seq"], 1)
            self.assertEqual(e2["seq"], 2)
            self.assertEqual(e2["prev_hash"], e1["entry_hash"])
            self.assertEqual(log.count(), 2)
            self.assertTrue(log.verify()["ok"])
            self.assertEqual(log.verify()["entries"], 2)
            self.assertEqual(len(log.tail(10)), 2)
            self.assertEqual(oct(os.stat(path).st_mode & 0o777), "0o600")

            # reload from disk continues chain
            log2 = core.AuditLog(path=path, fsync=False)
            e3 = log2.append("hash", {"sha256": "c" * 64})
            self.assertEqual(e3["seq"], 3)
            self.assertEqual(e3["prev_hash"], e2["entry_hash"])
            self.assertTrue(log2.verify()["ok"])

            # tamper detection
            with open(path, "r", encoding="utf-8") as f:
                lines = f.readlines()
            lines[1] = lines[1].replace('"email":1', '"email":2')
            with open(path, "w", encoding="utf-8") as f:
                f.writelines(lines)
            res = log2.verify()
            self.assertFalse(res["ok"])
            self.assertEqual(res["broken_at"], 2)

    def test_no_raw_fields(self):
        with tempfile.TemporaryDirectory() as td:
            path = os.path.join(td, "audit.log")
            log = core.AuditLog(path=path, fsync=False)
            log.append("redact", {"counts": {"email": 1}}, cls="K3", input_sha256="d" * 64, input_len=5)
            with open(path, "r", encoding="utf-8") as f:
                entry = json.loads(f.readline())
            self.assertNotIn("text", entry)
            self.assertNotIn("raw", entry)
            self.assertNotIn("redacted", entry)


class TestToken(unittest.TestCase):
    def test_generate_and_write_atomic_mode_0600(self):
        with tempfile.TemporaryDirectory() as td:
            p = os.path.join(td, "data", "token")
            tok = core.generate_token()
            self.assertGreaterEqual(len(tok), 64)
            out = core.write_token_atomic(tok, path=p)
            self.assertEqual(out, p)
            self.assertEqual(oct(os.stat(p).st_mode & 0o777), "0o600")
            self.assertEqual(oct(os.stat(os.path.dirname(p)).st_mode & 0o777), "0o700")
            self.assertEqual(core.load_token(p), tok)
            self.assertFalse(os.path.exists(p + ".tmp.%d" % os.getpid()))

    def test_unsafe_mode_rejected(self):
        with tempfile.TemporaryDirectory() as td:
            p = os.path.join(td, "token")
            core.write_token_atomic(core.generate_token(), path=p)
            os.chmod(p, 0o644)
            with self.assertRaises(PermissionError):
                core.load_token(p)

    def test_short_token_rejected(self):
        with self.assertRaises(ValueError):
            core.write_token_atomic("short")


if __name__ == "__main__":
    unittest.main(verbosity=2)
