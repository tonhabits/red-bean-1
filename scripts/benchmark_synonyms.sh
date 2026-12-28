#!/usr/bin/env bash
# Benchmark sinonim terkurasi opt-in RB1 v1 (15 expert).
# Deterministik, tanpa dependensi eksternal.
# Pemakaian: bash scripts/benchmark_synonyms.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_SYNONYMS_V1.md}"
WORK="${WORK:-reports/local/bench_synonyms}"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/models/v3.rbn" >/dev/null
MODEL="$WORK/models/v3.rbn"

SYNONYMS="$WORK/synonyms.tsv"
AFFIXES="$WORK/affixes.tsv"
NEGATIVES="$WORK/negatives.tsv"
CANONICAL="$WORK/canonical.tsv"

cat >"$SYNONYMS" <<'EOF'
tambah|2 3 9|SUM|14
min|2 3 9|MIN|2
max|2 3 9|MAX|9
hitung|2 3 9|COUNT|3
jarak|2 3 9|RANGE|7
kuadrat|2 3 9|SQUARE_SUM|94
kali|2 3 9|PRODUCT|54
rata|2 3 9|MEAN|4
tengah|2 3 9|MEDIAN|3
fpb|2 3 9|GCD|1
kpk|2 3 9|LCM|18
frekuensi|2 2 3|MODE|2
kurang|9 4|DIFF|5
rasio|1 4|PERCENT|25
rank|30 10 20 40|RANK|2
EOF

cat >"$AFFIXES" <<'EOF'
tambahnya|2 3 9|SUM|14
kurangnya|9 4|DIFF|5
maxnya|2 3 9|MAX|9
minnya|2 3 9|MIN|2
hitungnya|2 3 9|COUNT|3
kalinya|2 3 9|PRODUCT|54
ratanya|2 3 9|MEAN|4
tengahnya|2 3 9|MEDIAN|3
fpbnya|2 3 9|GCD|1
kpknya|2 3 9|LCM|18
frekuensinya|2 2 3|MODE|2
ranknya|30 10 20 40|RANK|2
EOF

cat >"$NEGATIVES" <<'EOF'
jangan tambah|2 3 9
tambah max|2 3 9
zzzqqq|2 3 9
pembagian|2 3 9
hello|2 3 9
compute|2 3 9
tambah kuadrat|2 3 9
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

syn_total=0; syn_ok=0; syn_default_rejected=0
aff_total=0; aff_ok=0
neg_total=0; neg_rejected=0; neg_false_accept=0
canon_total=0; canon_ok=0

{
    echo '# Benchmark Sinonim Terkurasi Opt-in RB1 v1 (2026-12-28)'
    echo
    echo '- Model: `RB1_ROUTER_LAB_V1` 15 expert (dilatih deterministik dari `data/experts_v3_train.txt` + validasi)'
    printf -- '- Biner: `%s`\n' "$RB1"
    echo '- Tabel: `data/synonyms.txt`'
    echo '- Metrik: pemetaan sinonim dengan `--synonyms`, penolakan default tanpa `--synonyms`, imbuhan, negatif/konflik/kata asing, dan regresi instruksi kanonik.'
    echo
    echo '## 1. Sinonim inti (15 expert)'
    echo
    echo '| Expert | Sinonim | Input | Default | Synonyms |'
    echo '|---|---|---|---|---|'
} >"$OUT"

while IFS='|' read -r word input expected result; do
    syn_total=$((syn_total + 1))
    default_out=$("$RB1" ask "$MODEL" "$word" "$input" 2>&1 || true)
    syn_out=$("$RB1" ask "$MODEL" "$word" "$input" --synonyms 2>&1 || true)
    if [[ "$default_out" == "UNKNOWN" ]]; then
        syn_default_rejected=$((syn_default_rejected + 1))
        default_cell="UNKNOWN"
    else
        default_cell="\`$default_out\`"
    fi
    if grep -qE "^EXPERT=$expected RESULT=$result " <<<"$syn_out"; then
        syn_ok=$((syn_ok + 1))
        syn_cell="\`$syn_out\`"
    else
        syn_cell="GAGAL: \`$syn_out\`"
    fi
    printf '| %s | `%s` | `%s` | %s | %s |\n' "$expected" "$word" "$input" "$default_cell" "$syn_cell" >>"$OUT"
done <"$SYNONYMS"

{
    echo
    echo '## 2. Sinonim berimbuhan'
    echo
    echo '| Expert | Kata | Input | Keluaran |'
    echo '|---|---|---|---|'
} >>"$OUT"

while IFS='|' read -r word input expected result; do
    aff_total=$((aff_total + 1))
    out=$("$RB1" ask "$MODEL" "$word" "$input" --synonyms 2>&1 || true)
    if grep -qE "^EXPERT=$expected RESULT=$result " <<<"$out"; then
        aff_ok=$((aff_ok + 1))
        cell="\`$out\`"
    else
        cell="GAGAL: \`$out\`"
    fi
    printf '| %s | `%s` | `%s` | %s |\n' "$expected" "$word" "$input" "$cell" >>"$OUT"
done <"$AFFIXES"

{
    echo
    echo '## 3. Negatif, konflik, dan kata asing (dengan `--synonyms`)'
    echo
    echo '| Instruksi | Input | Keluaran |'
    echo '|---|---|---|'
} >>"$OUT"

while IFS='|' read -r instruction input; do
    neg_total=$((neg_total + 1))
    out=$("$RB1" ask "$MODEL" "$instruction" "$input" --synonyms 2>&1 || true)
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
    echo '## 4. Regresi instruksi kanonik (tanpa `--synonyms`)'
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
    echo "| Sinonim dipetakan dengan \`--synonyms\` | $syn_ok/$syn_total |"
    echo "| Sinonim ditolak default (tanpa \`--synonyms\`) | $syn_default_rejected/$syn_total |"
    echo "| Sinonim berimbuhan dipetakan | $aff_ok/$aff_total |"
    echo "| Negatif/konflik/asing ditolak dengan \`--synonyms\` | $neg_rejected/$neg_total |"
    echo "| False accept pada set negatif | $neg_false_accept/$neg_total |"
    echo "| Instruksi kanonik tetap benar (tanpa \`--synonyms\`) | $canon_ok/$canon_total |"
    echo
    echo '## Catatan'
    echo
    echo '- Sinonim adalah tabel eksplisit `data/synonyms.txt`; bukan generalisasi semantik statistik.'
    echo '- Default tanpa `--synonyms` tetap kosakata tertutup (T15 lulus).'
    echo '- `--synonyms` bisa digabung `--fuzzy`; T27 menguji kombinasi tersebut.'
} >>"$OUT"

cat "$OUT"
if [[ $syn_ok -ne $syn_total || $syn_default_rejected -ne $syn_total || $aff_ok -ne $aff_total || $neg_rejected -ne $neg_total || $canon_ok -ne $canon_total ]]; then
    exit 1
fi
