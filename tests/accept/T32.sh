#!/usr/bin/env bash
# Tes penerimaan T32: opsi --fuzzy/--synonyms pada perintah eval.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T32: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

cat >"$TMP/optin.txt" <<'EOF'
terbesarr | 2 3 9 | 9
banyaknye | 2 3 9 | 3
tambah | 2 3 9 | 14
max | 2 3 9 | 9
EOF

# 1) Default tetap tertutup: semua UNKNOWN.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" 2>&1)
expect_grep "eval default total" '^TOTAL=4$' "$out"
expect_grep "eval default unknown" '^UNKNOWN=4$' "$out"
expect_grep "eval default correct" '^CORRECT=0$' "$out"

# 2) --fuzzy mengoreksi typo, sinonim tetap UNKNOWN.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --fuzzy 2>&1)
expect_grep "eval fuzzy correct" '^CORRECT=2$' "$out"
expect_grep "eval fuzzy unknown" '^UNKNOWN=2$' "$out"

# 3) --synonyms memetakan sinonim, typo tetap UNKNOWN.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --synonyms 2>&1)
expect_grep "eval synonyms correct" '^CORRECT=2$' "$out"
expect_grep "eval synonyms unknown" '^UNKNOWN=2$' "$out"

# 4) Kombinasi --fuzzy --synonyms: semua benar.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --fuzzy --synonyms 2>&1)
expect_grep "eval kombinasi correct" '^CORRECT=4$' "$out"
expect_grep "eval kombinasi unknown" '^UNKNOWN=0$' "$out"

# 5) Dataset kanonik tetap 19/19 dengan opt-in aktif.
out=$("$RB1" eval "$MODEL" "$ROOT/data/experts_v3_validation.txt" --fuzzy --synonyms 2>&1)
expect_grep "eval kanonik total" '^TOTAL=19$' "$out"
expect_grep "eval kanonik correct" '^CORRECT=19$' "$out"
expect_grep "eval kanonik unknown" '^UNKNOWN=0$' "$out"

# 6) Opsi tidak dikenal ditolak.
rc=0
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "eval --bogus harus gagal"; fi
expect_grep "eval opsi asing" 'Unknown eval option' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T32 OK"
