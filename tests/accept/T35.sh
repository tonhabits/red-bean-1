#!/usr/bin/env bash
# Tes penerimaan T35: keluaran JSON pada perintah ask dan paritas dengan batch.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T35: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

# 1) Known: JSON lengkap.
out=$("$RB1" ask "$MODEL" jumlahkan "2 3 9" --json 2>&1)
expect_grep "ask json known" '^\{"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","sentence":"jumlah 2\+3\+9 adalah 14","expert":"SUM","result":"14","margin":1,"known":true\}$' "$out"

# 2) Sinonim opt-in.
out=$("$RB1" ask "$MODEL" tambah "2 3 9" --synonyms --json 2>&1)
expect_grep "ask json synonyms" '"expert":"SUM","result":"14","margin":1,"known":true' "$out"

# 3) Default tertutup: UNKNOWN.
out=$("$RB1" ask "$MODEL" tambah "2 3 9" --json 2>&1)
expect_grep "ask json default" '^\{"answer":"UNKNOWN","sentence":"UNKNOWN","expert":"","result":"","margin":0,"known":false\}$' "$out"

# 4) Fuzzy opt-in.
out=$("$RB1" ask "$MODEL" jumlahan "2 3 9" --fuzzy --json 2>&1)
expect_grep "ask json fuzzy" '"expert":"SUM","result":"14","margin":1,"known":true' "$out"

# 5) Desimal.
out=$("$RB1" ask "$MODEL" mean "1 2" --decimals 2 --json 2>&1)
expect_grep "ask json decimals" '"answer":"EXPERT=MEAN RESULT=1.50 ROUTER_MARGIN=1","sentence":"rata-rata data 1, 2 adalah 1.50","expert":"MEAN","result":"1.50","margin":1,"known":true' "$out"

# 6) Paritas dengan batch untuk input yang sama.
ask_line=$("$RB1" ask "$MODEL" jumlahkan "2 3 9" --json 2>&1)
batch_line=$(printf 'jumlahkan | 2 3 9\n' | "$RB1" batch "$MODEL" 2>&1)
if [[ "$ask_line" != "$batch_line" ]]; then
    fail_msg "paritas ask vs batch berbeda: $ask_line vs $batch_line"
fi

# 7) Opsi tidak dikenal ditolak.
rc=0
out=$("$RB1" ask "$MODEL" jumlahkan "2 3 9" --json --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "ask --json --bogus harus gagal"; fi
expect_grep "ask json opsi asing" 'Unknown ask option' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T35 OK"
