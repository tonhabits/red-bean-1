#!/usr/bin/env bash
# Tes penerimaan T08 (instruksi campuran). Pemakaian: T08.sh <rb1> <model.rbn>
set -uo pipefail
fail=0
check() {
    out=$("$1" ask "$2" "$3" "2 3 9" 2>&1)
    grep -qE "$4" <<<"$out" || { echo "GAGAL T08: '$3' -> $out (harus cocok $4)"; fail=1; }
}
for q in "jumlahkan terbesar" "terbesar jumlahkan" "energi jumlahkan" "add maximum" "terbesar terkecil"; do
    check "$1" "$2" "$q" '^UNKNOWN$'
done
check "$1" "$2" "jumlahkan add" '^EXPERT=SUM RESULT=14 '
check "$1" "$2" "tolong terbesar" '^EXPERT=MAX RESULT=9 '
check "$1" "$2" "count" '^EXPERT=COUNT RESULT=3 '
exit $fail
