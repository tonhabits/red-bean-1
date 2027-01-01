#!/usr/bin/env bash
# Tes penerimaan T126: dataset lahan pertanian World Bank 2 desimal (AG.LND.AGRI.ZS) + benchmark lintas sumber v20 (24 sumber, 2537 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T126: $*"; fail=1; }

# 1) Dataset lahan pertanian 2 desimal: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_agri_land_2019_2023_2dp.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset lahan pertanian bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_agri_land_2019_2023_2dp.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q 'AG.LND.AGRI.ZS' data/worldbank_agri_land_2019_2023_2dp.txt || fail_msg "indikator AG.LND.AGRI.ZS tidak tercatat di header"
grep -q '^Indonesia | 2023 | 28.91$' data/worldbank_agri_land_2019_2023_2dp.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 75.11$' data/worldbank_agri_land_2019_2023_2dp.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2023 | 12.64$' data/worldbank_agri_land_2019_2023_2dp.txt || fail_msg "nilai Japan 2023 salah"

# 2) Benchmark lahan pertanian 110/110.
out=$(RB1="$RB1" OUT="$TMP/agri.md" WORK="$TMP/work_agri" bash scripts/benchmark_worldbank_agri_land_decimal_tasks.sh 2>&1) || { fail_msg "benchmark agri gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan agri salah: $out"
grep -q '| Indonesia | SUM | 144.59 | 144.59 | OK |' "$TMP/agri.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 98.00 | 98.00 | OK |' "$TMP/agri.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 9.00 | 9.00 | OK |' "$TMP/agri.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v20: 2537/2537 dari 24 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v20.sh 2>&1) || { fail_msg "benchmark v20 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V20_OK total=2537/2537 sources=24$' <<<"$out" || fail_msg "ringkasan v20 salah: $out"
grep -q '^Lulus: 2537/2537 tugas dari 24 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v20 salah"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| World Bank `IT.NET.BBND.P2` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris broadband tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T126 OK"
