#!/usr/bin/env bash
# Tes penerimaan T71: rb1 vault add (jalur tulis vault relatif, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
MODEL="$2"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T71: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
cp "$MODEL" "$V/base.rbn"
"$RB1" pack "$V/base.rbn" "$V/link.rbn1" >/dev/null 2>&1 || { fail_msg "pack gagal"; exit 1; }
"$RB1" pack "$V/base.rbn" "$V/derived.rbn1" >/dev/null 2>&1 || { fail_msg "pack derived gagal"; exit 1; }
"$RB1" pack "$V/base.rbn" "$V/extra.rbn1" >/dev/null 2>&1 || { fail_msg "pack extra gagal"; exit 1; }
cp "$MODEL" "$V/derived.rbn"
LINK_SIZE=$(stat -c %s "$V/link.rbn1")
DERIVED_SIZE=$(stat -c %s "$V/derived.rbn1")
EXTRA_SIZE=$(stat -c %s "$V/extra.rbn1")
BASE_SIZE=$(stat -c %s "$V/base.rbn")

printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM %s\n' "$LINK_SIZE" > "$V/vault.idx"

# 1) Tambah LINK dengan path absolut di dalam vault -> disimpan relatif.
add_json=$("$RB1" vault add "$V/vault.idx" "$V/derived.rbn1" MEAN --json 2>&1) || { fail_msg "vault add json gagal -> $add_json"; add_json=""; }
list_json=$("$RB1" vault "$V/vault.idx" --json 2>&1) || { fail_msg "vault list gagal -> $list_json"; list_json=""; }

python3 - "$add_json" "$list_json" "$LINK_SIZE" "$DERIVED_SIZE" "$BASE_SIZE" <<'PY' || fail_msg "keluaran vault add tidak konsisten"
import json
import sys

added = json.loads(sys.argv[1])
listed = json.loads(sys.argv[2])
link_size = int(sys.argv[3])
derived_size = int(sys.argv[4])
base_size = int(sys.argv[5])

assert added == listed, (added, listed)
assert added["base"] == "base.rbn", added
assert len(added["links"]) == 2, added
assert added["links"][0]["path"] == "link.rbn1", added
assert added["links"][1]["path"] == "derived.rbn1", added
assert added["links"][1]["expert"] == "MEAN", added
assert added["links"][1]["bytes"] == derived_size, added
assert added["total_bytes"] == base_size + link_size + derived_size, added
PY

# 2) Tambah dari dalam direktori vault dengan path relatif.
add_text=$(cd "$V" && "$RB1" vault add vault.idx extra.rbn1 MAX 2>&1) || { fail_msg "vault add relatif gagal -> $add_text"; add_text=""; }
echo "$add_text" | grep -q '^VAULT_BASE=base.rbn$' || fail_msg "VAULT_BASE salah"
echo "$add_text" | grep -q '^VAULT_LINKS=3$' || fail_msg "VAULT_LINKS bukan 3"
echo "$add_text" | grep -q "^VAULT_TOTAL_BYTES=$((BASE_SIZE + LINK_SIZE + DERIVED_SIZE + EXTRA_SIZE))$" || fail_msg "VAULT_TOTAL_BYTES salah"
echo "$add_text" | grep -q '^VAULT_OK$' || fail_msg "VAULT_OK tidak ada"
grep -q "^LINK extra.rbn1 MAX $EXTRA_SIZE$" "$V/vault.idx" || fail_msg "baris LINK extra tidak tertulis"

# 3) Negatif: semua harus ditolak dan indeks tidak berubah.
before=$(cat "$V/vault.idx")
printf 'bukan model\n' > "$V/bad.rbn"

if "$RB1" vault add "$V/vault.idx" "$V/derived.rbn1" SUM >/dev/null 2>&1; then fail_msg "LINK duplikat diterima"; fi
if "$RB1" vault add "$V/vault.idx" "$V/base.rbn" SUM >/dev/null 2>&1; then fail_msg "BASE dijadikan LINK diterima"; fi
if "$RB1" vault add "$V/vault.idx" "$MODEL" SUM >/dev/null 2>&1; then fail_msg "berkas di luar vault diterima"; fi
if "$RB1" vault add "$V/vault.idx" "$V/derived.rbn" NOPE >/dev/null 2>&1; then fail_msg "expert tak dikenal diterima"; fi
if "$RB1" vault add "$V/vault.idx" "$V/bad.rbn" SUM >/dev/null 2>&1; then fail_msg "model rusak diterima"; fi
if "$RB1" vault add "$V/vault.idx" "$V/hilang.rbn" SUM >/dev/null 2>&1; then fail_msg "model hilang diterima"; fi
if "$RB1" vault add "$V/vault.idx" "$V/derived.rbn" SUM --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi
if "$RB1" vault add "$V/vault.idx" "$V/derived.rbn" >/dev/null 2>&1; then fail_msg "argumen kurang diterima"; fi

after=$(cat "$V/vault.idx")
if [[ "$before" != "$after" ]]; then fail_msg "indeks berubah setelah add gagal"; fi
if [[ -e "$V/vault.idx.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T71 OK"
