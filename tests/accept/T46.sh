#!/usr/bin/env bash
# Tes penerimaan T46: log request terstruktur pada rb1 serve.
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
fail_msg() { echo "GAGAL T46: $*"; fail=1; }

"$RB1" serve "$MODEL" --port 0 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    sleep 0.1
done
[[ -n "$PORT" ]] || { fail_msg "server gagal start"; exit 1; }

curl -sS -o /dev/null -H 'X-Request-Id: log-test-1' "http://127.0.0.1:$PORT/health" || fail_msg "curl health gagal"
curl -sS -o /dev/null "http://127.0.0.1:$PORT/tidak-ada" || fail_msg "curl 404 gagal"
curl -sS -o /dev/null -X POST -H 'Content-Type: application/json' \
    --data-binary '{"model":"rb1","messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}' \
    "http://127.0.0.1:$PORT/v1/chat/completions" || fail_msg "curl chat gagal"

sleep 0.2

line=$(grep -m1 '^REQUEST id=log-test-1 ' "$TMP/server.log" || true)
[[ -n "$line" ]] || fail_msg "log request id client tidak ada"
grep -qE '^REQUEST id=log-test-1 method=GET path=/health status=200 duration_ms=[0-9]+\.[0-9]{3}$' <<<"$line" \
    || fail_msg "format log health -> $line"

grep -qE '^REQUEST id=rb1-[0-9]+ method=GET path=/tidak-ada status=404 duration_ms=[0-9]+\.[0-9]{3}$' "$TMP/server.log" \
    || fail_msg "log 404 tidak sesuai"

grep -qE '^REQUEST id=rb1-[0-9]+ method=POST path=/v1/chat/completions status=200 ' "$TMP/server.log" \
    || fail_msg "log chat tidak sesuai"

count=$(grep -c '^REQUEST ' "$TMP/server.log")
[[ "$count" == "3" ]] || fail_msg "jumlah baris log $count (harus 3)"

if [[ $fail -ne 0 ]]; then
    echo "--- server log"; cat "$TMP/server.log"
    exit 1
fi
echo "T46 OK"
