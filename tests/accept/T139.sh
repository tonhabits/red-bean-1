#!/usr/bin/env bash
# Tes penerimaan T139: dataset pengeluaran kesehatan out-of-pocket World Bank 2 desimal (SH.XPD.OOPC.CH.ZS) + benchmark lintas sumber v27 (31 sumber, 3307 tugas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T139: $*"; fail=1; }

# 1) Dataset pengeluaran kesehatan out-of-pocket 2 desimal: 10 negara x 5 tahun = 50 baris, semua 2 desimal.
rows=$(grep -vc '^#' data/worldbank_oop_health_2019_2023_2dp.txt) || true
[[ "$rows" == "50" ]] || fail_msg "dataset pengeluaran kesehatan out-of-pocket bukan 50 baris data ($rows)"
bad=$(grep -v '^#' data/worldbank_oop_health_2019_2023_2dp.txt | awk -F'|' '{ gsub(/^ +| +$/, "", $3); if ($3 !~ /^[0-9]+\.[0-9][0-9]$/) c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada nilai bukan 2 desimal: $bad"
grep -q 'SH.XPD.OOPC.CH.ZS' data/worldbank_oop_health_2019_2023_2dp.txt || fail_msg "indikator SH.XPD.OOPC.CH.ZS tidak tercatat di header"
grep -q '^Indonesia | 2023 | 31.08$' data/worldbank_oop_health_2019_2023_2dp.txt || fail_msg "nilai Indonesia 2023 salah"
grep -q '^Nigeria | 2021 | 76.24$' data/worldbank_oop_health_2019_2023_2dp.txt || fail_msg "nilai Nigeria 2021 salah"
grep -q '^Japan | 2021 | 10.82$' data/worldbank_oop_health_2019_2023_2dp.txt || fail_msg "nilai Japan 2021 salah"

# 2) Benchmark pengeluaran kesehatan out-of-pocket 110/110.
out=$(RB1="$RB1" OUT="$TMP/u5.md" WORK="$TMP/work_u5" bash scripts/benchmark_worldbank_oop_health_decimal_tasks.sh 2>&1) || { fail_msg "benchmark pengeluaran kesehatan out-of-pocket gagal -> $out"; exit 1; }
grep -q '^Lulus: 110/110$' <<<"$out" || fail_msg "ringkasan pengeluaran kesehatan out-of-pocket salah: $out"
grep -q '| Indonesia | SUM | 156.96 | 156.96 | OK |' "$TMP/u5.md" || fail_msg "baris SUM Indonesia salah"
grep -q '| Japan | PERCENT | 95.00 | 95.00 | OK |' "$TMP/u5.md" || fail_msg "baris PERCENT Japan salah"
grep -q '| Nigeria | RANK | 9.00 | 9.00 | OK |' "$TMP/u5.md" || fail_msg "baris RANK Nigeria salah"

# 3) Benchmark lintas sumber v27: 3307/3307 dari 31 sumber.
out=$(RB1="$RB1" OUT="$TMP/cross.md" bash scripts/benchmark_rb2_crosssource_v27.sh 2>&1) || { fail_msg "benchmark v27 gagal -> $out"; exit 1; }
grep -q '^RB2_CROSSSOURCE_BENCH_V27_OK total=3307/3307 sources=31$' <<<"$out" || fail_msg "ringkasan v27 salah: $out"
grep -q '^Lulus: 3307/3307 tugas dari 31 sumber data nyata\.$' "$TMP/cross.md" || fail_msg "ringkasan laporan v27 salah"
grep -q '| World Bank `SH.XPD.OOPC.CH.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris pengeluaran kesehatan out-of-pocket tidak ada"
grep -q '| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/cross.md" || fail_msg "baris agri land tidak ada"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/cross.md" || fail_msg "baris repo tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T139 OK"
