#!/usr/bin/env bash
# Tes penerimaan T31: opsi --fuzzy/--synonyms pada perintah image.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T31: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"
IMG="$ROOT/data/sample.pbm"

# 1) Kanonik tetap benar.
out=$("$RB1" image "$MODEL" jumlahkan "$IMG" 2>&1)
expect_grep "image kanonik" '^EXPERT=SUM RESULT=13 ' "$out"

# 2) Default tetap tertutup.
out=$("$RB1" image "$MODEL" jumlahan "$IMG" 2>&1)
expect_grep "image default typo" '^UNKNOWN$' "$out"
out=$("$RB1" image "$MODEL" tambah "$IMG" 2>&1)
expect_grep "image default sinonim" '^UNKNOWN$' "$out"

# 3) --fuzzy dan --synonyms.
out=$("$RB1" image "$MODEL" jumlahan "$IMG" --fuzzy 2>&1)
expect_grep "image fuzzy" '^EXPERT=SUM RESULT=13 ' "$out"
out=$("$RB1" image "$MODEL" tambah "$IMG" --synonyms 2>&1)
expect_grep "image synonyms" '^EXPERT=SUM RESULT=13 ' "$out"
out=$("$RB1" image "$MODEL" tambahnya "$IMG" --synonyms 2>&1)
expect_grep "image synonyms affix" '^EXPERT=SUM RESULT=13 ' "$out"
out=$("$RB1" image "$MODEL" jumlahan "$IMG" --fuzzy --synonyms 2>&1)
expect_grep "image kombinasi" '^EXPERT=SUM RESULT=13 ' "$out"

# 4) Negasi tetap ditolak.
out=$("$RB1" image "$MODEL" "jangan jumlahkan" "$IMG" --fuzzy --synonyms 2>&1)
expect_grep "image negasi" '^UNKNOWN$' "$out"

# 5) Opsi tidak dikenal ditolak.
rc=0
out=$("$RB1" image "$MODEL" jumlahkan "$IMG" --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "image --bogus harus gagal"; fi
expect_grep "image opsi asing" 'Unknown image option' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T31 OK"
