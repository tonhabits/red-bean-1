#!/usr/bin/env bash
# Tes penerimaan T102: rb1 ask --expect (audit hasil klaim: COCOK/BEDA + exit code 0/1, field JSON expect/match).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T102: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

# 1) Cocok: keluaran lama tetap, baris AUDIT=COCOK, exit 0.
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --expect 15 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect cocok exit $rc (harus 0): $out"
echo "$out" | grep -q '^EXPERT=SUM RESULT=15 ' || fail_msg "baris EXPERT/RESULT berubah: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "AUDIT=COCOK tidak ada: $out"

# 2) Beda: AUDIT=BEDA, exit 1.
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --expect 16 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "expect beda exit $rc (harus 1): $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "AUDIT=BEDA tidak ada: $out"
echo "$out" | grep -q '^EXPERT=SUM RESULT=15 ' || fail_msg "baris EXPERT/RESULT hilang saat BEDA: $out"

# 3) Normalisasi angka: 15.0, +015, 15.00, spasi -> cocok.
for val in "15.0" "+015" "15.00" " 15 "; do
    rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --expect "$val" 2>&1) || rc=$?
    [[ "$rc" == "0" ]] || fail_msg "expect '$val' harus cocok (exit $rc): $out"
    echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "expect '$val' bukan COCOK: $out"
done

# 4) Desimal: mean 1 2 --decimals 2 -> 1.50; expect 1.5 / 1.50 cocok, 1.51 beda.
rc=0; out=$("$RB1" ask "$M" mean "1 2" --decimals 2 --expect 1.5 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect desimal 1.5 exit $rc: $out"
echo "$out" | grep -q '^EXPERT=MEAN RESULT=1.50 ' || fail_msg "hasil desimal salah: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "desimal 1.5 bukan COCOK: $out"
rc=0; out=$("$RB1" ask "$M" mean "1 2" --decimals 2 --expect 1.51 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "expect desimal 1.51 exit $rc (harus 1): $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "desimal 1.51 bukan BEDA: $out"

# 5) Negatif: selisih 4 9 -> -5.
rc=0; out=$("$RB1" ask "$M" selisih "4 9" --expect -5 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect -5 exit $rc: $out"
echo "$out" | grep -q '^EXPERT=DIFF RESULT=-5 ' || fail_msg "hasil negatif salah: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "negatif -5 bukan COCOK: $out"
rc=0; out=$("$RB1" ask "$M" selisih "4 9" --expect 5 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "expect +5 untuk -5 harus exit 1 (dapat $rc): $out"

# 6) --sentence + --expect: baris SENTENCE tetap ada dan audit benar.
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --sentence --expect 15 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "sentence+expect exit $rc: $out"
echo "$out" | grep -q '^SENTENCE=' || fail_msg "SENTENCE hilang: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "sentence+expect bukan COCOK: $out"

# 7) JSON: field expect + match, field lama tetap, exit code sama.
rc=0; j=$("$RB1" ask "$M" jumlahkan "7 8" --json --expect 15 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "json expect cocok exit $rc: $j"
python3 - "$j" <<'PY' || fail_msg "JSON cocok salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert "RESULT=15" in obj["answer"], obj
assert obj["expert"] == "SUM", obj
assert obj["result"] == "15", obj
assert obj["known"] is True, obj
assert obj["expect"] == "15", obj
assert obj["match"] is True, obj
PY
rc=0; j=$("$RB1" ask "$M" jumlahkan "7 8" --json --expect 16 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "json expect beda exit $rc (harus 1): $j"
python3 - "$j" <<'PY' || fail_msg "JSON beda salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "15", obj
assert obj["expect"] == "16", obj
assert obj["match"] is False, obj
PY

# 8) Tanpa --expect: perilaku lama tidak berubah (tanpa baris AUDIT, JSON tanpa field match).
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "ask tanpa expect exit $rc: $out"
echo "$out" | grep -q '^AUDIT=' && fail_msg "baris AUDIT muncul tanpa --expect: $out"
rc=0; j=$("$RB1" ask "$M" jumlahkan "7 8" --json 2>&1) || rc=$?
python3 - "$j" <<'PY' || fail_msg "JSON tanpa expect berubah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert "expect" not in obj and "match" not in obj, obj
assert obj["result"] == "15", obj
PY

# 9) UNKNOWN: tanpa --expect tetap exit 0; dengan --expect AUDIT=BEDA exit 1.
rc=0; out=$("$RB1" ask "$M" halo "1 2" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "unknown tanpa expect exit $rc: $out"
[[ "$out" == "UNKNOWN" ]] || fail_msg "unknown tanpa expect berubah: $out"
rc=0; out=$("$RB1" ask "$M" halo "1 2" --expect 1 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "unknown dengan expect exit $rc (harus 1): $out"
echo "$out" | grep -q '^UNKNOWN$' || fail_msg "UNKNOWN tidak dicetak: $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "unknown+expect bukan BEDA: $out"
rc=0; j=$("$RB1" ask "$M" halo "1 2" --json --expect 1 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "unknown json expect exit $rc (harus 1): $j"
python3 - "$j" <<'PY' || fail_msg "JSON unknown+expect salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["known"] is False, obj
assert obj["expect"] == "1", obj
assert obj["match"] is False, obj
PY

# 10) Nilai expect invalid / tanpa nilai ditolak.
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --expect abc 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "expect invalid tidak ditolak: $out"
echo "$out" | grep -q 'Invalid expect value: abc' || fail_msg "pesan expect invalid salah: $out"
echo "$out" | grep -q '^AUDIT=' && fail_msg "baris AUDIT muncul untuk expect invalid: $out"
rc=0; out=$("$RB1" ask "$M" jumlahkan "7 8" --expect 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "expect tanpa nilai tidak ditolak: $out"
echo "$out" | grep -q 'Missing expect value' || fail_msg "pesan expect tanpa nilai salah: $out"

# 11) Bantuan menyebut --expect.
"$RB1" --help 2>&1 | grep -q -- '--expect <nilai>' || fail_msg "usage tidak menyebut --expect"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T102 OK"
