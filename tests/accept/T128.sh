#!/usr/bin/env bash
# Tes penerimaan T128: rb1 repl — mode interaktif deterministik (instruksi | angka per baris).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
MODEL="${2:-releases/v0.83.0/rb1-v0.83.0-experts15.rbn}"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T128: $*"; fail=1; }

# 1) Dasar: dua jawaban + UNKNOWN + komentar/kosong diabaikan + keluar menghentikan sisa baris.
out=$(printf 'jumlahkan | 2 3 4\n# komentar\n\nterbesar | 8 9 4\nrata-rata | 4 6 8\nkeluar\njumlahkan | 1 1\n' | "$RB1" repl "$MODEL" 2>"$TMP/err1")
grep -q '^EXPERT=SUM RESULT=9 ROUTER_MARGIN=1$' <<<"$out" || fail_msg "baris SUM salah: $out"
grep -q '^EXPERT=MAX RESULT=9 ROUTER_MARGIN=1$' <<<"$out" || fail_msg "baris MAX salah: $out"
grep -q '^UNKNOWN$' <<<"$out" || fail_msg "baris UNKNOWN tidak ada: $out"
[[ "$(wc -l <<<"$out")" == "3" ]] || fail_msg "jumlah baris keluaran bukan 3: $out"
grep -q '^REPL_DONE lines=3 answered=2 unknown=1 errors=0$' "$TMP/err1" || fail_msg "ringkasan stderr salah: $(cat "$TMP/err1")"

# 2) EOF tanpa keluar tetap selesai normal (exit 0).
out=$(printf 'terkecil | 5 2 9\n' | "$RB1" repl "$MODEL" 2>/dev/null) || fail_msg "EOF tanpa keluar gagal"
grep -q '^EXPERT=MIN RESULT=2 ' <<<"$out" || fail_msg "jawaban MIN salah: $out"

# 3) --decimals 2 dan --sentence.
out=$(printf 'mean | 1 2\n' | "$RB1" repl "$MODEL" --decimals 2 --sentence 2>/dev/null)
grep -q '^EXPERT=MEAN RESULT=1.50 ' <<<"$out" || fail_msg "mean --decimals 2 salah: $out"
grep -q '^SENTENCE=' <<<"$out" || fail_msg "SENTENCE tidak ada: $out"

# 4) --fuzzy dan --synonyms.
out=$(printf 'jumlahan | 2 3 4\n' | "$RB1" repl "$MODEL" --fuzzy 2>/dev/null)
grep -q '^EXPERT=SUM RESULT=9 ' <<<"$out" || fail_msg "fuzzy repl salah: $out"
out=$(printf 'tambah | 2 3 4\n' | "$RB1" repl "$MODEL" --synonyms 2>/dev/null)
grep -q '^EXPERT=SUM RESULT=9 ' <<<"$out" || fail_msg "synonyms repl salah: $out"
out=$(printf 'tambah | 2 3 4\n' | "$RB1" repl "$MODEL" 2>/dev/null)
grep -q '^UNKNOWN$' <<<"$out" || fail_msg "tanpa --synonyms seharusnya UNKNOWN: $out"

# 5) --json: JSON per baris (known true/false).
out=$(printf 'jumlahkan | 2 3 4\nrata-rata | 4 6 8\n' | "$RB1" repl "$MODEL" --json 2>/dev/null)
grep -q '"expert":"SUM"' <<<"$out" || fail_msg "json expert SUM tidak ada: $out"
grep -q '"known":true' <<<"$out" || fail_msg "json known true tidak ada: $out"
grep -q '"known":false' <<<"$out" || fail_msg "json known false tidak ada: $out"

# 6) Galat per baris tidak menghentikan sesi; ringkasan menghitung errors.
out=$(printf 'tanpa pipa\njumlahkan | \njumlahkan | 2 3 4\nexit\nterbesar | 9\n' | "$RB1" repl "$MODEL" 2>"$TMP/err2")
grep -q '^ERROR: format: instruksi | angka$' <<<"$out" || fail_msg "galat format tidak ada: $out"
grep -q '^ERROR: instruksi dan angka wajib diisi$' <<<"$out" || fail_msg "galat kosong tidak ada: $out"
grep -q '^EXPERT=SUM RESULT=9 ' <<<"$out" || fail_msg "baris valid setelah galat gagal: $out"
grep -q '^REPL_DONE lines=3 answered=1 unknown=0 errors=2$' "$TMP/err2" || fail_msg "ringkasan galat salah: $(cat "$TMP/err2")"
[[ "$(grep -c 'EXPERT=MAX' <<<"$out")" == "0" ]] || fail_msg "baris setelah exit masih diproses"

# 7) --json galat berbentuk {"error":...}.
out=$(printf 'tanpa pipa\n' | "$RB1" repl "$MODEL" --json 2>/dev/null)
grep -q '^{"error":"format: instruksi | angka"}$' <<<"$out" || fail_msg "json error salah: $out"

# 8) Opsi tidak dikenal ditolak (exit non-zero).
rc=0; printf 'jumlahkan | 2 3 4\n' | "$RB1" repl "$MODEL" --bogus >/dev/null 2>&1 || rc=$?
[[ $rc -ne 0 ]] || fail_msg "opsi --bogus seharusnya ditolak"

# 9) help memuat repl.
"$RB1" --help 2>&1 | grep -q 'rb1 repl <model.rbn>' || fail_msg "--help tidak memuat rb1 repl"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T128 OK"
