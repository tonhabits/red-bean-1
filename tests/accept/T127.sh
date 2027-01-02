#!/usr/bin/env bash
# Tes penerimaan T127: dataset kematian balita World Bank 1 desimal (SH.DYN.MORT) + benchmark lintas sumber v21 (25 sumber, 2647 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T127: $*"; fail=1; }

# 1) Dataset kematian balita 1 desimal: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_under5_mortality_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset kematian balita bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_under5_mortality_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q 'SH.DYN.MORT' data/worldbank_under5_mortality_2019_2023.txt || fail_msg "indikator SH.DYN.MORT tidak tercatat di header"
grep -q '^Indonesia | 2023 | 18.4$' data/worldbank_under5_mortality_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 117.4$' data/worldbank_under5_mortality_2019_2023.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q '^Japan | 2023 | 2.4$' data/worldbank_under5_mortality_2019_2023.txt || fail_msg "nilai Japan 2023 salah"

# 2) Benchmark kematian balita 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_under5_mortality_tasks.sh 2>&1) || { fail_msg "benchmark kematian balita gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan kematian balita salah: $out"
grep -q '| Indonesia | SUM | 100.0 | 100.0 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 96.0 | 96.0 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 9.0 | 9.0 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v21: 2647/2647 dari 25 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v21.sh 2>&1) || { fail_msg "benchmark v21 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V21_OK total=2647/2647 sources=25$' <<<"$out" || fail_msg "ringkasan v21 salah: $out"
grep -q '^Lulus: 2647/2647 tugas dari 25 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v21 salah"
grep -q '| World Bank `SH.DYN.MORT` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris kematian balita tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T127 OK"
