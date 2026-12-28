#!/usr/bin/env bash
# Benchmark throughput `rb1 stream` (default / --sentence / --json) pada data agregat nyata.
# Pemakaian: bash scripts/benchmark_stream.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/STREAM_BENCH_V1.md}"
WORK="${WORK:-reports/local/bench_stream}"
MODEL="${MODEL:-releases/v0.14.0/rb1-v0.14.0-experts15.rbn}"
DATA="data/worldbank_population_2019_2023.txt"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"

awk -F'|' '!/^#/ && NF == 3 {
    gsub(/^ +| +$/, "", $1); gsub(/^ +| +$/, "", $3)
    vals[$1] = (vals[$1] == "" ? $3 : vals[$1] " " $3)
}
END {
    for (c in vals) {
        print "jumlahkan | " vals[c]
        print "terbesar | " vals[c]
        print "terkecil | " vals[c]
        print "rentang | " vals[c]
        print "banyaknya | " vals[c]
    }
}' "$DATA" >"$WORK/base_lines.txt"

for _ in $(seq 1 1400); do cat "$WORK/base_lines.txt"; done >"$WORK/input.txt"
LINES=$(wc -l <"$WORK/input.txt")

bench() {
    local label="$1"; shift
    local best_ns="" best_produced=0 run start end ns produced
    for run in 1 2 3; do
        start=$(date +%s%N)
        "$RB1" stream "$MODEL" "$@" <"$WORK/input.txt" >"$WORK/out_$label.txt"
        end=$(date +%s%N)
        ns=$((end - start))
        produced=$(wc -l <"$WORK/out_$label.txt")
        if [[ -z "$best_ns" || "$ns" -lt "$best_ns" ]]; then
            best_ns="$ns"
            best_produced="$produced"
        fi
    done
    awk -v label="$label" -v ns="$best_ns" -v lines="$LINES" -v produced="$best_produced" 'BEGIN {
        if (ns <= 0) ns = 1
        printf "%s|%d|%d|%.2f|%d\n", label, lines, produced, lines / (ns / 1e9), ns
    }'
}

R1=$(bench plain)
R2=$(bench sentence --sentence)
R3=$(bench json --json)

{
echo "# Benchmark throughput \`rb1 stream\` v1 (2026-12-28)"
echo
echo "Perintah: \`bash scripts/benchmark_stream.sh\`; model \`$MODEL\`; input $LINES baris"
echo "(5 agregat x 10 negara, World Bank 2019-2023, diulang 1400x; data nyata)."
echo
echo "| Mode | Baris input | Baris keluaran | Baris/detik (terbaik 3 run) | Waktu (ns) |"
echo "|---|---|---|---|---|"
while IFS='|' read -r label lines produced rate ns; do
  printf '| %s | %s | %s | %s | %s |\n' "$label" "$lines" "$produced" "$rate" "$ns"
done <<<"$R1
$R2
$R3"
echo
echo "Catatan: satu proses, stdin/stdout file, 3 run per mode dan diambil waktu tercepat;"
echo "angka adalah hasil nyata run ini. Mode dibandingkan hanya untuk indikasi biaya tambahan"
echo "\`--sentence\`/\`--json\`, bukan benchmark lintas sistem."
} >"$OUT"
cat "$OUT"
