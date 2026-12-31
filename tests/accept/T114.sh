#!/usr/bin/env bash
# Tes penerimaan T114: rb1 vault ask --from-file <path> (INSIGHTS P13: angka dari berkas untuk jawaban vault).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T114: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
printf '7 8 9\n' > "$TMP/numbers.txt"
printf '1,1\n1,2\n' > "$TMP/csv.txt"
printf '# komentar\n\n7, 8;9\n' > "$TMP/mixed.txt"
printf '1.25 2.75\n' > "$TMP/dec.txt"
printf '1 1 1 4\n' > "$TMP/trunc.txt"
printf '# hanya komentar\n\n' > "$TMP/empty.txt"
printf '7 abc\n' > "$TMP/bad.txt"

# 1) --from-file teks: jumlahkan 7 8 9 -> 24 dengan SOURCE.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/numbers.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file teks exit $rc: $out"
echo "$out" | grep -q '^EXPERT=SUM RESULT=24 ROUTER_MARGIN=1 SOURCE=base.rbn$' || fail_msg "from-file teks salah: $out"

# 2) --from-file CSV + --decimals 1: mean 1,1,1,2 -> 1.3 (half-up).
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean --from-file "$TMP/csv.txt" --decimals 1 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file csv exit $rc: $out"
echo "$out" | grep -q '^EXPERT=MEAN RESULT=1.3 ROUTER_MARGIN=1 SOURCE=base.rbn$' || fail_msg "from-file csv salah: $out"

# 3) Komentar + pemisah campuran (koma, titik koma, spasi) -> 24.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/mixed.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file campuran exit $rc: $out"
echo "$out" | grep -q 'RESULT=24 ' || fail_msg "from-file campuran salah: $out"

# 4) --from-file desimal + --decimals 2: mean 1.25 2.75 -> 2.00.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean --from-file "$TMP/dec.txt" --decimals 2 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file desimal exit $rc: $out"
echo "$out" | grep -q 'RESULT=2.00 ' || fail_msg "from-file desimal salah: $out"

# 5) --from-file + --round + --expect cocok: half-even 1.25 -> 1.2 COCOK exit 0; trunc 1.75 -> 1.7.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean --from-file "$TMP/csv.txt" --decimals 1 --round half-even --expect 1.2 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file round expect cocok exit $rc: $out"
echo "$out" | grep -q 'RESULT=1.2 ' || fail_msg "from-file round hasil salah: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "from-file round tanpa AUDIT=COCOK: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean --from-file "$TMP/trunc.txt" --decimals 1 --round trunc 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file trunc exit $rc: $out"
echo "$out" | grep -q 'RESULT=1.7 ' || fail_msg "from-file trunc salah: $out"

# 6) --from-file + --expect beda -> AUDIT=BEDA exit 1.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/numbers.txt" --expect 25 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "from-file expect beda exit $rc (harus 1): $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "from-file expect beda tanpa AUDIT=BEDA: $out"

# 7) --from-file + --json + --expect: match true/false, source tetap.
rc=0; j=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/numbers.txt" --json --expect 24 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "json from-file cocok exit $rc: $j"
python3 - "$j" <<'PY' || fail_msg "json from-file cocok salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["expert"] == "SUM", obj
assert obj["result"] == "24", obj
assert obj["known"] is True, obj
assert obj["expect"] == "24" and obj["match"] is True, obj
assert obj["source"] == "base.rbn", obj
PY
rc=0; j=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/numbers.txt" --json --expect 25 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "json from-file beda exit $rc (harus 1): $j"
python3 - "$j" <<'PY' || fail_msg "json from-file beda salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "24", obj
assert obj["expect"] == "25" and obj["match"] is False, obj
PY

# 8) --from-file + --record merekam fakta dari angka berkas.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/numbers.txt" --record rekam.txt 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file record exit $rc: $out"
grep -q '^jumlahkan | 7 8 9 | 24$' "$V/rekam.txt" || fail_msg "berkas fakta from-file salah: $(cat "$V/rekam.txt" 2>/dev/null)"
rc=0; out=$("$RB1" vault facts "$V/vault.idx" rekam.txt 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "vault facts from-file exit $rc: $out"
echo "$out" | grep -q 'STATUS=OK' || fail_msg "vault facts from-file bukan OK: $out"

# 9) --from-file + --record + --decimals ditolak.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean --from-file "$TMP/dec.txt" --decimals 2 --record rekam2.txt 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "record+decimals tidak ditolak: $out"
echo "$out" | grep -q 'Cannot combine --record with --decimals' || fail_msg "pesan record+decimals salah: $out"

# 10) Posisi angka + --from-file sekaligus ditolak.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --from-file "$TMP/numbers.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "gabungan angka+from-file tidak ditolak: $out"
echo "$out" | grep -q 'Cannot combine numbers argument with --from-file' || fail_msg "pesan gabungan salah: $out"

# 11) Berkas hilang / kosong / token invalid / desimal tanpa --decimals ditolak jelas.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/tidak-ada.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "berkas hilang tidak ditolak: $out"
echo "$out" | grep -q 'Cannot open numbers file:' || fail_msg "pesan berkas hilang salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/empty.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "berkas kosong tidak ditolak: $out"
echo "$out" | grep -q 'Empty numbers file:' || fail_msg "pesan berkas kosong salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file "$TMP/bad.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "token invalid tidak ditolak: $out"
echo "$out" | grep -q 'Invalid integer: abc' || fail_msg "pesan token invalid salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean --from-file "$TMP/dec.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "desimal tanpa --decimals tidak ditolak: $out"
echo "$out" | grep -q 'Decimal input requires --decimals N' || fail_msg "pesan desimal tanpa flag salah: $out"

# 12) --from-file tanpa path / tanpa angka / argumen kurang ditolak jelas.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --from-file 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "from-file tanpa path tidak ditolak: $out"
echo "$out" | grep -q 'Missing from-file path' || fail_msg "pesan from-file tanpa path salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "tanpa angka tidak ditolak: $out"
echo "$out" | grep -q 'Missing numbers (or --from-file)' || fail_msg "pesan tanpa angka salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "argumen kurang tidak ditolak: $out"
echo "$out" | grep -q 'Usage: rb1 vault ask' || fail_msg "pesan usage salah: $out"

# 13) Perilaku lama tetap: angka posisi + --expect / --round / --json.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 --expect 1.3 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "posisi lama exit $rc: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "posisi lama bukan COCOK: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 --round half-even --expect 1.2 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "round lama exit $rc: $out"
echo "$out" | grep -q 'RESULT=1.2 ' || fail_msg "round lama salah: $out"

# 14) Opsi tak dikenal ditolak dengan nama opsi.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --bogus 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "opsi bogus (posisi) tidak ditolak: $out"
echo "$out" | grep -q 'Unknown vault option: --bogus' || fail_msg "pesan bogus posisi salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan --bogus 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "opsi bogus (flag) tidak ditolak: $out"
echo "$out" | grep -q 'Unknown vault option: --bogus' || fail_msg "pesan bogus flag salah: $out"

# 15) Bantuan menyebut [<numbers> | --from-file <path>] untuk vault ask.
"$RB1" --help 2>&1 | grep -q 'rb1 vault ask <vault.idx> <instruction> \[<numbers> | --from-file <path>\]' || fail_msg "usage vault ask tidak menyebut --from-file"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T114 OK"
