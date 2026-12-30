#!/usr/bin/env bash
# Tes penerimaan T113: dataset luas hutan World Bank + benchmark lintas sumber v12 (16 sumber, 1657 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T113: $*"; fail=1; }

# 1) Dataset luas hutan: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_forest_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset luas hutan bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_forest_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_forest_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'AG.LND.FRST.K2' data/worldbank_forest_2019_2023.txt || fail_msg "indikator AG.LND.FRST.K2 tidak tercatat di header"

# 2) Benchmark luas hutan 110/110.
out=$(RB1="$RB1" OUT="$TMP/forest.md" WORK="$TMP/work_forest" bash scripts/benchmark_worldbank_forest_tasks.sh 2>&1) || { fail_msg "benchmark luas hutan gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan luas hutan salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/forest.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/forest.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v12: 1657/1657 dari 16 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v12.sh 2>&1) || { fail_msg "benchmark v12 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V12_OK total=1657/1657 sources=16$' || fail_msg "ringkasan v12 salah: $out"
grep -q '^Lulus: 1657/1657 tugas dari 16 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v12 salah"
grep -q '| World Bank `AG.LND.FRST.K2` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris luas hutan tidak ada"
grep -q '| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran usia muda tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T113 OK"
