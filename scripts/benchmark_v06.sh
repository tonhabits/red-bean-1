#!/usr/bin/env bash
# Benchmark sintetis RB1 v0.5 — 11 expert (SUM..LCM) + format RB1W2 + templat C03.
# Deterministik, tanpa dependensi eksternal.
# Pemakaian: bash scripts/benchmark_v05.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_V05.md}"
WORK="${WORK:-reports/local/bench_v05}"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

awk -v work="$WORK" '
function next_rand() { seed = (seed * 48271) % 2147483647; return seed }
function gcd2(a, b,   t) {
    if (a < 0) a = -a
    if (b < 0) b = -b
    while (b != 0) { t = a % b; a = b; b = t }
    return a
}
function all_results(line, out,   vals, k, v, len, total, mn, mx, sq, prod, g, l, srt, i, j, t, a, b, mid) {
    split(line, vals, " ")
    len = length(vals)
    total = 0; mn = 1000001; mx = -1000001; sq = 0; prod = 1; g = 0; l = 1
    for (k = 1; k <= len; k++) {
        v = vals[k] + 0
        total += v
        if (v < mn) mn = v
        if (v > mx) mx = v
        sq += v * v
        prod *= v
        a = v < 0 ? -v : v
        if (a == 0) { g = g } else if (g == 0) { g = a } else { g = gcd2(g, a) }
        if (a == 0) { l = 0 } else if (l != 0) { b = gcd2(l, a); l = (l / b) * a }
    }
    for (i = 1; i <= len; i++) srt[i] = vals[i] + 0
    for (i = 1; i <= len; i++) for (j = i + 1; j <= len; j++)
        if (srt[j] < srt[i]) { t = srt[i]; srt[i] = srt[j]; srt[j] = t }
    mid = int(len / 2)
    out["SUM"] = total; out["MIN"] = mn; out["MAX"] = mx; out["COUNT"] = len
    out["RANGE"] = mx - mn; out["SQUARE_SUM"] = sq; out["PRODUCT"] = int(prod)
    out["MEAN"] = int(total / len)
    out["MEDIAN"] = (len % 2 == 1) ? srt[mid + 1] : int((srt[mid] + srt[mid + 1]) / 2)
    out["GCD"] = g; out["LCM"] = l
}
function unique_target(line, target,   out, e, hits, names, i) {
    all_results(line, out)
    split("SUM MIN MAX COUNT RANGE SQUARE_SUM PRODUCT MEAN MEDIAN GCD LCM", names, " ")
    hits = 0
    for (i = 1; i <= 11; i++) if (out[names[i]] == out[target]) hits++
    return hits == 1
}
function numbers(len, lo, hi,   k, v, line) {
    line = ""
    for (k = 0; k < len; k++) {
        v = lo + (next_rand() % (hi - lo + 1))
        if (v == 0) v = 1
        line = (k == 0) ? v : line " " v
    }
    return line
}
function gen(file, experts_list, count, seed0,   idx, n, e, names, i, len, line, out, target, ok, lo, hi, maxlen, tries) {
    names[1]="SUM"; names[2]="MIN"; names[3]="MAX"; names[4]="COUNT"; names[5]="RANGE"
    names[6]="SQUARE_SUM"; names[7]="PRODUCT"; names[8]="MEAN"; names[9]="MEDIAN"
    names[10]="GCD"; names[11]="LCM"
    split(experts_list, exps, " ")
    seed = seed0
    for (idx = 1; idx <= length(exps); idx++) {
        e = exps[idx]
        lo = -50; hi = 50; maxlen = 5
        if (e == "PRODUCT" || e == "LCM") { lo = 1; hi = 12; maxlen = 3 }
        if (e == "GCD") { lo = 1; hi = 60; maxlen = 4 }
        for (n = 0; n < count; n++) {
            ok = 0; tries = 0
            while (!ok && tries < 400) {
                tries++
                len = 2 + (next_rand() % (maxlen - 1))
                line = numbers(len, lo, hi)
                all_results(line, out)
                target = out[e]
                if (unique_target(line, e)) ok = 1
            }
            if (!ok) { print "GENERATOR_FAIL " e > "/dev/stderr"; exit 1 }
            print e_lower(e) " | " line " | " target >> file
        }
    }
}
function e_lower(e) {
    if (e == "SQUARE_SUM") return "energi"
    if (e == "PRODUCT") return "product"
    if (e == "MEAN") return "mean"
    if (e == "MEDIAN") return "median"
    if (e == "GCD") return "gcd"
    if (e == "LCM") return "lcm"
    if (e == "SUM") return "jumlahkan"
    if (e == "MIN") return "terkecil"
    if (e == "MAX") return "terbesar"
    if (e == "COUNT") return "banyaknya"
    if (e == "RANGE") return "rentang"
    return e
}
BEGIN {
    lista = "SUM MIN MAX COUNT RANGE SQUARE_SUM PRODUCT MEAN MEDIAN GCD LCM"
    lista2 = ""
    split(lista, arr, " ")
    for (i = 1; i <= 11; i++) lista2 = (i == 1) ? arr[i] : lista2 " " arr[i]

    gen(work "/train.txt", lista2, 200, 20261228)
    gen(work "/holdout.txt", lista2, 120, 90210)
    gen(work "/extra.txt", lista2, 60, 31337)
}
' 2>"$WORK/gen.err" || { cat "$WORK/gen.err"; exit 1; }

