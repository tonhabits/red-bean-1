#!/usr/bin/env bash
# Tes penerimaan T72: rb1 vault derive (fakta turunan disimpan kembali ke vault, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
MODEL="$2"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T72: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
cp "$MODEL" "$V/base.rbn"
"$RB1" pack "$V/base.rbn" "$V/link.rbn1" >/dev/null 2>&1 || { fail_msg "pack gagal"; exit 1; }
LINK_SIZE=$(stat -c %s "$V/link.rbn1")
BASE_SIZE=$(stat -c %s "$V/base.rbn")
printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM %s\n' "$LINK_SIZE" > "$V/vault.idx"

# 1) Derivasi pertama: fakta dari data/train.txt + validasi data/validation.txt.
derive_json=$("$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/derived.rbn" MAX --json 2>&1) || { fail_msg "vault derive json gagal -> $derive_json"; derive_json=""; }
list_json=$("$RB1" vault "$V/vault.idx" --json 2>&1) || { fail_msg "vault list gagal -> $list_json"; list_json=""; }
DERIVED_SIZE=$(stat -c %s "$V/derived.rbn" 2>/dev/null || echo 0)

python3 - "$derive_json" "$list_json" "$LINK_SIZE" "$DERIVED_SIZE" "$BASE_SIZE" <<'PY' || fail_msg "keluaran vault derive tidak konsisten"
import json
import sys

derived = json.loads(sys.argv[1])
listed = json.loads(sys.argv[2])
link_size = int(sys.argv[3])
derived_size = int(sys.argv[4])
base_size = int(sys.argv[5])

assert derived == listed, (derived, listed)
assert derived["base"] == "base.rbn", derived
assert len(derived["links"]) == 2, derived
assert derived["links"][1]["path"] == "derived.rbn", derived
assert derived["links"][1]["expert"] == "MAX", derived
assert derived["links"][1]["bytes"] == derived_size, derived
assert derived["total_bytes"] == base_size + link_size + derived_size, derived
PY

# 2) Model turunan valid dan lolos evaluasi.
"$RB1" eval "$V/derived.rbn" data/validation.txt > "$TMP/eval.txt" 2>&1 || fail_msg "eval model turunan gagal"
grep -q 'CORRECT=12' "$TMP/eval.txt" || fail_msg "model turunan tidak 12/12 pada validation"

# 3) Determinisme: derivasi kedua dengan input sama menghasilkan berkas identik.
"$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/derived2.rbn" SUM >/dev/null 2>&1 || fail_msg "derive kedua gagal"
cmp "$V/derived.rbn" "$V/derived2.rbn" || fail_msg "derivasi tidak deterministik"

# 4) Keluaran teks.
text=$("$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/derived3.rbn" MIN 2>&1) || { fail_msg "derive teks gagal -> $text"; text=""; }
echo "$text" | grep -q '^VAULT_BASE=base.rbn$' || fail_msg "VAULT_BASE salah"
echo "$text" | grep -q '^VAULT_LINKS=4$' || fail_msg "VAULT_LINKS bukan 4"
echo "$text" | grep -q '^VAULT_OK$' || fail_msg "VAULT_OK tidak ada"

# 5) Negatif: semua harus ditolak dan indeks tidak berubah.
before=$(cat "$V/vault.idx")

if "$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$TMP/outside.rbn" SUM >/dev/null 2>&1; then fail_msg "output di luar vault diterima"; fi
if "$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1; then fail_msg "output sudah ada diterima"; fi
if "$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/link.rbn1" SUM >/dev/null 2>&1; then fail_msg "LINK duplikat diterima"; fi
if "$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/base.rbn" SUM >/dev/null 2>&1; then fail_msg "BASE ditimpa diterima"; fi
if "$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/bad_expert.rbn" NOPE >/dev/null 2>&1; then fail_msg "expert tak dikenal diterima"; fi
if "$RB1" vault derive "$V/vault.idx" data/train.txt data/train.txt "$V/overlap.rbn" SUM >/dev/null 2>&1; then fail_msg "validasi tumpang tindih diterima"; fi
if "$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/opt.rbn" SUM --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi
if "$RB1" vault derive "$V/vault.idx" data/train.txt data/validation.txt "$V/short.rbn" >/dev/null 2>&1; then fail_msg "argumen kurang diterima"; fi

after=$(cat "$V/vault.idx")
if [[ "$before" != "$after" ]]; then fail_msg "indeks berubah setelah derive gagal"; fi
if [[ -e "$V/overlap.rbn" || -e "$V/bad_expert.rbn" || -e "$V/opt.rbn" || -e "$V/short.rbn" ]]; then fail_msg "berkas turunan tertinggal setelah derive gagal"; fi
if [[ -e "$V/vault.idx.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T72 OK"
