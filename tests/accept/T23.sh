#!/usr/bin/env bash
# Tes penerimaan T23: 4 expert baru (MODE, DIFF, PERCENT, RANK), RB1W2 15 expert,
# kompatibilitas RB1W2 11 expert, dan kalimat templat.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T23: $*"; fail=1; }

expect_ok() {
    local desc="$1"; shift
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then fail_msg "$desc (exit $rc) -> $out"; return 1; fi
    printf '%s\n' "$out"
}

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak memuat '$pattern' -> $text"
    fi
}

# 1) Latih model 15 expert.
out=$(expect_ok "train 15 expert" "$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn")
for pair in "modus -> MODE" "selisih -> DIFF" "persen -> PERCENT" "peringkat -> RANK"; do
    expect_grep "discovery $pair" "DISCOVERED $pair" "$out"
done
out=$(expect_ok "eval 15 expert" "$RB1" eval "$TMP/v3.rbn" "$ROOT/data/experts_v3_validation.txt")
expect_grep "akurasi validasi" '^ACCURACY=1$' "$out"

# 2) Expert baru: nilai dan kalimat.
out=$(expect_ok "ask modus" "$RB1" ask "$TMP/v3.rbn" modus "1 2 2 2 3 4 5 6 7" --sentence)
expect_grep "hasil modus" 'EXPERT=MODE RESULT=2 ' "$out"
expect_grep "kalimat modus" 'SENTENCE=modus data 1, 2, 2, 2, 3, 4, 5, 6, 7 adalah 2' "$out"

out=$(expect_ok "ask modus seri" "$RB1" ask "$TMP/v3.rbn" modus "1 2 3")
expect_grep "modus seri" 'EXPERT=MODE RESULT=0 ' "$out"

out=$(expect_ok "ask selisih" "$RB1" ask "$TMP/v3.rbn" selisih "4 9" --sentence)
expect_grep "hasil selisih" 'EXPERT=DIFF RESULT=-5 ' "$out"
expect_grep "kalimat selisih" 'SENTENCE=selisih 4 - 9 adalah -5' "$out"

out=$(expect_ok "ask persen" "$RB1" ask "$TMP/v3.rbn" persen "1 4" --sentence)
expect_grep "hasil persen" 'EXPERT=PERCENT RESULT=25 ' "$out"
expect_grep "kalimat persen" 'SENTENCE=persentase 1 dari 4 adalah 25%' "$out"

out=$(expect_ok "ask persen bulat" "$RB1" ask "$TMP/v3.rbn" persen "2 3")
expect_grep "pembulatan persen" 'EXPERT=PERCENT RESULT=67 ' "$out"

out=$(expect_ok "ask peringkat" "$RB1" ask "$TMP/v3.rbn" peringkat "30 10 20 40" --sentence)
expect_grep "hasil peringkat" 'EXPERT=RANK RESULT=2 ' "$out"
expect_grep "kalimat peringkat" 'SENTENCE=peringkat 30 pada data 30, 10, 20, 40 adalah 2' "$out"

# 3) Alias dan imbuhan untuk expert baru.
out=$(expect_ok "alias persentase" "$RB1" ask "$TMP/v3.rbn" persentase "1 4")
expect_grep "alias persentase" 'EXPERT=PERCENT RESULT=25 ' "$out"
out=$(expect_ok "imbuhan modusnya" "$RB1" ask "$TMP/v3.rbn" modusnya "1 2 2 2 3 4 5 6 7")
expect_grep "imbuhan modusnya" 'EXPERT=MODE RESULT=2 ' "$out"
out=$(expect_ok "imbuhan peringkatnya" "$RB1" ask "$TMP/v3.rbn" peringkatnya "30 10 20 40")
expect_grep "imbuhan peringkatnya" 'EXPERT=RANK RESULT=2 ' "$out"

# 4) RB1W2 15 expert: pack/unpack round-trip dan eval.
out=$(expect_ok "pack 15 expert" "$RB1" pack "$TMP/v3.rbn" "$TMP/v3.rbn1")
expect_grep "profil pack" 'PROFILE=RB1W2' "$out"
out=$(expect_ok "rbn 15 expert" "$RB1" rbn "$TMP/v3.rbn1")
expect_grep "valid 15 expert" 'VALID=1' "$out"
expect_ok "unpack 15 expert" "$RB1" unpack "$TMP/v3.rbn1" "$TMP/v3.unpacked.rbn" >/dev/null
if ! cmp -s "$TMP/v3.rbn" "$TMP/v3.unpacked.rbn"; then fail_msg "round-trip RB1W2 15 expert tidak identik"; fi
out=$(expect_ok "eval packed 15 expert" "$RB1" eval "$TMP/v3.rbn1" "$ROOT/data/experts_v3_validation.txt")
expect_grep "akurasi packed" '^ACCURACY=1$' "$out"

# 5) Kompatibilitas mudur: model RB1W2 11 expert tetap terbaca.
expect_ok "train 11 expert" "$RB1" train "$ROOT/data/experts_v2_train.txt" "$ROOT/data/experts_v2_validation.txt" "$TMP/v2.rbn" >/dev/null
expect_ok "pack 11 expert" "$RB1" pack "$TMP/v2.rbn" "$TMP/v2.rbn1" >/dev/null
out=$(expect_ok "rbn 11 expert" "$RB1" rbn "$TMP/v2.rbn1")
expect_grep "valid 11 expert" 'VALID=1' "$out"
out=$(expect_ok "ask 11 expert" "$RB1" ask "$TMP/v2.rbn1" product "3 4 5")
expect_grep "hasil 11 expert" 'EXPERT=PRODUCT RESULT=60 ' "$out"

# 6) Error domain.
out=$("$RB1" ask "$TMP/v3.rbn" selisih "7" 2>&1) || true
expect_grep "selisih butuh dua nilai" 'DIFF requires at least two values' "$out"
out=$("$RB1" ask "$TMP/v3.rbn" persen "7 0" 2>&1) || true
expect_grep "persen pembagi nol" 'Division by zero' "$out"

# 7) Instruksi tak dikenal tetap UNKNOWN.
out=$(expect_ok "unknown" "$RB1" ask "$TMP/v3.rbn" zzzqqq "1 2 3")
expect_grep "unknown" 'UNKNOWN' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T23 OK"
