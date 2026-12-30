#!/usr/bin/env bash
# Tes penerimaan T101: dataset emisi CO2 per kapita World Bank + benchmark lintas sumber v10 (14 sumber, 1437 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T101: $*"; fail=1; }

# 1) Dataset emisi CO2 per kapita: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_co2_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset emisi CO2 per kapita bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_co2_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_co2_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'EN.GHG.CO2.PC.CE.AR5' data/worldbank_co2_2019_2023.txt || fail_msg "indikator EN.GHG.CO2.PC.CE.AR5 tidak tercatat di header"

# 2) Benchmark emisi CO2 per kapita 110/110.
out=$(RB1="$RB1" OUT="$TMP/co2.md" WORK="$TMP/work_co2" bash scripts/benchmark_worldbank_co2_tasks.sh 2>&1) || { fail_msg "benchmark emisi CO2 per kapita gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan emisi CO2 per kapita salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/co2.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/co2.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v10: 1437/1437 dari 14 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v10.sh 2>&1) || { fail_msg "benchmark v10 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V10_OK total=1437/1437 sources=14$' || fail_msg "ringkasan v10 salah: $out"
grep -q '^Lulus: 1437/1437 tugas dari 14 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v10 salah"
grep -q '| World Bank `EN.GHG.CO2.PC.CE.AR5` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris emisi CO2 per kapita tidak ada"
grep -q '| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran usia muda tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T101 OK"
