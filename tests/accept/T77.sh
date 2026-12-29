#!/usr/bin/env bash
# Tes penerimaan T77: benchmark lintas sumber RB2 (B2) — repo + 4 dataset World Bank.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T77: $*"; fail=1; }

out=$(RB1="$RB1" OUT="$TMP/report.md" bash scripts/benchmark_rb2_crosssource.sh 2>&1) || { fail_msg "benchmark gagal -> $out"; exit 1; }

echo "$out" | grep -q '^RB2_CROSSSOURCE_BENCH_OK total=447/447 sources=5$' || fail_msg "ringkasan salah: $out"

[[ -s "$TMP/report.md" ]] || fail_msg "laporan tidak dibuat"
grep -q '^Lulus: 447/447 tugas dari 5 sumber data nyata\.$' "$TMP/report.md" || fail_msg "ringkasan laporan salah"
grep -q '| Agregat repo nyata (7 tugas) | 7 | 7 | OK |' "$TMP/report.md" || fail_msg "baris repo tidak ada"
grep -q '| World Bank `SP.POP.TOTL` 2019-2023 | 110 | 110 | OK |' "$TMP/report.md" || fail_msg "baris populasi tidak ada"
grep -q '| World Bank `SP.URB.TOTL` 2019-2023 | 110 | 110 | OK |' "$TMP/report.md" || fail_msg "baris populasi urban tidak ada"
grep -q '| World Bank `NY.GDP.PCAP.CD` 2019-2023 (2 desimal) | 110 | 110 | OK |' "$TMP/report.md" || fail_msg "baris PDB desimal tidak ada"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T77 OK"
