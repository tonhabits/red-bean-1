#!/usr/bin/env bash
# Tes penerimaan T83: dataset harapan hidup 1 desimal + benchmark lintas sumber v3 (7 sumber, 667 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T83: $*"; fail=1; }

# 1) Dataset harapan hidup: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_life_expectancy_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset harapan hidup bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_life_expectancy_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_life_expectancy_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"

# 2) Benchmark harapan hidup 110/110.
out=$(RB1="$RB1" OUT="$TMP/life.md" WORK="$TMP/work_life" bash scripts/benchmark_worldbank_life_decimal_tasks.sh 2>&1) || { fail_msg "benchmark harapan hidup gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan harapan hidup salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/life.md" || fail_msg "baris SUM Indonesia tidak ada"

# 3) Benchmark lintas sumber v3: 667/667 dari 7 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v3.sh 2>&1) || { fail_msg "benchmark v3 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V3_OK total=667/667 sources=7$' || fail_msg "ringkasan v3 salah: $out"
grep -q '^Lulus: 667/667 tugas dari 7 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v3 salah"
grep -q '| World Bank `SP.DYN.LE00.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris harapan hidup tidak ada"
grep -q '| World Bank `SP.RUR.TOTL` 2019-2023 | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris rural tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T83 OK"
