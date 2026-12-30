#!/usr/bin/env bash
# Tes penerimaan T62: endpoint POST /v1/stats/reset pada rb1 serve.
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
fail_msg() { echo "GAGAL T62: $*"; fail=1; }

: > "$TMP/server.out"
: > "$TMP/server.err"
"$RB1" serve "$MODEL" --port 0 --max-requests 100 >"$TMP/server.out" 2>"$TMP/server.err" &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.out" | head -n 1)
    [[ -n "$PORT" ]] && break
    kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server berhenti sebelum siap"; exit 1; }
    sleep 0.1
done
[[ -n "$PORT" ]] || { fail_msg "server gagal start"; exit 1; }

curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/health" || fail_msg "health gagal"
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/v1/experts" || fail_msg "experts gagal"

before=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/stats") || before=""
python3 - "$before" <<'PY' || fail_msg "counter awal tidak sesuai"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["requests_total"] == 2, obj
PY

reset=$(curl -sS -m 5 -X POST "http://127.0.0.1:$PORT/v1/stats/reset") || reset=""
python3 - "$reset" <<'PY' || fail_msg "respons reset tidak sesuai"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj == {"reset": True}, obj
PY

after=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/stats") || after=""
python3 - "$after" <<'PY' || fail_msg "counter setelah reset tidak bersih"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["requests_total"] == 1, obj
assert obj["requests_by_status"] == {"200": 1}, obj
assert obj["keep_alive_connections"] == 0, obj
assert obj["uptime_seconds"] >= 0, obj
assert obj["bytes_sent_total"] > 0, obj
PY

# GET pada /v1/stats/reset bukan rute yang ada.
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/v1/stats/reset" 2>&1) || code="000"
[[ "$code" == "404" ]] || fail_msg "GET /v1/stats/reset -> $code (harus 404)"

if [[ $fail -ne 0 ]]; then
    echo "--- server stderr"; cat "$TMP/server.err"
    exit 1
fi
echo "T62 OK"
