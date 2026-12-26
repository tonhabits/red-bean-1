#!/usr/bin/env bash
# Benchmark sintetis RB1 v0.3 — deterministik, tanpa dependensi eksternal.
# Pemakaian: bash scripts/benchmark_v03.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
# Cakupan: 28.800 tantangan (12.000 dikenal, 10.000 tak dikenal, 2.400 negasi,
# 2.000 campuran konflik, 2.400 parafrase) + kalibrasi margin pada tugas dikenal.
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_V03.md}"
WORK="${WORK:-reports/local/bench_v03}"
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
    seed = 20261226
    n = 12
    split("jumlahkan terbesar terkecil banyaknya rentang energi piksel add maximum minimum count spread", ins, " ")
    split("SUM MAX MIN COUNT RANGE SQUARE_SUM SUM SUM MAX MIN COUNT RANGE", exps, " ")

    # 1) Known tasks: 12 instructions x 1.000 = 12.000 (2 files).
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

    # 1b) Paired synonyms known (calibration bucket margin > 1): 5 pairs x 100 = 500.
    split("jumlahkan:add:SUM terbesar:maximum:MAX terkecil:minimum:MIN banyaknya:count:COUNT rentang:spread:RANGE", pairs, " ")
    for (p = 1; p <= 5; p++) {
        split(pairs[p], pp, ":")
        for (j = 0; j < 100; j++) {
            len = 1 + (next_rand() % 12)
            line = numbers(len)
            split(line, vals, " ")
            sum = 0; mn = 1000001; mx = -1000001; sq = 0
            for (k = 1; k <= len; k++) {
                v = vals[k] + 0
                sum += v; if (v < mn) mn = v; if (v > mx) mx = v; sq += v * v
            }
            e = pp[3]
            if (e == "SUM") r = sum
            else if (e == "MIN") r = mn
            else if (e == "MAX") r = mx
            else if (e == "COUNT") r = len
            else if (e == "RANGE") r = mx - mn
            else r = sq
            print pp[1] " " pp[2] " | " line " | " r >> (work "/paired.txt")
        }
    }

    # 2) Unknown instructions: 43 stems x 200 = 8.600.
    #    (7 imbuhan/alias yang kini didukung T15 dipindah ke kategori ALIAS.)
    split("jumlah sum tambah total max min hitung kali rata modus \
banyaknye hitungan added adding maximums \
minimums counted counts spreaded spreading deret angka nilai daftar urut besar kecil \
semua masing totalnya jumlahan penjumlahan pengurangan perkalian pembagian rata-rata \
median selisih jarak beda kuat kuadrat akar pangkat persen modusnya maksimum",
         unk, " ")
    unk_n = 43
    for (i = 1; i <= unk_n; i++) {
        for (j = 0; j < 200; j++) {
            print unk[i] " | " numbers(1 + (next_rand() % 8)) > (work "/unknown.txt")
        }
    }

    # 2b) Alias/imbuhan yang sah (T15): 7 alias x 200 = 1.400; harus diterima.
    split("jumlahkanlah:SUM terbesarnya:MAX terkecilnya:MIN rentangan:RANGE energinya:SQUARE_SUM pikselnya:SUM minimumnya:MIN", affix, " ")
    for (i = 1; i <= 7; i++) {
        split(affix[i], aa, ":")
        for (j = 0; j < 200; j++) {
            len = 1 + (next_rand() % 12)
            line = numbers(len)
            split(line, vals, " ")
            sum = 0; mn = 1000001; mx = -1000001; sq = 0
            for (k = 1; k <= len; k++) {
                v = vals[k] + 0
                sum += v; if (v < mn) mn = v; if (v > mx) mx = v; sq += v * v
            }
            e = aa[2]
            if (e == "SUM") r = sum
            else if (e == "MIN") r = mn
            else if (e == "MAX") r = mx
            else if (e == "COUNT") r = len
            else if (e == "RANGE") r = mx - mn
            else r = sq
            print aa[1] " | " line > (work "/affix.txt")
            print r > (work "/affix_expected.txt")
        }
    }

    # 3) Negation: 4 words x 12 x 50 = 2.400.
    split("jangan bukan tidak not", neg, " ")
    for (i = 1; i <= 4; i++) {
        for (j = 1; j <= n; j++) {
            for (k = 0; k < 50; k++) {
                print neg[i] " " ins[j] " | " numbers(1 + (next_rand() % 8)) > (work "/negation.txt")
            }
        }
    }

    # 4) Mixed conflict: 2.000 pairs with different experts.
    count = 0
    while (count < 2000) {
        a = 1 + (next_rand() % n)
        b = 1 + (next_rand() % n)
        if (a == b || exps[a] == exps[b]) continue
        print ins[a] " " ins[b] " | " numbers(1 + (next_rand() % 8)) > (work "/mixed.txt")
        count++
    }

    # 5) Valid paraphrase: 4 variants x 12 x 50 = 2.400.
    for (i = 1; i <= n; i++) {
        for (v = 1; v <= 4; v++) {
            for (k = 0; k < 50; k++) {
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

"$RB1" eval "$MODEL" "$WORK/known_a.txt" >"$WORK/known_a.log" 2>&1 || true
"$RB1" eval "$MODEL" "$WORK/known_b.txt" >"$WORK/known_b.log" 2>&1 || true
awk '
    { split($1, p, "=") }
    p[1] == "TOTAL" { t += p[2] }
    p[1] == "CORRECT" { c += p[2] }
    p[1] == "INCORRECT" { i += p[2] }
    p[1] == "UNKNOWN" { u += p[2] }
    END { printf "KNOWN total=%d correct=%d incorrect=%d unknown=%d\n", t, c, i, u }
' "$WORK/known_a.log" "$WORK/known_b.log" >"$WORK/known.summary"

"$RB1" stream "$MODEL" <"$WORK/unknown.txt" >"$WORK/unknown.out"
"$RB1" stream "$MODEL" <"$WORK/negation.txt" >"$WORK/negation.out"
"$RB1" stream "$MODEL" <"$WORK/mixed.txt" >"$WORK/mixed.out"
"$RB1" stream "$MODEL" <"$WORK/paraphrase.txt" >"$WORK/paraphrase.out"
"$RB1" stream "$MODEL" <"$WORK/affix.txt" >"$WORK/affix.out"

reject_summary() {
    awk -v label="$1" '
        { total++; if ($0 == "UNKNOWN") unknown++; else accepted++ }
        END {
            printf "%s total=%d accepted=%d unknown=%d false_acceptance=%.6f\n",
                label, total, accepted, unknown, (total ? accepted / total : 0)
        }
    ' "$2"
}

reject_summary "UNKNOWN" "$WORK/unknown.out" >"$WORK/reject.summary"
reject_summary "NEGATION" "$WORK/negation.out" >>"$WORK/reject.summary"
reject_summary "MIXED" "$WORK/mixed.out" >>"$WORK/reject.summary"

awk -v label="PARAPHRASE" '
    NR==FNR { expected[FNR] = $1; next }
    {
        total++
        if ($0 ~ /^EXPERT=/) {
            split($1, a, "=")
            if (a[2] == expected[FNR]) correct++
            else incorrect++
        } else unknown++
    }
    END {
        printf "%s total=%d correct=%d incorrect=%d unknown=%d false_rejection=%.6f accuracy=%.6f\n",
            label, total, correct, incorrect, unknown,
            (total ? unknown / total : 0),
            (total ? correct / total : 0)
    }
' "$WORK/paraphrase_expected.txt" "$WORK/paraphrase.out" >"$WORK/paraphrase.summary"

awk -v label="ALIAS" '
    NR==FNR { expected[FNR] = $1; next }
    {
        total++
        if ($0 ~ /^EXPERT=/) {
            split($2, r, "=")
            if (r[2] + 0 == expected[FNR] + 0) correct++
            else incorrect++
        } else unknown++
    }
    END {
        printf "%s total=%d correct=%d incorrect=%d unknown=%d false_rejection=%.6f accuracy=%.6f\n",
            label, total, correct, incorrect, unknown,
            (total ? unknown / total : 0),
            (total ? correct / total : 0)
    }
' "$WORK/affix_expected.txt" "$WORK/affix.out" >"$WORK/affix.summary"

# Calibration: stream known tasks, bucket accuracy by ROUTER_MARGIN.
cat "$WORK/known_a.txt" "$WORK/known_b.txt" "$WORK/paired.txt" >"$WORK/known_all.txt"
awk -F'|' '{ print $1 "|" $2 }' "$WORK/known_all.txt" >"$WORK/known_stream_in.txt"
"$RB1" stream "$MODEL" <"$WORK/known_stream_in.txt" >"$WORK/known.stream.out"
awk '
    NR==FNR { expected[FNR] = $NF; next }
    {
        total++
        if ($0 == "UNKNOWN") { unknown++; next }
        split($1, e, "=")
        split($2, r, "=")
        split($3, m, "=")
        mval = m[2] + 0
        margin_total[mval]++
        if (r[2] + 0 == expected[FNR] + 0) margin_correct[mval]++
    }
    END {
        print "MARGIN TOTAL CORRECT ACCURACY"
        for (k in margin_total) {
            printf "%s %d %d %.6f\n", k, margin_total[k], margin_correct[k], margin_correct[k] / margin_total[k]
        }
        printf "UNKNOWN %d\n", unknown + 0
    }
' "$WORK/known_all.txt" "$WORK/known.stream.out" >"$WORK/calibration.raw"

awk 'NR == 1 && $1 == "MARGIN" { header = $0; next } $1 != "MARGIN" && $1 != "UNKNOWN" { print }' \
    "$WORK/calibration.raw" | sort -n >"$WORK/calibration.rows"
awk '$1 == "UNKNOWN" { print }' "$WORK/calibration.raw" >"$WORK/calibration.unknown"
{
    echo "MARGIN TOTAL CORRECT ACCURACY"
    cat "$WORK/calibration.rows" "$WORK/calibration.unknown"
} >"$WORK/calibration.txt"

{
    echo "# Benchmark Sintetis RB1 v0.3"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Model: upgraded.rbn ($(stat -c %s "$MODEL") byte)"
    echo "- Generator: LCG seed 20261226 (deterministik)"
    echo
    echo "## Tugas dikenal"
    echo
    echo '```text'
    cat "$WORK/known.summary"
    echo '```'
    echo
    echo "## Penolakan dan parafrase"
    echo
    echo "| Kategori | Total | Hasil | Metrik |"
    echo "|---|---:|---|---|"
    awk '
        $1 == "UNKNOWN" { printf "| Instruksi tak dikenal | %d | %d diterima | false acceptance = %.6f |\n", $3, $5, $9 }
        $1 == "NEGATION" { printf "| Negasi | %d | %d diterima | false acceptance = %.6f |\n", $3, $5, $9 }
        $1 == "MIXED" { printf "| Campuran konflik | %d | %d diterima | false acceptance = %.6f |\n", $3, $5, $9 }
    ' FS='[ =]' "$WORK/reject.summary"
    awk '
        $1 == "PARAPHRASE" {
            printf "| Parafrase valid (tolong/mohon/!/KAPITAL) | %d | %d benar | false rejection = %.6f; accuracy = %.6f |\n",
                $3, $5, $11, $13
        }
    ' FS='[ =]' "$WORK/paraphrase.summary"
    awk '
        $1 == "ALIAS" {
            printf "| Alias/imbuhan sah (T15) | %d | %d benar | false rejection = %.6f; accuracy = %.6f |\n",
                $3, $5, $11, $13
        }
    ' FS='[ =]' "$WORK/affix.summary"
    echo
    echo "## Kalibrasi margin (tugas dikenal)"
    echo
    echo '```text'
    cat "$WORK/calibration.txt"
    echo '```'
    echo
    echo "## Catatan"
    echo
    echo "- Suite memakai 6 expert dan 12 instruksi yang dikenal router; belum ada keluarga expert baru."
    echo '- Instruksi tak dikenal: 43 stem (8.600) termasuk sinonim/imbuhan yang tidak didukung (`jumlah`, `sum`, `penjumlahan`, ...).'
    echo '- Sejak T15 (2026-12-26), 7 imbuhan/alias sah (`jumlahkanlah`, `terbesarnya`, ...; 1.400) diuji di kategori Alias.'
    echo '- Kalibrasi memakai `ROUTER_MARGIN` dari `rb1 stream`; 12.000 tugas satu token + 500 tugas pasangan sinonim yang disepakati.'
    echo '- Angka dihasilkan oleh `scripts/benchmark_v03.sh`; tidak ada angka yang ditulis manual.'
} > "$OUT"

cat "$OUT"
