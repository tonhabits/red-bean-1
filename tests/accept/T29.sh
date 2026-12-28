#!/usr/bin/env bash
# Tes penerimaan T29: mode batch JSONL (rb1 batch).
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T29: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

# 1) Dua baris: satu dikenal, satu default tertutup.
out=$(printf 'jumlahkan | 2 3 9\ntambah | 2 3 9\n' | "$RB1" batch "$MODEL" 2>&1)
lines=$(wc -l <<<"$out")
if [[ "$lines" -ne 2 ]]; then fail_msg "batch 2 baris -> $lines baris"; fi
expect_grep "batch sum answer" '"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"' "$out"
expect_grep "batch sum sentence" '"sentence":"jumlah 2\+3\+9 adalah 14"' "$out"
expect_grep "batch sum expert" '"expert":"SUM","result":"14","margin":1,"known":true' "$out"
expect_grep "batch default unknown" '"answer":"UNKNOWN","sentence":"UNKNOWN","expert":"","result":"","margin":0,"known":false' "$out"

# 2) --synonyms dan --fuzzy.
out=$(printf 'tambah | 2 3 9\n' | "$RB1" batch "$MODEL" --synonyms 2>&1)
expect_grep "batch synonyms" '"expert":"SUM","result":"14","margin":1,"known":true' "$out"

out=$(printf 'jumlahan | 2 3 9\n' | "$RB1" batch "$MODEL" --fuzzy 2>&1)
expect_grep "batch fuzzy" '"expert":"SUM","result":"14","margin":1,"known":true' "$out"

out=$(printf 'tambah | 2 3 9\n' | "$RB1" batch "$MODEL" --fuzzy 2>&1)
expect_grep "batch fuzzy saja sinonim" '"known":false' "$out"

out=$(printf 'jumlahkan | 2 3 9\n' | "$RB1" batch "$MODEL" --synonyms --fuzzy 2>&1)
expect_grep "batch kombinasi" '"expert":"SUM","result":"14","margin":1,"known":true' "$out"

# 3) Desimal dan kalimat.
out=$(printf 'mean | 1.5 2.5\n' | "$RB1" batch "$MODEL" --decimals 2 2>&1)
expect_grep "batch desimal" '"answer":"EXPERT=MEAN RESULT=2\.00 ROUTER_MARGIN=1"' "$out"
expect_grep "batch desimal sentence" '"sentence":"rata-rata data 1\.5, 2\.5 adalah 2\.00"' "$out"

# 4) Negasi dan baris tidak valid.
out=$(printf 'jangan jumlahkan | 2 3 9\n' | "$RB1" batch "$MODEL" 2>&1)
expect_grep "batch negasi" '"known":false' "$out"

out=$(printf 'invalid\n' | "$RB1" batch "$MODEL" 2>&1)
expect_grep "batch error" '^\{"error":".+"\}$' "$out"

# 5) Opsi tidak dikenal ditolak.
rc=0
out=$(printf 'jumlahkan | 2 3 9\n' | "$RB1" batch "$MODEL" --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "batch --bogus harus gagal"; fi
expect_grep "batch opsi asing" 'Unknown batch option' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T29 OK"
