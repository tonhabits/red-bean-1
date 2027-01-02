#!/usr/bin/env bash
# Tes penerimaan T135: dataset kematian bayi World Bank 1 desimal (SP.DYN.IMRT.IN) + benchmark lintas sumber v24 (28 sumber, 2977 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T135: $*"; fail=1; }

# 1) Dataset kematian bayi 1 desimal: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_infant_mortality_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset kematian bayi bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_infant_mortality_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q 'SP.DYN.IMRT.IN' data/worldbank_infant_mortality_2019_2023.txt || fail_msg "indikator SP.DYN.IMRT.IN tidak tercatat di header"
grep -q '^Indonesia | 2023 | 15.7$' data/worldbank_infant_mortality_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 69.1$' data/worldbank_infant_mortality_2019_2023.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2023 | 1.8$' data/worldbank_infant_mortality_2019_2023.txt || fail_msg "nilai Japan 2023 salah"

# 2) Benchmark kematian bayi 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_infant_mortality_tasks.sh 2>&1) || { fail_msg "benchmark kematian bayi gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan kematian bayi salah: $out"
grep -q '| Indonesia | SUM | 85.2 | 85.2 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 100.0 | 100.0 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 9.0 | 9.0 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v24: 2977/2977 dari 28 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v24.sh 2>&1) || { fail_msg "benchmark v24 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V24_OK total=2977/2977 sources=28$' <<<"$out" || fail_msg "ringkasan v24 salah: $out"
grep -q '^Lulus: 2977/2977 tugas dari 28 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v24 salah"
grep -q '| World Bank `SP.DYN.IMRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris kematian bayi tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T135 OK"
