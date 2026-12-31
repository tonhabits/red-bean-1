#!/usr/bin/env bash
# Tes penerimaan T115: rb1 batch --allow-beda N (INSIGHTS P14: toleransi jumlah baris beda untuk CI).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T115: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\nselisih | 4 9 | -5\n' > "$TMP/mix.txt"
printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\nselisih | 4 9 | -4\n' > "$TMP/two_beda.txt"
printf 'jumlahkan | 7 8 | 15\nselisih | 4 9 | -5\nmean | 2 4 10 | 5\n' > "$TMP/ok.txt"
printf 'halo | 1 2 | 1\n' > "$TMP/unknown.txt"

# 1) Default tanpa flag tetap exit 1 saat ada beda; output + ringkasan audit sama.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "default beda exit $rc (harus 1): $out"
grep -q '^BATCH_AUDIT total=3 cocok=2 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan default salah: $(cat "$TMP/err.txt")"
grep -q '^BATCH_AUDIT_JSON {"total":3,"cocok":2,"beda":1}$' "$TMP/err.txt" || fail_msg "JSON default salah: $(cat "$TMP/err.txt")"
base_out="$out"

# 2) --allow-beda 0 tetap exit 1; --allow-beda 1 exit 0 dengan output dan ringkasan identik.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda 0 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "allow-beda 0 exit $rc (harus 1): $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "allow-beda 1 exit $rc (harus 0): $out"
[[ "$out" == "$base_out" ]] || fail_msg "output JSONL berubah karena --allow-beda: $out"
grep -q '^BATCH_AUDIT total=3 cocok=2 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan allow-beda 1 salah: $(cat "$TMP/err.txt")"
grep -q '^BATCH_AUDIT_JSON {"total":3,"cocok":2,"beda":1}$' "$TMP/err.txt" || fail_msg "JSON allow-beda 1 salah: $(cat "$TMP/err.txt")"

# 3) Ambang di bawah jumlah beda tetap exit 1; sama dengan jumlah beda exit 0.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/two_beda.txt" --allow-beda 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "dua beda allow 1 exit $rc (harus 1): $out"
grep -q '^BATCH_AUDIT total=3 cocok=1 beda=2$' "$TMP/err.txt" || fail_msg "ringkasan dua beda salah: $(cat "$TMP/err.txt")"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/two_beda.txt" --allow-beda 2 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "dua beda allow 2 exit $rc (harus 0): $out"

# 4) Semua cocok + --allow-beda 0 tetap exit 0.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/ok.txt" --allow-beda 0 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "semua cocok allow 0 exit $rc: $out"
grep -q '^BATCH_AUDIT total=3 cocok=3 beda=0$' "$TMP/err.txt" || fail_msg "ringkasan semua cocok salah: $(cat "$TMP/err.txt")"

# 5) Baris UNKNOWN dihitung beda dan ditoleransi --allow-beda 1.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/unknown.txt" --allow-beda 0 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "unknown allow 0 exit $rc: $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/unknown.txt" --allow-beda 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "unknown allow 1 exit $rc: $out"
grep -q '^BATCH_AUDIT total=1 cocok=0 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan unknown salah: $(cat "$TMP/err.txt")"

# 6) --csv --expect-file --allow-beda 1: exit 0, status COCOK/BEDA tidak berubah.
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/mix.txt" --allow-beda 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv allow 1 exit $rc: $out"
grep -q '^jumlahkan,7 8,15,15,COCOK$' <<<"$out" || fail_msg "baris COCOK csv salah: $out"
grep -q '^jumlahkan,7 8,16,15,BEDA$' <<<"$out" || fail_msg "baris BEDA csv salah: $out"
grep -q '^BATCH_AUDIT_JSON {"total":3,"cocok":2,"beda":1}$' "$TMP/err.txt" || fail_msg "JSON csv allow 1 salah: $(cat "$TMP/err.txt")"

# 7) --csv --out --expect-file --allow-beda 1: exit 0, berkas tertulis, stdout kosong.
rc=0; out=$("$RB1" batch "$M" --csv --out "$TMP/out.csv" --expect-file "$TMP/mix.txt" --allow-beda 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv --out allow 1 exit $rc: $out"
[[ -z "$out" ]] || fail_msg "stdout tidak kosong saat --out: $out"
grep -q '^jumlahkan,7 8,16,15,BEDA$' "$TMP/out.csv" || fail_msg "berkas --out allow 1 salah: $(cat "$TMP/out.csv")"
grep -q '^BATCH_AUDIT total=3 cocok=2 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan --out allow 1 salah"

# 8) Mode stdin --expect + --allow-beda 1.
rc=0; out=$(printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\n' | "$RB1" batch "$M" --expect --allow-beda 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "stdin allow 1 exit $rc: $out"
grep -q '^BATCH_AUDIT total=2 cocok=1 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan stdin allow 1 salah: $(cat "$TMP/err.txt")"

# 9) --allow-beda tanpa audit ditolak (termasuk nilai 0).
rc=0; out=$("$RB1" batch "$M" --allow-beda 1 < /dev/null 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "allow-beda tanpa audit tidak ditolak: $out"
echo "$out" | grep -q -- '--allow-beda requires --expect or --expect-file' || fail_msg "pesan allow-beda tanpa audit salah: $out"
rc=0; out=$("$RB1" batch "$M" --csv --allow-beda 0 < /dev/null 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "allow-beda 0 tanpa audit tidak ditolak: $out"
echo "$out" | grep -q -- '--allow-beda requires --expect or --expect-file' || fail_msg "pesan allow-beda 0 tanpa audit salah: $out"

# 10) Nilai --allow-beda invalid ditolak jelas.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "allow-beda tanpa nilai tidak ditolak: $out"
echo "$out" | grep -q 'Missing allow-beda value' || fail_msg "pesan tanpa nilai salah: $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda abc 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "allow-beda abc tidak ditolak: $out"
echo "$out" | grep -q 'Invalid integer: abc' || fail_msg "pesan abc salah: $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda -1 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "allow-beda -1 tidak ditolak: $out"
echo "$out" | grep -q 'Invalid allow-beda (0..1000000)' || fail_msg "pesan -1 salah: $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda 1000001 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "allow-beda 1000001 tidak ditolak: $out"
echo "$out" | grep -q 'Invalid allow-beda (0..1000000)' || fail_msg "pesan 1000001 salah: $out"

# 11) Flag terakhir menang.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda 0 --allow-beda 1 2>/dev/null) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "0 lalu 1 exit $rc (harus 0): $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" --allow-beda 1 --allow-beda 0 2>/dev/null) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "1 lalu 0 exit $rc (harus 1): $out"

# 12) Perilaku lama tanpa --allow-beda: opsi asing tetap ditolak; bantuan menyebut --allow-beda N.
rc=0; out=$("$RB1" batch "$M" --bogus < /dev/null 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "opsi bogus tidak ditolak: $out"
echo "$out" | grep -q 'Unknown batch option: --bogus' || fail_msg "pesan opsi bogus salah: $out"
"$RB1" --help 2>&1 | grep -q 'rb1 batch <model.rbn> .*\[--allow-beda N\]' || fail_msg "usage batch tidak menyebut --allow-beda N"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T115 OK"
