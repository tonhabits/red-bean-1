#!/usr/bin/env bash
# Tes penerimaan T69: perintah rb1 vault (vault relatif RB2 slice B1).
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T69: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
cp "$MODEL" "$V/base.rbn"
"$RB1" pack "$V/base.rbn" "$V/link.rbn1" >/dev/null 2>&1 || { fail_msg "pack gagal"; exit 1; }
SIZE=$(stat -c %s "$V/link.rbn1")

cat > "$V/vault.idx" <<IDX
VERSION 1
BASE base.rbn
LINK link.rbn1 SUM $SIZE
IDX

text=$("$RB1" vault "$V/vault.idx" 2>&1) || { fail_msg "vault teks gagal -> $text"; text=""; }
json=$("$RB1" vault "$V/vault.idx" --json 2>&1) || { fail_msg "vault json gagal -> $json"; json=""; }

python3 - "$text" "$json" "$SIZE" <<'PY' || fail_msg "keluaran vault tidak konsisten"
import json
import os
import sys

text = sys.argv[1]
obj = json.loads(sys.argv[2])
link_size = int(sys.argv[3])

fields = {}
for line in text.splitlines():
    if "=" in line:
        key, _, value = line.partition("=")
        fields[key.strip()] = value.strip()

assert fields.get("VAULT_BASE") == "base.rbn", fields
assert fields.get("VAULT_LINKS") == "1", fields
assert fields.get("VAULT_OK", "") == "" or "VAULT_OK" in text.splitlines(), text

assert set(obj) == {"base", "links", "total_bytes"}, obj
assert obj["base"] == "base.rbn", obj
assert len(obj["links"]) == 1, obj
assert obj["links"][0]["path"] == "link.rbn1", obj
assert obj["links"][0]["expert"] == "SUM", obj
assert obj["links"][0]["bytes"] == link_size, obj
assert obj["total_bytes"] == link_size + int(fields["VAULT_TOTAL_BYTES"]) - link_size, obj
assert obj["total_bytes"] > link_size, obj
PY

# Negatif: tanpa BASE.
printf 'VERSION 1\n' > "$TMP/no_base.idx"
if "$RB1" vault "$TMP/no_base.idx" >/dev/null 2>&1; then fail_msg "vault tanpa BASE diterima"; fi

# Negatif: versi salah.
printf 'VERSION 2\nBASE base.rbn\n' > "$V/nover.idx"
if "$RB1" vault "$V/nover.idx" >/dev/null 2>&1; then fail_msg "VERSION 2 diterima"; fi

# Negatif: ukuran LINK tidak cocok.
printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM 1\n' > "$V/size.idx"
if "$RB1" vault "$V/size.idx" >/dev/null 2>&1; then fail_msg "ukuran LINK tidak cocok diterima"; fi

# Negatif: LINK duplikat.
printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM %s\nLINK link.rbn1 SUM %s\n' "$SIZE" "$SIZE" > "$V/dup.idx"
if "$RB1" vault "$V/dup.idx" >/dev/null 2>&1; then fail_msg "LINK duplikat diterima"; fi

# Negatif: berkas hilang.
printf 'VERSION 1\nBASE base.rbn\nLINK hilang.rbn1 SUM %s\n' "$SIZE" > "$V/missing.idx"
if "$RB1" vault "$V/missing.idx" >/dev/null 2>&1; then fail_msg "berkas hilang diterima"; fi

if "$RB1" vault "$V/vault.idx" --nope >/dev/null 2>&1; then fail_msg "opsi tak dikenal diterima"; fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T69 OK"
