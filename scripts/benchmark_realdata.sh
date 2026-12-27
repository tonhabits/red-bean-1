#!/usr/bin/env bash
# Benchmark data nyata RB1 — agregat atas jumlah baris berkas repo (angka nyata, bukan sintetis).
# Pemakaian: bash scripts/benchmark_realdata.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_REALDATA_V1.md}"
WORK="${WORK:-reports/local/bench_realdata}"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

FILES=(src/main.cpp data/train.txt data/validation.txt data/upgrade_train.txt data/upgrade_validation.txt data/aliases.txt)
VALS=$(wc -l "${FILES[@]}" | sed '$d' | awk '{printf "%s ", $1}')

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
    print "SUM=" s; print "MIN=" mn; print "MAX=" mx; print "COUNT=" n
    print "RANGE=" (mx - mn); print "MEAN=" int(s / n); print "MEDIAN=" med
}')

"$RB1" train data/train.txt data/validation.txt "$WORK/models/base.rbn" >/dev/null
"$RB1" upgrade "$WORK/models/base.rbn" data/upgrade_train.txt data/upgrade_validation.txt "$WORK/models/upgraded.rbn" >/dev/null
"$RB1" train data/experts_v2_train.txt data/experts_v2_validation.txt "$WORK/models/v2.rbn" >/dev/null

get_expect() { grep "^$1=" <<<"$EXPECT" | cut -d= -f2; }

check() {
    local label="$1" model="$2" instruction="$3" expected
    expected=$(get_expect "$label")
    local out
    out=$("$RB1" ask "$model" "$instruction" "$VALS" --sentence 2>&1) || true
    local got
    got=$(sed -nE 's/.* RESULT=(-?[0-9]+) .*/\1/p' <<<"$out" | head -n 1)
    local sentence
    sentence=$(sed -nE 's/^SENTENCE=//p' <<<"$out" | head -n 1)
    local status="GAGAL"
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
echo "# Benchmark Data Nyata RB1 v1 — agregat jumlah baris berkas repo"
echo
echo "Tanggal: 2026-12-28. Angka masukan adalah jumlah baris nyata berkas berikut di commit ini:"
echo
for f in "${FILES[@]}"; do echo "- \`$f\`"; done
echo
echo "Nilai: \`$VALS\`"
echo
echo "Ekspektasi dihitung terpisah dengan awk; model RB1 menjalankan instruksi yang sama."
echo
echo "## Hasil"
echo
echo "| Agregat | Instruksi | Ekspektasi | Hasil RB1 | Status | Kalimat |"
echo "|---|---|---|---|---|---|"
while IFS='|' read -r label ins exp got status sentence; do
    [[ -z "$label" ]] && continue
    printf '| %s | %s | %s | %s | %s | %s |\n' "$label" "$ins" "$exp" "$got" "$status" "$sentence"
done <<<"$RESULTS"
echo
echo "Lulus: $PASS/$TOTAL"
echo
echo "## Catatan"
echo
echo "- Data masukan nyata (dari repo), tetapi tugasnya tetap 7 agregat aritmetika sederhana;"
echo "  bukan benchmark bahasa atau penalaran umum."
echo "- SUM/MIN/MAX/COUNT/RANGE memakai model 6 expert hasil \`train\`+\`upgrade\`; MEAN/MEDIAN"
echo "  memakai model 5 expert baru (\`data/experts_v2_*\`)."
} >"$OUT"
cat "$OUT"
if [[ "$PASS" != "$TOTAL" ]]; then exit 1; fi
