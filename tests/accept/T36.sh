#!/usr/bin/env bash
# Tes penerimaan T36: keluaran JSON pada perintah image.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T36: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

# 1) Known: JSON lengkap.
out=$("$RB1" image "$MODEL" jumlahkan "$ROOT/data/sample.pbm" --json 2>&1)
expect_grep "image json known" '^\{"answer":"EXPERT=SUM RESULT=13 ROUTER_MARGIN=1","sentence":"jumlah 1\+3\+5\+3\+1 adalah 13","expert":"SUM","result":"13","margin":1,"known":true\}$' "$out"

# 2) Default tertutup: UNKNOWN.
out=$("$RB1" image "$MODEL" tambah "$ROOT/data/sample.pbm" --json 2>&1)
expect_grep "image json default" '^\{"answer":"UNKNOWN","sentence":"UNKNOWN","expert":"","result":"","margin":0,"known":false\}$' "$out"

# 3) Sinonim opt-in.
out=$("$RB1" image "$MODEL" tambah "$ROOT/data/sample.pbm" --synonyms --json 2>&1)
expect_grep "image json synonyms" '"expert":"SUM","result":"13","margin":1,"known":true' "$out"

# 4) Fuzzy opt-in.
out=$("$RB1" image "$MODEL" jumlahan "$ROOT/data/sample.pbm" --fuzzy --json 2>&1)
expect_grep "image json fuzzy" '"expert":"SUM","result":"13","margin":1,"known":true' "$out"

# 5) Paritas dengan ask untuk nilai baris PBM yang sama.
image_line=$("$RB1" image "$MODEL" jumlahkan "$ROOT/data/sample.pbm" --json 2>&1)
ask_line=$("$RB1" ask "$MODEL" jumlahkan "1 3 5 3 1" --json 2>&1)
if [[ "$image_line" != "$ask_line" ]]; then
    fail_msg "paritas image vs ask berbeda: $image_line vs $ask_line"
fi

# 6) Opsi tidak dikenal ditolak.
rc=0
out=$("$RB1" image "$MODEL" jumlahkan "$ROOT/data/sample.pbm" --json --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "image --json --bogus harus gagal"; fi
expect_grep "image json opsi asing" 'Unknown image option' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T36 OK"
