#!/usr/bin/env bash
# Tes penerimaan T112: ringkasan audit JSON `BATCH_AUDIT_JSON` (INSIGHTS P8) + `rb1 batch --csv --out <path>` (INSIGHTS P11).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T112: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

check_json() {
    local errfile="$1" want="$2"
    python3 - "$errfile" "$want" <<'PY' || return 1
import json, re, sys
text = open(sys.argv[1]).read()
m = re.search(r"^BATCH_AUDIT_JSON (.+)$", text, re.M)
assert m, text
obj = json.loads(m.group(1))
assert set(obj.keys()) == {"total", "cocok", "beda"}, obj
assert f'{obj["total"]},{obj["cocok"]},{obj["beda"]}' == sys.argv[2], (obj, sys.argv[2])
PY
}

# 1) P8: batch --expect campuran -> baris teks + BATCH_AUDIT_JSON valid, exit 1.
printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\nselisih | 4 9 | -5\n' > "$TMP/mix.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/mix.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "audit campuran exit $rc: $out"
grep -q '^BATCH_AUDIT total=3 cocok=2 beda=1$' "$TMP/err.txt" || fail_msg "baris BATCH_AUDIT hilang: $(cat "$TMP/err.txt")"
grep -q '^BATCH_AUDIT_JSON {"total":3,"cocok":2,"beda":1}$' "$TMP/err.txt" || fail_msg "baris BATCH_AUDIT_JSON salah: $(cat "$TMP/err.txt")"
check_json "$TMP/err.txt" "3,2,1" || fail_msg "JSON audit campuran tidak valid: $(cat "$TMP/err.txt")"

# 2) P8: semua cocok -> JSON total=3 cocok=3 beda=0, exit 0.
printf 'jumlahkan | 7 8 | 15\nselisih | 4 9 | -5\nmean | 2 4 10 | 5\n' > "$TMP/ok.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/ok.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "audit cocok exit $rc: $out"
check_json "$TMP/err.txt" "3,3,0" || fail_msg "JSON audit cocok salah: $(cat "$TMP/err.txt")"

# 3) P8: baris error/UNKNOWN ikut dihitung di JSON.
printf 'halo | 1 2 | 1\njumlahkan | 7 8\n' > "$TMP/bad.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/bad.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "audit error exit $rc: $out"
check_json "$TMP/err.txt" "2,0,2" || fail_msg "JSON audit error salah: $(cat "$TMP/err.txt")"

# 4) P8: batch --csv --expect-file juga mengeluarkan BATCH_AUDIT_JSON; stdout CSV tetap benar.
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/mix.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "csv audit exit $rc: $out"
check_json "$TMP/err.txt" "3,2,1" || fail_msg "JSON audit csv salah: $(cat "$TMP/err.txt")"
[[ $(printf '%s\n' "$out" | wc -l) -eq 4 ]] || fail_msg "baris csv audit salah: $out"

# 5) P8: tanpa audit tidak ada BATCH_AUDIT_JSON.
printf 'jumlahkan | 7 8\n' | "$RB1" batch "$M" --csv >/dev/null 2>"$TMP/err.txt" || fail_msg "csv biasa gagal"
[[ ! -s "$TMP/err.txt" ]] || fail_msg "csv biasa menulis stderr: $(cat "$TMP/err.txt")"

# 6) P11: --csv --out menulis ke berkas; stdout kosong; isi sama dengan mode stdout.
printf 'jumlahkan | 7 8\nhalo | 1 2\n' > "$TMP/plain.txt"
rc=0; out=$("$RB1" batch "$M" --csv < "$TMP/plain.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv stdout exit $rc: $out"
rc=0; out2=$("$RB1" batch "$M" --csv --out "$TMP/out.csv" < "$TMP/plain.txt" 2>"$TMP/err2.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv --out exit $rc: $out2"
[[ -z "$out2" ]] || fail_msg "stdout tidak kosong saat --out: $out2"
[[ ! -s "$TMP/err2.txt" ]] || fail_msg "csv --out menulis stderr: $(cat "$TMP/err2.txt")"
cmp -s "$TMP/out.csv" <(printf '%s\n' "$out") || fail_msg "isi berkas --out beda dengan stdout: $(cat "$TMP/out.csv")"
[[ $(wc -l < "$TMP/out.csv") -eq 3 ]] || fail_msg "jumlah baris berkas salah: $(cat "$TMP/out.csv")"

# 7) P11: --csv --out + audit -> berkas berisi COCOK/BEDA, stderr ringkasan, exit 1.
rc=0; out2=$("$RB1" batch "$M" --csv --out "$TMP/audit.csv" --expect-file "$TMP/mix.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "csv --out audit exit $rc: $out2"
[[ -z "$out2" ]] || fail_msg "stdout tidak kosong saat --out audit: $out2"
grep -q '^instruksi,angka,harapan,hasil,status$' "$TMP/audit.csv" || fail_msg "header berkas audit salah: $(cat "$TMP/audit.csv")"
grep -q '^jumlahkan,7 8,15,15,COCOK$' "$TMP/audit.csv" || fail_msg "baris COCOK berkas salah: $(cat "$TMP/audit.csv")"
grep -q '^jumlahkan,7 8,16,15,BEDA$' "$TMP/audit.csv" || fail_msg "baris BEDA berkas salah: $(cat "$TMP/audit.csv")"
grep -q '^BATCH_AUDIT total=3 cocok=2 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan audit --out hilang"
check_json "$TMP/err.txt" "3,2,1" || fail_msg "JSON audit --out salah"

# 8) P11: --out menimpa berkas lama (truncate).
printf 'sampah lama\n' > "$TMP/over.csv"
rc=0; "$RB1" batch "$M" --csv --out "$TMP/over.csv" < "$TMP/plain.txt" 2>"$TMP/err.txt" || rc=$?
[[ "$rc" == "0" ]] || fail_msg "overwrite --out exit $rc"
grep -q 'sampah lama' "$TMP/over.csv" && fail_msg "berkas lama tidak ter-truncate"
grep -q '^instruksi,angka,harapan,hasil,status$' "$TMP/over.csv" || fail_msg "header overwrite salah"

# 9) P11: --out tanpa --csv ditolak; path hilang ditolak; path tidak bisa dibuka ditolak.
rc=0; out=$("$RB1" batch "$M" --out "$TMP/x.csv" < "$TMP/plain.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "--out tanpa --csv tidak ditolak: $out"
echo "$out" | grep -q -- '--out requires --csv' || fail_msg "pesan --out tanpa --csv salah: $out"
rc=0; out=$("$RB1" batch "$M" --csv --out 2>&1 < "$TMP/plain.txt") || rc=$?
[[ "$rc" != "0" ]] || fail_msg "--out tanpa path tidak ditolak: $out"
echo "$out" | grep -q 'Missing out path' || fail_msg "pesan missing out path salah: $out"
rc=0; out=$("$RB1" batch "$M" --csv --out "$TMP/tidak-ada-dir/x.csv" < "$TMP/plain.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "--out ke dir tidak ada tidak ditolak: $out"
echo "$out" | grep -q 'Cannot open out file: ' || fail_msg "pesan cannot open out salah: $out"

if [[ "$fail" -eq 0 ]]; then echo "T112 OK"; else exit 1; fi
