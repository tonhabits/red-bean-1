#!/usr/bin/env bash
# Tes penerimaan T117: dataset inflasi World Bank + benchmark lintas sumber v13 (17 sumber, 1767 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T117: $*"; fail=1; }

# 1) Dataset inflasi: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_inflation_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset inflasi bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_inflation_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^-?[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_inflation_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'FP.CPI.TOTL.ZG' data/worldbank_inflation_2019_2023.txt || fail_msg "indikator FP.CPI.TOTL.ZG tidak tercatat di header"

# 2) Benchmark inflasi 110/110.
out=$(RB1="$RB1" OUT="$TMP/inflation.md" WORK="$TMP/work_inflation" bash scripts/benchmark_worldbank_inflation_tasks.sh 2>&1) || { fail_msg "benchmark inflasi gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan inflasi salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/inflation.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/inflation.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v13: 1767/1767 dari 17 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v13.sh 2>&1) || { fail_msg "benchmark v13 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V13_OK total=1767/1767 sources=17$' || fail_msg "ringkasan v13 salah: $out"
grep -q '^Lulus: 1767/1767 tugas dari 17 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v13 salah"
grep -q '| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris inflasi tidak ada"
grep -q '| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran usia muda tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T117 OK"
