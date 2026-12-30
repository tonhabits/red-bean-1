#!/usr/bin/env python3
"""Demo alur thread LTC (Zona A -> Zona B):

payload campuran K1/K2/K3 -> classify -> redact -> policy check -> turunan siap Zona B
+ audit tercatat; memverifikasi tidak ada raw K3 di output.

Jalankan (service harus hidup): python3 ~/.capy/ltc/examples/thread_flow_demo.py
"""

import json
import os
import secrets
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
import ltc_client  # noqa: E402


def main():
    client = ltc_client.LTCClient()
    nonce = secrets.token_hex(6)
    k3_email = "demo-canary-%s@example-secret.test" % nonce
    k3_token = "ghp_" + ("DEMO" + nonce).ljust(30, "Z")
    k3_nik = "327301010199" + ("%04d" % (int(nonce[:4], 16) % 10000))
    k3_phone = "0812-3456-7890"
    k3_letter_phrase = "penawaran kontrak rahasia senilai Rp 150.000.000 untuk klien " + nonce
    raw_canaries = [k3_email, k3_token, k3_nik, k3_phone, k3_letter_phrase]

    payloads = [
        {"id": "public_readme", "expected": "K1",
         "text": "README repo publik tonhabits/red-bean-1: dokumentasi open source lisensi Apache-2.0 dan changelog."},
        {"id": "internal_plan", "expected": "K2",
         "text": "Rencana koordinasi internal: catatan rapat sprint membahas roadmap dan backlog."},
        {"id": "sensitive_mixed", "expected": "K3",
         "text": ("Dengan hormat,\nMohon proses data klien: email %s, token %s, NIK %s, HP %s.\n%s\n"
                  "Hormat kami,\nTim LTC\n") % (k3_email, k3_token, k3_nik, k3_phone, k3_letter_phrase)},
    ]

    audit_before = client.audit_tail(limit=1)["count"]
    bundles = []
    for item in payloads:
        cls = client.classify(item["text"])
        red = client.redact(item["text"])
        raw_policy = client.policy_check(cls["class"], "B", derivative=False)
        deriv_policy = client.policy_check(cls["class"], "B", derivative=True)
        if cls["class"] != item["expected"]:
            raise SystemExit("classify mismatch for %s: expected %s got %s (%s)" % (
                item["id"], item["expected"], cls["class"], cls["reasons"]))
        if cls["class"] == "K3" and raw_policy["allowed"]:
            raise SystemExit("K3 raw must not be allowed to Zone B")
        if not deriv_policy["allowed"]:
            raise SystemExit("derivative must be allowed to Zone B for %s" % item["id"])
        bundles.append({
            "id": item["id"],
            "class": cls["class"],
            "reasons": cls["reasons"],
            "redacted": red["redacted"],
            "counts": red["counts"],
            "total_redactions": red["total_redactions"],
            "sha256_in": red["sha256_in"],
            "sha256_out": red["sha256_out"],
            "zone_b_ready": True,
            "policy": {
                "raw_allowed": raw_policy["allowed"],
                "raw_code": raw_policy["code"],
                "derivative_allowed": deriv_policy["allowed"],
                "derivative_code": deriv_policy["code"],
            },
        })

    result = {
        "flow": "classify -> redact -> policy_check -> zone_b_derivative",
        "items": bundles,
        "raw_k3_forwarded": False,
    }
    serialized = json.dumps(result, ensure_ascii=False)
    for canary in raw_canaries:
        if canary in serialized:
            raise SystemExit("raw K3 leaked into Zone B bundle")
    k3_bundle = [b for b in bundles if b["id"] == "sensitive_mixed"][0]
    if k3_bundle["class"] != "K3" or k3_bundle["total_redactions"] < 5 or "[REDACTED:" not in k3_bundle["redacted"]:
        raise SystemExit("K3 bundle not properly redacted")
    if k3_bundle["policy"]["raw_allowed"] is not False or k3_bundle["policy"]["derivative_allowed"] is not True:
        raise SystemExit("K3 policy check mismatch")

    audit_after = client.audit_tail(limit=30)
    new_entries = [e for e in audit_after["entries"] if e["seq"] > audit_before]
    if len(new_entries) < 12:
        raise SystemExit("expected >=12 audit entries, got %d" % len(new_entries))
    if not all(e.get("action") in ("classify", "redact", "policy_check") for e in new_entries):
        raise SystemExit("unexpected audit action")
    if any(c in json.dumps(new_entries) for c in raw_canaries):
        raise SystemExit("raw K3 found in audit entries")
    verify = client.audit_verify()
    if not verify.get("ok"):
        raise SystemExit("audit chain verify failed")

    result["audit"] = {
        "entries_before": audit_before,
        "entries_after": audit_after["count"],
        "new_entries": len(new_entries),
        "chain_ok": True,
    }
    result["checks"] = [
        "no raw K3 in Zone B bundle",
        "audit recorded without raw data",
        "K3 raw denied for Zone B",
        "K3 derivative allowed for Zone B",
    ]
    print(json.dumps(result, ensure_ascii=False, indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
