#!/usr/bin/env bash
# Tes penerimaan T81: benchmark lintas sumber RB2 v2 (B2) — repo + 5 dataset World Bank (tambah rural).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T81: $*"; fail=1; }

# 1) Dataset rural: 10 negara x 5 tahun = 50 baris data.
rows=$(grep -vc '^#' data/worldbank_rural_population_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset rural bukan 50 baris data ($rows)"
grep -q '^Indonesia | 2023 | ' data/worldbank_rural_population_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"

# 2) Benchmark rural 110/110.
out=$(RB1="$RB1" OUT="$TMP/rural.md" WORK="$TMP/work_rural" bash scripts/benchmark_worldbank_rural_tasks.sh 2>&1) || { fail_msg "benchmark rural gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan rural salah: $out"
grep -q '| Indonesia | RANK |' "$TMP/rural.md" || fail_msg "baris peringkat Indonesia tidak ada"

# 3) Benchmark lintas sumber v2: 557/557 dari 6 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v2.sh 2>&1) || { fail_msg "benchmark v2 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V2_OK total=557/557 sources=6$' || fail_msg "ringkasan v2 salah: $out"
grep -q '^Lulus: 557/557 tugas dari 6 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v2 salah"
grep -q '| World Bank `SP.RUR.TOTL` 2019-2023 | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris rural tidak ada"
grep -q '| World Bank `SP.URB.TOTL` 2019-2023 | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris urban tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T81 OK"
