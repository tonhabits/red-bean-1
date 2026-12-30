#!/usr/bin/env python3
"""Pre-commit gate LTC untuk repo red-bean (profile red-bean, freepi dilarang permanen).

Memindai perubahan staged (`git diff --cached`): baris yang ditambahkan pada berkas yang
diubah + seluruh isi berkas baru; atau daftar `--files` (seluruh isi berkas) lewat LTC
service Zona A (default 127.0.0.1:8795; env `LTC_URL`/`LTC_TOKEN`) dengan alur
`process(zone="B", profile="red-bean")`:

- K3 dengan redaksi > 0 (rahasia/PII mentah yang cocok pola) -> tolak commit;
- policy freepi untuk semua kelas harus `allowed: false` (REDBEAN_FREEPI_FORBIDDEN);
- folder `ltc/` (vendored LTC + fixture sintetis) dilewati.

Pemakaian:
    python3 scripts/ltc_gate.py                # perubahan staged
    python3 scripts/ltc_gate.py --files a.md   # berkas tertentu (isi penuh)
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


def git_output(args):
    result = subprocess.run(
        ["git"] + args,
        capture_output=True,
        text=True,
        cwd=str(ROOT),
    )
    if result.returncode != 0:
        raise SystemExit("LTC gate: git " + " ".join(args) + " gagal: " + result.stderr.strip())
    return result.stdout


def staged_changes():
    added = set(git_output(["diff", "--cached", "--name-only", "--diff-filter=A"]).splitlines())
    changed = [
        line.strip()
        for line in git_output(["diff", "--cached", "--name-only", "--diff-filter=ACMR"]).splitlines()
        if line.strip()
    ]
    entries = []
    for rel in changed:
        normalized = rel.replace(os.sep, "/")
        if normalized in added:
            path = ROOT / normalized
            try:
                entries.append((normalized, path.read_text(encoding="utf-8")))
            except (OSError, UnicodeDecodeError):
                continue
            continue
        diff = git_output(["diff", "--cached", "--unified=0", "--", normalized])
        added_lines = [
            line[1:]
            for line in diff.splitlines()
            if line.startswith("+") and not line.startswith("+++")
        ]
        if added_lines:
            entries.append((normalized, "\n".join(added_lines)))
    return entries


def explicit_files(files):
    entries = []
    for rel in files:
        path = Path(rel) if os.path.isabs(rel) else ROOT / rel
        try:
            entries.append((rel, path.read_text(encoding="utf-8")))
        except (OSError, UnicodeDecodeError):
            continue
    return entries


def main():
    parser = argparse.ArgumentParser(description="Pre-commit gate LTC (profile red-bean)")
    parser.add_argument("--files", nargs="*", default=None, help="berkas yang dipindai penuh (default: perubahan staged)")
    args = parser.parse_args()

    if args.files is None:
        entries = staged_changes()
    else:
        entries = explicit_files(args.files)

    client = ltc_client.LTCClient()

    bad = []
    checked = 0

    for cls in ("K1", "K2", "K3"):
        policy = client.policy_check(cls, "freepi", profile="red-bean")
        if policy.get("allowed"):
            bad.append(("<policy>", cls, ["freepi_allowed"], {}))

    for rel, text in entries:
        normalized = rel.replace(os.sep, "/")
        while normalized.startswith("./"):
            normalized = normalized[2:]
        if normalized.startswith(SKIP_PREFIXES):
            continue
        if not normalized.endswith(SCAN_EXTS):
            continue
        if not text.strip():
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
