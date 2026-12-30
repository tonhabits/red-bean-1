#!/usr/bin/env bash
# Tes penerimaan T103: rb1 ask --from-file <path> (INSIGHTS P2: baca deretan angka dari berkas teks/CSV, kompatibel --expect).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T103: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

# 1) Berkas teks spasi: 7 8 -> SUM 15.
printf '7 8\n' > "$TMP/numbers.txt"
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/numbers.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file teks exit $rc: $out"
echo "$out" | grep -q '^EXPERT=SUM RESULT=15 ' || fail_msg "hasil from-file teks salah: $out"

# 2) CSV koma: 1,2,3,4,5 -> MEAN 3.
printf '1,2,3,4,5\n' > "$TMP/data.csv"
rc=0; out=$("$RB1" ask "$M" mean --from-file "$TMP/data.csv" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file csv exit $rc: $out"
echo "$out" | grep -q '^EXPERT=MEAN RESULT=3 ' || fail_msg "hasil csv salah: $out"

# 3) Multi-baris + komentar + titik koma + koma campur -> SUM 100.
printf '# data uji\n\n10; 20\n30, 40\n' > "$TMP/mixed.txt"
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/mixed.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file campuran exit $rc: $out"
echo "$out" | grep -q '^EXPERT=SUM RESULT=100 ' || fail_msg "hasil campuran salah: $out"

# 4) Pemisah berulang/kosong diabaikan: 7,,8 -> SUM 15.
printf '7,,8\n' > "$TMP/gaps.txt"
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/gaps.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file pemisah berulang exit $rc: $out"
echo "$out" | grep -q '^EXPERT=SUM RESULT=15 ' || fail_msg "hasil pemisah berulang salah: $out"

# 5) Desimal dengan --decimals 2: 1.5, 2.5 -> MEAN 2.00.
printf '1.5, 2.5\n' > "$TMP/dec.txt"
rc=0; out=$("$RB1" ask "$M" mean --from-file "$TMP/dec.txt" --decimals 2 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file desimal exit $rc: $out"
echo "$out" | grep -q '^EXPERT=MEAN RESULT=2.00 ' || fail_msg "hasil desimal salah: $out"

# 6) Kompatibel dengan --expect: COCOK exit 0, BEDA exit 1.
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/numbers.txt" --expect 15 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file+expect cocok exit $rc: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "from-file+expect bukan COCOK: $out"
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/numbers.txt" --expect 16 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "from-file+expect beda exit $rc (harus 1): $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "from-file+expect bukan BEDA: $out"

# 7) JSON + --from-file (+ --expect): field lama dan match benar.
rc=0; j=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/numbers.txt" --json --expect 15 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "json from-file exit $rc: $j"
python3 - "$j" <<'PY' || fail_msg "JSON from-file salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["expert"] == "SUM", obj
assert obj["result"] == "15", obj
assert obj["known"] is True, obj
assert obj["expect"] == "15" and obj["match"] is True, obj
PY

# 8) Posisi angka + --from-file sekaligus ditolak.
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --from-file "$TMP/numbers.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "gabungan angka+from-file tidak ditolak: $out"
echo "$out" | grep -q 'Cannot combine numbers argument with --from-file' || fail_msg "pesan gabungan salah: $out"

# 9) Berkas tidak ada ditolak.
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/tidak-ada.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "berkas hilang tidak ditolak: $out"
echo "$out" | grep -q 'Cannot open numbers file:' || fail_msg "pesan berkas hilang salah: $out"

# 10) Berkas kosong / hanya komentar ditolak.
printf '# hanya komentar\n\n' > "$TMP/empty.txt"
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/empty.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "berkas kosong tidak ditolak: $out"
echo "$out" | grep -q 'Empty numbers file:' || fail_msg "pesan berkas kosong salah: $out"

# 11) Token invalid di berkas ditolak dengan nama token.
printf '7 abc\n' > "$TMP/bad.txt"
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file "$TMP/bad.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "token invalid tidak ditolak: $out"
echo "$out" | grep -q 'Invalid integer: abc' || fail_msg "pesan token invalid salah: $out"

# 12) Desimal di berkas tanpa --decimals ditolak.
rc=0; out=$("$RB1" ask "$M" mean --from-file "$TMP/dec.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "desimal tanpa --decimals tidak ditolak: $out"
echo "$out" | grep -q 'Decimal input requires --decimals N' || fail_msg "pesan desimal tanpa flag salah: $out"

# 13) --from-file tanpa path ditolak.
rc=0; out=$("$RB1" ask "$M" jumlahkan --from-file 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "from-file tanpa path tidak ditolak: $out"
echo "$out" | grep -q 'Missing from-file path' || fail_msg "pesan from-file tanpa path salah: $out"

# 14) Tanpa angka dan tanpa --from-file ditolak jelas.
rc=0; out=$("$RB1" ask "$M" jumlahkan 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "ask tanpa angka tidak ditolak: $out"
echo "$out" | grep -q 'Missing numbers (or --from-file)' || fail_msg "pesan tanpa angka salah: $out"

# 15) Perilaku lama tetap: angka posisi + --expect.
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --expect 15 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "ask posisi lama berubah: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "ask posisi lama bukan COCOK: $out"

# 16) Bantuan menyebut --from-file.
"$RB1" --help 2>&1 | grep -q -- '--from-file <path>' || fail_msg "usage tidak menyebut --from-file"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T103 OK"
