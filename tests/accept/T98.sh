#!/usr/bin/env bash
# Tes penerimaan T98: dataset pengangguran usia muda World Bank + benchmark lintas sumber v7 (11 sumber, 1107 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T98: $*"; fail=1; }

# 1) Dataset pengangguran usia muda: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_youth_unemployment_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset pengangguran usia muda bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_youth_unemployment_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_youth_unemployment_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'SL.UEM.1524.ZS' data/worldbank_youth_unemployment_2019_2023.txt || fail_msg "indikator SL.UEM.1524.ZS tidak tercatat di header"

# 2) Benchmark pengangguran usia muda 110/110.
out=$(RB1="$RB1" OUT="$TMP/youth.md" WORK="$TMP/work_youth" bash scripts/benchmark_worldbank_youth_tasks.sh 2>&1) || { fail_msg "benchmark pengangguran usia muda gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan pengangguran usia muda salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/youth.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/youth.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v7: 1107/1107 dari 11 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v7.sh 2>&1) || { fail_msg "benchmark v7 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V7_OK total=1107/1107 sources=11$' || fail_msg "ringkasan v7 salah: $out"
grep -q '^Lulus: 1107/1107 tugas dari 11 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v7 salah"
grep -q '| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran usia muda tidak ada"
grep -q '| World Bank `SL.TLF.CACT.FE.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris angkatan kerja perempuan tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T98 OK"
