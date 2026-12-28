#!/usr/bin/env bash
# Tes penerimaan T57: rb1 fuzz --json sejajar dengan keluaran teks.
set -uo pipefail

RB1="$1"
MODEL="$2"
fail=0
fail_msg() { echo "GAGAL T57: $*"; fail=1; }

text=$("$RB1" fuzz "$MODEL" 2>&1) || { fail_msg "fuzz teks gagal -> $text"; text=""; }
json=$("$RB1" fuzz "$MODEL" --json 2>&1) || { fail_msg "fuzz json gagal -> $json"; json=""; }

python3 - "$text" "$json" <<'PY' || fail_msg "nilai teks dan json tidak sejajar"
import json
import re
import sys

text = sys.argv[1].strip()
raw = sys.argv[2].strip()

match = re.match(
    r"^FUZZ_OK mutations=(\d+) accepted=(\d+) rejected=(\d+)$", text
)
assert match, text

obj = json.loads(raw)
assert set(obj) == {"ok", "mutations", "accepted", "rejected"}, obj
assert obj["ok"] is True, obj
assert obj["mutations"] == int(match.group(1)), (obj, text)
assert obj["accepted"] == int(match.group(2)), (obj, text)
assert obj["rejected"] == int(match.group(3)), (obj, text)
assert obj["mutations"] == obj["accepted"] + obj["rejected"], obj
assert obj["mutations"] > 0, obj
PY

if "$RB1" fuzz "$MODEL" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T57 OK"
