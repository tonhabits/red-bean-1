#!/usr/bin/env bash
# Tes penerimaan T137: prototipe Distilasi Output Reasoning (T4 red-bean tiny model) — base vs siswa vs bank T3.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T137: $*"; fail=1; }

# 1) Benchmark: 14 tugas tertutup, 15 hold-out; base 4, siswa 14, bank 14; holdout base 1, siswa 1, bank 0.
out=$(RB1="$RB1" OUT="$TMP/t4.md" WORK="$TMP/work" bash scripts/benchmark_reasoning_distillation.sh 2>&1) || { fail_msg "benchmark gagal -> $out"; exit 1; }
grep -qE '^REASONING_DISTILLATION_OK tasks=14 base=4 student=14 bank=14 holdout=15 holdout_base=1 holdout_student=1 holdout_bank=0 student_bytes=[0-9]+ bank_bytes=[0-9]+ epochs=[0-9]+$' <<<"$out" || fail_msg "ringkasan salah: $out"
grep -q 'DISTILLED train_rows=28 val_rows=14 trace=14' <<<"$out" || fail_msg "baris DISTILLED salah: $out"
[[ -s "$TMP/work/student.rbn" ]] || fail_msg "model siswa tidak terbentuk"
[[ "$(grep -vc '^#' "$TMP/work/teacher_reasoning.txt")" == "14" ]] || fail_msg "trace guru bukan 14 baris"
[[ "$(grep -vc '^#' "$TMP/work/distilled_train.txt")" == "28" ]] || fail_msg "data latih siswa bukan 28 baris"
[[ "$(grep -vc '^#' "$TMP/work/distilled_val.txt")" == "14" ]] || fail_msg "data validasi siswa bukan 14 baris"

# 2) Laporan memuat ringkasan, rincian, dan catatan kejujuran.
grep -q 'base 4/14 (28.6%) · siswa distilasi 14/14 (100.0%) · bank artefak T3 14/14 (100.0%)' "$TMP/t4.md" || fail_msg "baris ringkasan tertutup salah"
grep -q 'base 1/15 (6.7%) · siswa 1/15 (6.7%) · bank 0/15 (0.0%)' "$TMP/t4.md" || fail_msg "baris ringkasan hold-out salah"
grep -q 'Rasio pemulihan perilaku (siswa/bank pada tugas tertutup): 1.00' "$TMP/t4.md" || fail_msg "rasio pemulihan salah"
grep -q '| tambahin | SUM | UNKNOWN (SALAH) | SUM (BENAR) | jumlahkan → SUM (BENAR) |' "$TMP/t4.md" || fail_msg "baris tambahin salah"
grep -q '| tambahin ya | SUM | UNKNOWN (SALAH) | SUM (BENAR) | UNKNOWN (tidak ada di bank) (SALAH) |' "$TMP/t4.md" || fail_msg "baris hold-out tambahin ya salah"
grep -q 'SIMULASI guru' "$TMP/t4.md" || fail_msg "label SIMULASI guru hilang"
grep -q 'bukan API frontier' "$TMP/t4.md" || fail_msg "catatan guru frontier hilang"
grep -q 'Hold-out tidak dipakai saat latih/validasi' "$TMP/t4.md" || fail_msg "catatan hold-out hilang"
grep -q 'Catatan batas: siswa dilatih dari nol' "$TMP/t4.md" || fail_msg "catatan batas hilang"

# 3) Model tidak ada -> exit non-zero.
if RB1="$RB1" MODEL="$TMP/tidak-ada.rbn" OUT="$TMP/x.md" WORK="$TMP/w2" bash scripts/benchmark_reasoning_distillation.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat model tidak ada"
fi

# 4) Bank tidak ada -> exit non-zero.
if RB1="$RB1" BANK="$TMP/tidak-ada.txt" OUT="$TMP/y.md" WORK="$TMP/w3" bash scripts/benchmark_reasoning_distillation.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat bank tidak ada"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T137 OK"
