#!/usr/bin/env bash
# Tes penerimaan T67: opsi --force pada rb1 pack/unpack.
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T67: $*"; fail=1; }

OUT1="$TMP/a.rbn1"
"$RB1" pack "$MODEL" "$OUT1" >/dev/null 2>&1 || { fail_msg "pack pertama gagal"; exit 1; }

# Tanpa --force: menolak menimpa.
if "$RB1" pack "$MODEL" "$OUT1" >"$TMP/out1.txt" 2>"$TMP/err1.txt"; then
    fail_msg "pack menimpa berkas yang ada tanpa --force"
fi
grep -q 'Output already exists' "$TMP/err1.txt" || fail_msg "pesan overwrite berubah: $(cat "$TMP/err1.txt")"

# Dengan --force: menimpa dan hasilnya identik.
"$RB1" pack "$MODEL" "$OUT1" --force >/dev/null 2>&1 || fail_msg "pack --force gagal"
"$RB1" pack "$MODEL" "$TMP/b.rbn1" >/dev/null 2>&1 || fail_msg "pack pembanding gagal"
cmp "$OUT1" "$TMP/b.rbn1" || fail_msg "hasil pack --force berbeda dari pack biasa"

# --force + --json bekerja bersama.
json=$("$RB1" pack "$MODEL" "$OUT1" --force --json 2>&1) || fail_msg "pack --force --json gagal -> $json"
python3 - "$json" "$OUT1" <<'PY' || fail_msg "keluaran pack --force --json tidak valid"
import json
import os
import sys
obj = json.loads(sys.argv[1])
assert obj["packed"] == sys.argv[2], obj
assert obj["bytes"] == os.path.getsize(sys.argv[2]), obj
PY

# unpack: menolak tanpa --force, menimpa dengan --force.
UNP="$TMP/a.rbn"
"$RB1" unpack "$OUT1" "$UNP" >/dev/null 2>&1 || fail_msg "unpack pertama gagal"
if "$RB1" unpack "$OUT1" "$UNP" >/dev/null 2>&1; then
    fail_msg "unpack menimpa berkas yang ada tanpa --force"
fi
"$RB1" unpack "$OUT1" "$UNP" --force >/dev/null 2>&1 || fail_msg "unpack --force gagal"
cmp "$MODEL" "$UNP" || fail_msg "hasil unpack --force tidak identik dengan model asal"

if "$RB1" pack "$MODEL" "$TMP/c.rbn1" --force --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima bersama --force"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T67 OK"
