#!/usr/bin/env bash
# Tes penerimaan T61: endpoint GET /v1/lut sejajar dengan rb1 lut --json.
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
fail_msg() { echo "GAGAL T61: $*"; fail=1; }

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

cli=$("$RB1" lut "$MODEL" --json 2>&1) || { fail_msg "lut --json gagal -> $cli"; cli=""; }
http=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/lut" 2>&1) || http=""

python3 - "$cli" "$http" <<'PY' || fail_msg "JSON HTTP dan CLI tidak identik"
import json
import sys

cli_obj = json.loads(sys.argv[1])
http_obj = json.loads(sys.argv[2])
assert cli_obj == http_obj, (cli_obj, http_obj)
assert set(http_obj) == {
    "features", "states", "known", "unknown",
    "per_expert", "table_bytes", "lut6_table", "equivalent",
}, http_obj
assert http_obj["features"] >= 1, http_obj
assert http_obj["states"] == 1 << http_obj["features"], http_obj
assert http_obj["equivalent"] is True, http_obj
PY

# Aturan --api-key juga berlaku untuk /v1/lut.
kill "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

"$RB1" serve "$MODEL" --port 0 --api-key secret >"$TMP/server2.out" 2>"$TMP/server2.err" &
SERVER_PID=$!
PORT2=""
for _ in $(seq 1 300); do
    PORT2=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server2.out" | head -n 1)
    [[ -n "$PORT2" ]] && break
    sleep 0.1
done
[[ -n "$PORT2" ]] || { fail_msg "server ber-api-key gagal start"; exit 1; }

code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT2/v1/lut" 2>&1) || code="000"
[[ "$code" == "401" ]] || fail_msg "tanpa API key -> $code"

code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -H 'Authorization: Bearer secret' \
    "http://127.0.0.1:$PORT2/v1/lut" 2>&1) || code="000"
[[ "$code" == "200" ]] || fail_msg "dengan API key -> $code"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T61 OK"
