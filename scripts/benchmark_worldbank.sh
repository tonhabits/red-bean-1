#!/usr/bin/env bash
# Benchmark data nyata eksternal RB1 — agregat populasi 2023 dari World Bank API.
# Pemakaian: bash scripts/benchmark_worldbank.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_WORLDBANK_V1.md}"
WORK="${WORK:-reports/local/bench_worldbank}"
DATA="data/worldbank_population_2023.txt"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

VALS=$(awk '!/^#/ && NF >= 2 { printf "%d ", int($NF / 1000000) }' "$DATA")

EXPECT=$(awk -v vals="$VALS" 'BEGIN {
    n = split(vals, a, " ")
    s = 0; mn = 1e18; mx = -1e18
    for (i = 1; i <= n; i++) {
        v = a[i] + 0; s += v
        if (v < mn) mn = v
        if (v > mx) mx = v
        b[i] = v
    }
    for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++)
        if (b[j] < b[i]) { t = b[i]; b[i] = b[j]; b[j] = t }
    mid = int(n / 2)
    med = (n % 2 == 1) ? b[mid + 1] : int((b[mid] + b[mid + 1]) / 2)
    printf "SUM=%.0f\nMIN=%.0f\nMAX=%.0f\nCOUNT=%d\nRANGE=%.0f\nMEAN=%.0f\nMEDIAN=%.0f\n", s, mn, mx, n, mx - mn, int(s / n), med
}')

"$RB1" train data/train.txt data/validation.txt "$WORK/models/base.rbn" >/dev/null
"$RB1" upgrade "$WORK/models/base.rbn" data/upgrade_train.txt data/upgrade_validation.txt "$WORK/models/upgraded.rbn" >/dev/null
"$RB1" train data/experts_v2_train.txt data/experts_v2_validation.txt "$WORK/models/v2.rbn" >/dev/null

get_expect() { grep "^$1=" <<<"$EXPECT" | cut -d= -f2; }

check() {
    local label="$1" model="$2" instruction="$3" expected
    expected=$(get_expect "$label")
    local out got sentence status="GAGAL"
    out=$("$RB1" ask "$model" "$instruction" "$VALS" --sentence 2>&1) || true
    got=$(sed -nE 's/.* RESULT=(-?[0-9]+) .*/\1/p' <<<"$out" | head -n 1)
    sentence=$(sed -nE 's/^SENTENCE=//p' <<<"$out" | head -n 1)
    if [[ "$got" == "$expected" ]]; then status="OK"; fi
    echo "$label|$instruction|$expected|$got|$status|$sentence"
}

RESULTS=""
for pair in "SUM jumlahkan" "MIN terkecil" "MAX terbesar" "COUNT banyaknya" "RANGE rentang"; do
    set -- $pair
    RESULTS+="$(check "$1" "$WORK/models/upgraded.rbn" "$2")"$'\n'
done
for pair in "MEAN mean" "MEDIAN median"; do
    set -- $pair
    RESULTS+="$(check "$1" "$WORK/models/v2.rbn" "$2")"$'\n'
done

PASS=$(grep -c '|OK|' <<<"$RESULTS" || true)
TOTAL=7

{
echo "# Benchmark Data Nyata Eksternal v1 — populasi 10 negara (World Bank 2023)"
echo
echo "Tanggal: 2026-12-28. Sumber: World Bank API \`SP.POP.TOTL\` 2023 (lastupdated 2026-12-16),"
echo "disalin apa adanya ke \`$DATA\`. Nilai: \`$VALS\`"
echo
echo "Ekspektasi dihitung terpisah dengan awk; model RB1 menjalankan instruksi yang sama."
echo
echo "## Hasil"
echo
echo "| Agregat | Instruksi | Ekspektasi | Hasil RB1 | Status |"
echo "|---|---|---|---|---|"
while IFS='|' read -r label ins exp got status sentence; do
    [[ -z "$label" ]] && continue
    printf '| %s | %s | %s | %s | %s |\n' "$label" "$ins" "$exp" "$got" "$status"
done <<<"$RESULTS"
echo
echo "Lulus: $PASS/$TOTAL"
echo
echo "## Catatan"
echo
echo "- Data eksternal nyata (10 negara), tetapi tugasnya 7 agregat aritmetika; bukan benchmark"
echo "  penalaran atau bahasa umum, dan bukan AA/Epoch-style."
echo "- Nilai populasi diskalakan ke juta jiwa (pembagian integer 10^6) karena parser RB1 membatasi"
echo "  nilai absolut <= 1.000.000; nilai mentah dari API ditolak (lihat catatan ledger)."
} >"$OUT"
cat "$OUT"
if [[ "$PASS" != "$TOTAL" ]]; then exit 1; fi
