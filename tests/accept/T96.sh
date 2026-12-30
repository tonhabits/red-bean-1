#!/usr/bin/env bash
# Tes penerimaan T96: dataset partisipasi angkatan kerja perempuan World Bank + benchmark lintas sumber v6 (10 sumber, 997 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T96: $*"; fail=1; }

# 1) Dataset angkatan kerja perempuan: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_female_labor_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset angkatan kerja perempuan bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_female_labor_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_female_labor_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'SL.TLF.CACT.FE.ZS' data/worldbank_female_labor_2019_2023.txt || fail_msg "indikator SL.TLF.CACT.FE.ZS tidak tercatat di header"

# 2) Benchmark angkatan kerja perempuan 110/110.
out=$(RB1="$RB1" OUT="$TMP/female.md" WORK="$TMP/work_female" bash scripts/benchmark_worldbank_female_labor_tasks.sh 2>&1) || { fail_msg "benchmark angkatan kerja perempuan gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan angkatan kerja perempuan salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/female.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/female.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v6: 997/997 dari 10 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v6.sh 2>&1) || { fail_msg "benchmark v6 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V6_OK total=997/997 sources=10$' || fail_msg "ringkasan v6 salah: $out"
grep -q '^Lulus: 997/997 tugas dari 10 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v6 salah"
grep -q '| World Bank `SL.TLF.CACT.FE.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris angkatan kerja perempuan tidak ada"
grep -q '| World Bank `SL.TLF.CACT.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris angkatan kerja tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T96 OK"
