#!/usr/bin/env bash
# Benchmark tugas data nyata — 110 tugas pertumbuhan PDB 1 desimal (World Bank 2019-2023),
# memakai parsing masukan desimal fixed-point (--decimals 1).
# Pemakaian: bash scripts/benchmark_worldbank_gdp_growth_tasks.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_WORLDBANK_GDP_GROWTH_V1.md}"
WORK="${WORK:-reports/local/bench_worldbank_gdp_growth}"
DATA="data/worldbank_gdp_growth_2019_2023.txt"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/models/v3.rbn" >/dev/null

TASKS="$WORK/tasks.tsv"
awk -F'|' '
function to_scaled(s,   neg, dot, ip, fp, v) {
    neg = 0
    if (substr(s, 1, 1) == "-") { neg = 1; s = substr(s, 2) }
    dot = index(s, ".")
    if (dot == 0) { ip = s; fp = "0" }
    else {
        ip = substr(s, 1, dot - 1)
        fp = substr(s, dot + 1)
        while (length(fp) < 1) fp = fp "0"
        fp = substr(fp, 1, 1)
    }
    v = (ip == "" ? 0 : ip + 0) * 10 + (fp + 0)
    return neg ? -v : v
}
function fmt1(v,   neg, ip, fp) {
    neg = v < 0
    if (neg) v = -v
    ip = int(v / 10)
    fp = v - ip * 10
    return (neg ? "-" : "") ip "." sprintf("%d", fp)
}
function round_div(num, den,   q, r, neg) {
    if (den < 0) { num = -num; den = -den }
    neg = 0
    if (num < 0) { neg = 1; num = -num }
    q = int(num / den)
    r = num - q * den
    if (2 * r >= den) q++
    return neg ? -q : q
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
    raw[$1, $2] = $3
    year[$1, $2] = to_scaled($3)
    if ($2 == "2023") { pop2023[$1] = to_scaled($3); popraw[$1] = $3 }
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
        med = (m % 2 == 1) ? b[mid + 1] : round_div(b[mid] + b[mid + 1], 2)
        vstr = raw[c, "2019"] " " raw[c, "2020"] " " raw[c, "2021"] " " raw[c, "2022"] " " raw[c, "2023"]
        printf "%s|jumlahkan|SUM|%s|%s\n", c, fmt1(s), vstr
        printf "%s|terbesar|MAX|%s|%s\n", c, fmt1(mx), vstr
        printf "%s|terkecil|MIN|%s|%s\n", c, fmt1(mn), vstr
        printf "%s|banyaknya|COUNT|%s|%s\n", c, fmt1(m * 10), vstr
        printf "%s|rentang|RANGE|%s|%s\n", c, fmt1(mx - mn), vstr
        printf "%s|mean|MEAN|%s|%s\n", c, fmt1(round_div(s, m)), vstr
        printf "%s|median|MEDIAN|%s|%s\n", c, fmt1(med), vstr
        printf "%s|selisih|DIFF|%s|%s %s\n", c, fmt1(vals[5] - vals[1]), raw[c, "2023"], raw[c, "2019"]
        printf "%s|persen|PERCENT|%s|%s %s\n", c, fmt1(round_div(vals[5] * 100, vals[1]) * 10), raw[c, "2023"], raw[c, "2019"]
        printf "%s|modus|MODE|%s|%s\n", c, fmt1(mode_of(vals, m)), vstr
        rank = 0
        for (j = 1; j <= n; j++) if (pop2023[order[j]] < pop2023[c]) rank++
        rstr = popraw[c]
        for (j = 1; j <= n; j++) rstr = rstr " " popraw[order[j]]
        printf "%s|peringkat|RANK|%s|%s\n", c, fmt1(rank * 10), rstr
    }
}' "$DATA" >"$TASKS"

TOTAL=0
PASS=0
ROWS=""
while IFS='|' read -r country instruction label expected vals; do
    TOTAL=$((TOTAL + 1))
    out=$("$RB1" ask "$WORK/models/v3.rbn" "$instruction" "$vals" --decimals 1 2>&1) || true
    got=$(sed -nE 's/.* RESULT=(-?[0-9]+(\.[0-9]+)?) .*/\1/p' <<<"$out" | head -n 1)
    status="GAGAL"
    if [[ "$got" == "$expected" ]]; then status="OK"; PASS=$((PASS + 1)); fi
    ROWS+="| $country | $label | $expected | $got | $status |"$'\n'
done <"$TASKS"

{
echo "# Benchmark Tugas Data Nyata v16 — 110 tugas Pertumbuhan PDB 1 desimal (World Bank 2019-2023)"
echo
echo "Tanggal: 2026-12-31. Sumber: World Bank API \`NY.GDP.MKTP.KD.ZG\` 2019-2023 (lastupdated 2026-12-16),"
echo "dibulatkan ke 1 angka desimal ke \`$DATA\`. 10 negara x 11 tugas = $TOTAL tugas."
echo
echo "Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan"
echo "instruksi yang sama dengan \`--decimals 1\` (parsing masukan desimal fixed-point)."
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
echo "  MODE, dan RANK (peringkat 0-based pertumbuhan PDB 2023 antar 10 negara)."
echo "- Nilai 1 desimal diproses tanpa pembulatan ke integer; 11 nilai negatif (termasuk 2020)"
echo "  diuji pada SUM/DIFF/PERCENT/RANK; pembulatan PERCENT untuk nilai negatif memakai half-up"
echo "  simetris (pembagi negatif ditangani). Tetap aritmetika deterministik, bukan benchmark"
echo "  penalaran atau bahasa umum."
} >"$OUT"
head -12 "$OUT"
if [[ "$PASS" != "$TOTAL" ]]; then exit 1; fi
