#!/usr/bin/env bash
# Tes penerimaan T138: dataset populasi usia 0-14 tahun World Bank 2 desimal (SP.POP.0014.TO.ZS) + benchmark lintas sumber v26 (30 sumber, 3197 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T138: $*"; fail=1; }

# 1) Dataset populasi usia 0-14 tahun 2 desimal: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_population_0_14_2019_2023_2dp.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset populasi usia 0-14 tahun bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_population_0_14_2019_2023_2dp.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q 'SP.POP.0014.TO.ZS' data/worldbank_population_0_14_2019_2023_2dp.txt || fail_msg "indikator SP.POP.0014.TO.ZS tidak tercatat di header"
grep -q '^Indonesia | 2023 | 24.93$' data/worldbank_population_0_14_2019_2023_2dp.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 43.23$' data/worldbank_population_0_14_2019_2023_2dp.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2023 | 11.65$' data/worldbank_population_0_14_2019_2023_2dp.txt || fail_msg "nilai Japan 2023 salah"

# 2) Benchmark populasi usia 0-14 tahun 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh 2>&1) || { fail_msg "benchmark populasi usia 0-14 tahun gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan populasi usia 0-14 tahun salah: $out"
grep -q '| Indonesia | SUM | 127.70 | 127.70 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 94.00 | 94.00 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 9.00 | 9.00 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v26: 3197/3197 dari 30 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v26.sh 2>&1) || { fail_msg "benchmark v26 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V26_OK total=3197/3197 sources=30$' <<<"$out" || fail_msg "ringkasan v26 salah: $out"
grep -q '^Lulus: 3197/3197 tugas dari 30 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v26 salah"
grep -q '| World Bank `SP.POP.0014.TO.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris populasi usia 0-14 tahun tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T138 OK"
