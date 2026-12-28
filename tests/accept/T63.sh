#!/usr/bin/env bash
# Tes penerimaan T63: train/upgrade --json sejajar dengan keluaran teks.
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T63: $*"; fail=1; }

# --- train
text=$("$RB1" train data/train.txt data/validation.txt "$TMP/a.rbn" 2>&1) \
    || { fail_msg "train teks gagal"; text=""; }
json=$("$RB1" train data/train.txt data/validation.txt "$TMP/b.rbn" --json 2>&1) \
    || { fail_msg "train json gagal -> $json"; json=""; }

python3 - "$text" "$json" <<'PY' || fail_msg "train teks vs json tidak sejajar"
import json
import re
import sys

text = sys.argv[1]
obj = json.loads(sys.argv[2])

discovered = {}
for line in text.splitlines():
    match = re.match(r"^DISCOVERED (\S+) -> (\S+)$", line)
    if match:
        discovered[match.group(1)] = match.group(2)
assert discovered, text

epochs = None
for line in text.splitlines():
    match = re.match(r"^TRAINING_CONVERGED (\d+) epochs$", line)
    if match:
        epochs = int(match.group(1))
assert epochs is not None, text

assert obj["upgrading"] is False, obj
assert obj["discovered"] == discovered, (obj["discovered"], discovered)
assert obj["epochs"] == epochs, (obj["epochs"], epochs)
assert obj["evaluation"]["total"] > 0, obj
assert obj["evaluation"]["correct"] == obj["evaluation"]["total"], obj
assert obj["features"] > 0 and obj["nonzero_weights"] > 0, obj
PY

cmp "$TMP/a.rbn" "$TMP/b.rbn" || fail_msg "model hasil train teks dan json berbeda"

# --- upgrade
text_up=$("$RB1" upgrade "$MODEL" data/upgrade_train.txt data/upgrade_validation.txt "$TMP/ua.rbn" 2>&1) \
    || { fail_msg "upgrade teks gagal"; text_up=""; }
json_up=$("$RB1" upgrade "$MODEL" data/upgrade_train.txt data/upgrade_validation.txt "$TMP/ub.rbn" --json 2>&1) \
    || { fail_msg "upgrade json gagal -> $json_up"; json_up=""; }

python3 - "$text_up" "$json_up" <<'PY' || fail_msg "upgrade teks vs json tidak sejajar"
import json
import re
import sys

text = sys.argv[1]
obj = json.loads(sys.argv[2])

def block(marker):
    values = {}
    current = None
    for line in text.splitlines():
        if line in ("BASELINE_EVALUATION", "CANDIDATE_EVALUATION"):
            current = line
            continue
        if current and "=" in line:
            key, _, value = line.partition("=")
            values.setdefault(current, {})[key.strip()] = value.strip()
    return values.get(marker, {})

baseline = block("BASELINE_EVALUATION")
candidate = block("CANDIDATE_EVALUATION")

assert obj["upgrading"] is True, obj
assert "baseline" in obj, obj
assert obj["baseline"]["total"] == int(baseline["TOTAL"]), obj
assert obj["baseline"]["correct"] == int(baseline["CORRECT"]), obj
assert obj["baseline"]["unknown"] == int(baseline["UNKNOWN"]), obj
assert obj["evaluation"]["total"] == int(candidate["TOTAL"]), obj
assert obj["evaluation"]["correct"] == int(candidate["CORRECT"]), obj
assert obj["evaluation"]["unknown"] == int(candidate["UNKNOWN"]), obj
PY

cmp "$TMP/ua.rbn" "$TMP/ub.rbn" || fail_msg "model hasil upgrade teks dan json berbeda"

if "$RB1" train data/train.txt data/validation.txt "$TMP/c.rbn" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima (train)"
fi
if "$RB1" upgrade "$MODEL" data/upgrade_train.txt data/upgrade_validation.txt "$TMP/uc.rbn" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima (upgrade)"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T63 OK"
