#!/usr/bin/env bash
# Tes penerimaan T94: dataset pengangguran World Bank + benchmark lintas sumber v4 (8 sumber, 777 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T94: $*"; fail=1; }

# 1) Dataset pengangguran: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_unemployment_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset pengangguran bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_unemployment_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_unemployment_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'SL.UEM.TOTL.ZS' data/worldbank_unemployment_2019_2023.txt || fail_msg "indikator SL.UEM.TOTL.ZS tidak tercatat di header"

# 2) Benchmark pengangguran 110/110.
out=$(RB1="$RB1" OUT="$TMP/unemp.md" WORK="$TMP/work_unemp" bash scripts/benchmark_worldbank_unemployment_tasks.sh 2>&1) || { fail_msg "benchmark pengangguran gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan pengangguran salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/unemp.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/unemp.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v4: 777/777 dari 8 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v4.sh 2>&1) || { fail_msg "benchmark v4 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V4_OK total=777/777 sources=8$' || fail_msg "ringkasan v4 salah: $out"
grep -q '^Lulus: 777/777 tugas dari 8 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v4 salah"
grep -q '| World Bank `SL.UEM.TOTL.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran tidak ada"
grep -q '| World Bank `SP.DYN.LE00.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris harapan hidup tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T94 OK"
