#!/usr/bin/env bash
# Benchmark koreksi typo fuzzy opt-in RB1 v1 (15 expert).
# Deterministik, tanpa dependensi eksternal.
# Pemakaian: bash scripts/benchmark_fuzzy.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_FUZZY_V1.md}"
WORK="${WORK:-reports/local/bench_fuzzy}"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/models/v3.rbn" >/dev/null
MODEL="$WORK/models/v3.rbn"

TYPOS="$WORK/typos.tsv"
NEGATIVES="$WORK/negatives.tsv"
CANONICAL="$WORK/canonical.tsv"

cat >"$TYPOS" <<'EOF'
jumlahkan|jumlahkann|2 3 9|SUM|14
terkecil|terkecill|2 3 9|MIN|2
terbesar|terbesarr|2 3 9|MAX|9
banyaknya|banyaknyaa|2 3 9|COUNT|3
rentang|rentangg|2 3 9|RANGE|7
energi|energix|2 3 9|SQUARE_SUM|94
product|productt|2 3 9|PRODUCT|54
mean|meann|2 3 9|MEAN|4
median|mediana|2 3 9|MEDIAN|3
gcd|gccd|2 3 9|GCD|1
lcm|lcmm|2 3 9|LCM|18
modus|moduss|2 2 3|MODE|2
selisih|selisihh|9 4|DIFF|5
persen|persenn|1 4|PERCENT|25
peringkat|peringkatt|30 10 20 40|RANK|2
EOF

cat >"$NEGATIVES" <<'EOF'
jangan jumlahan|2 3 9
jumlahan terbesarr|2 3 9
zzzqqq|2 3 9
tambah|2 3 9
total|2 3 9
kali|2 3 9
rata|2 3 9
hitung|2 3 9
hello|2 3 9
compute|2 3 9
EOF

cat >"$CANONICAL" <<'EOF'
jumlahkan|2 3 9|SUM|14
terkecil|2 3 9|MIN|2
terbesar|2 3 9|MAX|9
banyaknya|2 3 9|COUNT|3
rentang|2 3 9|RANGE|7
energi|2 3 9|SQUARE_SUM|94
product|2 3 9|PRODUCT|54
mean|2 3 9|MEAN|4
median|2 3 9|MEDIAN|3
gcd|2 3 9|GCD|1
lcm|2 3 9|LCM|18
modus|2 2 3|MODE|2
selisih|9 4|DIFF|5
persen|1 4|PERCENT|25
peringkat|30 10 20 40|RANK|2
EOF

typo_total=0; typo_fuzzy_ok=0; typo_default_rejected=0
neg_total=0; neg_rejected=0; neg_false_accept=0
canon_total=0; canon_ok=0

{
    echo '# Benchmark Fuzzy Opt-in RB1 v1 (2026-12-28)'
    echo
    echo '- Model: `RB1_ROUTER_LAB_V1` 15 expert (dilatih deterministik dari `data/experts_v3_train.txt` + validasi)'
    printf -- '- Biner: `%s`\n' "$RB1"
    echo '- Metrik: koreksi typo dengan `--fuzzy`, penolakan default tanpa `--fuzzy`, penolakan negatif/konflik/sinonim/kata asing, dan regresi instruksi kanonik.'
    echo
    echo '## 1. Typo kata instruksi (15 expert)'
    echo
    echo '| Expert | Kanonik | Typo | Input | Default | Fuzzy |'
    echo '|---|---|---|---|---|---|'
} >"$OUT"

