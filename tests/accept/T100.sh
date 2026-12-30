#!/usr/bin/env bash
# Tes penerimaan T100: dataset pengguna internet World Bank + benchmark lintas sumber v9 (13 sumber, 1327 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T100: $*"; fail=1; }

# 1) Dataset pengguna internet: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_internet_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset pengguna internet bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_internet_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_internet_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'IT.NET.USER.ZS' data/worldbank_internet_2019_2023.txt || fail_msg "indikator IT.NET.USER.ZS tidak tercatat di header"

# 2) Benchmark pengguna internet 110/110.
out=$(RB1="$RB1" OUT="$TMP/internet.md" WORK="$TMP/work_internet" bash scripts/benchmark_worldbank_internet_tasks.sh 2>&1) || { fail_msg "benchmark pengguna internet gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan pengguna internet salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/internet.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/internet.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v9: 1327/1327 dari 13 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v9.sh 2>&1) || { fail_msg "benchmark v9 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V9_OK total=1327/1327 sources=13$' || fail_msg "ringkasan v9 salah: $out"
grep -q '^Lulus: 1327/1327 tugas dari 13 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v9 salah"
grep -q '| World Bank `IT.NET.USER.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengguna internet tidak ada"
grep -q '| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran usia muda tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T100 OK"
