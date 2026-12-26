#!/usr/bin/env bash
# Tes penerimaan T11 (parser RBN terpadu). Pemakaian: T11.sh <rb1> <model.rbn>
set -uo pipefail

RB1="$1"
MODEL="$2"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() {
    echo "GAGAL T11: $*"
    fail=1
}

expect_ok() {
    local desc="$1"
    shift
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then
        fail_msg "$desc (exit $rc) -> $out"
        return 1
    fi
    printf '%s\n' "$out"
}

expect_error() {
    local desc="$1"
    local pattern="$2"
    shift 2
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -eq 0 ]]; then
        fail_msg "$desc: seharusnya gagal, tetapi exit 0 -> $out"
        return
    fi
    if ! grep -q '^RB1 ERROR: ' <<<"$out"; then
        fail_msg "$desc: tidak ada pesan RB1 ERROR -> $out"
        return
    fi
    if [[ -n "$pattern" ]] && ! grep -qF -- "$pattern" <<<"$out"; then
        fail_msg "$desc: pesan tidak memuat '$pattern' -> $out"
    fi
}

expect_grep() {
    local desc="$1"
    local pattern="$2"
    local text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

# --- 1. RbnReader terpadu + manifest -------------------------------------
out=$(expect_ok "rbn teks" "$RB1" rbn "$MODEL")
expect_grep "profil teks" '^PROFILE=RB1_ROUTER_LAB_V1$' "$out"
expect_grep "fitur teks" '^FEATURES=12$' "$out"
expect_grep "bobot teks" '^NONZERO_WEIGHTS=24$' "$out"
expect_grep "valid teks" '^VALID=1$' "$out"

expect_ok "pack untuk T11" "$RB1" pack "$MODEL" "$TMP/upgraded.rbn1" >/dev/null
out=$(expect_ok "rbn RB1W1" "$RB1" rbn "$TMP/upgraded.rbn1")
expect_grep "profil RB1W1" '^PROFILE=RB1W1$' "$out"
expect_grep "fitur RB1W1" '^FEATURES=12$' "$out"
expect_grep "bobot RB1W1" '^NONZERO_WEIGHTS=24$' "$out"
expect_grep "valid RB1W1" '^VALID=1$' "$out"

VAULT="$ROOT/tests/accept/rbn3core_sample.rbn"
out=$(expect_ok "rbn RBN3CORE" "$RB1" rbn "$VAULT")
expect_grep "profil RBN3CORE" '^PROFILE=RBN3CORE$' "$out"
expect_grep "versi RBN3CORE" '^VERSION=1$' "$out"
expect_grep "blok RBN3CORE" '^BLOCKS=2$' "$out"
expect_grep "modalitas RBN3CORE" '^MODALITIES=text,text$' "$out"
expect_grep "tip RBN3CORE" '^TIP_HASH=a5c461b6[0-9a-f]{56}$' "$out"
expect_grep "valid RBN3CORE" '^VALID=1$' "$out"

out=$(expect_ok "inspect RB1W1" "$RB1" inspect "$TMP/upgraded.rbn1")
expect_grep "inspect profil" '^PROFILE=RB1W1$' "$out"

# --- 2. Round-trip RB1W1 -------------------------------------------------
expect_ok "unpack" "$RB1" unpack "$TMP/upgraded.rbn1" "$TMP/unpacked.rbn" >/dev/null
if ! cmp -s "$MODEL" "$TMP/unpacked.rbn"; then
    fail_msg "round-trip unpack tidak identik"
fi
expect_ok "repack" "$RB1" pack "$MODEL" "$TMP/repacked.rbn1" >/dev/null
if ! cmp -s "$TMP/upgraded.rbn1" "$TMP/repacked.rbn1"; then
    fail_msg "repack tidak idempoten"
fi
out=$(expect_ok "eval RB1W1" "$RB1" eval "$TMP/upgraded.rbn1" "$ROOT/data/upgrade_validation.txt")
expect_grep "eval RB1W1 total" '^TOTAL=11$' "$out"
expect_grep "eval RB1W1 benar" '^CORRECT=11$' "$out"

# --- 3. Parser blok tantangan/prompt -------------------------------------
out=$(expect_ok "parse train" "$RB1" parse "$ROOT/data/train.txt")
expect_grep "parse record 1" '^RECORD=1 TOKENS=jumlahkan IMAGE=0 VALUES=3 ROWS=0 EXPECTED=9 LABEL=NONE$' "$out"
expect_grep "parse PBM" '^RECORD=19 TOKENS=piksel IMAGE=1 VALUES=2 ROWS=2 EXPECTED=5 LABEL=NONE$' "$out"

out=$(expect_ok "parse upgrade_validation" "$RB1" parse "$ROOT/data/upgrade_validation.txt")
expect_grep "parse record 11" '^RECORD=11 TOKENS=spread IMAGE=0 VALUES=3 ROWS=0 EXPECTED=400 LABEL=NONE$' "$out"

cat >"$TMP/labeled.txt" <<'EOF'
jumlahkan | 2 3 4 | 9 | SUM
terbesar | 2 9 4 | 9 | EXPERT=MAX
EOF
out=$(expect_ok "parse label" "$RB1" parse "$TMP/labeled.txt")
expect_grep "label SUM" '^RECORD=1 TOKENS=jumlahkan IMAGE=0 VALUES=3 ROWS=0 EXPECTED=9 LABEL=SUM$' "$out"
expect_grep "label MAX" '^RECORD=2 TOKENS=terbesar IMAGE=0 VALUES=3 ROWS=0 EXPECTED=9 LABEL=MAX$' "$out"

printf 'jumlahkan 2 3 4\n' >"$TMP/missing.txt"
expect_error "challenge tanpa pemisah" 'Missing first separator' "$RB1" parse "$TMP/missing.txt"
printf 'jumlahkan | 2 3 4 | 9 | SUM | x\n' >"$TMP/extra.txt"
expect_error "challenge kolom berlebih" 'Invalid challenge format' "$RB1" parse "$TMP/extra.txt"
printf ' | 2 3 4 | 9\n' >"$TMP/empty_instruction.txt"
expect_error "instruksi kosong" 'Instruction has no features' "$RB1" parse "$TMP/empty_instruction.txt"
printf 'jumlahkan | 2 x 4 | 9\n' >"$TMP/bad_integer.txt"
expect_error "integer rusak" 'Invalid integer: x' "$RB1" parse "$TMP/bad_integer.txt"
printf 'jumlahkan | 2 3 4 | 9 | MAX\n' >"$TMP/mismatch.txt"
expect_error "label tidak cocok" 'Challenge label mismatch' "$RB1" parse "$TMP/mismatch.txt"
printf 'jumlahkan | 2 3 4 | 9 | NOPE\n' >"$TMP/bad_label.txt"
expect_error "label asing" 'Unknown expert name: NOPE' "$RB1" parse "$TMP/bad_label.txt"
printf '# hanya komentar\n\n' >"$TMP/no_records.txt"
expect_error "tanpa record" 'No challenge examples' "$RB1" parse "$TMP/no_records.txt"

prompt_out=$(printf 'jumlahkan | 2 3 4\nno separator\njumlahkan | x y\n' | "$RB1" stream "$MODEL" 2>&1)
expect_grep "prompt valid" '^EXPERT=SUM RESULT=9 ROUTER_MARGIN=1$' "$prompt_out"
expect_grep "prompt tanpa pemisah" '^ERROR=INVALID_REQUEST$' "$prompt_out"
expect_grep "prompt payload rusak" '^ERROR=Invalid integer: x$' "$prompt_out"

# --- 4. Input rusak: teks RB1_ROUTER_LAB_V1 ------------------------------
head -n -1 "$MODEL" >"$TMP/no_end.rbn"
expect_error "teks tanpa END_RB1" 'Incomplete or empty RBN' "$RB1" rbn "$TMP/no_end.rbn"

printf 'RB1_ROUTER_LAB_V1\njumlahkan NOPE 1\nEND_RB1\n' >"$TMP/unknown_expert.rbn"
expect_error "expert asing" 'Unknown expert name: NOPE' "$RB1" rbn "$TMP/unknown_expert.rbn"

printf 'RB1_ROUTER_LAB_V1\njumlahkan SUM 0\nEND_RB1\n' >"$TMP/zero_weight.rbn"
expect_error "bobot nol" 'Invalid RBN weight' "$RB1" rbn "$TMP/zero_weight.rbn"

printf 'RB1_ROUTER_LAB_V1\njumlahkan SUM 1000001\nEND_RB1\n' >"$TMP/big_weight.rbn"
expect_error "bobot berlebih" 'Invalid RBN weight' "$RB1" rbn "$TMP/big_weight.rbn"

printf 'RB1_ROUTER_LAB_V1\njumlahkan SUM 1\njumlahkan SUM 1\nEND_RB1\n' >"$TMP/dup_weight.rbn"
expect_error "bobot duplikat" 'Duplicate RBN weight' "$RB1" rbn "$TMP/dup_weight.rbn"

printf 'RB1_ROUTER_LAB_V1\nBad! SUM 1\nEND_RB1\n' >"$TMP/bad_feature.rbn"
expect_error "fitur tidak valid" 'Invalid RBN feature' "$RB1" rbn "$TMP/bad_feature.rbn"

{ cat "$MODEL"; printf 'extra\n'; } >"$TMP/trailing.rbn"
expect_error "data sisa teks" 'Unexpected trailing RBN data' "$RB1" rbn "$TMP/trailing.rbn"

: >"$TMP/empty.rbn"
expect_error "berkas kosong" 'Unsupported RBN profile' "$RB1" rbn "$TMP/empty.rbn"

printf 'NOPE\n' >"$TMP/bad_magic.rbn"
expect_error "magic asing" 'Unsupported RBN profile' "$RB1" rbn "$TMP/bad_magic.rbn"

{ printf 'RB1_ROUTER_LAB_V1\n'; head -c 1048577 /dev/zero | tr '\0' 'a'; printf '\nEND_RB1\n'; } >"$TMP/oversize.rbn"
expect_error "baris teks berlebih" 'Input line too large' "$RB1" rbn "$TMP/oversize.rbn"

# --- 5. Input rusak: RB1W1 ------------------------------------------------
head -c 10 "$TMP/upgraded.rbn1" >"$TMP/trunc.rbn1"
expect_error "RB1W1 terpotong" 'Truncated RB1W1' "$RB1" rbn "$TMP/trunc.rbn1"

cp "$TMP/upgraded.rbn1" "$TMP/bad_experts.rbn1"
printf '\005' | dd of="$TMP/bad_experts.rbn1" bs=1 seek=7 conv=notrunc status=none
expect_error "RB1W1 expert count" 'Unsupported RB1W1 expert count' "$RB1" rbn "$TMP/bad_experts.rbn1"

cp "$TMP/upgraded.rbn1" "$TMP/trailing.rbn1"
printf '\000' >>"$TMP/trailing.rbn1"
expect_error "RB1W1 data sisa" 'Unexpected trailing RB1W1 data' "$RB1" rbn "$TMP/trailing.rbn1"

cp "$TMP/upgraded.rbn1" "$TMP/bad_token.rbn1"
printf 'A' | dd of="$TMP/bad_token.rbn1" bs=1 seek=9 conv=notrunc status=none
expect_error "RB1W1 token tidak valid" 'Invalid RB1W1 feature' "$RB1" rbn "$TMP/bad_token.rbn1"

printf 'RB1W1\002\000\006\003add\020\003add\020' >"$TMP/dup_feature.rbn1"
expect_error "RB1W1 fitur duplikat" 'Duplicate RB1W1 feature' "$RB1" rbn "$TMP/dup_feature.rbn1"

printf 'RB1W1\001\000\006\003add\000' >"$TMP/bad_code.rbn1"
expect_error "RB1W1 kode tidak valid" 'Invalid RB1W1 code' "$RB1" rbn "$TMP/bad_code.rbn1"

printf 'RB1W1\001\000\006\003add\076' >"$TMP/bad_expert_idx.rbn1"
expect_error "RB1W1 indeks expert" 'Invalid RB1W1 positive expert' "$RB1" rbn "$TMP/bad_expert_idx.rbn1"

printf 'RB1W1\001\000\006\000\000' >"$TMP/bad_length.rbn1"
expect_error "RB1W1 panjang token" 'Invalid RB1W1 token length' "$RB1" rbn "$TMP/bad_length.rbn1"

printf 'RB1W1\000\000\006' >"$TMP/bad_count.rbn1"
expect_error "RB1W1 jumlah fitur" 'Invalid RB1W1 feature count' "$RB1" rbn "$TMP/bad_count.rbn1"

printf 'RB1W1\001\000\005\003add\020' >"$TMP/bad_experts2.rbn1"
expect_error "RB1W1 expert count 5" 'Unsupported RB1W1 expert count' "$RB1" rbn "$TMP/bad_experts2.rbn1"

printf 'RB1W1\001\000\006\003ad' >"$TMP/trunc_token.rbn1"
expect_error "RB1W1 token terpotong" 'Truncated RB1W1 token' "$RB1" rbn "$TMP/trunc_token.rbn1"

# --- 6. Input rusak: RBN3CORE --------------------------------------------
head -c 32 "$VAULT" >"$TMP/vault_trunc_header.rbn"
expect_error "RBN3CORE header terpotong" 'Truncated RBN3CORE header' "$RB1" rbn "$TMP/vault_trunc_header.rbn"

head -c 100 "$VAULT" >"$TMP/vault_trunc_count.rbn"
expect_error "RBN3CORE jumlah blok terpotong" 'Invalid RBN3CORE block count' "$RB1" rbn "$TMP/vault_trunc_count.rbn"

head -c 196 "$VAULT" >"$TMP/vault_trunc_trailer.rbn"
printf '\001' | dd of="$TMP/vault_trunc_trailer.rbn" bs=1 seek=24 conv=notrunc status=none
expect_error "RBN3CORE trailer terpotong" 'Truncated RBN3CORE trailer' "$RB1" rbn "$TMP/vault_trunc_trailer.rbn"

head -c 196 "$VAULT" >"$TMP/vault_trunc_payload.rbn"
printf '\001' | dd of="$TMP/vault_trunc_payload.rbn" bs=1 seek=24 conv=notrunc status=none
printf '\144' | dd of="$TMP/vault_trunc_payload.rbn" bs=1 seek=76 conv=notrunc status=none
expect_error "RBN3CORE payload terpotong" 'Truncated RBN3CORE payload' "$RB1" rbn "$TMP/vault_trunc_payload.rbn"

cp "$VAULT" "$TMP/vault_bad_version.rbn"
printf '\002' | dd of="$TMP/vault_bad_version.rbn" bs=1 seek=8 conv=notrunc status=none
expect_error "RBN3CORE versi" 'Unsupported RBN3CORE version' "$RB1" rbn "$TMP/vault_bad_version.rbn"

cp "$VAULT" "$TMP/vault_bad_flags.rbn"
printf '\001' | dd of="$TMP/vault_bad_flags.rbn" bs=1 seek=12 conv=notrunc status=none
expect_error "RBN3CORE flags" 'Invalid RBN3CORE flags' "$RB1" rbn "$TMP/vault_bad_flags.rbn"

cp "$VAULT" "$TMP/vault_bad_timestamp.rbn"
printf '\001' | dd of="$TMP/vault_bad_timestamp.rbn" bs=1 seek=16 conv=notrunc status=none
expect_error "RBN3CORE timestamp" 'Invalid RBN3CORE genesis timestamp' "$RB1" rbn "$TMP/vault_bad_timestamp.rbn"

cp "$VAULT" "$TMP/vault_bad_genesis.rbn"
printf '\000' | dd of="$TMP/vault_bad_genesis.rbn" bs=1 seek=32 conv=notrunc status=none
expect_error "RBN3CORE genesis hash" 'Invalid RBN3CORE genesis hash' "$RB1" rbn "$TMP/vault_bad_genesis.rbn"

cp "$VAULT" "$TMP/vault_bad_count.rbn"
printf '\003' | dd of="$TMP/vault_bad_count.rbn" bs=1 seek=24 conv=notrunc status=none
expect_error "RBN3CORE jumlah blok" 'Invalid RBN3CORE block count' "$RB1" rbn "$TMP/vault_bad_count.rbn"

cp "$VAULT" "$TMP/vault_bad_index.rbn"
printf '\001' | dd of="$TMP/vault_bad_index.rbn" bs=1 seek=64 conv=notrunc status=none
expect_error "RBN3CORE indeks blok" 'Invalid RBN3CORE block index' "$RB1" rbn "$TMP/vault_bad_index.rbn"

cp "$VAULT" "$TMP/vault_bad_modality.rbn"
printf '\000' | dd of="$TMP/vault_bad_modality.rbn" bs=1 seek=72 conv=notrunc status=none
expect_error "RBN3CORE modalitas" 'Invalid RBN3CORE modality' "$RB1" rbn "$TMP/vault_bad_modality.rbn"

cp "$VAULT" "$TMP/vault_bad_reserved.rbn"
printf '\001' | dd of="$TMP/vault_bad_reserved.rbn" bs=1 seek=75 conv=notrunc status=none
expect_error "RBN3CORE reserved" 'Invalid RBN3CORE reserved byte' "$RB1" rbn "$TMP/vault_bad_reserved.rbn"

cp "$VAULT" "$TMP/vault_bad_payload.rbn"
printf 'X' | dd of="$TMP/vault_bad_payload.rbn" bs=1 seek=148 conv=notrunc status=none
expect_error "RBN3CORE payload hash" 'Invalid RBN3CORE payload hash' "$RB1" rbn "$TMP/vault_bad_payload.rbn"

cp "$VAULT" "$TMP/vault_bad_crc.rbn"
printf '\000' | dd of="$TMP/vault_bad_crc.rbn" bs=1 seek=171 conv=notrunc status=none
expect_error "RBN3CORE CRC" 'Invalid RBN3CORE payload CRC' "$RB1" rbn "$TMP/vault_bad_crc.rbn"

cp "$VAULT" "$TMP/vault_bad_block_hash.rbn"
printf '\000' | dd of="$TMP/vault_bad_block_hash.rbn" bs=1 seek=179 conv=notrunc status=none
expect_error "RBN3CORE block hash" 'Invalid RBN3CORE block hash' "$RB1" rbn "$TMP/vault_bad_block_hash.rbn"

cp "$VAULT" "$TMP/vault_bad_endblock.rbn"
printf 'X' | dd of="$TMP/vault_bad_endblock.rbn" bs=1 seek=211 conv=notrunc status=none
expect_error "RBN3CORE ENDBLOCK" 'Missing RBN3CORE ENDBLOCK' "$RB1" rbn "$TMP/vault_bad_endblock.rbn"

cp "$VAULT" "$TMP/vault_bad_chain.rbn"
printf '\000' | dd of="$TMP/vault_bad_chain.rbn" bs=1 seek=239 conv=notrunc status=none
expect_error "RBN3CORE rantai" 'Invalid RBN3CORE chain' "$RB1" rbn "$TMP/vault_bad_chain.rbn"

cp "$VAULT" "$TMP/vault_trailing.rbn"
printf '\000' >>"$TMP/vault_trailing.rbn"
expect_error "RBN3CORE data sisa" 'Unexpected trailing RBN3CORE data' "$RB1" rbn "$TMP/vault_trailing.rbn"

cp "$VAULT" "$TMP/vault_bad_magic.rbn"
printf 'X' | dd of="$TMP/vault_bad_magic.rbn" bs=1 seek=0 conv=notrunc status=none
expect_error "RBN3CORE magic asing" 'Unsupported RBN profile' "$RB1" rbn "$TMP/vault_bad_magic.rbn"

# --- 7. Fuzz deterministik -------------------------------------------------
for f in "$MODEL" "$TMP/upgraded.rbn1" "$VAULT"; do
    out=$(expect_ok "fuzz $f" "$RB1" fuzz "$f")
    expect_grep "fuzz $f" '^FUZZ_OK mutations=[0-9]+ accepted=[0-9]+ rejected=[0-9]+$' "$out"
done

exit $fail
