#!/usr/bin/env bash
# Tes penerimaan T73: benchmark vault relatif RB2 (penguatan data + retensi + ukuran).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T73: $*"; fail=1; }

out=$(RB1="$RB1" OUT="$TMP/report.md" WORK="$TMP/work" bash scripts/benchmark_rb2_vault.sh 2>&1) || { fail_msg "benchmark gagal -> $out"; exit 1; }

grep -q '^RB2_VAULT_BENCH_OK ' <<<"$out" || fail_msg "baris ringkasan tidak ada"
grep -q 'base_base=12/12' <<<"$out" || fail_msg "base_base bukan 12/12"
grep -q 'base_upgrade=6/11' <<<"$out" || fail_msg "base_upgrade bukan 6/11"
grep -q 'derived_upgrade=11/11' <<<"$out" || fail_msg "derived_upgrade bukan 11/11"
grep -q 'derived_retention=12/12' <<<"$out" || fail_msg "derived_retention bukan 12/12"
grep -q 'deterministic=1' <<<"$out" || fail_msg "derivasi tidak deterministik"

[[ -s "$TMP/report.md" ]] || fail_msg "laporan tidak dibuat"
grep -q '| Akurasi pada validasi fakta turunan' "$TMP/report.md" || fail_msg "tabel akurasi tidak ada"
grep -q '| Total byte vault' "$TMP/report.md" || fail_msg "tabel ukuran tidak ada"
grep -q '| Jumlah LINK | 1 |' "$TMP/report.md" || fail_msg "jumlah LINK bukan 1"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T73 OK"
