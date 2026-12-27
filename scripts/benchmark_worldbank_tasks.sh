#!/usr/bin/env bash
# Benchmark tugas data nyata RB1 — 70 tugas agregat per negara (World Bank 2019-2023).
# Pemakaian: bash scripts/benchmark_worldbank_tasks.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_WORLDBANK_TASKS_V1.md}"
WORK="${WORK:-reports/local/bench_worldbank_tasks}"
DATA="data/worldbank_population_2019_2023.txt"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

"$RB1" train data/train.txt data/validation.txt "$WORK/models/base.rbn" >/dev/null
"$RB1" upgrade "$WORK/models/base.rbn" data/upgrade_train.txt data/upgrade_validation.txt "$WORK/models/upgraded.rbn" >/dev/null
"$RB1" train data/experts_v2_train.txt data/experts_v2_validation.txt "$WORK/models/v2.rbn" >/dev/null

TASKS="$WORK/tasks.tsv"
awk -F'|' '!/^#/ && NF == 3 {
    gsub(/^ +| +$/, "", $1); gsub(/^ +| +$/, "", $3)
    if (!($1 in seen)) { order[++n] = $1; seen[$1] = 1 }
    vals[$1] = (vals[$1] == "" ? $3 : vals[$1] " " $3)
}
END {
    for (i = 1; i <= n; i++) {
        c = order[i]; m = split(vals[c], a, " ")
        s = 0; mn = a[1] + 0; mx = a[1] + 0
        for (j = 1; j <= m; j++) {
            v = a[j] + 0; s += v
            if (v < mn) mn = v
            if (v > mx) mx = v
            b[j] = v
        }
        for (j = 1; j <= m; j++) for (k = j + 1; k <= m; k++)
            if (b[k] < b[j]) { t = b[j]; b[j] = b[k]; b[k] = t }
        mid = int(m / 2)
        med = (m % 2 == 1) ? b[mid + 1] : int((b[mid] + b[mid + 1]) / 2)
        printf "%s|jumlahkan|SUM|%d|%s\n", c, s, vals[c]
        printf "%s|terbesar|MAX|%d|%s\n", c, mx, vals[c]
        printf "%s|terkecil|MIN|%d|%s\n", c, mn, vals[c]
        printf "%s|banyaknya|COUNT|%d|%s\n", c, m, vals[c]
        printf "%s|rentang|RANGE|%d|%s\n", c, mx - mn, vals[c]
        printf "%s|mean|MEAN|%d|%s\n", c, int(s / m), vals[c]
        printf "%s|median|MEDIAN|%d|%s\n", c, med, vals[c]
    }
}' "$DATA" >"$TASKS"

TOTAL=0
PASS=0
ROWS=""
while IFS='|' read -r country instruction label expected vals; do
    TOTAL=$((TOTAL + 1))
    case "$label" in
        MEAN|MEDIAN) model="$WORK/models/v2.rbn" ;;
        *) model="$WORK/models/upgraded.rbn" ;;
    esac
    out=$("$RB1" ask "$model" "$instruction" "$vals" 2>&1) || true
    got=$(sed -nE 's/.* RESULT=(-?[0-9]+) .*/\1/p' <<<"$out" | head -n 1)
    status="GAGAL"
    if [[ "$got" == "$expected" ]]; then status="OK"; PASS=$((PASS + 1)); fi
    ROWS+="| $country | $label | $expected | $got | $status |"$'\n'
done <"$TASKS"

{
echo "# Benchmark Tugas Data Nyata v1 — 70 agregat per negara (World Bank 2019-2023)"
echo
echo "Tanggal: 2026-12-28. Sumber: World Bank API \`SP.POP.TOTL\` 2019-2023 (lastupdated 2026-12-16),"
echo "disalin apa adanya ke \`$DATA\`. 10 negara x 7 agregat = $TOTAL tugas."
echo
echo "Ekspektasi dihitung terpisah dengan awk; model RB1 menjalankan instruksi yang sama."
echo
echo "## Ringkasan"
echo
echo "Lulus: $PASS/$TOTAL"
echo
echo "## Rincian"
echo
echo "| Negara | Agregat | Ekspektasi | Hasil RB1 | Status |"
echo "|---|---|---|---|---|"
printf '%s' "$ROWS"
echo
echo "## Catatan"
echo
echo "- Data eksternal nyata (10 negara, 5 tahun), tetapi semua tugas adalah agregat aritmetika"
echo "  dengan 7 expert; bukan benchmark penalaran atau bahasa umum."
} >"$OUT"
head -12 "$OUT"
if [[ "$PASS" != "$TOTAL" ]]; then exit 1; fi
