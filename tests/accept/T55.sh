#!/usr/bin/env bash
# Tes penerimaan T55: rb1 lut --json sejajar dengan keluaran teks.
set -uo pipefail

RB1="$1"
MODEL="$2"
fail=0
fail_msg() { echo "GAGAL T55: $*"; fail=1; }

text=$("$RB1" lut "$MODEL" 2>&1) || { fail_msg "lut teks gagal -> $text"; text=""; }
json=$("$RB1" lut "$MODEL" --json 2>&1) || { fail_msg "lut json gagal -> $json"; json=""; }

python3 - "$text" "$json" <<'PY' || fail_msg "nilai teks dan json tidak sejajar"
import json
import sys

text = sys.argv[1]
raw = sys.argv[2]

fields = {}
for line in text.splitlines():
    if "=" not in line:
        continue
    key, _, value = line.partition("=")
    fields[key.strip()] = value.strip()

obj = json.loads(raw)
expected_keys = {
    "features", "states", "known", "unknown",
    "per_expert", "table_bytes", "lut6_table", "equivalent",
}
assert set(obj) == expected_keys, obj

assert obj["features"] == int(fields["LUT_FEATURES"]), obj
assert obj["states"] == int(fields["LUT_STATES"]), obj
assert obj["known"] == int(fields["LUT_KNOWN"]), obj
assert obj["unknown"] == int(fields["LUT_UNKNOWN"]), obj
assert obj["table_bytes"] == int(fields["LUT_TABLE_BYTES"]), obj
assert obj["lut6_table"] == int(fields["LUT6_TABLE"]), obj
assert obj["equivalent"] is (fields["LUT_EQUIVALENT"] == "1"), obj

pairs = {}
for item in fields["LUT_PER_EXPERT"].split(","):
    name, _, count = item.partition(":")
    pairs[name] = int(count)

assert obj["per_expert"] == pairs, (obj["per_expert"], pairs)
PY

if "$RB1" lut "$MODEL" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T55 OK"
