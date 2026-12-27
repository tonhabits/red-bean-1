#!/usr/bin/env bash
# Tes penerimaan T20 (C03: generator templat terstruktur deterministik).
set -uo pipefail

RB1="$1"
MODEL="$2"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T20: $*"; fail=1; }

check() {
    local desc="$1" pattern="$2"
    shift 2
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then fail_msg "$desc (exit $rc) -> $out"; return; fi
    if ! grep -qF -- "$pattern" <<<"$out"; then
        fail_msg "$desc: tidak memuat '$pattern' -> $out"
    fi
}

# 6 expert dasar pada model utama.
check "sum" 'SENTENCE=jumlah 2+3+9 adalah 14' "$RB1" ask "$MODEL" jumlahkan "2 3 9" --sentence
check "min" 'SENTENCE=nilai terkecil dari 4, 1, 7 adalah 1' "$RB1" ask "$MODEL" terkecil "4 1 7" --sentence
check "max" 'SENTENCE=nilai terbesar dari 4, 1, 7 adalah 7' "$RB1" ask "$MODEL" terbesar "4 1 7" --sentence
check "count" 'SENTENCE=banyaknya data 4, 1, 7 adalah 3' "$RB1" ask "$MODEL" banyaknya "4 1 7" --sentence
check "range" 'SENTENCE=rentang data 4, 1, 7 adalah 6' "$RB1" ask "$MODEL" rentang "4 1 7" --sentence

# 5 expert baru.
"$RB1" train "$ROOT/data/experts_v2_train.txt" "$ROOT/data/experts_v2_validation.txt" "$TMP/v2.rbn" >/dev/null
check "product" 'SENTENCE=hasil kali 3x4x5 adalah 60' "$RB1" ask "$TMP/v2.rbn" product "3 4 5" --sentence
check "mean" 'SENTENCE=rata-rata data 6, 10 adalah 8' "$RB1" ask "$TMP/v2.rbn" mean "6 10" --sentence
check "median" 'SENTENCE=median data 9, 1, 4 adalah 4' "$RB1" ask "$TMP/v2.rbn" median "9 1 4" --sentence
check "gcd" 'SENTENCE=FPB data 8, 12, 20 adalah 4' "$RB1" ask "$TMP/v2.rbn" gcd "8 12 20" --sentence
check "lcm" 'SENTENCE=KPK data 6, 8 adalah 24' "$RB1" ask "$TMP/v2.rbn" lcm "6 8" --sentence

# Determinisme: dua pemanggilan identik menghasilkan keluaran identik.
a=$("$RB1" ask "$TMP/v2.rbn" lcm "6 8" --sentence)
b=$("$RB1" ask "$TMP/v2.rbn" lcm "6 8" --sentence)
if [[ "$a" != "$b" ]]; then fail_msg "keluaran tidak deterministik"; fi

# Instruksi tak dikenal: tetap UNKNOWN, tanpa kalimat karangan.
out=$("$RB1" ask "$TMP/v2.rbn" zzzqqq "1 2 3" --sentence 2>&1) || true
if [[ "$out" != "UNKNOWN" ]]; then fail_msg "instruksi tak dikenal -> $out"; fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T20 OK"
