#!/usr/bin/env bash
# Tes penerimaan T122: dataset penggunaan energi World Bank + benchmark lintas sumber v17 (21 sumber, 2207 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T122: $*"; fail=1; }

# 1) Dataset penggunaan energi: 10 negara x 5 tahun = 50 baris, semua 1 desimal positif.
rows=$(grep -vc '^#' data/worldbank_energy_use_2019_2023.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset penggunaan energi bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_energy_use_2019_2023.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 1 desimal: $bad"
grep -q '^Indonesia | 2023 | ' data/worldbank_energy_use_2019_2023.txt || fail_msg "baris Indonesia 2023 tidak ada"
grep -q '^Indonesia | 2023 | 991.8$' data/worldbank_energy_use_2019_2023.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q 'EG.USE.PCAP.KG.OE' data/worldbank_energy_use_2019_2023.txt || fail_msg "indikator EG.USE.PCAP.KG.OE tidak tercatat di header"

# 2) Benchmark penggunaan energi 110/110.
out=$(RB1="$RB1" OUT="$TMP/energy.md" WORK="$TMP/work_energy" bash scripts/benchmark_worldbank_energy_use_tasks.sh 2>&1) || { fail_msg "benchmark penggunaan energi gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan penggunaan energi salah: $out"
grep -q '| Indonesia | SUM |' "$TMP/energy.md" || fail_msg "baris SUM Indonesia tidak ada"
grep -q '| Indonesia | SUM | 4572.0 | 4572.0 | OK |' "$TMP/energy.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 93.0 | 93.0 | OK |' "$TMP/energy.md" || fail_msg "baris PERCENT Japan salah"

# 3) Benchmark lintas sumber v17: 2207/2207 dari 21 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v17.sh 2>&1) || { fail_msg "benchmark v17 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V17_OK total=2207/2207 sources=21$' <<<"$out" || fail_msg "ringkasan v17 salah: $out"
grep -q '^Lulus: 2207/2207 tugas dari 21 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v17 salah"
grep -q '| World Bank `EG.USE.PCAP.KG.OE` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris penggunaan energi tidak ada"
grep -q '| World Bank `IT.CEL.SETS.P2` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris seluler tidak ada"
grep -q '| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris inflasi tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T122 OK"
