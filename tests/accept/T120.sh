#!/usr/bin/env bash
# Tes penerimaan T120: dataset pertumbuhan PDB World Bank + benchmark lintas sumber v15 (19 sumber, 1987 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T120: $*"; fail=1; }

# 1) Dataset pertumbuhan PDB: 10 negara x 5 tahun = 50 baris, semua 1 desimal (boleh negatif).
rows=$(grep -vc '^#' data/worldbank_gdp_growth_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset pertumbuhan PDB bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_gdp_growth_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^-?[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
neg=$(grep -v '^#' data/worldbank_gdp_growth_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 ~ /^-/) c++ } END { print c + 0 }')
[[ "$neg" -ge 5 ]] || fail_msg "nilai negatif terlalu sedikit ($neg)"
grep -q '^Indonesia | 2023 | ' data/worldbank_gdp_growth_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q '^Indonesia | 2020 | -' data/worldbank_gdp_growth_2019_2023.txt || fail_msg "baris Indonesia 2020 negatif tidak ada"
grep -q 'NY.GDP.MKTP.KD.ZG' data/worldbank_gdp_growth_2019_2023.txt || fail_msg "indikator NY.GDP.MKTP.KD.ZG tidak tercatat di header"

# 2) Benchmark pertumbuhan PDB 110/110.
out=$(RB1="$RB1" OUT="$TMP/gdp_growth.md" WORK="$TMP/work_gdp_growth" bash scripts/benchmark_worldbank_gdp_growth_tasks.sh 2>&1) || { fail_msg "benchmark pertumbuhan PDB gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan pertumbuhan PDB salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/gdp_growth.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Germany | PERCENT | -91.0 | -91.0 | OK |' "$TMP/gdp_growth.md" || fail_msg "pembulatan PERCENT negatif Germany salah"
grep -q '| Japan | PERCENT | -233.0 | -233.0 | OK |' "$TMP/gdp_growth.md" || fail_msg "pembulatan PERCENT negatif Japan salah"

# 3) Benchmark lintas sumber v15: 1987/1987 dari 19 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v15.sh 2>&1) || { fail_msg "benchmark v15 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V15_OK total=1987/1987 sources=19$' || fail_msg "ringkasan v15 salah: $out"
grep -q '^Lulus: 1987/1987 tugas dari 19 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v15 salah"
grep -q '| World Bank `NY.GDP.MKTP.KD.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pertumbuhan PDB tidak ada"
grep -q '| World Bank `SH.XPD.CHEX.GD.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris belanja kesehatan tidak ada"
grep -q '| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris inflasi tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T120 OK"