while IFS='|' read -r canonical typo input expected result; do
    typo_total=$((typo_total + 1))
    default_out=$("$RB1" ask "$MODEL" "$typo" "$input" 2>&1 || true)
    fuzzy_out=$("$RB1" ask "$MODEL" "$typo" "$input" --fuzzy 2>&1 || true)
    if [[ "$default_out" == "UNKNOWN" ]]; then
        typo_default_rejected=$((typo_default_rejected + 1))
        default_cell="UNKNOWN"
    else
        default_cell="\`$default_out\`"
    fi
    if grep -qE "^EXPERT=$expected RESULT=$result " <<<"$fuzzy_out"; then
        typo_fuzzy_ok=$((typo_fuzzy_ok + 1))
        fuzzy_cell="\`$fuzzy_out\`"
    else
        fuzzy_cell="GAGAL: \`$fuzzy_out\`"
    fi
    printf '| %s | `%s` | `%s` | `%s` | %s | %s |\n' "$expected" "$canonical" "$typo" "$input" "$default_cell" "$fuzzy_cell" >>"$OUT"
done <"$TYPOS"

{
    echo
    echo '## 2. Negatif, konflik, sinonim, dan kata asing (dengan `--fuzzy`)'
    echo
    echo '| Instruksi | Input | Keluaran |'
    echo '|---|---|---|'
} >>"$OUT"

while IFS='|' read -r instruction input; do
    neg_total=$((neg_total + 1))
    out=$("$RB1" ask "$MODEL" "$instruction" "$input" --fuzzy 2>&1 || true)
    if [[ "$out" == "UNKNOWN" ]]; then
        neg_rejected=$((neg_rejected + 1))
        cell="UNKNOWN"
    else
        neg_false_accept=$((neg_false_accept + 1))
        cell="FALSE ACCEPT: \`$out\`"
    fi
    printf '| `%s` | `%s` | %s |\n' "$instruction" "$input" "$cell" >>"$OUT"
done <"$NEGATIVES"

{
    echo
    echo '## 3. Regresi instruksi kanonik (tanpa `--fuzzy`)'
    echo
    echo '| Expert | Instruksi | Input | Keluaran |'
    echo '|---|---|---|---|'
} >>"$OUT"

while IFS='|' read -r instruction input expected result; do
    canon_total=$((canon_total + 1))
    out=$("$RB1" ask "$MODEL" "$instruction" "$input" 2>&1 || true)
    if grep -qE "^EXPERT=$expected RESULT=$result " <<<"$out"; then
        canon_ok=$((canon_ok + 1))
        cell="\`$out\`"
    else
        cell="GAGAL: \`$out\`"
    fi
    printf '| %s | `%s` | `%s` | %s |\n' "$expected" "$instruction" "$input" "$cell" >>"$OUT"
done <"$CANONICAL"

{
    echo
    echo '## Ringkasan'
    echo
    echo '| Metrik | Hasil |'
    echo '|---|---|'
    echo "| Typo dikoreksi dengan \`--fuzzy\` | $typo_fuzzy_ok/$typo_total |"
    echo "| Typo ditolak default (tanpa \`--fuzzy\`) | $typo_default_rejected/$typo_total |"
    echo "| Negatif/konflik/sinonim/asing ditolak dengan \`--fuzzy\` | $neg_rejected/$neg_total |"
    echo "| False accept pada set negatif | $neg_false_accept/$neg_total |"
    echo "| Instruksi kanonik tetap benar (tanpa \`--fuzzy\`) | $canon_ok/$canon_total |"
    echo
    echo '## Catatan'
    echo
    echo '- Set typo sengaja memakai satu varian per expert (umumnya duplikasi huruf terakhir); ini smoke benchmark, bukan klaim generalisasi typo.'
    echo '- `--fuzzy` hanya mengoreksi typo; sinonim (`tambah`, `total`, `kali`, `rata`, `hitung`) tetap `UNKNOWN`.'
    echo '- Default tanpa `--fuzzy` tetap kosakata tertutup (T15 lulus).'
} >>"$OUT"

cat "$OUT"
if [[ $typo_fuzzy_ok -ne $typo_total || $typo_default_rejected -ne $typo_total || $neg_rejected -ne $neg_total || $canon_ok -ne $canon_total ]]; then
    exit 1
fi
