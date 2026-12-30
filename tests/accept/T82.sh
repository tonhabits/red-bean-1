#!/usr/bin/env bash
# Tes penerimaan T82: evaluasi ukuran artefak RB2 (B4) — total terukur vs batas 33 MB.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T82: $*"; fail=1; }

# 1) Run normal: total di bawah batas 33 MB, angka terukur.
out=$(RB1="$RB1" OUT="$TMP/size.md" WORK="$TMP/work" bash scripts/benchmark_artifact_size.sh 2>&1) || { fail_msg "benchmark ukuran gagal -> $out"; exit 1; }
echo "$out" | grep -qE '^RB2_ARTIFACT_SIZE_OK total=[0-9]+ budget=34603008 pct=[0-9]+$' || fail_msg "ringkasan salah: $out"

python3 - "$out" "$TMP/size.md" "$RB1" <<'PY' || fail_msg "laporan ukuran tidak konsisten"
import os
import re
import sys

out, report, binary = sys.argv[1], sys.argv[2], sys.argv[3]
m = re.search(r"^RB2_ARTIFACT_SIZE_OK total=(\d+) budget=(\d+) pct=(\d+)$", out, re.M)
assert m, out
total, budget, pct = map(int, m.groups())
assert budget == 33 * 1024 * 1024, budget
assert total <= budget, (total, budget)
assert pct == total * 10000 // budget, (pct, total, budget)

text = open(report).read()
assert "33 MB = 34603008 byte" in text, text
assert f"Total artefak: {total} byte dari batas {budget} byte" in text, text
assert f"Sisa ruang: {budget - total} byte" in text, text
assert "| Biner Linux `rb1` |" in text
assert "| Model 15 expert (.rbn + .rbn1) |" in text
assert "| Data (alias, sinonim, 15 dataset World Bank) |" in text
assert "| Source (src/main.cpp + CMakeLists.txt) |" in text
assert "| Vault contoh (BASE + turunan + LINK + fakta) |" in text

binary_bytes = os.path.getsize(binary)
row = re.search(r"\| Biner Linux `rb1` \| (\d+) \|", text)
assert row and int(row.group(1)) == binary_bytes, (row and row.group(1), binary_bytes)
PY

# 2) Plafon lebih kecil dari total -> skrip gagal (exit non-zero).
if RB1="$RB1" OUT="$TMP/small.md" WORK="$TMP/work2" BUDGET_BYTES=100 bash scripts/benchmark_artifact_size.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat total melebihi plafon"
fi

# 3) Deterministik: dua run pada biner sama menghasilkan total sama.
out2=$(RB1="$RB1" OUT="$TMP/size2.md" WORK="$TMP/work3" bash scripts/benchmark_artifact_size.sh 2>&1) || { fail_msg "run kedua gagal -> $out2"; exit 1; }
t1=$(sed -nE 's/^RB2_ARTIFACT_SIZE_OK total=([0-9]+) .*/\1/p' <<<"$out")
t2=$(sed -nE 's/^RB2_ARTIFACT_SIZE_OK total=([0-9]+) .*/\1/p' <<<"$out2")
[[ -n "$t1" && "$t1" == "$t2" ]] || fail_msg "total tidak deterministik: $t1 vs $t2"

# 4) Semua rilis punya SHA256SUMS yang konsisten (termasuk berkas yang diedit setelah rilis).
out=$(bash scripts/check_release_checksums.sh 2>&1) || { fail_msg "checksum rilis gagal -> $out"; exit 1; }
echo "$out" | grep -qE '^RELEASE_CHECKSUMS_OK dirs=[0-9]+$' || fail_msg "ringkasan checksum rilis salah: $out"
echo "$out" | grep -q '^GAGAL' && fail_msg "ada direktori rilis dengan checksum gagal"
out=$(cd releases/v0.33.0 && sha256sum -c SHA256SUMS 2>&1) || { fail_msg "SHA256SUMS v0.33.0 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^README.md: OK$' || fail_msg "README.md v0.33.0 tidak OK"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T82 OK"
