#!/usr/bin/env python3
"""Pre-commit gate LTC untuk repo red-bean (profile red-bean, freepi dilarang permanen).

Memindai berkas staged (`git diff --cached --name-only`) atau daftar `--files` lewat
LTC service Zona A (default 127.0.0.1:8795; env `LTC_URL`/`LTC_TOKEN`) dengan alur
`process(zone="B", profile="red-bean")`:

- K3 dengan redaksi > 0 (rahasia/PII mentah yang cocok pola) -> tolak commit;
- policy freepi untuk semua kelas harus `allowed: false` (REDBEAN_FREEPI_FORBIDDEN);
- folder `ltc/` (vendored LTC + fixture sintetis) dilewati.

Pemakaian:
    python3 scripts/ltc_gate.py                # berkas staged
    python3 scripts/ltc_gate.py --files a.md   # berkas tertentu
"""

import argparse
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "ltc"))

import ltc_client  # noqa: E402

SKIP_PREFIXES = ("ltc/",)
SCAN_EXTS = (
    ".py", ".md", ".txt", ".json", ".yml", ".yaml", ".toml",
    ".c", ".cpp", ".h", ".hpp", ".sh",
)


def staged_files():
    result = subprocess.run(
        ["git", "diff", "--cached", "--name-only", "--diff-filter=ACMR"],
        capture_output=True,
        text=True,
        cwd=str(ROOT),
    )
    if result.returncode != 0:
        raise SystemExit("LTC gate: git diff --cached gagal: " + result.stderr.strip())
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]


def main():
    parser = argparse.ArgumentParser(description="Pre-commit gate LTC (profile red-bean)")
    parser.add_argument("--files", nargs="*", default=None, help="berkas yang dipindai (default: staged)")
    args = parser.parse_args()

    files = staged_files() if args.files is None else args.files
    client = ltc_client.LTCClient()

    bad = []
    checked = 0

    for cls in ("K1", "K2", "K3"):
        policy = client.policy_check(cls, "freepi", profile="red-bean")
        if policy.get("allowed"):
            bad.append(("<policy>", cls, ["freepi_allowed"], {}))

    for rel in files:
        normalized = rel.replace(os.sep, "/")
        while normalized.startswith("./"):
            normalized = normalized[2:]
        if normalized.startswith(SKIP_PREFIXES):
            continue
        if not normalized.endswith(SCAN_EXTS):
            continue
        path = Path(rel) if os.path.isabs(rel) else ROOT / normalized
        try:
            text = path.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        checked += 1
        result = client.process(text, zone="B", profile="red-bean")
        if result["class"] == "K3" and result["total_redactions"] > 0:
            bad.append((normalized, result["class"], result["reasons"], result["counts"]))

    if bad:
        print("LTC gate: tolak commit — K3/rahasia mentah terdeteksi (redact dulu / simpan di Zona A):")
        for item in bad:
            print(" -", item[0], item[2], item[3])
        return 1

    print(f"LTC gate: OK (profile red-bean, freepi dilarang, {checked} berkas dipindai)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
