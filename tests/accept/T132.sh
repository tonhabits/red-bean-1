#!/usr/bin/env bash
# Tes penerimaan T132: penjaga anggaran artefak "red-bean tiny model" ≤1 MB (T1).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T132: $*"; fail=1; }

# 1) Normal: total ≤1.000.000 byte, ringkasan & laporan benar.
out=$(RB1="$RB1" OUT="$TMP/budget.md" WORK="$TMP/work" bash scripts/benchmark_tiny_model_budget.sh 2>&1) || { fail_msg "skrip gagal -> $out"; exit 1; }
grep -qE '^TINY_MODEL_BUDGET_OK total=[0-9]+ budget=1000000 headroom=[0-9]+ binary=[0-9]+ model=606$' <<<"$out" || fail_msg "ringkasan salah: $out"
grep -q 'Status: \*\*LULUS\*\*' "$TMP/budget.md" || fail_msg "status laporan bukan LULUS"
grep -q 'Anggaran: 1000000 byte' "$TMP/budget.md" || fail_msg "anggaran tidak tercatat"
total=$(sed -nE 's/^TINY_MODEL_BUDGET_OK total=([0-9]+) .*/\1/p' <<<"$out")
[[ -n "$total" && "$total" -le 1000000 ]] || fail_msg "total melebihi 1 MB: $total"

# 2) Anggaran dipaksa lebih kecil dari total -> gagal exit non-zero.
set +e
out2=$(RB1="$RB1" OUT="$TMP/fail.md" WORK="$TMP/work2" TINY_BUDGET_BYTES=100 bash scripts/benchmark_tiny_model_budget.sh 2>&1)
rc=$?
set -e
[[ "$rc" -ne 0 ]] || fail_msg "skrip tidak gagal saat total melebihi anggaran"
grep -q 'TINY_MODEL_BUDGET_FAILED' <<<"$out2" || fail_msg "ringkasan gagal tidak muncul: $out2"

# 2b) Mode perbandingan biner arsip (ARCHIVE_RB1) -> seksi perbandingan + ringkasan arsip.
out3=$(RB1="$RB1" ARCHIVE_RB1="$RB1" OUT="$TMP/archive.md" WORK="$TMP/work_arch" bash scripts/benchmark_tiny_model_budget.sh 2>&1) || { fail_msg "mode arsip gagal -> $out3"; exit 1; }
grep -qE '^ARCHIVE_BINER_CHECK archive_binary=[0-9]+ archive_total=[0-9]+ archive_headroom=[0-9]+ archive_status=LULUS$' <<<"$out3" || fail_msg "ringkasan arsip salah: $out3"
grep -q '## Perbandingan biner build lokal vs biner arsip rilis' "$TMP/archive.md" || fail_msg "seksi perbandingan arsip hilang"
grep -q '| Arsip rilis' "$TMP/archive.md" || fail_msg "baris arsip hilang"

# 3) Biner tidak ada -> exit non-zero.
if RB1="$TMP/tidak-ada" OUT="$TMP/x.md" WORK="$TMP/w3" bash scripts/benchmark_tiny_model_budget.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat biner tidak ada"
fi

# 4) Biner arsip tidak ada -> exit non-zero.
if RB1="$RB1" ARCHIVE_RB1="$TMP/tidak-ada" OUT="$TMP/y.md" WORK="$TMP/w4" bash scripts/benchmark_tiny_model_budget.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat biner arsip tidak ada"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T132 OK"
