#!/usr/bin/env bash
# Tes penerimaan T134: prototipe kurasi data textbook (T2 red-bean tiny model) — base vs siswa terkurasi.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T134: $*"; fail=1; }

# 1) Benchmark: 90 baris latih, 19 validasi, hold-out 15; base 1/15, siswa 15/15, gain +93.3.
out=$(RB1="$RB1" OUT="$TMP/textbook.md" WORK="$TMP/work" bash scripts/benchmark_textbook_curation.sh 2>&1) || { fail_msg "benchmark gagal -> $out"; exit 1; }
grep -qE '^TEXTBOOK_CURATION_OK train_rows=90 val_rows=19 holdout=15 base=1 student=15 gain=\+93\.3 student_epochs=2$' <<<"$out" || fail_msg "ringkasan salah: $out"
grep -q 'CURATED train_rows=90 val_rows=19 holdout=15' <<<"$out" || fail_msg "baris CURATED salah: $out"
[[ -s "$TMP/work/student.rbn" ]] || fail_msg "model siswa tidak terbentuk"
[[ "$(grep -vc '^#' "$TMP/work/curated_train.txt")" == "90" ]] || fail_msg "jumlah baris latih bukan 90"
[[ "$(grep -vc '^#' "$TMP/work/curated_val.txt")" == "19" ]] || fail_msg "jumlah baris validasi bukan 19"

# 2) Laporan memuat angka base vs siswa, rincian hold-out, dan catatan kejujuran.
grep -q 'Base (guru, latih standar): 1/15 benar (6.7%)' "$TMP/textbook.md" || fail_msg "baris base salah"
grep -q 'Siswa (latih data textbook, 2 epoch): 15/15 benar (100.0%)' "$TMP/textbook.md" || fail_msg "baris siswa salah"
grep -q 'Selisih siswa − base: +93.3 poin persen' "$TMP/textbook.md" || fail_msg "baris selisih salah"
grep -q '| tambahin ya | SUM | UNKNOWN (SALAH) | SUM (BENAR) |' "$TMP/textbook.md" || fail_msg "baris tambahin ya salah"
grep -q '| range ya | RANGE | RANGE (BENAR) | RANGE (BENAR) |' "$TMP/textbook.md" || fail_msg "baris range ya salah"
grep -q 'Catatan iterasi' "$TMP/textbook.md" || fail_msg "catatan iterasi hilang"
grep -q 'hold-out tidak dipakai saat latih maupun validasi' "$TMP/textbook.md" || fail_msg "catatan hold-out hilang"
grep -q 'bukan LLM frontier' "$TMP/textbook.md" || fail_msg "catatan guru hilang"

# 3) Biner tidak ada -> exit non-zero.
if RB1="$TMP/tidak-ada" OUT="$TMP/x.md" WORK="$TMP/w2" bash scripts/benchmark_textbook_curation.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat biner tidak ada"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T134 OK"
