#!/usr/bin/env bash
# Tes penerimaan T84: audit validasi menyeluruh RB2 (ctest + benchmark v3 + ukuran + checksum + OpenAPI).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T84: $*"; fail=1; }

# 1) Audit pada build yang ada -> LULUS + ringkasan terbaca.
out=$(RB1="$RB1" BUILD="$(dirname "$RB1")" OUT="$TMP/audit.md" WORK="$TMP/work" bash scripts/audit_validation.sh 2>&1) || { fail_msg "audit gagal -> $out"; exit 1; }
echo "$out" | grep -qE '^RB2_AUDIT_OK cross=667/667 sources=7 artifact=711932/34603008 checksums=[0-9]+ openapi=ok ctest=ok$' || fail_msg "ringkasan audit salah: $out"

python3 - "$TMP/audit.md" <<'PY' || fail_msg "laporan audit tidak lengkap"
import sys

text = open(sys.argv[1]).read()
assert "# Audit Validasi Menyeluruh RB2" in text, text
assert "Status: **LULUS**" in text, text
assert "| ctest |" in text and "| OK |" in text, text
assert "| Benchmark lintas sumber v3 | 667/667 sources=7 | OK |" in text, text
assert "| Ukuran artefak B4 (total/batas) | 711932/34603008 | OK |" in text, text
assert "| Checksum rilis (direktori) |" in text, text
assert "| Drift OpenAPI | OPENAPI_OK paths=14" in text, text
assert "GAGAL" not in text.split("## Hasil pemeriksaan")[1], text
PY

# 2) Biner tidak ada -> exit non-zero.
if RB1="$TMP/tidak-ada" BUILD="$TMP" OUT="$TMP/x.md" WORK="$TMP/w2" bash scripts/audit_validation.sh >/dev/null 2>&1; then
    fail_msg "audit tidak gagal saat biner tidak ada"
fi

# 3) T79/T80 punya pembersih server di trap (tidak meninggalkan proses rb1 serve).
grep -q 'declare -F stop_server' tests/accept/T79.sh || fail_msg "T79 tanpa cleanup stop_server"
grep -q 'declare -F stop_server' tests/accept/T80.sh || fail_msg "T80 tanpa cleanup stop_server"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T84 OK"
