#!/usr/bin/env bash
# Tes penerimaan T142: dataset harapan hidup laki-laki World Bank 2 desimal (SP.DYN.LE00.MA.IN) + benchmark lintas sumber v29 (33 sumber, 3527 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T142: $*"; fail=1; }

# 1) Dataset harapan hidup laki-laki 2 desimal: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_life_expectancy_male_2019_2023_2dp.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset harapan hidup laki-laki bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_life_expectancy_male_2019_2023_2dp.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q 'SP.DYN.LE00.MA.IN' data/worldbank_life_expectancy_male_2019_2023_2dp.txt || fail_msg "indikator SP.DYN.LE00.MA.IN tidak tercatat di header"
grep -q '^Indonesia | 2023 | 69.04$' data/worldbank_life_expectancy_male_2019_2023_2dp.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2020 | 52.71$' data/worldbank_life_expectancy_male_2019_2023_2dp.txt || fail_msg "nilai Nigeria 2020 salah"
grep -q '^Japan | 2020 | 81.56$' data/worldbank_life_expectancy_male_2019_2023_2dp.txt || fail_msg "nilai Japan 2020 salah"

# 2) Benchmark harapan hidup laki-laki 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_life_male_decimal_tasks.sh 2>&1) || { fail_msg "benchmark harapan hidup laki-laki gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan harapan hidup laki-laki salah: $out"
grep -q '| Indonesia | SUM | 338.43 | 338.43 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 100.00 | 100.00 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 0.00 | 0.00 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v29: 3527/3527 dari 33 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v29.sh 2>&1) || { fail_msg "benchmark v29 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V29_OK total=3527/3527 sources=33$' <<<"$out" || fail_msg "ringkasan v29 salah: $out"
grep -q '^Lulus: 3527/3527 tugas dari 33 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v29 salah"
grep -q '| World Bank `SP.DYN.LE00.MA.IN` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris harapan hidup laki-laki tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T142 OK"
