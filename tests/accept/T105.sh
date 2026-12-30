#!/usr/bin/env bash
# Tes penerimaan T105: rb1 batch --expect / --expect-file (INSIGHTS P4: audit batch baris `instruksi | angka | harapan`).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T105: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

# 1) Audit via stdin: 2 cocok, 1 beda -> JSONL per baris + ringkasan stderr + exit 1.
printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\nselisih | 4 9 | -5\n' > "$TMP/audit.txt"
rc=0; out=$("$RB1" batch "$M" --expect < "$TMP/audit.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "audit campuran exit $rc (harus 1): $out"
grep -q '^BATCH_AUDIT total=3 cocok=2 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan audit salah: $(cat "$TMP/err.txt")"
python3 - "$out" <<'PY' || fail_msg "JSONL audit campuran salah: $out"
import json, sys
lines = [json.loads(x) for x in sys.argv[1].splitlines()]
assert len(lines) == 3, lines
assert lines[0]["result"] == "15" and lines[0]["expect"] == "15" and lines[0]["match"] is True, lines[0]
assert lines[1]["result"] == "15" and lines[1]["expect"] == "16" and lines[1]["match"] is False, lines[1]
assert lines[2]["result"] == "-5" and lines[2]["expect"] == "-5" and lines[2]["match"] is True, lines[2]
for obj in lines:
    assert obj["known"] is True and obj["expert"] in ("SUM", "DIFF"), obj
PY

# 2) Semua cocok -> exit 0, beda=0.
printf 'jumlahkan | 7 8 | 15\nselisih | 4 9 | -5\nmean | 2 4 10 | 5\n' > "$TMP/ok.txt"
rc=0; out=$("$RB1" batch "$M" --expect < "$TMP/ok.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "audit semua cocok exit $rc: $out"
grep -q '^BATCH_AUDIT total=3 cocok=3 beda=0$' "$TMP/err.txt" || fail_msg "ringkasan semua cocok salah: $(cat "$TMP/err.txt")"

# 3) --expect-file membaca berkas (tanpa stdin).
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/ok.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect-file cocok exit $rc: $out"
[[ $(printf '%s\n' "$out" | wc -l) -eq 3 ]] || fail_msg "jumlah baris JSONL expect-file salah: $out"
grep -q '^BATCH_AUDIT total=3 cocok=3 beda=0$' "$TMP/err.txt" || fail_msg "ringkasan expect-file salah"

# 4) Normalisasi angka harapan: 15.0, +015, ' 15 ' cocok.
printf 'jumlahkan | 7 8 | 15.0\njumlahkan | 7 8 | +015\njumlahkan | 7 8 |  15 \n' > "$TMP/norm.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/norm.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "normalisasi harapan exit $rc: $out"
grep -q '^BATCH_AUDIT total=3 cocok=3 beda=0$' "$TMP/err.txt" || fail_msg "ringkasan normalisasi salah"

# 5) --decimals + --round: mean 1 1 1 2 desimal 1 -> half-even 1.2 (cocok), default half-up 1.3 (beda).
printf 'mean | 1 1 1 2 | 1.2\n' > "$TMP/round.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/round.txt" --decimals 1 --round half-even 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "round half-even exit $rc: $out"
echo "$out" | grep -q '"result":"1.2"' || fail_msg "hasil round half-even salah: $out"
echo "$out" | grep -q '"match":true' || fail_msg "match half-even bukan true: $out"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/round.txt" --decimals 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "default half-up harus beda (exit 1), dapat $rc: $out"
echo "$out" | grep -q '"result":"1.3"' || fail_msg "hasil default salah: $out"
echo "$out" | grep -q '"match":false' || fail_msg "match default bukan false: $out"

# 6) UNKNOWN: known=false, match=false, dihitung beda, exit 1.
printf 'halo | 1 2 | 1\n' > "$TMP/unknown.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/unknown.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "unknown audit exit $rc (harus 1): $out"
echo "$out" | grep -q '"known":false' || fail_msg "unknown bukan known=false: $out"
echo "$out" | grep -q '"match":false' || fail_msg "unknown bukan match=false: $out"
grep -q '^BATCH_AUDIT total=1 cocok=0 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan unknown salah: $(cat "$TMP/err.txt")"

# 7) Baris tanpa harapan / harapan invalid -> baris error JSON, dihitung beda, exit 1.
printf 'jumlahkan | 7 8\n' > "$TMP/missing.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/missing.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "baris tanpa harapan exit $rc (harus 1): $out"
echo "$out" | grep -q '"error":"Missing expect value"' || fail_msg "error missing expect salah: $out"
grep -q '^BATCH_AUDIT total=1 cocok=0 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan missing salah"
printf 'jumlahkan | 7 8 | abc\n' > "$TMP/bad.txt"
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/bad.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "harapan invalid exit $rc (harus 1): $out"
echo "$out" | grep -q '"error":"Invalid expect value: abc"' || fail_msg "error expect invalid salah: $out"

# 8) --expect-file tidak ada ditolak.
rc=0; out=$("$RB1" batch "$M" --expect-file "$TMP/tidak-ada.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "expect-file hilang tidak ditolak: $out"
echo "$out" | grep -q 'Cannot open expect file:' || fail_msg "pesan expect-file hilang salah: $out"
rc=0; out=$("$RB1" batch "$M" --expect-file 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "expect-file tanpa path tidak ditolak: $out"
echo "$out" | grep -q 'Missing expect-file path' || fail_msg "pesan expect-file tanpa path salah: $out"

# 9) Mode batch lama tidak berubah: tanpa --expect, JSON tanpa field expect/match, exit 0.
printf 'jumlahkan | 7 8\nselisih | 4 9\n' > "$TMP/plain.txt"
rc=0; out=$("$RB1" batch "$M" < "$TMP/plain.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "batch biasa exit $rc: $out"
[[ ! -s "$TMP/err.txt" ]] || fail_msg "batch biasa menulis stderr: $(cat "$TMP/err.txt")"
python3 - "$out" <<'PY' || fail_msg "JSONL batch biasa berubah: $out"
import json, sys
lines = [json.loads(x) for x in sys.argv[1].splitlines()]
assert len(lines) == 2, lines
for obj in lines:
    assert "expect" not in obj and "match" not in obj, obj
assert lines[0]["result"] == "15" and lines[1]["result"] == "-5", lines
PY

# 10) --round di batch biasa (tanpa --expect).
printf 'mean | 1 1 1 2\n' > "$TMP/roundplain.txt"
rc=0; out=$("$RB1" batch "$M" --decimals 1 --round half-even < "$TMP/roundplain.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "batch round exit $rc: $out"
echo "$out" | grep -q '"result":"1.2"' || fail_msg "batch round hasil salah: $out"

# 11) Bantuan menyebut --expect dan --expect-file.
"$RB1" --help 2>&1 | grep -q -- '--expect-file <path>' || fail_msg "usage tidak menyebut --expect-file"
"$RB1" --help 2>&1 | grep -q -- '\[--expect\]' || fail_msg "usage tidak menyebut --expect"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T105 OK"
