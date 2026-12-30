#!/usr/bin/env bash
# Tes penerimaan T104: rb1 ask --round half-up|half-even|trunc (INSIGHTS P3: mode pembulatan desimal).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T104: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

expect_result() {
    local mode_flag="$1" want="$2" desc="$3"; shift 3
    local rc=0 out
    out=$("$RB1" ask "$M" "$@" $mode_flag 2>&1) || rc=$?
    [[ "$rc" == "0" ]] || fail_msg "$desc exit $rc: $out"
    echo "$out" | grep -q "RESULT=$want " || fail_msg "$desc: harap RESULT=$want, dapat: $out"
}

# 1) Default (tanpa --round) = half-up: mean 1 1 1 2 --decimals 1 -> 1.25 -> 1.3.
expect_result "" "1.3" "default half-up 1.25" mean "1 1 1 2" --decimals 1
expect_result "--round half-up" "1.3" "half-up 1.25" mean "1 1 1 2" --decimals 1

# 2) Tie: 1.25 -> half-even 1.2 (genap), trunc 1.2.
expect_result "--round half-even" "1.2" "half-even 1.25" mean "1 1 1 2" --decimals 1
expect_result "--round trunc" "1.2" "trunc 1.25" mean "1 1 1 2" --decimals 1

# 3) Tie: 1.75 -> half-up 1.8, half-even 1.8 (8 genap), trunc 1.7.
expect_result "--round half-up" "1.8" "half-up 1.75" mean "1 1 1 4" --decimals 1
expect_result "--round half-even" "1.8" "half-even 1.75" mean "1 1 1 4" --decimals 1
expect_result "--round trunc" "1.7" "trunc 1.75" mean "1 1 1 4" --decimals 1

# 4) Negatif: mean -1 -1 -1 -2 --decimals 1 -> -1.25 -> half-up -1.3, half-even -1.2, trunc -1.2.
expect_result "--round half-up" "-1.3" "half-up -1.25" mean "-1 -1 -1 -2" --decimals 1
expect_result "--round half-even" "-1.2" "half-even -1.25" mean "-1 -1 -1 -2" --decimals 1
expect_result "--round trunc" "-1.2" "trunc -1.25" mean "-1 -1 -1 -2" --decimals 1

# 5) Masukan desimal: mean 1.24 1.24 1.25 1.25 --decimals 2 -> 1.245 -> half-up 1.25, half-even 1.24, trunc 1.24.
expect_result "--round half-up" "1.25" "half-up desimal 1.245" mean "1.24 1.24 1.25 1.25" --decimals 2
expect_result "--round half-even" "1.24" "half-even desimal 1.245" mean "1.24 1.24 1.25 1.25" --decimals 2
expect_result "--round trunc" "1.24" "trunc desimal 1.245" mean "1.24 1.24 1.25 1.25" --decimals 2

# 6) Median desimal: median 1.24 1.24 1.25 1.25 --decimals 2 -> 1.245 -> sama seperti mean.
expect_result "--round half-up" "1.25" "half-up median 1.245" median "1.24 1.24 1.25 1.25" --decimals 2
expect_result "--round half-even" "1.24" "half-even median 1.245" median "1.24 1.24 1.25 1.25" --decimals 2
expect_result "--round trunc" "1.24" "trunc median 1.245" median "1.24 1.24 1.25 1.25" --decimals 2

# 7) PERCENT (mode integer): 1 8 = 12.5 -> half-up 13, half-even 12, trunc 12.
expect_result "" "13" "percent default 12.5" persen "1 8"
expect_result "--round half-even" "12" "percent half-even 12.5" persen "1 8"
expect_result "--round trunc" "12" "percent trunc 12.5" persen "1 8"
expect_result "--round half-up" "67" "percent half-up 66.67" persen "2 3"
expect_result "--round trunc" "66" "percent trunc 66.67" persen "2 3"

# 8) --round + --expect: audit memakai mode yang sama.
rc=0; out=$("$RB1" ask "$M" mean "1 1 1 2" --decimals 1 --round half-even --expect 1.2 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "expect+half-even cocok exit $rc: $out"
echo "$out" | grep -q '^AUDIT=COCOK$' || fail_msg "expect+half-even bukan COCOK: $out"
rc=0; out=$("$RB1" ask "$M" mean "1 1 1 2" --decimals 1 --round half-even --expect 1.3 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "expect+half-even beda exit $rc (harus 1): $out"
echo "$out" | grep -q '^AUDIT=BEDA$' || fail_msg "expect+half-even bukan BEDA: $out"

# 9) --round + --json: field result mengikuti mode; default tetap 1.3.
rc=0; j=$("$RB1" ask "$M" mean "1 1 1 2" --decimals 1 --round half-even --json 2>&1) || rc=$?
python3 - "$j" <<'PY' || fail_msg "JSON half-even salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.2", obj
assert obj["expert"] == "MEAN", obj
PY
rc=0; j=$("$RB1" ask "$M" mean "1 1 1 2" --decimals 1 --json 2>&1) || rc=$?
python3 - "$j" <<'PY' || fail_msg "JSON default berubah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.3", obj
PY

# 10) --round + --from-file + --sentence.
printf '1 1 1 2\n' > "$TMP/angka.txt"
rc=0; out=$("$RB1" ask "$M" mean --from-file "$TMP/angka.txt" --decimals 1 --round trunc --sentence 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file+round exit $rc: $out"
echo "$out" | grep -q 'RESULT=1.2 ' || fail_msg "from-file+trunc hasil salah: $out"
echo "$out" | grep -q '^SENTENCE=' || fail_msg "SENTENCE hilang: $out"

# 11) Mode invalid / tanpa nilai ditolak.
rc=0; out=$("$RB1" ask "$M" mean "1 1 1 2" --decimals 1 --round bogus 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "round bogus tidak ditolak: $out"
echo "$out" | grep -q 'Invalid round mode: bogus (expected half-up|half-even|trunc)' || fail_msg "pesan mode invalid salah: $out"
rc=0; out=$("$RB1" ask "$M" mean "1 1 1 2" --decimals 1 --round 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "round tanpa nilai tidak ditolak: $out"
echo "$out" | grep -q 'Missing round mode' || fail_msg "pesan round tanpa nilai salah: $out"

# 12) Bantuan menyebut --round.
"$RB1" --help 2>&1 | grep -q -- '--round half-up|half-even|trunc' || fail_msg "usage tidak menyebut --round"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T104 OK"
