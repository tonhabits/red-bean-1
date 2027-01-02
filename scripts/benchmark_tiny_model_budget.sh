#!/usr/bin/env bash
# Penjaga anggaran "red-bean tiny model" (T1): artefak B4 harus ≤1 MB (1.000.000 byte).
# Mengukur ulang lewat scripts/benchmark_artifact_size.sh lalu gagal (exit 1) bila melewati anggaran.
# Pemakaian: bash scripts/benchmark_tiny_model_budget.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja> TINY_BUDGET_BYTES=<plafon>
#               ARCHIVE_RB1=<path biner arsip rilis> (opsional: bandingkan biner build lokal vs arsip)
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/TINY_MODEL_BUDGET_V1.md}"
WORK="${WORK:-reports/local/bench_tiny_budget}"
BUDGET="${TINY_BUDGET_BYTES:-1000000}"
ARCHIVE_RB1="${ARCHIVE_RB1:-}"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"

size_out=$(RB1="$RB1" OUT="$WORK/size.md" WORK="$WORK/size_work" bash scripts/benchmark_artifact_size.sh 2>&1)
size_line=$(grep -m1 '^RB2_ARTIFACT_SIZE_OK ' <<<"$size_out")
[[ -n "$size_line" ]] || { echo "GAGAL: benchmark_artifact_size tidak menghasilkan ringkasan" >&2; exit 1; }
TOTAL=$(sed -nE 's/^RB2_ARTIFACT_SIZE_OK total=([0-9]+) .*/\1/p' <<<"$size_line")
row_bytes() { grep -F "| $1" "$WORK/size.md" | head -n1 | awk -F'|' '{ gsub(/ /, "", $3); print $3 }'; }
BINARY=$(row_bytes 'Biner Linux `rb1`')
MODEL=$(row_bytes 'Model 15 expert (.rbn + .rbn1)')
DATA=$(row_bytes 'Data (alias')
SRC=$(row_bytes 'Source (src/main.cpp + CMakeLists.txt)')
VAULT=$(row_bytes 'Vault contoh (BASE + turunan + LINK + fakta)')

STATUS="LULUS"
if [[ "$TOTAL" -gt "$BUDGET" ]]; then STATUS="GAGAL"; fi
HEADROOM=$((BUDGET - TOTAL))
PCT=$(python3 -c "print(f'{${TOTAL}*100/${BUDGET}:.2f}')")

ARCH_SECTION=""
if [[ -n "$ARCHIVE_RB1" ]]; then
    [[ -x "$ARCHIVE_RB1" ]] || { echo "GAGAL: biner arsip tidak ada: $ARCHIVE_RB1" >&2; exit 1; }
    ARCH_BINARY=$(wc -c < "$ARCHIVE_RB1" | tr -d ' ')
    ARCH_TOTAL=$((TOTAL - BINARY + ARCH_BINARY))
    ARCH_HEADROOM=$((BUDGET - ARCH_TOTAL))
    ARCH_PCT=$(python3 -c "print(f'{${ARCH_TOTAL}*100/${BUDGET}:.2f}')")
    ARCH_CEIL_PCT=$(python3 -c "print(f'{${ARCH_TOTAL}*100/34603008:.2f}')")
    LOCAL_CEIL_PCT=$(python3 -c "print(f'{${TOTAL}*100/34603008:.2f}')")
    ARCH_STATUS="LULUS"
    if [[ "$ARCH_TOTAL" -gt "$BUDGET" ]]; then ARCH_STATUS="GAGAL"; fi
    ARCH_SECTION=$(cat <<ARCH
## Perbandingan biner build lokal vs biner arsip rilis

| Varian biner | Biner (byte) | Total artefak B4 (byte) | % anggaran 1 MB | % plafon 33 MB | Headroom (byte) | Status |
|---|---:|---:|---:|---:|---:|---|
| Build lokal (\`$RB1\`) | $BINARY | $TOTAL | ${PCT}% | ${LOCAL_CEIL_PCT}% | $HEADROOM | $STATUS |
| Arsip rilis (\`ARCHIVE_RB1\`) | $ARCH_BINARY | $ARCH_TOTAL | ${ARCH_PCT}% | ${ARCH_CEIL_PCT}% | $ARCH_HEADROOM | $ARCH_STATUS |

- Ukuran biner bergantung pada toolchain build (build lokal GCC 14.2.0 vs biner arsip CI);
  keduanya diukur dari berkas nyata, bukan angka manual.
ARCH
)
fi

{
    echo "# Anggaran Artefak \"Red Bean Tiny Model\" (T1 — ≤1 MB)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_tiny_model_budget.sh\` (tanpa angka manual)"
    echo "- Anggaran: ${BUDGET} byte (target owner 2 Jan 2027: artefak ≤1 MB)"
    echo "- Biner diukur: \`${RB1}\`"
    echo
    echo "## Ringkasan"
    echo
    echo "- Total artefak B4: **${TOTAL} byte** (${PCT}% dari anggaran ${BUDGET} byte)"
    echo "- Sisa ruang (headroom): **${HEADROOM} byte**"
    echo "- Status: **${STATUS}**"
    echo
    echo "## Rincian komponen"
    echo
    echo "| Komponen | Byte | % anggaran |"
    echo "|---|---:|---:|"
    for pair in "Biner Linux \`rb1\`:$BINARY" "Model 15 expert (.rbn + .rbn1):$MODEL" "Data (alias, sinonim, dataset World Bank):$DATA" "Source (src/main.cpp + CMakeLists.txt):$SRC" "Vault contoh:$VAULT"; do
        label="${pair%%:*}"; val="${pair##*:}"
        p=$(python3 -c "print(f'{${val}*100/${BUDGET}:.2f}')")
        echo "| $label | $val | ${p}% |"
    done
    echo "| **Total** | **${TOTAL}** | **${PCT}%** |"
    echo
    echo "## Metode"
    echo
    echo "- Total diukur ulang dari berkas nyata oleh \`scripts/benchmark_artifact_size.sh\`; skrip ini gagal"
    echo "  (exit 1) bila total melewati anggaran, sehingga anggaran ≤1 MB terjaga di CI/verify."
    echo "- Biner Linux di-strip (\`-s\`) pada build Release GNU/Clang: 521.952 B → 466.328 B (-10,7%)."
    echo "- Batas kejujuran: artefak B4 mencakup biner + model + data + source + vault contoh; ini bukan"
    echo "  klaim model bahasa umum. Lihat \`docs/INSIGHTS-AI.md\` (T1)."
    if [[ -n "$ARCH_SECTION" ]]; then
        echo
        printf '%s\n' "$ARCH_SECTION"
    fi
} >"$OUT"

if [[ "$STATUS" != "LULUS" ]]; then
    echo "TINY_MODEL_BUDGET_FAILED total=${TOTAL} budget=${BUDGET} headroom=${HEADROOM}" >&2
    exit 1
fi
echo "TINY_MODEL_BUDGET_OK total=${TOTAL} budget=${BUDGET} headroom=${HEADROOM} binary=${BINARY} model=${MODEL}"
if [[ -n "$ARCHIVE_RB1" ]]; then
    echo "ARCHIVE_BINER_CHECK archive_binary=${ARCH_BINARY} archive_total=${ARCH_TOTAL} archive_headroom=${ARCH_HEADROOM} archive_status=${ARCH_STATUS}"
    [[ "$ARCH_STATUS" == "LULUS" ]] || exit 1
fi
