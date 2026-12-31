#!/usr/bin/env bash
# Audit validasi menyeluruh RB2: ctest + benchmark lintas sumber v14 + ukuran artefak + checksum rilis
# + drift OpenAPI. Memerlukan biner hasil build (default build/rb1).
# Pemakaian: bash scripts/audit_validation.sh
# Env opsional: RB1=<path biner> BUILD=<folder build> OUT=<path laporan> WORK=<folder kerja>
set -uo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
BUILD="${BUILD:-build}"
OUT="${OUT:-reports/RB2_AUDIT_V1.md}"
WORK="${WORK:-reports/local/audit_validation}"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"
fail=0

if [[ ! -x "$RB1" ]]; then
    echo "GAGAL biner tidak ada: $RB1" >&2
    exit 1
fi

ctest_out=$(ctest --test-dir "$BUILD" -C Release --output-on-failure 2>&1)
ctest_rc=$?
ctest_line=$(grep -m1 'tests passed' <<<"$ctest_out" || echo "ctest tidak terbaca")
if [[ "$ctest_rc" -ne 0 ]]; then fail=1; fi

cross_out=$(RB1="$RB1" OUT="$WORK/cross.md" WORK="$WORK/cross_work" bash scripts/benchmark_rb2_crosssource_v14.sh 2>&1)
cross_rc=$?
cross_line=$(grep -m1 '^RB2_CROSSSOURCE_BENCH_V14_OK ' <<<"$cross_out" || true)
cross_total=$(sed -nE 's/^RB2_CROSSSOURCE_BENCH_V14_OK total=([0-9]+)\/([0-9]+) sources=([0-9]+)$/\1\/\2 sources=\3/p' <<<"$cross_line")
if [[ "$cross_rc" -ne 0 || -z "$cross_total" ]]; then fail=1; fi

size_out=$(RB1="$RB1" OUT="$WORK/size.md" WORK="$WORK/size_work" bash scripts/benchmark_artifact_size.sh 2>&1)
size_rc=$?
size_line=$(grep -m1 '^RB2_ARTIFACT_SIZE_OK ' <<<"$size_out" || true)
size_total=$(sed -nE 's/^RB2_ARTIFACT_SIZE_OK total=([0-9]+) budget=([0-9]+) pct=([0-9]+)$/\1\/\2/p' <<<"$size_line")
if [[ "$size_rc" -ne 0 || -z "$size_total" ]]; then fail=1; fi

chk_out=$(bash scripts/check_release_checksums.sh 2>&1)
chk_rc=$?
chk_line=$(grep -m1 '^RELEASE_CHECKSUMS_OK ' <<<"$chk_out" || true)
chk_dirs=$(sed -nE 's/^RELEASE_CHECKSUMS_OK dirs=([0-9]+)$/\1/p' <<<"$chk_line")
if [[ "$chk_rc" -ne 0 || -z "$chk_dirs" ]]; then fail=1; fi

oa_out=$(python3 scripts/check_openapi.py 2>&1)
oa_rc=$?
oa_line=$(grep -m1 '^OPENAPI_OK ' <<<"$oa_out" || true)
if [[ "$oa_rc" -ne 0 || -z "$oa_line" ]]; then fail=1; fi

status() { if [[ "$1" -eq 0 ]]; then echo OK; else echo GAGAL; fi; }

{
    echo "# Audit Validasi Menyeluruh RB2"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/audit_validation.sh\` (tanpa angka manual)"
    echo
    echo "## Ringkasan"
    echo
    if [[ "$fail" -eq 0 ]]; then
        echo "Status: **LULUS** — seluruh pemeriksaan di bawah OK."
    else
        echo "Status: **GAGAL** — ada pemeriksaan yang tidak OK."
    fi
    echo
    echo "## Hasil pemeriksaan"
    echo
    echo "| Pemeriksaan | Hasil | Status |"
    echo "|---|---|---|"
    echo "| ctest | $ctest_line | $(status "$ctest_rc") |"
    echo "| Benchmark lintas sumber v14 | ${cross_total:-tidak terbaca} | $(status "$cross_rc") |"
    echo "| Ukuran artefak B4 (total/batas) | ${size_total:-tidak terbaca} | $(status "$size_rc") |"
    echo "| Checksum rilis (direktori) | ${chk_dirs:-tidak terbaca} | $(status "$chk_rc") |"
    echo "| Drift OpenAPI | ${oa_line:-tidak terbaca} | $(status "$oa_rc") |"
    echo
    echo "## Catatan"
    echo
    echo "- \`verify.sh\` (tes penerimaan T07–T119) dijalankan terpisah sebelum audit ini; skrip ini tidak"
    echo "  mengulanginya agar tidak membangun ulang biner."
    echo "- Benchmark memakai biner yang diberikan lewat \`RB1\` dan model v3 yang dilatih ulang oleh"
    echo "  masing-masing skrip benchmark; angka ekspektasi dihitung terpisah dengan awk."
    echo "- Audit tidak mengubah kode atau berkas rilis; semua keluaran antara ada di folder kerja."
} >"$OUT"

if [[ "$fail" -eq 0 ]]; then
    echo "RB2_AUDIT_OK cross=${cross_total:-?} artifact=${size_total:-?} checksums=${chk_dirs:-?} openapi=ok ctest=ok"
    exit 0
fi
echo "RB2_AUDIT_FAILED lihat $OUT" >&2
exit 1
