#!/usr/bin/env bash
# Tes penerimaan T141: dataset harapan hidup perempuan World Bank 2 desimal (SP.DYN.LE00.FE.IN) + benchmark lintas sumber v28 (32 sumber, 3417 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T141: $*"; fail=1; }

# 1) Dataset populasi usia 0-14 tahun 2 desimal: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_life_expectancy_female_2019_2023_2dp.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset harapan hidup perempuan bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_life_expectancy_female_2019_2023_2dp.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q 'SP.DYN.LE00.FE.IN' data/worldbank_life_expectancy_female_2019_2023_2dp.txt || fail_msg "indikator SP.DYN.LE00.FE.IN tidak tercatat di header"
grep -q '^Indonesia | 2023 | 73.27$' data/worldbank_life_expectancy_female_2019_2023_2dp.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 53.24$' data/worldbank_life_expectancy_female_2019_2023_2dp.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2020 | 87.71$' data/worldbank_life_expectancy_female_2019_2023_2dp.txt || fail_msg "nilai Japan 2020 salah"

# 2) Benchmark harapan hidup perempuan 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_life_female_decimal_tasks.sh 2>&1) || { fail_msg "benchmark harapan hidup perempuan gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan harapan hidup perempuan salah: $out"
grep -q '| Indonesia | SUM | 359.18 | 359.18 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 100.00 | 100.00 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 0.00 | 0.00 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v28: 3417/3417 dari 32 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v28.sh 2>&1) || { fail_msg "benchmark v28 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V28_OK total=3417/3417 sources=32$' <<<"$out" || fail_msg "ringkasan v28 salah: $out"
grep -q '^Lulus: 3417/3417 tugas dari 32 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v28 salah"
grep -q '| World Bank `SP.DYN.LE00.FE.IN` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris harapan hidup perempuan tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T141 OK"
