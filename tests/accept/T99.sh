#!/usr/bin/env bash
# Tes penerimaan T99: dataset partisipasi angkatan kerja laki-laki World Bank + benchmark lintas sumber v8 (12 sumber, 1217 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T99: $*"; fail=1; }

# 1) Dataset angkatan kerja laki-laki: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_male_labor_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset angkatan kerja laki-laki bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_male_labor_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_male_labor_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'SL.TLF.CACT.MA.ZS' data/worldbank_male_labor_2019_2023.txt || fail_msg "indikator SL.TLF.CACT.MA.ZS tidak tercatat di header"

# 2) Benchmark angkatan kerja laki-laki 110/110.
out=$(RB1="$RB1" OUT="$TMP/male.md" WORK="$TMP/work_male" bash scripts/benchmark_worldbank_male_labor_tasks.sh 2>&1) || { fail_msg "benchmark angkatan kerja laki-laki gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan angkatan kerja laki-laki salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/male.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/male.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v8: 1217/1217 dari 12 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v8.sh 2>&1) || { fail_msg "benchmark v8 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V8_OK total=1217/1217 sources=12$' || fail_msg "ringkasan v8 salah: $out"
grep -q '^Lulus: 1217/1217 tugas dari 12 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v8 salah"
grep -q '| World Bank `SL.TLF.CACT.MA.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris angkatan kerja laki-laki tidak ada"
grep -q '| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran usia muda tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T99 OK"
