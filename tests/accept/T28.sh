#!/usr/bin/env bash
# Tes penerimaan T28: perintah explain (transparansi token, fitur, skor, keputusan).
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() { echo "GAGAL T28: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

# 1) Instruksi kanonik: token, fitur, skor, keputusan.
out=$("$RB1" explain "$MODEL" jumlahkan 2>&1)
expect_grep "explain kanonik token" '^TOKEN=jumlahkan NORMALIZED=jumlahkan FEATURE=jumlahkan$' "$out"
expect_grep "explain kanonik features" '^FEATURES=jumlahkan$' "$out"
expect_grep "explain kanonik scores" '^SCORES=SUM:1 .* RANK:0$' "$out"
expect_grep "explain kanonik decision" '^EXPERT=SUM MARGIN=1 KNOWN=1$' "$out"

# 2) Default tetap tertutup: sinonim/typo tidak dipetakan tanpa flag.
out=$("$RB1" explain "$MODEL" tambah 2>&1)
expect_grep "explain default token" '^TOKEN=tambah NORMALIZED=tambah FEATURE=-$' "$out"
expect_grep "explain default features" '^FEATURES=$' "$out"
expect_grep "explain default decision" '^EXPERT=NONE MARGIN=0 KNOWN=0$' "$out"

out=$("$RB1" explain "$MODEL" jumlahan 2>&1)
expect_grep "explain default typo" '^EXPERT=NONE MARGIN=0 KNOWN=0$' "$out"

# 3) --synonyms menampilkan fitur hasil pemetaan.
out=$("$RB1" explain "$MODEL" tambah --synonyms 2>&1)
expect_grep "explain synonyms token" '^TOKEN=tambah NORMALIZED=tambah FEATURE=jumlahkan$' "$out"
expect_grep "explain synonyms decision" '^EXPERT=SUM MARGIN=1 KNOWN=1$' "$out"

out=$("$RB1" explain "$MODEL" tambahnya --synonyms 2>&1)
expect_grep "explain synonyms affix" '^TOKEN=tambahnya NORMALIZED=tambahnya FEATURE=jumlahkan$' "$out"
expect_grep "explain synonyms affix decision" '^EXPERT=SUM MARGIN=1 KNOWN=1$' "$out"

out=$("$RB1" explain "$MODEL" max --synonyms 2>&1)
expect_grep "explain synonyms max" '^EXPERT=MAX MARGIN=1 KNOWN=1$' "$out"

# 4) --fuzzy menampilkan fitur hasil koreksi typo.
out=$("$RB1" explain "$MODEL" jumlahan --fuzzy 2>&1)
expect_grep "explain fuzzy token" '^TOKEN=jumlahan NORMALIZED=jumlahan FEATURE=jumlahkan$' "$out"
expect_grep "explain fuzzy decision" '^EXPERT=SUM MARGIN=1 KNOWN=1$' "$out"

out=$("$RB1" explain "$MODEL" tambah --fuzzy 2>&1)
expect_grep "explain fuzzy saja sinonim" '^EXPERT=NONE MARGIN=0 KNOWN=0$' "$out"

# 5) Kombinasi --synonyms --fuzzy.
out=$("$RB1" explain "$MODEL" jumlahan --synonyms --fuzzy 2>&1)
expect_grep "explain kombinasi typo" '^EXPERT=SUM MARGIN=1 KNOWN=1$' "$out"
out=$("$RB1" explain "$MODEL" tambah --synonyms --fuzzy 2>&1)
expect_grep "explain kombinasi sinonim" '^EXPERT=SUM MARGIN=1 KNOWN=1$' "$out"

# 6) Negasi dan konflik tetap ditolak.
out=$("$RB1" explain "$MODEL" "jangan jumlahkan" 2>&1)
expect_grep "explain negasi" '^EXPERT=NONE MARGIN=0 KNOWN=0$' "$out"
out=$("$RB1" explain "$MODEL" "jumlahkan terbesar" 2>&1)
expect_grep "explain konflik" '^EXPERT=NONE MARGIN=0 KNOWN=0$' "$out"

# 7) Opsi tidak dikenal ditolak.
rc=0
out=$("$RB1" explain "$MODEL" jumlahkan --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "explain --bogus harus gagal"; fi
expect_grep "explain opsi asing" 'Unknown explain option' "$out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T28 OK"
