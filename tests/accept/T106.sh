#!/usr/bin/env bash
# Tes penerimaan T106: dataset akses listrik World Bank + benchmark lintas sumber v11 (15 sumber, 1547 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T106: $*"; fail=1; }

# 1) Dataset akses listrik: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_electricity_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset akses listrik bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_electricity_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_electricity_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'EG.ELC.ACCS.ZS' data/worldbank_electricity_2019_2023.txt || fail_msg "indikator EG.ELC.ACCS.ZS tidak tercatat di header"

# 2) Benchmark akses listrik 110/110.
out=$(RB1="$RB1" OUT="$TMP/electricity.md" WORK="$TMP/work_electricity" bash scripts/benchmark_worldbank_electricity_tasks.sh 2>&1) || { fail_msg "benchmark akses listrik gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan akses listrik salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/electricity.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/electricity.md" || fail_msg "baris RANK Indonesia tidak ada"

# 3) Benchmark lintas sumber v11: 1547/1547 dari 15 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v11.sh 2>&1) || { fail_msg "benchmark v11 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V11_OK total=1547/1547 sources=15$' || fail_msg "ringkasan v11 salah: $out"
grep -q '^Lulus: 1547/1547 tugas dari 15 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v11 salah"
grep -q '| World Bank `EG.ELC.ACCS.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris akses listrik tidak ada"
grep -q '| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengangguran usia muda tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T106 OK"