awk -F'|' '{ key = $2; gsub(/^ +| +$/, "", key); gsub(/ +/, " ", key); if (!seen[key]++) print }' "$WORK/train.txt" >"$WORK/train.clean.txt"
mv "$WORK/train.clean.txt" "$WORK/train.txt"
awk -F'\\|' 'NR==FNR { gsub(/^ +| +$/, "", $2); gsub(/ +/, " ", $2); seen[$2] = 1; next } { key = $2; gsub(/^ +| +$/, "", key); gsub(/ +/, " ", key); if (!(key in seen)) print }' "$WORK/train.txt" "$WORK/extra.txt" >"$WORK/extra.clean.txt"
"$RB1" train "$WORK/train.txt" "$WORK/extra.clean.txt" "$WORK/models/v05.rbn" >"$WORK/train.log"
MODEL="$WORK/models/v05.rbn"

# baris di write memakai variabel work awk, jadi gunakan versi ber-argumen:
awk -v work="$WORK" -F'|' '{
  ins=$1; gsub(/^ +| +$/, "", ins)
  vals=$2; gsub(/^ +| +$/, "", vals)
  res=$3; gsub(/^ +| +$/, "", res)
  print "tolong " ins " | " vals " | " res > (work "/p_tolong.txt")
  print "mohon " ins " | " vals " | " res > (work "/p_mohon.txt")
  print "berapakah " ins " | " vals " | " res > (work "/p_tanya.txt")
  print toupper(ins) " | " vals " | " res > (work "/p_upper.txt")
  print ins "!" " | " vals " | " res > (work "/p_seru.txt")
  print ins "lah | " vals " | " res > (work "/p_imbuh.txt")
}' "$WORK/holdout.txt"

awk -v work="$WORK" 'BEGIN {
  split("kubus faktorial mundur balik acak modulus pangkat separuh sampel urutan medianya", w, " ")
  split("1 2 3", v, " ")
  for (i = 1; i <= 11; i++) print w[i] " | 4 7 9 | 20" > (work "/unknown.txt")
}'

grab() { sed -nE "s/^$2=//p" "$1" | head -n 1; }

run_eval() {
  local label="$1" file="$2"
  "$RB1" eval "$MODEL" "$file" >"$WORK/eval_${label}.log"
  echo "${label}|$(grab "$WORK/eval_${label}.log" TOTAL)|$(grab "$WORK/eval_${label}.log" CORRECT)|$(grab "$WORK/eval_${label}.log" UNKNOWN)"
}

SENT_OK=0
SENT_TOTAL=11
while IFS='|' read -r ins vals res; do
    ins=$(printf '%s' "$ins" | sed -E 's/^ +| +$//g')
    vals=$(printf '%s' "$vals" | sed -E 's/^ +| +$//g')
    res=$(printf '%s' "$res" | sed -E 's/^ +| +$//g')
    out=$("$RB1" ask "$MODEL" "$ins" "$vals" --sentence 2>/dev/null || true)
    if grep -q '^SENTENCE=.*' <<<"$out" && grep -q "RESULT=$res " <<<"$out"; then
        SENT_OK=$((SENT_OK + 1))
    fi
done < <(awk 'BEGIN{seen=""} { key=$1; if (index(seen, "|" key "|") == 0) { print; seen = seen "|" key "|" } }' "$WORK/holdout.txt")

RESULTS=""
for cat in holdout p_tolong p_mohon p_tanya p_upper p_seru p_imbuh unknown; do
  file="$WORK/$cat.txt"
  [[ "$cat" == "holdout" ]] && file="$WORK/holdout.txt"
  RESULTS+="$(run_eval "$cat" "$file")"$'\n'
done

{
echo "# Benchmark RB1 v0.6 — generalisasi bahasa (parafrase) untuk 11 expert"
echo
echo "Tanggal: 2026-12-28. Sintetis deterministik; model dilatih hanya pada instruksi kanonik"
echo "(= benchmark v0.5). Kategori uji TIDAK ada di data latih."
echo
echo "Perintah: \`bash scripts/benchmark_v06.sh\`."
echo
echo "## Hasil per kategori"
echo
echo "| Kategori | Benar/Total | UNKNOWN | Akurasi |"
echo "|---|---|---|---|"
while IFS='|' read -r label total correct unknown; do
  [[ -z "$label" ]] && continue
  awkv=$(awk -v c="$correct" -v t="$total" 'BEGIN { if (t > 0) printf "%.6f", c / t; else print "NA" }')
  printf '| %s | %s/%s | %s | %s |\n' "$label" "$correct" "$total" "$unknown" "$awkv"
done <<<"$RESULTS"
echo
echo "| Templat benar (1 contoh/expert) | $SENT_OK/$SENT_TOTAL | | |"
echo
echo "## Catatan"
echo
echo "- Kategori parafrase (tolong/mohon/berapakah/UPPERCASE/seru/imbuhan -lah) dan kata"
echo "  tak dikenal menguji generalisasi di luar instruksi kanonik."
echo "- Angka di atas adalah keluaran nyata run ini; kategori dengan akurasi rendah adalah"
echo "  kesenjangan yang belum ditutup RB1."
} >"$OUT"
cat "$OUT"
