#!/usr/bin/env bash
# Tes penerimaan T07 (negasi). Pemakaian: T07.sh <rb1> <model.rbn>
set -uo pipefail
fail=0
check() {
    out=$("$1" ask "$2" "$3" "2 3 9" 2>&1)
    grep -qE "$4" <<<"$out" || { echo "GAGAL T07: '$3' -> $out (harus cocok $4)"; fail=1; }
}
for q in "jangan jumlahkan" "Jangan JUMLAHKAN" "jumlahkan jangan" "bukan terbesar" "tidak terkecil" "not maximum"; do
    check "$1" "$2" "$q" '^UNKNOWN$'
done
check "$1" "$2" "jumlahkan" '^EXPERT=SUM RESULT=14 '
check "$1" "$2" "tolong jumlahkan semua" '^EXPERT=SUM RESULT=14 '
check "$1" "$2" "terbesar" '^EXPERT=MAX RESULT=9 '
exit $fail
