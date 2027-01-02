#!/usr/bin/env bash
# Tes penerimaan T129: dataset populasi usia 65+ World Bank 1 desimal (SP.POP.65UP.TO.ZS) + benchmark lintas sumber v22 (26 sumber, 2757 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T129: $*"; fail=1; }

# 1) Dataset populasi usia 65+ 1 desimal: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_population_65plus_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset populasi usia 65+ bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_population_65plus_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q 'SP.POP.65UP.TO.ZS' data/worldbank_population_65plus_2019_2023.txt || fail_msg "indikator SP.POP.65UP.TO.ZS tidak tercatat di header"
grep -q '^Indonesia | 2023 | 7.0$' data/worldbank_population_65plus_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 3.0$' data/worldbank_population_65plus_2019_2023.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2023 | 29.6$' data/worldbank_population_65plus_2019_2023.txt || fail_msg "nilai Japan 2023 salah"

# 2) Benchmark populasi usia 65+ 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_pop65_tasks.sh 2>&1) || { fail_msg "benchmark populasi usia 65+ gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan populasi usia 65+ salah: $out"
grep -q '| Indonesia | SUM | 33.6 | 33.6 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 103.0 | 103.0 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 0.0 | 0.0 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v22: 2757/2757 dari 26 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v22.sh 2>&1) || { fail_msg "benchmark v22 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V22_OK total=2757/2757 sources=26$' <<<"$out" || fail_msg "ringkasan v22 salah: $out"
grep -q '^Lulus: 2757/2757 tugas dari 26 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v22 salah"
grep -q '| World Bank `SP.POP.65UP.TO.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris populasi usia 65+ tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T129 OK"
