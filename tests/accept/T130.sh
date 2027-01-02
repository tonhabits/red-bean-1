#!/usr/bin/env bash
# Tes penerimaan T130: dataset PM2.5 polusi udara World Bank 1 desimal (EN.ATM.PM25.MC.M3) + benchmark lintas sumber v23 (27 sumber, 2867 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T130: $*"; fail=1; }

# 1) Dataset PM2.5 polusi udara 1 desimal: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_pm25_air_pollution_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset PM2.5 bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_pm25_air_pollution_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q 'EN.ATM.PM25.MC.M3' data/worldbank_pm25_air_pollution_2019_2023.txt || fail_msg "indikator EN.ATM.PM25.MC.M3 tidak tercatat di header"
grep -q '^Indonesia | 2023 | 20.8$' data/worldbank_pm25_air_pollution_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 56.2$' data/worldbank_pm25_air_pollution_2019_2023.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2023 | 11.5$' data/worldbank_pm25_air_pollution_2019_2023.txt || fail_msg "nilai Japan 2023 salah"

# 2) Benchmark PM2.5 polusi udara 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_pm25_tasks.sh 2>&1) || { fail_msg "benchmark PM2.5 gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan PM2.5 salah: $out"
grep -q '| Indonesia | SUM | 103.5 | 103.5 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 96.0 | 96.0 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 9.0 | 9.0 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v23: 2867/2867 dari 27 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v23.sh 2>&1) || { fail_msg "benchmark v23 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V23_OK total=2867/2867 sources=27$' <<<"$out" || fail_msg "ringkasan v23 salah: $out"
grep -q '^Lulus: 2867/2867 tugas dari 27 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v23 salah"
grep -q '| World Bank `EN.ATM.PM25.MC.M3` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris PM2.5 tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T130 OK"
