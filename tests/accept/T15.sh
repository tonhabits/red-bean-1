#!/usr/bin/env bash
# Tes penerimaan T15 (normalisasi imbuhan/alias bahasa Indonesia). Pemakaian: T15.sh <rb1> <model.rbn>
set -uo pipefail

RB1="$1"
MODEL="$2"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
fail=0

fail_msg() {
    echo "GAGAL T15: $*"
    fail=1
}

check() {
    local instruction="$1"
    local pattern="$2"
    local out
    out=$("$RB1" ask "$MODEL" "$instruction" "2 3 9" 2>&1)
    if ! grep -qE -- "$pattern" <<<"$out"; then
        fail_msg "'$instruction' -> $out (harus cocok $pattern)"
    fi
}

# --- 1. Variasi imbuhan sah (suffix -lah/-nya/-an/-kan, prefix me-/di-) ------
check "jumlahkanlah" '^EXPERT=SUM RESULT=14 '
check "terbesarnya" '^EXPERT=MAX RESULT=9 '
check "terkecilnya" '^EXPERT=MIN RESULT=2 '
check "rentangan" '^EXPERT=RANGE RESULT=7 '
check "energinya" '^EXPERT=SQUARE_SUM RESULT=94 '
check "pikselnya" '^EXPERT=SUM RESULT=14 '
check "minimumnya" '^EXPERT=MIN RESULT=2 '
check "menjumlahkan" '^EXPERT=SUM RESULT=14 '
check "dijumlahkan" '^EXPERT=SUM RESULT=14 '

# --- 2. Tabel alias data/aliases.txt ----------------------------------------
check "tertinggi" '^EXPERT=MAX RESULT=9 '
check "terendah" '^EXPERT=MIN RESULT=2 '
check "banyak" '^EXPERT=COUNT RESULT=3 '
check "range" '^EXPERT=RANGE RESULT=7 '
check "pixel" '^EXPERT=SUM RESULT=14 '
check "energy" '^EXPERT=SQUARE_SUM RESULT=94 '

# --- 3. Negasi tetap ditolak, termasuk dengan imbuhan ------------------------
check "jangan jumlahkanlah" '^UNKNOWN$'
check "tidak terbesarnya" '^UNKNOWN$'
check "bukan terkecilnya" '^UNKNOWN$'
check "not tertinggi" '^UNKNOWN$'

# --- 4. Instruksi campuran tetap ditolak ------------------------------------
check "jumlahkanlah terbesar" '^UNKNOWN$'
check "terbesarnya terkecilnya" '^UNKNOWN$'
check "energinya rentangan" '^UNKNOWN$'

# --- 5. Kata tak dikenal tetap UNKNOWN (tidak ada false accept) -------------
for token in jumlah sum tambah total max min hitung kali rata modus \
             penjumlahan pengurangan perkalian pembagian hitungan \
             banyaknye jumlahan totalnya modusnya deret angka nilai \
             besar kecil median selisih; do
    check "$token" '^UNKNOWN$'
done

# --- 6. Evaluasi tidak regresi ----------------------------------------------
out=$("$RB1" eval "$MODEL" "$ROOT/data/validation.txt" 2>&1)
if ! grep -q '^CORRECT=12$' <<<"$out"; then
    fail_msg "eval validation berubah -> $out"
fi

out=$("$RB1" eval "$MODEL" "$ROOT/data/upgrade_validation.txt" 2>&1)
if ! grep -q '^CORRECT=11$' <<<"$out"; then
    fail_msg "eval upgrade_validation berubah -> $out"
fi

exit $fail
