#!/usr/bin/env python3
"""Tes contoh alur red-bean (klaster proprietary) terhadap service LTC hidup.

Verifikasi: payload campuran K1/K2/K3 -> classify -> redact -> policy check
(profile="red-bean") -> process -> turunan siap repo/prompt Zona B + audit;
freepi dilarang permanen untuk semua kelas; tidak ada raw K3 di output/audit.

Run: python3 tests/test_redbean_flow.py -v
"""

import json
import os
import secrets
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, ROOT)
sys.path.insert(0, os.path.join(ROOT, "examples"))
import ltc_client  # noqa: E402
from redbean_flow_demo import run_flow  # noqa: E402


class TestRedBeanFlow(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.client = ltc_client.LTCClient()
        cls.flow = run_flow(cls.client)

    def test_mixed_payload_derivative_ready_for_repo_prompt(self):
        self.assertEqual(self.flow["profile"], "red-bean")
        self.assertFalse(self.flow["raw_k3_forwarded"])
        self.assertTrue(self.flow["freepi_forbidden"])
        by_id = {b["id"]: b for b in self.flow["items"]}
        self.assertEqual(by_id["redbean_public_docs"]["class"], "K1")
        self.assertEqual(by_id["redbean_internal_plan"]["class"], "K2")
        k3 = by_id["redbean_proprietary_k3"]
        self.assertEqual(k3["class"], "K3")
        self.assertTrue(k3["zone_b_ready"])
        self.assertIn("[REDACTED:", k3["redacted"])
        self.assertGreaterEqual(k3["total_redactions"], 5)
        self.assertFalse(k3["policy"]["raw_allowed"])
        self.assertEqual(k3["policy"]["raw_code"], "K3_ONLY_ZONE_A")
        self.assertTrue(k3["policy"]["derivative_allowed"])
        self.assertEqual(k3["policy"]["derivative_code"], "K3_DERIVATIVE_ONLY")
        self.assertFalse(k3["policy"]["freepi_allowed"])
        self.assertEqual(k3["policy"]["freepi_code"], "REDBEAN_FREEPI_FORBIDDEN")
        self.assertTrue(k3["policy"]["local_allowed"])
        for bundle in self.flow["items"]:
            self.assertFalse(bundle["freepi_allowed"])
            self.assertEqual(bundle["policy"]["profile"], "red-bean")
        blob = json.dumps(self.flow, ensure_ascii=False)
        self.assertNotIn("rb-canary-", blob)
        self.assertNotIn("ghp_REDBEAN", blob)

    def test_freepi_permanently_forbidden_all_classes(self):
        for cls in ("K1", "K2", "K3"):
            for deriv in (False, True):
                with self.subTest(cls=cls, derivative=deriv):
                    res = self.client.policy_check(cls, "freepi", derivative=deriv, profile="red-bean")
                    self.assertFalse(res["allowed"], res)
                    self.assertEqual(res["code"], "REDBEAN_FREEPI_FORBIDDEN")
                    self.assertEqual(res["profile"], "red-bean")
        # alias profil
        self.assertEqual(self.client.policy_check("K1", "freepi", profile="redbean")["code"],
                         "REDBEAN_FREEPI_FORBIDDEN")
        # perilaku generik tanpa profil tidak berubah: K1 boleh, K2/K3 tidak
        self.assertTrue(self.client.policy_check("K1", "freepi")["allowed"])
        self.assertFalse(self.client.policy_check("K2", "freepi")["allowed"])
        self.assertFalse(self.client.policy_check("K3", "freepi")["allowed"])
        # Zona A selalu boleh; K3 turunan ke Zona B boleh
        for cls in ("K1", "K2", "K3"):
            self.assertTrue(self.client.policy_check(cls, "A", profile="red-bean")["allowed"])
        self.assertTrue(self.client.policy_check("K3", "B", derivative=True, profile="red-bean")["allowed"])
        self.assertFalse(self.client.policy_check("K3", "B", profile="red-bean")["allowed"])

    def test_audit_recorded_without_raw_k3(self):
        nonce = secrets.token_hex(8)
        email = "rb-audit-%s@example-secret.test" % nonce
        text = "Dokumen proprietary red-bean belum publik: hubungi %s, token ghp_%s" % (
            email, ("AUDIT" + nonce).ljust(30, "W"))
        res = self.client.process(text, zone="B", profile="red-bean")
        self.assertEqual(res["class"], "K3")
        self.assertEqual(res["policy"]["profile"], "red-bean")
        self.assertTrue(res["policy"]["allowed"])
        self.assertNotIn(email, json.dumps(res))
        self.assertIn("[REDACTED:EMAIL]", res["redacted"])
        aud = self.client.audit_tail(limit=15)
        blob = json.dumps(aud)
        self.assertNotIn(email, blob)
        self.assertNotIn("ghp_AUDIT", blob)
        proc_entries = [e for e in aud["entries"] if e.get("action") == "process"]
        self.assertTrue(proc_entries)
        self.assertEqual(proc_entries[-1]["class"], "K3")
        self.assertEqual(proc_entries[-1]["result"].get("profile"), "red-bean")
        self.assertTrue(self.client.audit_verify()["ok"])
        self.assertGreaterEqual(self.flow["audit"]["new_entries"], 21)
        self.assertTrue(self.flow["audit"]["chain_ok"])

    def test_invalid_profile_rejected(self):
        with self.assertRaises(ltc_client.LTCError) as ctx:
            self.client.policy_check("K1", "B", profile="tidak-ada")
        self.assertEqual(ctx.exception.status, 400)


if __name__ == "__main__":
    unittest.main(verbosity=2)
