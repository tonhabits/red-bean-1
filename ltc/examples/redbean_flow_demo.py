#!/usr/bin/env python3
"""Demo + self-check alur red-bean (klaster proprietary) di LTC.

Payload campuran K1/K2/K3 -> classify -> redact -> policy check (profile="red-bean")
-> process -> turunan siap repo/prompt Zona B + audit.

Memverifikasi:
- freepi DILARANG PERMANEN untuk klaster red-bean (semua kelas, termasuk K1);
- K3 mentah tidak boleh ke Zona B; turunan teredaksi/label/hash boleh;
- tidak ada raw K3 di bundle turunan maupun di audit;
- audit tercatat dan hash chain terverifikasi.

Jalankan (service harus hidup): python3 ~/.capy/ltc/examples/redbean_flow_demo.py
"""

import json
import os
import secrets
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
import ltc_client  # noqa: E402

PROFILE = "red-bean"


def run_flow(client, nonce=None):
    nonce = nonce or secrets.token_hex(6)
    k3_email = "rb-canary-%s@example-secret.test" % nonce
    k3_token = "ghp_" + ("REDBEAN" + nonce).ljust(30, "Q")
    k3_nik = "327301010199" + ("%04d" % (int(nonce[:4], 16) % 10000))
    k3_phone = "0812-3456-7890"
    k3_phrase = "algoritma proprietary red-bean engine v9 dan kontrak senilai Rp 250.000.000 klien " + nonce
    k3_pass = "RbCanaryPass" + nonce
    raw_canaries = [k3_email, k3_token, k3_nik, k3_phone, k3_phrase, k3_pass]

    payloads = [
        {"id": "redbean_public_docs", "expected": "K1",
         "text": "README repo publik red-bean-1: dokumentasi open source lisensi Apache-2.0 dan changelog."},
        {"id": "redbean_internal_plan", "expected": "K2",
         "text": "Rencana koordinasi internal red-bean: catatan rapat sprint membahas roadmap dan backlog."},
        {"id": "redbean_proprietary_k3", "expected": "K3",
         "text": ("Dokumen proprietary red-bean (belum publik): email %s, token %s, NIK %s, HP %s, "
                  "password: %s.\nDengan hormat,\n%s.\nHormat kami,\nTim Red Bean\n") % (
                      k3_email, k3_token, k3_nik, k3_phone, k3_pass, k3_phrase)},
    ]

    audit_before = client.audit_tail(limit=1)["count"]
    bundles = []
    for item in payloads:
        cls = client.classify(item["text"])
        red = client.redact(item["text"])
        raw_policy_b = client.policy_check(cls["class"], "B", profile=PROFILE)
        deriv_policy_b = client.policy_check(cls["class"], "B", derivative=True, profile=PROFILE)
        freepi_policy = client.policy_check(cls["class"], "freepi", profile=PROFILE)
        local_policy = client.policy_check(cls["class"], "A", profile=PROFILE)
        proc = client.process(item["text"], zone="B", profile=PROFILE)

        if cls["class"] != item["expected"]:
            raise SystemExit("classify mismatch for %s: expected %s got %s (%s)" % (
                item["id"], item["expected"], cls["class"], cls["reasons"]))
        if freepi_policy["allowed"] or freepi_policy["code"] != "REDBEAN_FREEPI_FORBIDDEN":
            raise SystemExit("freepi must be permanently forbidden for red-bean (%s)" % item["id"])
        if not local_policy["allowed"]:
            raise SystemExit("Zone A must always be allowed (%s)" % item["id"])
        if cls["class"] == "K3":
            if raw_policy_b["allowed"] or raw_policy_b["code"] != "K3_ONLY_ZONE_A":
                raise SystemExit("raw K3 must be denied for Zone B (%s)" % item["id"])
            if not deriv_policy_b["allowed"] or deriv_policy_b["code"] != "K3_DERIVATIVE_ONLY":
                raise SystemExit("K3 derivative must be allowed for Zone B (%s)" % item["id"])
        else:
            if not raw_policy_b["allowed"] or not deriv_policy_b["allowed"]:
                raise SystemExit("K1/K2 must be allowed for Zone B (%s)" % item["id"])
        if not proc["policy"]["allowed"] or proc["policy"].get("profile") != PROFILE:
            raise SystemExit("process policy mismatch (%s)" % item["id"])

        bundles.append({
            "id": item["id"],
            "class": cls["class"],
            "reasons": cls["reasons"],
            "redacted": proc["redacted"],
            "counts": proc["counts"],
            "total_redactions": proc["total_redactions"],
            "sha256_in": proc["sha256_in"],
            "sha256_out": proc["sha256_out"],
            "zone_b_ready": True,
            "freepi_allowed": False,
            "policy": {
                "profile": PROFILE,
                "raw_allowed": raw_policy_b["allowed"],
                "raw_code": raw_policy_b["code"],
                "derivative_allowed": deriv_policy_b["allowed"],
                "derivative_code": deriv_policy_b["code"],
                "freepi_allowed": freepi_policy["allowed"],
                "freepi_code": freepi_policy["code"],
                "local_allowed": local_policy["allowed"],
            },
        })

    result = {
        "flow": "classify -> redact -> policy_check(profile=red-bean) -> process -> zone_b_derivative",
        "profile": PROFILE,
        "items": bundles,
        "raw_k3_forwarded": False,
        "freepi_forbidden": True,
    }
    serialized = json.dumps(result, ensure_ascii=False)
    for canary in raw_canaries:
        if canary in serialized:
            raise SystemExit("raw K3 leaked into red-bean Zone B bundle")
    k3_bundle = [b for b in bundles if b["id"] == "redbean_proprietary_k3"][0]
    if k3_bundle["class"] != "K3" or k3_bundle["total_redactions"] < 5 or "[REDACTED:" not in k3_bundle["redacted"]:
        raise SystemExit("K3 bundle not properly redacted")

    audit_after = client.audit_tail(limit=60)
    new_entries = [e for e in audit_after["entries"] if e["seq"] > audit_before]
    if len(new_entries) < 21:
        raise SystemExit("expected >=21 audit entries, got %d" % len(new_entries))
    allowed_actions = ("classify", "redact", "process", "policy_check")
    if not all(e.get("action") in allowed_actions for e in new_entries):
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
        "no raw K3 in Zone B repo/prompt bundle",
        "audit recorded without raw data",
        "K3 raw denied for Zone B; derivative allowed",
        "freepi permanently forbidden for red-bean (all classes)",
        "Zone A always allowed",
    ]
    return result


def main():
    client = ltc_client.LTCClient()
    result = run_flow(client)
    print(json.dumps(result, ensure_ascii=False, indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
