#!/usr/bin/env bash
# Tes penerimaan T60: rb1 pack/unpack --json sejajar dengan keluaran teks.
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T60: $*"; fail=1; }

text_pack=$("$RB1" pack "$MODEL" "$TMP/x.rbn1" 2>&1) || { fail_msg "pack teks gagal -> $text_pack"; text_pack=""; }
rm -f "$TMP/x.rbn1"
json_pack=$("$RB1" pack "$MODEL" "$TMP/x.rbn1" --json 2>&1) || { fail_msg "pack json gagal -> $json_pack"; json_pack=""; }

python3 - "$text_pack" "$json_pack" "$TMP/x.rbn1" <<'PY' || fail_msg "pack teks vs json tidak sejajar"
import json
import os
import sys

text = sys.argv[1]
raw = sys.argv[2]
target = sys.argv[3]

fields = {}
for line in text.splitlines():
    if "=" in line:
        key, _, value = line.partition("=")
        fields[key.strip()] = value.strip()

obj = json.loads(raw)
assert set(obj) == {"packed", "profile", "bytes"}, obj
assert obj["packed"] == fields["PACKED"], (obj, fields)
assert obj["profile"] == fields["PROFILE"], (obj, fields)
assert obj["bytes"] == os.path.getsize(target), (obj, os.path.getsize(target))
assert obj["bytes"] > 0, obj
PY

text_unpack=$("$RB1" unpack "$TMP/x.rbn1" "$TMP/y.rbn" 2>&1) || { fail_msg "unpack teks gagal -> $text_unpack"; text_unpack=""; }
rm -f "$TMP/y.rbn"
json_unpack=$("$RB1" unpack "$TMP/x.rbn1" "$TMP/y.rbn" --json 2>&1) || { fail_msg "unpack json gagal -> $json_unpack"; json_unpack=""; }

python3 - "$text_unpack" "$json_unpack" "$TMP/y.rbn" <<'PY' || fail_msg "unpack teks vs json tidak sejajar"
import json
import os
import sys

text = sys.argv[1]
raw = sys.argv[2]
target = sys.argv[3]

fields = {}
for line in text.splitlines():
    if "=" in line:
        key, _, value = line.partition("=")
        fields[key.strip()] = value.strip()

obj = json.loads(raw)
assert set(obj) == {"unpacked", "profile", "bytes"}, obj
assert obj["unpacked"] == fields["UNPACKED"], (obj, fields)
assert obj["profile"] == fields["PROFILE"], (obj, fields)
assert obj["bytes"] == os.path.getsize(target), (obj, os.path.getsize(target))
PY

cmp "$MODEL" "$TMP/y.rbn" || fail_msg "unpack hasil JSON tidak identik dengan model asal"

if "$RB1" pack "$MODEL" "$TMP/c.rbn1" --nope >/dev/null 2>&1; then
    fail_msg "pack opsi tak dikenal diterima"
fi
if "$RB1" unpack "$TMP/x.rbn1" "$TMP/c.rbn" --nope >/dev/null 2>&1; then
    fail_msg "unpack opsi tak dikenal diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T60 OK"
