#!/usr/bin/env bash
# Tes penerimaan T119: dataset belanja kesehatan World Bank + benchmark lintas sumber v14 (18 sumber, 1877 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T119: $*"; fail=1; }

# 1) Dataset kesehatan: 10 negara x 5 tahun = 50 baris, semua 1 desimal.
rows=$(grep -vc '^#' data/worldbank_health_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset kesehatan bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_health_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal positif: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_health_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q 'SH.XPD.CHEX.GD.ZS' data/worldbank_health_2019_2023.txt || fail_msg "indikator SH.XPD.CHEX.GD.ZS tidak tercatat di header"
grep -q '^United States | 2023 | ' data/worldbank_health_2019_2023.txt || fail_msg "baris United States 2023 tidak ada"

# 2) Benchmark kesehatan 110/110.
out=$(RB1="$RB1" OUT="$TMP/health.md" WORK="$TMP/work_health" bash scripts/benchmark_worldbank_health_tasks.sh 2>&1) || { fail_msg "benchmark kesehatan gagal -> $out"; exit 1; }
echo "$out" | grep -q '^Lulus: 110/110$' || fail_msg "ringkasan kesehatan salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/health.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | RANK |' "$TMP/health.md" || fail_msg "baris RANK Indonesia tidak ada"
grep -q 'SH.XPD.CHEX.GD.ZS' "$TMP/health.md" || fail_msg "indikator tidak disebut di laporan kesehatan"

# 3) Benchmark lintas sumber v14: 1877/1877 dari 18 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v14.sh 2>&1) || { fail_msg "benchmark v14 gagal -> $out"; exit 1; }
echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_V14_OK total=1877/1877 sources=18$' || fail_msg "ringkasan v14 salah: $out"
grep -q '^Lulus: 1877/1877 tugas dari 18 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v14 salah"
grep -q '| World Bank `SH.XPD.CHEX.GD.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris kesehatan tidak ada"
grep -q '| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris inflasi tidak ada"
grep -q '| World Bank `AG.LND.FRST.K2` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris luas hutan tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T119 OK"
