#!/usr/bin/env bash
# Tes penerimaan T143: dataset tutupan hutan World Bank 2 desimal (AG.LND.FRST.ZS) + benchmark lintas sumber v30 (34 sumber, 3637 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T143: $*"; fail=1; }

# 1) Dataset tutupan hutan 2 desimal: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_forest_cover_2019_2023_2dp.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset tutupan hutan bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_forest_cover_2019_2023_2dp.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q 'AG.LND.FRST.ZS' data/worldbank_forest_cover_2019_2023_2dp.txt || fail_msg "indikator AG.LND.FRST.ZS tidak tercatat di header"
grep -q '^Indonesia | 2023 | 50.63$' data/worldbank_forest_cover_2019_2023_2dp.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2023 | 19.09$' data/worldbank_forest_cover_2019_2023_2dp.txt || fail_msg "nilai Nigeria 2023 salah"
grep -q '^Japan | 2019 | 68.38$' data/worldbank_forest_cover_2019_2023_2dp.txt || fail_msg "nilai Japan 2019 salah"

# 2) Benchmark tutupan hutan 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh 2>&1) || { fail_msg "benchmark tutupan hutan gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan tutupan hutan salah: $out"
grep -q '| Indonesia | SUM | 253.49 | 253.49 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 100.00 | 100.00 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 1.00 | 1.00 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v30: 3637/3637 dari 34 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v30.sh 2>&1) || { fail_msg "benchmark v30 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V30_OK total=3637/3637 sources=34$' <<<"$out" || fail_msg "ringkasan v30 salah: $out"
grep -q '^Lulus: 3637/3637 tugas dari 34 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v30 salah"
grep -q '| World Bank `AG.LND.FRST.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris tutupan hutan tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T143 OK"
