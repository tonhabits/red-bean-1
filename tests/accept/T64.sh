#!/usr/bin/env bash
# Tes penerimaan T64: endpoint POST /v1/ask sejajar dengan rb1 ask --json.
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
SERVER_PID=""
cleanup() {
    if [[ -n "$SERVER_PID" ]]; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
    fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T64: $*"; fail=1; }

: > "$TMP/server.out"
: > "$TMP/server.err"
"$RB1" serve "$MODEL" --port 0 >"$TMP/server.out" 2>"$TMP/server.err" &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.out" | head -n 1)
    [[ -n "$PORT" ]] && break
    kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server berhenti sebelum siap"; exit 1; }
    sleep 0.1
done
[[ -n "$PORT" ]] || { fail_msg "server gagal start"; exit 1; }

ask_http() {
    local body="$1"
    curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
        --data-binary "$body" "http://127.0.0.1:$PORT/v1/ask" 2>&1
}

check_pair() {
    local instruction="$1"
    local numbers="$2"
    shift 2
    local cli http
    if [[ $# -gt 0 ]]; then
        cli=$("$RB1" ask "$MODEL" "$instruction" "$numbers" "$@" --json 2>&1) || { fail_msg "ask cli gagal: $instruction"; return; }
    else
        cli=$("$RB1" ask "$MODEL" "$instruction" "$numbers" --json 2>&1) || { fail_msg "ask cli gagal: $instruction"; return; }
    fi
    local decimals=0
    while [[ $# -gt 0 ]]; do
        if [[ "$1" == "--decimals" ]]; then decimals="$2"; shift 2; else shift; fi
    done
    if [[ "$decimals" == "0" ]]; then
        http=$(ask_http "{\"prompt\":\"$instruction | $numbers\"}")
    else
        http=$(ask_http "{\"prompt\":\"$instruction | $numbers\",\"decimals\":$decimals}")
    fi
    python3 - "$cli" "$http" "$instruction" <<'PY' || fail_msg "HTTP vs CLI beda untuk $instruction"
import json
import sys
cli = json.loads(sys.argv[1])
http = json.loads(sys.argv[2])
assert cli == http, (sys.argv[3], cli, http)
PY
}

check_pair "jumlahkan" "2 3 9"
check_pair "terkecil" "55 12 80"
check_pair "mean" "5 9"
check_pair "mean" "5 9" --decimals 2
check_pair "modus" "2 3 3 3 4"
check_pair "tidakada" "1 2"

# Instruksi tak dikenal -> known=false, expert kosong.
unknown=$(ask_http '{"prompt":"xyzzy | 1 2 3"}')
python3 - "$unknown" <<'PY' || fail_msg "instruksi tak dikenal tidak UNKNOWN"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["known"] is False, obj
assert obj["answer"] == "UNKNOWN", obj
PY

# Body tanpa prompt / prompt tidak valid -> 400.
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST "http://127.0.0.1:$PORT/v1/ask" -d '{}' 2>&1) || code="000"
[[ "$code" == "400" ]] || fail_msg "tanpa prompt -> $code (harus 400)"

code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST "http://127.0.0.1:$PORT/v1/ask" -d '{"prompt":"tanpa angka"}' 2>&1) || code="000"
[[ "$code" == "400" ]] || fail_msg "prompt tanpa angka -> $code (harus 400)"

# decimals di luar 0..6 -> 400.
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST "http://127.0.0.1:$PORT/v1/ask" \
    -d '{"prompt":"mean | 5 9","decimals":9}' 2>&1) || code="000"
[[ "$code" == "400" ]] || fail_msg "decimals 9 -> $code (harus 400)"

if [[ $fail -ne 0 ]]; then
    echo "--- server stderr"; cat "$TMP/server.err"
    exit 1
fi
echo "T64 OK"
