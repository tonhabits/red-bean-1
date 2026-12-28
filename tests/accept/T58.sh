#!/usr/bin/env bash
# Tes penerimaan T58: rb1 parse --json sejajar dengan keluaran teks.
set -uo pipefail

RB1="$1"
MODEL="$2"
DATASET="data/experts_v3_validation.txt"
fail=0
fail_msg() { echo "GAGAL T58: $*"; fail=1; }

if [[ ! -f "$DATASET" ]]; then
    fail_msg "dataset tidak ditemukan: $DATASET"
    exit 1
fi

text=$("$RB1" parse "$DATASET" 2>&1) || { fail_msg "parse teks gagal -> $text"; text=""; }
json=$("$RB1" parse "$DATASET" --json 2>&1) || { fail_msg "parse json gagal -> $json"; json=""; }

python3 - "$text" "$json" <<'PY' || fail_msg "nilai teks dan json tidak sejajar"
import json
import re
import sys

text_lines = [line for line in sys.argv[1].splitlines() if line.strip()]
json_lines = [line for line in sys.argv[2].splitlines() if line.strip()]

assert len(text_lines) > 0, "parse teks kosong"
assert len(text_lines) == len(json_lines), (len(text_lines), len(json_lines))

pattern = re.compile(
    r"^RECORD=(\d+) TOKENS=(\S*) IMAGE=(\d) VALUES=(\d+) ROWS=(\d+) "
    r"EXPECTED=(-?\d+) LABEL=(\S+)$"
)

for text_line, json_line in zip(text_lines, json_lines):
    match = pattern.match(text_line)
    assert match, text_line
    raw = json_line.strip()
    obj = json.loads(raw)
    assert set(obj) == {
        "record", "tokens", "image", "values", "rows", "expected", "label"
    }, obj
    assert obj["record"] == int(match.group(1)), (obj, text_line)
    tokens = [t for t in match.group(2).split(",") if t]
    assert obj["tokens"] == tokens, (obj, text_line)
    assert obj["image"] is (match.group(3) == "1"), (obj, text_line)
    assert obj["values"] == int(match.group(4)), (obj, text_line)
    assert obj["rows"] == int(match.group(5)), (obj, text_line)
    assert obj["expected"] == int(match.group(6)), (obj, text_line)
    assert obj["label"] == match.group(7), (obj, text_line)
PY

if "$RB1" parse "$DATASET" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T58 OK"
