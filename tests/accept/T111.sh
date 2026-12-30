#!/usr/bin/env bash
# Tes penerimaan T111: rb1 vault ask --round/--expect (INSIGHTS P12: paritas penuh CLI ↔ HTTP vault).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T111: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"

# 1) Default (tanpa --round): half-up 1.25 -> 1.3, baris tetap dengan SOURCE.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "default exit $rc: $out"
echo "$out" | grep -q '^EXPERT=MEAN RESULT=1.3 ROUTER_MARGIN=1 SOURCE=base.rbn$' || fail_msg "default salah: $out"

# 2) --round half-up / half-even / trunc: 1.25 -> 1.3 / 1.2 / 1.2; 1.75 trunc -> 1.7.
for spec in 'half-up:1.3' 'half-even:1.2' 'trunc:1.2'; do
    mode="${spec%%:*}"; want="${spec##*:}"
    rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 --round "$mode" 2>&1) || rc=$?
    [[ "$rc" == "0" ]] || fail_msg "round $mode exit $rc: $out"
    echo "$out" | grep -q "RESULT=$want " || fail_msg "round $mode salah: $out"
done
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 4" --decimals 1 --round trunc 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "trunc 1.75 exit $rc: $out"
echo "$out" | grep -q 'RESULT=1.7 ' || fail_msg "trunc 1.75 salah: $out"

# 3) --round + --expect cocok: half-even 1.25 -> 1.2, AUDIT=COCOK exit 0.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 --round half-even --expect 1.2 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect cocok exit $rc: $out"
echo "$out" | grep -q 'RESULT=1.2 ' || fail_msg "expect cocok hasil salah: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "expect cocok tanpa AUDIT=COCOK: $out"

# 4) --expect beda: half-even 1.25 -> 1.2, expect 1.3 -> AUDIT=BEDA exit 1.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 --round half-even --expect 1.3 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "expect beda exit $rc (harus 1): $out"
echo "$out" | grep -q 'RESULT=1.2 ' || fail_msg "expect beda hasil salah: $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "expect beda tanpa AUDIT=BEDA: $out"

# 5) --json + --expect: cocok (match true, exit 0) dan beda (match false, exit 1), source tetap.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 --round half-even --expect 1.2 --json 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "json expect cocok exit $rc: $out"
python3 - "$out" <<'PY' || fail_msg "json expect cocok salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.2", obj
assert obj["expect"] == "1.2" and obj["match"] is True, obj
assert obj["source"] == "base.rbn", obj
PY
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "1 1 1 2" --decimals 1 --round half-even --expect 1.3 --json 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "json expect beda exit $rc (harus 1): $out"
python3 - "$out" <<'PY' || fail_msg "json expect beda salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.2", obj
assert obj["expect"] == "1.3" and obj["match"] is False, obj
PY

# 6) Tanpa --expect: JSON tidak berubah (tanpa expect/match), exit 0.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --json 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "json tanpa expect exit $rc: $out"
python3 - "$out" <<'PY' || fail_msg "json tanpa expect salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "15" and obj["source"] == "base.rbn", obj
assert "expect" not in obj and "match" not in obj, obj
PY

# 7) Normalisasi harapan: 15.0 cocok dengan 15; -1.20 cocok dengan -1.2.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --expect 15.0 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect 15.0 exit $rc: $out"
echo "$out" | grep -q 'RESULT=15 ' || fail_msg "expect 15.0 hasil salah: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "expect 15.0 tanpa AUDIT=COCOK: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" mean "-1 -1 -1 -2" --decimals 1 --round half-even --expect -1.20 --json 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect -1.20 exit $rc: $out"
python3 - "$out" <<'PY' || fail_msg "expect -1.20 salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "-1.2" and obj["expect"] == "-1.20" and obj["match"] is True, obj
PY

# 8) UNKNOWN + expect: AUDIT=BEDA exit 1 (teks) dan known/match false (JSON).
rc=0; out=$("$RB1" vault ask "$V/vault.idx" halo "1 2" --expect 1 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "unknown expect exit $rc (harus 1): $out"
echo "$out" | grep -q '^UNKNOWN$' || fail_msg "unknown tidak mencetak UNKNOWN: $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "unknown tanpa AUDIT=BEDA: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" halo "1 2" --expect 1 --json 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "unknown json expect exit $rc (harus 1): $out"
python3 - "$out" <<'PY' || fail_msg "unknown json expect salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["known"] is False and obj["match"] is False and obj["expect"] == "1", obj
assert obj["source"] == "", obj
PY

# 9) Galat opsi: round/expect invalid atau nilai hilang ditolak.
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --round half-away 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "round invalid tidak ditolak: $out"
echo "$out" | grep -q 'Invalid round mode: half-away' || fail_msg "pesan round invalid salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --round 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "missing round tidak ditolak: $out"
echo "$out" | grep -q 'Missing round mode' || fail_msg "pesan missing round salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --expect abc 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "expect invalid tidak ditolak: $out"
echo "$out" | grep -q 'Invalid expect value: abc' || fail_msg "pesan expect invalid salah: $out"
rc=0; out=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --expect 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "missing expect tidak ditolak: $out"
echo "$out" | grep -q 'Missing expect value' || fail_msg "pesan missing expect salah: $out"

# 10) --record + --expect: fakta integer tetap terekam, audit tetap jalan.
rc=0; out=$(cd "$V" && "$RB1" vault ask vault.idx jumlahkan "7 8" --expect 15 --record rekam.txt 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "record+expect exit $rc: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "record+expect tanpa AUDIT=COCOK: $out"
grep -q '^jumlahkan | 7 8 | 15$' "$V/rekam.txt" || fail_msg "fakta record+expect tidak tertulis: $(cat "$V/rekam.txt" 2>/dev/null)"

if [[ "$fail" -eq 0 ]]; then echo "T111 OK"; else exit 1; fi
