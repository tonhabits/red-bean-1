#!/usr/bin/env bash
# Tes penerimaan T33: keluaran JSON pada perintah eval.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T33: $*"; fail=1; }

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

# 1) Default tertutup: JSON satu baris dengan hitungan benar.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --json 2>&1)
expect_grep "json default" '^{"total":4,"correct":0,"incorrect":0,"unknown":4,"accuracy":0,"coverage":0,"fuzzy":false,"synonyms":false}$' "$out"

# 2) --fuzzy: typo dikoreksi, sinonim tetap UNKNOWN.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --fuzzy --json 2>&1)
expect_grep "json fuzzy" '^{"total":4,"correct":2,"incorrect":0,"unknown":2,"accuracy":0.5,"coverage":0.5,"fuzzy":true,"synonyms":false}$' "$out"

# 3) --synonyms: sinonim dipetakan, typo tetap UNKNOWN.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --synonyms --json 2>&1)
expect_grep "json synonyms" '^{"total":4,"correct":2,"incorrect":0,"unknown":2,"accuracy":0.5,"coverage":0.5,"fuzzy":false,"synonyms":true}$' "$out"

# 4) Kombinasi: semua benar.
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --fuzzy --synonyms --json 2>&1)
expect_grep "json kombinasi" '^{"total":4,"correct":4,"incorrect":0,"unknown":0,"accuracy":1,"coverage":1,"fuzzy":true,"synonyms":true}$' "$out"

# 5) Dataset kanonik 19/19.
out=$("$RB1" eval "$MODEL" "$ROOT/data/experts_v3_validation.txt" --json 2>&1)
expect_grep "json kanonik" '^{"total":19,"correct":19,"incorrect":0,"unknown":0,"accuracy":1,"coverage":1,"fuzzy":false,"synonyms":false}$' "$out"

# 6) Opsi tidak dikenal ditolak.
rc=0
out=$("$RB1" eval "$MODEL" "$TMP/optin.txt" --json --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "eval --json --bogus harus gagal"; fi
expect_grep "json opsi asing" 'Unknown eval option' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T33 OK"
