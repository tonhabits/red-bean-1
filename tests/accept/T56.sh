#!/usr/bin/env bash
# Tes penerimaan T56: rb1 bench --json sejajar dengan keluaran teks.
set -uo pipefail

RB1="$1"
MODEL="$2"
fail=0
fail_msg() { echo "GAGAL T56: $*"; fail=1; }

text=$("$RB1" bench "$MODEL" 1 2>&1) || { fail_msg "bench teks gagal -> $text"; text=""; }
json=$("$RB1" bench "$MODEL" 1 --json 2>&1) || { fail_msg "bench json gagal -> $json"; json=""; }
json2=$("$RB1" bench "$MODEL" --json 1 2>&1) || { fail_msg "bench --json sebelum iterasi gagal -> $json2"; json2=""; }

python3 - "$text" "$json" <<'PY' || fail_msg "struktur teks dan json tidak sejajar"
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
expected = {
    "uses_popcount", "queries", "iterations",
    "instr_loop_ns", "instr_popcount_ns", "instr_speedup",
    "core_loop_ns", "core_popcount_ns", "core_speedup",
    "scores_identical", "predictions_identical",
}
assert set(obj) == expected, obj

assert obj["uses_popcount"] is (fields["BENCH_USES_POPCOUNT"] == "1"), obj
assert obj["queries"] == int(fields["BENCH_QUERIES"]), obj
assert obj["iterations"] == int(fields["BENCH_ITERATIONS"]), obj
assert obj["queries"] == 7, obj
assert obj["iterations"] == 1, obj
assert obj["scores_identical"] is (fields["SCORES_IDENTICAL"] == "1"), obj
assert obj["predictions_identical"] is (fields["PREDICTIONS_IDENTICAL"] == "1"), obj
for key in ("instr_loop_ns", "instr_popcount_ns", "instr_speedup",
            "core_loop_ns", "core_popcount_ns", "core_speedup"):
    assert isinstance(obj[key], (int, float)), (key, obj[key])
    assert obj[key] >= 0, (key, obj[key])
PY

python3 - "$json2" <<'PY' || fail_msg "urutan --json sebelum iterasi tidak menghasilkan objek yang sama"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["iterations"] == 1, obj
assert obj["queries"] == 7, obj
PY

if "$RB1" bench "$MODEL" 1 --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi
if "$RB1" bench "$MODEL" 0 >/dev/null 2>&1; then
    fail_msg "iterasi 0 diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T56 OK"
