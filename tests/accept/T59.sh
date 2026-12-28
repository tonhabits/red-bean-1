#!/usr/bin/env bash
# Tes penerimaan T59: rb1 core --json sejajar dengan keluaran teks.
set -uo pipefail

RB1="$1"
MODEL="$2"
fail=0
fail_msg() { echo "GAGAL T59: $*"; fail=1; }

check_pair() {
    local expert="$1"
    local numbers="$2"
    shift 2
    local text json
    text=$("$RB1" core "$expert" "$numbers" "$@" 2>&1) || { fail_msg "core teks $expert gagal -> $text"; return; }
    json=$("$RB1" core "$expert" "$numbers" "$@" --json 2>&1) || { fail_msg "core json $expert gagal -> $json"; return; }

    python3 - "$expert" "$text" "$json" "$@" <<'PY' || fail_msg "core $expert tidak sejajar"
import json
import sys

expert = sys.argv[1]
text = sys.argv[2].strip()
raw = sys.argv[3].strip()
args = sys.argv[4:]

decimals = 0
for i, arg in enumerate(args):
    if arg == "--decimals" and i + 1 < len(args):
        decimals = int(args[i + 1])

obj = json.loads(raw)
assert set(obj) == {"expert", "result", "decimals"}, obj
assert obj["expert"] == expert, obj
assert obj["result"] == text, (obj, text)
assert obj["decimals"] == decimals, obj
PY
}

check_pair SUM "2 3 9"
check_pair MAX "2 3 9"
check_pair MEAN "2 3 9"
check_pair MEAN "2 3 9" --decimals 2
check_pair COUNT "5 10"
check_pair RANK "4 1 7"

if "$RB1" core SUM "2 3 9" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi
if "$RB1" core MEAN "2 3 9" --decimals 9 --json >/dev/null 2>&1; then
    fail_msg "decimals 9 diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T59 OK"
