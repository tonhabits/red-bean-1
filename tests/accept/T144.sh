#!/usr/bin/env bash
# Tes penerimaan T144: dataset tingkat kematian kasar World Bank 1 desimal (SP.DYN.CDRT.IN) + benchmark lintas sumber v31 (35 sumber, 3747 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T144: $*"; fail=1; }

# 1) Dataset tingkat kematian kasar 1 desimal: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_crude_death_rate_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset tingkat kematian kasar bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_crude_death_rate_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q 'SP.DYN.CDRT.IN' data/worldbank_crude_death_rate_2019_2023.txt || fail_msg "indikator SP.DYN.CDRT.IN tidak tercatat di header"
grep -q '^Indonesia | 2023 | 7.5$' data/worldbank_crude_death_rate_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 12.7$' data/worldbank_crude_death_rate_2019_2023.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2023 | 13.0$' data/worldbank_crude_death_rate_2019_2023.txt || fail_msg "nilai Japan 2023 salah"

# 2) Benchmark tingkat kematian kasar 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_crude_death_rate_tasks.sh 2>&1) || { fail_msg "benchmark tingkat kematian kasar gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan tingkat kematian kasar salah: $out"
grep -q '| Indonesia | SUM | 41.4 | 41.4 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 116.0 | 116.0 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 7.0 | 7.0 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v31: 3747/3747 dari 35 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v31.sh 2>&1) || { fail_msg "benchmark v31 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V31_OK total=3747/3747 sources=35$' <<<"$out" || fail_msg "ringkasan v31 salah: $out"
grep -q '^Lulus: 3747/3747 tugas dari 35 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v31 salah"
grep -q '| World Bank `SP.DYN.CDRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris tingkat kematian kasar tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T144 OK"
