#!/usr/bin/env bash
# Benchmark tugas data nyata RB1 v3 — 110 tugas PDB per kapita per negara (World Bank 2019-2023),
# termasuk expert non-agregat MODE, DIFF, PERCENT, RANK.
# Pemakaian: bash scripts/benchmark_worldbank_gdp_tasks.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_WORLDBANK_GDP_TASKS_V1.md}"
WORK="${WORK:-reports/local/bench_worldbank_gdp_tasks}"
DATA="data/worldbank_gdp_per_capita_2019_2023.txt"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/models/v3.rbn" >/dev/null

TASKS="$WORK/tasks.tsv"
awk -F'|' '
function round_div(num, den,   q, r) {
    q = int(num / den)
    r = num - q * den
    if (r < 0) r = -r
    if (2 * r >= den) q++
    return q
}
function mode_of(vals, n,   i, v, c, best, bestc, winners) {
    delete cnt
    for (i = 1; i <= n; i++) { v = vals[i] + 0; cnt[v]++ }
    best = 0; bestc = 0; winners = 0
    for (v in cnt) {
        c = cnt[v]
        if (c > bestc) { bestc = c; best = v + 0; winners = 1 }
        else if (c == bestc) winners++
    }
    return winners == 1 ? best : 0
}
!/^#/ && NF == 3 {
    gsub(/^ +| +$/, "", $1); gsub(/^ +| +$/, "", $2); gsub(/^ +| +$/, "", $3)
    if (!($1 in seen)) { order[++n] = $1; seen[$1] = 1 }
    year[$1, $2] = $3 + 0
    if ($2 == "2023") pop2023[$1] = $3 + 0
}
END {
    for (i = 1; i <= n; i++) {
        c = order[i]
        m = 5
        vals[1] = year[c, "2019"]; vals[2] = year[c, "2020"]; vals[3] = year[c, "2021"]
        vals[4] = year[c, "2022"]; vals[5] = year[c, "2023"]
        s = 0; mn = vals[1]; mx = vals[1]
        for (j = 1; j <= m; j++) {
            v = vals[j]; s += v
            if (v < mn) mn = v
            if (v > mx) mx = v
            b[j] = v
        }
        for (j = 1; j <= m; j++) for (k = j + 1; k <= m; k++)
            if (b[k] < b[j]) { t = b[j]; b[j] = b[k]; b[k] = t }
        mid = int(m / 2)
        med = (m % 2 == 1) ? b[mid + 1] : int((b[mid] + b[mid + 1]) / 2)
        vstr = vals[1] " " vals[2] " " vals[3] " " vals[4] " " vals[5]
        printf "%s|jumlahkan|SUM|%d|%s\n", c, s, vstr
        printf "%s|terbesar|MAX|%d|%s\n", c, mx, vstr
        printf "%s|terkecil|MIN|%d|%s\n", c, mn, vstr
        printf "%s|banyaknya|COUNT|%d|%s\n", c, m, vstr
        printf "%s|rentang|RANGE|%d|%s\n", c, mx - mn, vstr
        printf "%s|mean|MEAN|%d|%s\n", c, int(s / m), vstr
        printf "%s|median|MEDIAN|%d|%s\n", c, med, vstr
        printf "%s|selisih|DIFF|%d|%d %d\n", c, vals[5] - vals[1], vals[5], vals[1]
        printf "%s|persen|PERCENT|%d|%d %d\n", c, round_div(vals[5] * 100, vals[1]), vals[5], vals[1]
        printf "%s|modus|MODE|%d|%s\n", c, mode_of(vals, m), vstr
        rank = 0
        for (j = 1; j <= n; j++) if (pop2023[order[j]] < pop2023[c]) rank++
        rstr = pop2023[c]
        for (j = 1; j <= n; j++) rstr = rstr " " pop2023[order[j]]
        printf "%s|peringkat|RANK|%d|%s\n", c, rank, rstr
    }
}' "$DATA" >"$TASKS"

TOTAL=0
PASS=0
ROWS=""
while IFS='|' read -r country instruction label expected vals; do
    TOTAL=$((TOTAL + 1))
    out=$("$RB1" ask "$WORK/models/v3.rbn" "$instruction" "$vals" 2>&1) || true
    got=$(sed -nE 's/.* RESULT=(-?[0-9]+) .*/\1/p' <<<"$out" | head -n 1)
    status="GAGAL"
    if [[ "$got" == "$expected" ]]; then status="OK"; PASS=$((PASS + 1)); fi
    ROWS+="| $country | $label | $expected | $got | $status |"$'\n'
done <"$TASKS"

{
echo "# Benchmark Tugas Data Nyata v3 — 110 tugas PDB per kapita per negara (World Bank 2019-2023)"
echo
echo "Tanggal: 2026-12-28. Sumber: World Bank API \`NY.GDP.PCAP.CD\` 2019-2023 (lastupdated 2026-12-16),"
echo "disalin dari API dan dibulatkan ke dolar AS terdekat ke \`$DATA\`. 10 negara x 11 tugas = $TOTAL tugas."
echo
echo "Ekspektasi dihitung terpisah dengan awk; model RB1 v3 (15 expert) menjalankan instruksi yang sama."
echo
echo "## Ringkasan"
echo
echo "Lulus: $PASS/$TOTAL"
echo
echo "## Rincian"
echo
echo "| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |"
echo "|---|---|---|---|---|"
printf '%s' "$ROWS"
echo
echo "## Catatan"
echo
echo "- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,"
echo "  MODE, dan RANK (peringkat 0-based PDB per kapita 2023 antar 10 negara)."
echo "- Nilai PDB per kapita dibulatkan ke dolar AS terdekat sebelum diuji; tetap aritmetika"
echo "  deterministik, bukan benchmark penalaran atau bahasa umum."
} >"$OUT"
head -12 "$OUT"
if [[ "$PASS" != "$TOTAL" ]]; then exit 1; fi
