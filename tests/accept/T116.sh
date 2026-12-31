#!/usr/bin/env bash
# Tes penerimaan T116: rb1 batch --from-file <path> (INSIGHTS P15: baris input batch dari berkas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T116: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

printf 'jumlahkan | 7 8\nhalo | 1 2\n' > "$TMP/plain.txt"
printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\n' > "$TMP/expect.txt"
printf 'mean | 1 1 1 2\n' > "$TMP/dec.txt"
printf 'selisih | 4 9\n' > "$TMP/other.txt"
: > "$TMP/empty.txt"

# 1) --from-file tanpa audit: keluaran JSONL sama dengan stdin, stderr kosong, exit 0.
rc=0; from_out=$("$RB1" batch "$M" --from-file "$TMP/plain.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file polos exit $rc: $from_out"
[[ ! -s "$TMP/err.txt" ]] || fail_msg "from-file polos menulis stderr: $(cat "$TMP/err.txt")"
rc=0; in_out=$("$RB1" batch "$M" < "$TMP/plain.txt" 2>/dev/null) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "stdin polos exit $rc: $in_out"
[[ "$from_out" == "$in_out" ]] || fail_msg "keluaran from-file beda dengan stdin"
[[ $(printf '%s\n' "$from_out" | wc -l) -eq 2 ]] || fail_msg "jumlah baris JSONL salah: $from_out"

# 2) --from-file + --csv: header + baris OK/UNKNOWN.
rc=0; out=$("$RB1" batch "$M" --csv --from-file "$TMP/plain.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv from-file exit $rc: $out"
grep -q '^instruksi,angka,harapan,hasil,status$' <<<"$out" || fail_msg "header csv salah: $out"
grep -q '^jumlahkan,7 8,,15,OK$' <<<"$out" || fail_msg "baris OK csv salah: $out"
grep -q '^halo,1 2,,,UNKNOWN$' <<<"$out" || fail_msg "baris UNKNOWN csv salah: $out"

# 3) --from-file + --expect: audit dari berkas, exit 1; --allow-beda 1 -> exit 0.
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/expect.txt" --expect 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "from-file expect exit $rc (harus 1): $out"
grep -q '^BATCH_AUDIT total=2 cocok=1 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan audit from-file salah: $(cat "$TMP/err.txt")"
grep -q '^BATCH_AUDIT_JSON {"total":2,"cocok":1,"beda":1}$' "$TMP/err.txt" || fail_msg "JSON audit from-file salah: $(cat "$TMP/err.txt")"
grep -q '"expect":"15","match":true' <<<"$out" || fail_msg "baris match true salah: $out"
grep -q '"expect":"16","match":false' <<<"$out" || fail_msg "baris match false salah: $out"
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/expect.txt" --expect --allow-beda 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file expect allow-beda 1 exit $rc: $out"
grep -q '^BATCH_AUDIT total=2 cocok=1 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan allow-beda from-file salah"

# 4) --from-file + --csv --out: berkas tertulis, stdout kosong, isi sama dengan mode stdout.
rc=0; out=$("$RB1" batch "$M" --csv --from-file "$TMP/plain.txt" 2>/dev/null) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv stdout exit $rc"
rc=0; out2=$("$RB1" batch "$M" --csv --from-file "$TMP/plain.txt" --out "$TMP/out.csv" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv --out from-file exit $rc: $out2"
[[ -z "$out2" ]] || fail_msg "stdout tidak kosong saat --out: $out2"
cmp -s "$TMP/out.csv" <(printf '%s\n' "$out") || fail_msg "isi --out beda dengan stdout: $(cat "$TMP/out.csv")"

# 5) --from-file tidak membaca stdin (stdin berisi sampah diabaikan).
rc=0; out=$(printf 'sampah | bukan angka\n' | "$RB1" batch "$M" --from-file "$TMP/plain.txt" 2>/dev/null) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file dengan stdin sampah exit $rc: $out"
[[ "$out" == "$from_out" ]] || fail_msg "stdin ikut terbaca saat --from-file: $out"

# 6) --from-file + --expect-file ditolak.
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/plain.txt" --expect-file "$TMP/expect.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "gabungan from-file + expect-file tidak ditolak: $out"
echo "$out" | grep -q 'Cannot combine --from-file with --expect-file' || fail_msg "pesan gabungan salah: $out"

# 7) --from-file tanpa path / path kosong / berkas tidak ada ditolak jelas.
rc=0; out=$("$RB1" batch "$M" --from-file 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "from-file tanpa path tidak ditolak: $out"
echo "$out" | grep -q 'Missing from-file path' || fail_msg "pesan tanpa path salah: $out"
rc=0; out=$("$RB1" batch "$M" --from-file "" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "from-file path kosong tidak ditolak: $out"
echo "$out" | grep -q 'Missing from-file path' || fail_msg "pesan path kosong salah: $out"
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/tidak-ada.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "berkas hilang tidak ditolak: $out"
echo "$out" | grep -q 'Cannot open from-file:' || fail_msg "pesan berkas hilang salah: $out"

# 8) Berkas kosong: tanpa output exit 0; --csv hanya header; audit total=0 exit 0.
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/empty.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "berkas kosong exit $rc: $out"
[[ -z "$out" ]] || fail_msg "berkas kosong menghasilkan output: $out"
[[ ! -s "$TMP/err.txt" ]] || fail_msg "berkas kosong menulis stderr: $(cat "$TMP/err.txt")"
rc=0; out=$("$RB1" batch "$M" --csv --from-file "$TMP/empty.txt" 2>/dev/null) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "berkas kosong csv exit $rc: $out"
[[ "$out" == "instruksi,angka,harapan,hasil,status" ]] || fail_msg "berkas kosong csv bukan hanya header: $out"
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/empty.txt" --expect 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "berkas kosong expect exit $rc: $out"
grep -q '^BATCH_AUDIT total=0 cocok=0 beda=0$' "$TMP/err.txt" || fail_msg "ringkasan berkas kosong salah: $(cat "$TMP/err.txt")"

# 9) --from-file + --allow-beda tanpa audit tetap ditolak.
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/plain.txt" --allow-beda 1 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "allow-beda tanpa audit (from-file) tidak ditolak: $out"
echo "$out" | grep -q -- '--allow-beda requires --expect or --expect-file' || fail_msg "pesan allow-beda tanpa audit salah: $out"

# 10) --from-file + --decimals + --round: mean 1 1 1 2 -> 1.2 half-even.
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/dec.txt" --decimals 1 --round half-even 2>/dev/null) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file desimal exit $rc: $out"
grep -q '"expert":"MEAN","result":"1.2"' <<<"$out" || fail_msg "hasil desimal from-file salah: $out"

# 11) Flag terakhir menang: dua --from-file -> berkas terakhir dipakai.
rc=0; out=$("$RB1" batch "$M" --from-file "$TMP/plain.txt" --from-file "$TMP/other.txt" 2>/dev/null) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "dua from-file exit $rc: $out"
[[ $(printf '%s\n' "$out" | wc -l) -eq 1 ]] || fail_msg "dua from-file jumlah baris salah: $out"
grep -q '"expert":"DIFF","result":"-5"' <<<"$out" || fail_msg "from-file terakhir tidak dipakai: $out"

# 12) Perilaku lama tetap: stdin polos, --expect-file, dan bantuan menyebut --from-file <path>.
rc=0; out=$(printf 'jumlahkan | 7 8 | 15\n' | "$RB1" batch "$M" --expect 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "stdin lama exit $rc: $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/expect.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "expect-file lama exit $rc: $out"
"$RB1" --help 2>&1 | grep -q 'rb1 batch <model.rbn> \[--from-file <path>\]' || fail_msg "usage batch tidak menyebut --from-file <path>"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T116 OK"
