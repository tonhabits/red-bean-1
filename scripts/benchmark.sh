#!/usr/bin/env bash
# Benchmark sintetis RB1 v0.2 — deterministik, tanpa dependensi eksternal.
# Pemakaian: bash scripts/benchmark.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_V02.md}"
WORK="${WORK:-reports/local/bench}"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

"$RB1" train data/train.txt data/validation.txt "$WORK/models/base.rbn" >/dev/null
"$RB1" upgrade "$WORK/models/base.rbn" data/upgrade_train.txt data/upgrade_validation.txt "$WORK/models/upgraded.rbn" >/dev/null
MODEL="$WORK/models/upgraded.rbn"

awk -v work="$WORK" '
function next_rand() {
    seed = (seed * 48271) % 2147483647
    return seed
}
function numbers(len,   k, v, line) {
    line = ""
    for (k = 0; k < len; k++) {
        v = (next_rand() % 2001) - 1000
        line = (k == 0) ? v : line " " v
    }
    return line
}
BEGIN {
    seed = 20261223
    n = 12
    split("jumlahkan terbesar terkecil banyaknya rentang energi piksel add maximum minimum count spread", ins, " ")
    split("SUM MAX MIN COUNT RANGE SQUARE_SUM SUM SUM MAX MIN COUNT RANGE", exps, " ")

    # 1) Known tasks: 12 instructions x 1000 = 12.000 contoh berlabel (2 berkas @ 6.000).
    for (i = 1; i <= n; i++) {
        known_file = (i <= 6) ? (work "/known_a.txt") : (work "/known_b.txt")
        for (j = 0; j < 1000; j++) {
            len = 1 + (next_rand() % 12)
            line = numbers(len)
            split(line, vals, " ")
            sum = 0; mn = 1000001; mx = -1000001; sq = 0
            for (k = 1; k <= len; k++) {
                v = vals[k] + 0
                sum += v; if (v < mn) mn = v; if (v > mx) mx = v; sq += v * v
            }
            e = exps[i]
            if (e == "SUM") r = sum
            else if (e == "MIN") r = mn
            else if (e == "MAX") r = mx
            else if (e == "COUNT") r = len
            else if (e == "RANGE") r = mx - mn
            else r = sq
            print ins[i] " | " line " | " r > known_file
        }
    }

    # 2) Unknown instructions: 10 token x 100 = 1.000.
    split("jumlah sum tambah total max min hitung kali rata modus", unk, " ")
    for (i = 1; i <= 10; i++) {
        for (j = 0; j < 100; j++) {
            print unk[i] " | " numbers(1 + (next_rand() % 8)) > (work "/unknown.txt")
        }
    }

    # 3) Negasi: 4 kata x 12 instruksi x 25 = 1.200.
    split("jangan bukan tidak not", neg, " ")
    for (i = 1; i <= 4; i++) {
        for (j = 1; j <= n; j++) {
            for (k = 0; k < 25; k++) {
                print neg[i] " " ins[j] " | " numbers(1 + (next_rand() % 8)) > (work "/negation.txt")
            }
        }
    }

    # 4) Campuran konflik: 1.000 pasangan dengan expert berbeda.
    count = 0
    while (count < 1000) {
        a = 1 + (next_rand() % n)
        b = 1 + (next_rand() % n)
        if (a == b || exps[a] == exps[b]) continue
        print ins[a] " " ins[b] " | " numbers(1 + (next_rand() % 8)) > (work "/mixed.txt")
        count++
    }

    # 5) Parafrase valid: 4 varian x 12 instruksi x 25 = 1.200.
    for (i = 1; i <= n; i++) {
        for (v = 1; v <= 4; v++) {
            for (k = 0; k < 25; k++) {
                if (v == 1) q = "tolong " ins[i]
                else if (v == 2) q = "mohon " ins[i]
                else if (v == 3) q = ins[i] "!"
                else q = toupper(ins[i])
                print q " | " numbers(1 + (next_rand() % 8)) > (work "/paraphrase.txt")
                print exps[i] > (work "/paraphrase_expected.txt")
            }
        }
    }
}
'

echo "== known (eval)"
$RB1 eval "$MODEL" "$WORK/known_a.txt" >"$WORK/known_a.log" 2>&1 || true
$RB1 eval "$MODEL" "$WORK/known_b.txt" >"$WORK/known_b.log" 2>&1 || true
cat "$WORK/known_a.log" "$WORK/known_b.log"

echo "== unknown / negation / mixed / paraphrase (stream)"
$RB1 stream "$MODEL" <"$WORK/unknown.txt" >"$WORK/unknown.out"
$RB1 stream "$MODEL" <"$WORK/negation.txt" >"$WORK/negation.out"
$RB1 stream "$MODEL" <"$WORK/mixed.txt" >"$WORK/mixed.out"
$RB1 stream "$MODEL" <"$WORK/paraphrase.txt" >"$WORK/paraphrase.out"

metric() {
    awk -v label="$1" '
        { total++; if ($0 == "UNKNOWN") unknown++; else accepted++ }
        END {
            printf "%s total=%d accepted=%d unknown=%d false_acceptance=%.6f\n",
                label, total, accepted, unknown, (total ? accepted / total : 0)
        }
    ' "$2"
}

