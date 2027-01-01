#!/usr/bin/env bash
# Tes penerimaan T124: dataset broadband tetap World Bank 2 desimal + benchmark lintas sumber v19 (23 sumber, 2427 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T124: $*"; fail=1; }

# 1) Dataset broadband tetap 2 desimal: 10 negara x 5 tahun = 50 baris, semua 2 desimal positif.
rows=$(grep -vc '^#' data/worldbank_broadband_2019_2023_2dp.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset broadband bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_broadband_2019_2023_2dp.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_broadband_2019_2023_2dp.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q '^Indonesia | 2023 | 4.82$' data/worldbank_broadband_2019_2023_2dp.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2019 | 0.04$' data/worldbank_broadband_2019_2023_2dp.txt || fail_msg "nilai Nigeria 2019 salah"
grep -q 'IT.NET.BBND.P2' data/worldbank_broadband_2019_2023_2dp.txt || fail_msg "indikator IT.NET.BBND.P2 tidak tercatat di header"

# 2) Benchmark broadband 110/110.
out=$(RB1="$RB1" OUT="$TMP/broadband.md" WORK="$TMP/work_broadband" bash scripts/benchmark_worldbank_broadband_decimal_tasks.sh 2>&1) || { fail_msg "benchmark broadband gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan broadband salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/broadband.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | SUM | 21.83 | 21.83 | OK |' "$TMP/broadband.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 115.00 | 115.00 | OK |' "$TMP/broadband.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | PERCENT | 125.00 | 125.00 | OK |' "$TMP/broadband.md" || fail_msg "baris PERCENT Nigeria salah"

# 3) Benchmark lintas sumber v19: 2427/2427 dari 23 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v19.sh 2>&1) || { fail_msg "benchmark v19 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V19_OK total=2427/2427 sources=23$' <<<"$out" || fail_msg "ringkasan v19 salah: $out"
grep -q '^Lulus: 2427/2427 tugas dari 23 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v19 salah"
grep -q '| World Bank `IT.NET.BBND.P2` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris broadband tidak ada"
grep -q '| World Bank `SP.DYN.TFRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris fertilitas tidak ada"
grep -q '| World Bank `EG.USE.PCAP.KG.OE` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris penggunaan energi tidak ada"
grep -q '| World Bank `IT.CEL.SETS.P2` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris seluler tidak ada"
grep -q '| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris inflasi tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T124 OK"
