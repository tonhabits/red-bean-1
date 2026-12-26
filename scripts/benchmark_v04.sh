#!/usr/bin/env bash
# Benchmark sintetis RB1 v0.4 — alias/imbuhan, parafrase bahasa, dan kalibrasi margin.
# Deterministik, tanpa dependensi eksternal; tidak menambah expert.
# Pemakaian: bash scripts/benchmark_v04.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BENCHMARK_V04.md}"
WORK="${WORK:-reports/local/bench_v04}"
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
function expert_result(e, total, mn, mx, len) {
    if (e == "SUM") return total
    if (e == "MIN") return mn
    if (e == "MAX") return mx
    if (e == "COUNT") return len
    if (e == "RANGE") return mx - mn
    return sq
}
function compute_result(line, e,   vals, k, v, total, mn, mx) {
    split(line, vals, " ")
    total = 0; mn = 1000001; mx = -1000001; sq = 0
    for (k = 1; k <= 12; k++) {
        if (k in vals) {
            v = vals[k] + 0
            total += v; if (v < mn) mn = v; if (v > mx) mx = v; sq += v * v
        }
    }
    return expert_result(e, total, mn, mx, length(vals))
}
BEGIN {
    seed = 20261226
    n = 12
    split("jumlahkan terbesar terkecil banyaknya rentang energi piksel add maximum minimum count spread", ins, " ")
    split("SUM MAX MIN COUNT RANGE SQUARE_SUM SUM SUM MAX MIN COUNT RANGE", exps, " ")

    # 1) Known canonical tasks: 12 x 1.000 = 12.000.
    for (i = 1; i <= n; i++) {
        known_file = (i <= 6) ? (work "/known_a.txt") : (work "/known_b.txt")
        for (j = 0; j < 1000; j++) {
            len = 1 + (next_rand() % 12)
            line = numbers(len)
            r = compute_result(line, exps[i])
            print ins[i] " | " line " | " r > known_file
        }
    }

    # 1b) Paired synonyms for calibration margin 2: 5 x 100 = 500.
    split("jumlahkan:add:SUM terbesar:maximum:MAX terkecil:minimum:MIN banyaknya:count:COUNT rentang:spread:RANGE", pairs, " ")
    for (p = 1; p <= 5; p++) {
        split(pairs[p], pp, ":")
        for (j = 0; j < 100; j++) {
            len = 1 + (next_rand() % 12)
            line = numbers(len)
            r = compute_result(line, pp[3])
            print pp[1] " " pp[2] " | " line " | " r >> (work "/paired.txt")
        }
    }

    # 2) Unknown stems: 43 x 200 = 8.600.
    split("jumlah sum tambah total max min hitung kali rata modus \
banyaknye hitungan added adding maximums \
minimums counted counts spreaded spreading deret angka nilai daftar urut besar kecil \
semua masing totalnya jumlahan penjumlahan pengurangan perkalian pembagian rata-rata \
median selisih jarak beda kuat kuadrat akar pangkat persen modusnya maksimum", unk, " ")
    for (i = 1; i <= 43; i++) {
        for (j = 0; j < 200; j++) {
            print unk[i] " | " numbers(1 + (next_rand() % 8)) > (work "/unknown.txt")
        }
    }

    # 2b) Alias/imbuhan sah: 22 x 200 = 4.400.
    split("jumlahkanlah:SUM menjumlahkan:SUM dijumlahkan:SUM \
terbesarnya:MAX tertinggi:MAX terkecilnya:MIN terendah:MIN banyak:COUNT \
rentangan:RANGE range:RANGE energinya:SQUARE_SUM energy:SQUARE_SUM \
pikselnya:SUM pixel:SUM maximumnya:MAX maximumlah:MAX minimumnya:MIN \
minimumlah:MIN countnya:COUNT countlah:COUNT spreadnya:RANGE spreadlah:RANGE", affix, " ")
    for (i = 1; i <= 22; i++) {
        split(affix[i], aa, ":")
        for (j = 0; j < 200; j++) {
            len = 1 + (next_rand() % 12)
            line = numbers(len)
            r = compute_result(line, aa[2])
            print aa[1] " | " line > (work "/alias.txt")
            print r > (work "/alias_expected.txt")
        }
    }

    # 3) Negation canonical: 4 x 12 x 50 = 2.400.
    split("jangan bukan tidak not", neg, " ")
    for (i = 1; i <= 4; i++) {
        for (j = 1; j <= n; j++) {
            for (k = 0; k < 50; k++) {
                print neg[i] " " ins[j] " | " numbers(1 + (next_rand() % 8)) > (work "/negation.txt")
            }
        }
    }

    # 3b) Negation with affixes: 4 x 22 x 10 = 880.
    for (i = 1; i <= 4; i++) {
        for (j = 1; j <= 22; j++) {
            split(affix[j], aa, ":")
            for (k = 0; k < 10; k++) {
                print neg[i] " " aa[1] " | " numbers(1 + (next_rand() % 8)) > (work "/negation_alias.txt")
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

    # 5) Valid paraphrase: 4 x 12 x 50 = 2.400.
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

    # 5b) Paraphrase with affixed aliases: 22 x 20 = 440.
    for (i = 1; i <= 22; i++) {
        split(affix[i], aa, ":")
        for (j = 0; j < 20; j++) {
            print "tolong " aa[1] " | " numbers(1 + (next_rand() % 8)) > (work "/paraphrase_alias.txt")
            print aa[2] > (work "/paraphrase_alias_expected.txt")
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
"$RB1" stream "$MODEL" <"$WORK/alias.txt" >"$WORK/alias.out"
"$RB1" stream "$MODEL" <"$WORK/negation.txt" >"$WORK/negation.out"
"$RB1" stream "$MODEL" <"$WORK/negation_alias.txt" >"$WORK/negation_alias.out"
"$RB1" stream "$MODEL" <"$WORK/mixed.txt" >"$WORK/mixed.out"
"$RB1" stream "$MODEL" <"$WORK/paraphrase.txt" >"$WORK/paraphrase.out"
"$RB1" stream "$MODEL" <"$WORK/paraphrase_alias.txt" >"$WORK/paraphrase_alias.out"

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
reject_summary "NEGATION_ALIAS" "$WORK/negation_alias.out" >>"$WORK/reject.summary"
reject_summary "MIXED" "$WORK/mixed.out" >>"$WORK/reject.summary"

expect_summary() {
    awk -v label="$1" '
        NR==FNR { expected[FNR] = $1; next }
        {
            total++
            if ($0 ~ /^EXPERT=/) {
                split($1, e, "=")
                split($2, r, "=")
                if (expected[FNR] ~ /^-?[0-9]+$/) {
                    if (r[2] + 0 == expected[FNR] + 0) correct++
                    else incorrect++
                } else {
                    if (e[2] == expected[FNR]) correct++
                    else incorrect++
                }
            } else unknown++
        }
        END {
            printf "%s total=%d correct=%d incorrect=%d unknown=%d false_rejection=%.6f accuracy=%.6f\n",
                label, total, correct, incorrect, unknown,
                (total ? unknown / total : 0),
                (total ? correct / total : 0)
        }
    ' "$2" "$3"
}

expect_summary "ALIAS" "$WORK/alias_expected.txt" "$WORK/alias.out" >"$WORK/alias.summary"
expect_summary "PARAPHRASE" "$WORK/paraphrase_expected.txt" "$WORK/paraphrase.out" >"$WORK/paraphrase.summary"
expect_summary "PARAPHRASE_ALIAS" "$WORK/paraphrase_alias_expected.txt" "$WORK/paraphrase_alias.out" >"$WORK/paraphrase_alias.summary"

# Calibration: known + paired synonyms bucketed by ROUTER_MARGIN.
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
        for (k in margin_total) {
            printf "%s %d %d %.6f\n", k, margin_total[k], margin_correct[k], margin_correct[k] / margin_total[k]
        }
    }
' "$WORK/known_all.txt" "$WORK/known.stream.out" | sort -n >"$WORK/calibration.rows"
{
    echo "MARGIN TOTAL CORRECT ACCURACY"
    cat "$WORK/calibration.rows"
} >"$WORK/calibration.txt"

{
    echo "# Benchmark Sintetis RB1 v0.4"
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
    echo "## Alias, parafrase, penolakan"
    echo
    echo "| Kategori | Total | Hasil | Metrik |"
    echo "|---|---:|---|---|"
    awk '
        $1 == "UNKNOWN" { printf "| Instruksi tak dikenal | %d | %d diterima | false acceptance = %.6f |\n", $3, $5, $9 }
        $1 == "NEGATION" { printf "| Negasi | %d | %d diterima | false acceptance = %.6f |\n", $3, $5, $9 }
        $1 == "NEGATION_ALIAS" { printf "| Negasi berimbuhan | %d | %d diterima | false acceptance = %.6f |\n", $3, $5, $9 }
        $1 == "MIXED" { printf "| Campuran konflik | %d | %d diterima | false acceptance = %.6f |\n", $3, $5, $9 }
    ' FS='[ =]' "$WORK/reject.summary"
    awk '
        $1 == "ALIAS" { printf "| Alias/imbuhan sah | %d | %d benar | false rejection = %.6f; accuracy = %.6f |\n", $3, $5, $11, $13 }
        $1 == "PARAPHRASE" { printf "| Parafrase valid | %d | %d benar | false rejection = %.6f; accuracy = %.6f |\n", $3, $5, $11, $13 }
        $1 == "PARAPHRASE_ALIAS" { printf "| Parafrase + alias | %d | %d benar | false rejection = %.6f; accuracy = %.6f |\n", $3, $5, $11, $13 }
    ' FS='[ =]' "$WORK/alias.summary" "$WORK/paraphrase.summary" "$WORK/paraphrase_alias.summary"
    echo
    echo "## Kalibrasi margin (tugas dikenal)"
    echo
    echo '```text'
    cat "$WORK/calibration.txt"
    echo '```'
    echo
    echo "## Catatan"
    echo
    echo "- Suite memakai 6 expert dan 12 instruksi kanonik; tidak menambah expert atau mengubah format RB1W1."
    echo "- 22 alias/imbuhan sah (4.400) dari normalisasi T15 + parafrase berimbuhan (440)."
    echo "- Unknown 43 stem (8.600) tetap harus ditolak; negasi dan campuran tidak boleh lolos."
    echo "- Angka dihasilkan oleh \`scripts/benchmark_v04.sh\`; tidak ada angka yang ditulis manual."
} > "$OUT"

cat "$OUT"
