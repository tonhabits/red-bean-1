#!/usr/bin/env bash
# Tes penerimaan T121: dataset langganan seluler World Bank + benchmark lintas sumber v16 (20 sumber, 2097 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T121: $*"; fail=1; }

# 1) Dataset seluler: 10 negara x 5 tahun = 50 baris, semua 1 desimal positif.
rows=$(grep -vc '^#' data/worldbank_mobile_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset seluler bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_mobile_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_mobile_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q '^Indonesia | 2023 | 125.2$' data/worldbank_mobile_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q 'IT.CEL.SETS.P2' data/worldbank_mobile_2019_2023.txt || fail_msg "indikator IT.CEL.SETS.P2 tidak tercatat di header"

# 2) Benchmark seluler 110/110.
out=$(RB1="$RB1" OUT="$TMP/mobile.md" WORK="$TMP/work_mobile" bash scripts/benchmark_worldbank_mobile_tasks.sh 2>&1) || { fail_msg "benchmark seluler gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan seluler salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/mobile.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | SUM | 634.9 | 634.9 | OK |' "$TMP/mobile.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 121.0 | 121.0 | OK |' "$TMP/mobile.md" || fail_msg "baris PERCENT Japan salah"

# 3) Benchmark lintas sumber v16: 2097/2097 dari 20 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v16.sh 2>&1) || { fail_msg "benchmark v16 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V16_OK total=2097/2097 sources=20$' <<<"$out" || fail_msg "ringkasan v16 salah: $out"
grep -q '^Lulus: 2097/2097 tugas dari 20 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v16 salah"
grep -q '| World Bank `IT.CEL.SETS.P2` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris seluler tidak ada"
grep -q '| World Bank `NY.GDP.MKTP.KD.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pertumbuhan PDB tidak ada"
grep -q '| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris inflasi tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T121 OK"
