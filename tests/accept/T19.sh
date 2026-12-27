#!/usr/bin/env bash
# Tes penerimaan T19 (C02: 5 expert baru + C01: format RB1W2, legacy RB1W1 tetap terbaca).
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T19: $*"; fail=1; }

expect_ok() {
    local desc="$1"; shift
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then fail_msg "$desc (exit $rc) -> $out"; return 1; fi
    printf '%s\n' "$out"
}

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then fail_msg "$desc: tidak cocok /$pattern/ -> $text"; fi
}

# 1) Latih model 11 expert dan uji expert baru.
out=$(expect_ok "train 11 expert" "$RB1" train "$ROOT/data/experts_v2_train.txt" "$ROOT/data/experts_v2_validation.txt" "$TMP/v2.rbn")
expect_grep "expert baru ditemukan" 'DISCOVERED product -> PRODUCT' "$out"
out=$(expect_ok "eval 11 expert" "$RB1" eval "$TMP/v2.rbn" "$ROOT/data/experts_v2_validation.txt")
expect_grep "semua benar" '^ACCURACY=1$' "$out"

out=$(expect_ok "ask product" "$RB1" ask "$TMP/v2.rbn" product "3 4 5")
expect_grep "hasil product" '^EXPERT=PRODUCT RESULT=60' "$out"
out=$(expect_ok "ask mean" "$RB1" ask "$TMP/v2.rbn" mean "6 10")
expect_grep "hasil mean" '^EXPERT=MEAN RESULT=8' "$out"
out=$(expect_ok "ask median" "$RB1" ask "$TMP/v2.rbn" median "9 1 4")
expect_grep "hasil median" '^EXPERT=MEDIAN RESULT=4' "$out"
out=$(expect_ok "ask gcd" "$RB1" ask "$TMP/v2.rbn" gcd "8 12 20")
expect_grep "hasil gcd" '^EXPERT=GCD RESULT=4' "$out"
out=$(expect_ok "ask lcm" "$RB1" ask "$TMP/v2.rbn" lcm "6 8")
expect_grep "hasil lcm" '^EXPERT=LCM RESULT=24' "$out"

# 2) RB1W2: profil, round-trip byte-identik, lebih kecil dari teks.
out=$(expect_ok "pack RB1W2" "$RB1" pack "$TMP/v2.rbn" "$TMP/v2.rbn1")
expect_grep "profil pack" '^PROFILE=RB1W2$' "$out"
out=$(expect_ok "rbn RB1W2" "$RB1" rbn "$TMP/v2.rbn1")
expect_grep "profil rbn" '^PROFILE=RB1W2$' "$out"
expect_grep "versi rbn" '^VERSION=2$' "$out"
expect_grep "valid rbn" '^VALID=1$' "$out"
expect_ok "unpack RB1W2" "$RB1" unpack "$TMP/v2.rbn1" "$TMP/v2.unpacked.rbn" >/dev/null
if ! cmp -s "$TMP/v2.rbn" "$TMP/v2.unpacked.rbn"; then fail_msg "round-trip RB1W2 tidak identik"; fi
expect_ok "pack ulang RB1W2" "$RB1" pack "$TMP/v2.unpacked.rbn" "$TMP/v2.repacked.rbn1" >/dev/null
if ! cmp -s "$TMP/v2.rbn1" "$TMP/v2.repacked.rbn1"; then fail_msg "pack RB1W2 tidak deterministik"; fi
if [[ $(stat -c %s "$TMP/v2.rbn1") -ge $(stat -c %s "$TMP/v2.rbn") ]]; then fail_msg "RB1W2 tidak lebih kecil dari teks"; fi

# 3) Kompatibilitas mudur: RB1W1 lama (6 expert, 3 bit/sisi) tetap terbaca.
printf 'RB1W1\001\000\006\007product\070' >"$TMP/legacy.rbn1"
out=$(expect_ok "rbn RB1W1 lama" "$RB1" rbn "$TMP/legacy.rbn1")
expect_grep "profil lama" '^PROFILE=RB1W1$' "$out"
expect_grep "versi lama" '^VERSION=1$' "$out"
expect_grep "valid lama" '^VALID=1$' "$out"
out=$(expect_ok "ask RB1W1 lama" "$RB1" ask "$TMP/legacy.rbn1" product "2 3 4")
expect_grep "hasil lama" '^EXPERT=SUM RESULT=9' "$out"

# 4) Indeks expert di luar EXPERT_COUNT (>10, != sentinel 15) ditolak.
printf 'RB1W2\001\000\013\007product\013' >"$TMP/bad_idx.rbn1"
out=$("$RB1" rbn "$TMP/bad_idx.rbn1" 2>&1) || true
expect_grep "indeks expert tidak valid" 'Invalid RB1W2 positive expert' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T19 OK"
