#!/usr/bin/env bash
# Tes penerimaan T95: dataset partisipasi angkatan kerja World Bank + benchmark lintas sumber v5 (9 sumber, 887 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T95: $*"; fail=1; }

# 1) Dataset angkatan kerja: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_labor_force_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset angkatan kerja bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_labor_force_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_labor_force_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'SL.TLF.CACT.ZS' data/worldbank_labor_force_2019_2023.txt || fail_msg "indikator SL.TLF.CACT.ZS tidak tercatat di header"

# 2) Benchmark angkatan kerja 110/110.
out=$(RB1="$RB1" OUT="$TMP/labor.md" WORK="$TMP/work_labor" bash scripts/benchmark_worldbank_labor_tasks.sh 2>&1) || { fail_msg "benchmark angkatan kerja gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan angkatan kerja salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/labor.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/labor.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v5: 887/887 dari 9 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v5.sh 2>&1) || { fail_msg "benchmark v5 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V5_OK total=887/887 sources=9$' || fail_msg "ringkasan v5 salah: $out"
grep -q '^Lulus: 887/887 tugas dari 9 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v5 salah"
grep -q '| World Bank `SL.TLF.CACT.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris angkatan kerja tidak ada"
grep -q '| World Bank `SL.UEM.TOTL.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T95 OK"