metric unknown "$WORK/unknown.out" >"$WORK/unknown.metric"
metric negation "$WORK/negation.out" >"$WORK/negation.metric"
metric mixed "$WORK/mixed.out" >"$WORK/mixed.metric"

paste -d'|' "$WORK/paraphrase_expected.txt" "$WORK/paraphrase.out" | awk -F'|' '
    {
        total++
        if ($2 == "UNKNOWN") rejected++
        else if (index($2, "EXPERT=" $1 " ") == 1) correct++
        else wrong++
    }
    END {
        printf "paraphrase total=%d correct=%d rejected=%d wrong=%d false_rejection=%.6f accuracy=%.6f\n",
            total, correct, rejected, wrong, (total ? rejected / total : 0), (total ? correct / total : 0)
    }
' >"$WORK/paraphrase.metric"

sum_metric() {
    awk -F= -v key="$1" '$1 == key { s += $2 } END { print s }' "$WORK/known_a.log" "$WORK/known_b.log"
}
KNOWN_TOTAL=$(sum_metric TOTAL)
KNOWN_CORRECT=$(sum_metric CORRECT)
KNOWN_INCORRECT=$(sum_metric INCORRECT)
KNOWN_UNKNOWN=$(sum_metric UNKNOWN)
KNOWN_ACC=$(awk -v c="$KNOWN_CORRECT" -v t="$KNOWN_TOTAL" 'BEGIN { printf "%.6f", (t ? c / t : 0) }')
KNOWN_COV=$(awk -v c="$KNOWN_CORRECT" -v i="$KNOWN_INCORRECT" -v t="$KNOWN_TOTAL" 'BEGIN { printf "%.6f", (t ? (c + i) / t : 0) }')

{
    echo "# Benchmark Sintetis RB1 v0.2"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Model: \`$MODEL\` ($(stat -c %s "$MODEL") byte)"
    echo "- Generator: \`scripts/benchmark.sh\` (LCG seed 20261223, deterministik)"
    echo
    echo "## Tugas dikenal (12 instruksi × 1.000 contoh acak = 12.000)"
    echo
    echo "| Metrik | Nilai |"
    echo "|---|---:|"
    echo "| Total | $KNOWN_TOTAL |"
    echo "| Correct | $KNOWN_CORRECT |"
    echo "| Incorrect | $KNOWN_INCORRECT |"
    echo "| Unknown | $KNOWN_UNKNOWN |"
    echo "| Accuracy | $KNOWN_ACC |"
    echo "| Coverage | $KNOWN_COV |"
    echo
    echo "## Penolakan dan parafrase"
    echo
    echo "| Kategori | Total | Hasil | Metrik |"
    echo "|---|---:|---|---|"
    echo "| Instruksi tak dikenal | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^total=/){split($i,a,"="); print a[2]}}' "$WORK/unknown.metric") | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^accepted=/){split($i,a,"="); print a[2]}}' "$WORK/unknown.metric") diterima | false acceptance = $(awk '{for(i=1;i<=NF;i++) if($i ~ /^false_acceptance=/){split($i,a,"="); print a[2]}}' "$WORK/unknown.metric") |"
    echo "| Negasi | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^total=/){split($i,a,"="); print a[2]}}' "$WORK/negation.metric") | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^accepted=/){split($i,a,"="); print a[2]}}' "$WORK/negation.metric") diterima | false acceptance = $(awk '{for(i=1;i<=NF;i++) if($i ~ /^false_acceptance=/){split($i,a,"="); print a[2]}}' "$WORK/negation.metric") |"
    echo "| Campuran konflik | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^total=/){split($i,a,"="); print a[2]}}' "$WORK/mixed.metric") | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^accepted=/){split($i,a,"="); print a[2]}}' "$WORK/mixed.metric") diterima | false acceptance = $(awk '{for(i=1;i<=NF;i++) if($i ~ /^false_acceptance=/){split($i,a,"="); print a[2]}}' "$WORK/mixed.metric") |"
    echo "| Parafrase valid (tolong/mohon/!/KAPITAL) | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^total=/){split($i,a,"="); print a[2]}}' "$WORK/paraphrase.metric") | $(awk '{for(i=1;i<=NF;i++) if($i ~ /^correct=/){split($i,a,"="); print a[2]}}' "$WORK/paraphrase.metric") benar | false rejection = $(awk '{for(i=1;i<=NF;i++) if($i ~ /^false_rejection=/){split($i,a,"="); print a[2]}}' "$WORK/paraphrase.metric"); accuracy = $(awk '{for(i=1;i<=NF;i++) if($i ~ /^accuracy=/){split($i,a,"="); print a[2]}}' "$WORK/paraphrase.metric") |"
    echo
    echo "## Catatan"
    echo
    echo "- Benchmark ini sintetis dan hanya menguji 12 instruksi yang dikenal router; ia mengukur konsistensi numerik dan perilaku penolakan, bukan pemahaman bahasa umum."
    echo "- Kosakata di luar data latih tetap \`UNKNOWN\`; tidak ada sinonim/imbuhan yang dikenali."
    echo "- Angka dihasilkan oleh \`scripts/benchmark.sh\`; tidak ada angka yang ditulis manual."
} >"$OUT"

cat "$OUT"
