#!/usr/bin/env bash
# Tes penerimaan T123: dataset tingkat fertilitas World Bank + benchmark lintas sumber v18 (22 sumber, 2317 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T123: $*"; fail=1; }

# 1) Dataset tingkat fertilitas: 10 negara x 5 tahun = 50 baris, semua 1 desimal positif.
rows=$(grep -vc '^#' data/worldbank_fertility_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset fertilitas bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_fertility_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_fertility_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q '^Indonesia | 2023 | 2.1$' data/worldbank_fertility_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q 'SP.DYN.TFRT.IN' data/worldbank_fertility_2019_2023.txt || fail_msg "indikator SP.DYN.TFRT.IN tidak tercatat di header"

# 2) Benchmark fertilitas 110/110.
out=$(RB1="$RB1" OUT="$TMP/fertility.md" WORK="$TMP/work_fertility" bash scripts/benchmark_worldbank_fertility_tasks.sh 2>&1) || { fail_msg "benchmark fertilitas gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan fertilitas salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/fertility.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | SUM | 10.8 | 10.8 | OK |' "$TMP/fertility.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 86.0 | 86.0 | OK |' "$TMP/fertility.md" || fail_msg "baris PERCENT Japan salah"

# 3) Benchmark lintas sumber v18: 2317/2317 dari 22 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v18.sh 2>&1) || { fail_msg "benchmark v18 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V18_OK total=2317/2317 sources=22$' <<<"$out" || fail_msg "ringkasan v18 salah: $out"
grep -q '^Lulus: 2317/2317 tugas dari 22 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v18 salah"
grep -q '| World Bank `SP.DYN.TFRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris fertilitas tidak ada"
grep -q '| World Bank `EG.USE.PCAP.KG.OE` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris penggunaan energi tidak ada"
grep -q '| World Bank `IT.CEL.SETS.P2` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris seluler tidak ada"
grep -q '| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris inflasi tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T123 OK"
