#!/usr/bin/env bash
# Tes penerimaan T21 (C03 di HTTP: field "sentence" pada /v1/chat/completions & /v1/completions).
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
fail_msg() { echo "GAGAL T21: $*"; fail=1; }

"$RB1" serve "$MODEL" --port 0 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then break; fi
    sleep 0.1
done

if [[ -z "$PORT" ]]; then
    echo "GAGAL T21: server tidak mencetak LISTENING port=..."
    cat "$TMP/server.log" 2>/dev/null || true
    exit 1
fi

BASE="http://127.0.0.1:$PORT"

post() {
    local url="$1" body="$2"
    local code
    code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
        -X POST -H 'Content-Type: application/json' \
        --data-binary "$body" "$url" 2>&1) || code="000"
    printf '%s' "$code"
}

expect() {
    local desc="$1" pattern="$2"
    if ! grep -qF -- "$pattern" "$TMP/body"; then
        fail_msg "$desc: body tidak memuat '$pattern' -> $(head -c 400 "$TMP/body" 2>/dev/null)"
    fi
}

code=$(post "$BASE/v1/chat/completions" \
    '{"model":"rb1","messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat status $code"; fi
expect "chat content" '"content":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"'
expect "chat sentence" '"sentence":"jumlah 2+3+9 adalah 14"'

code=$(post "$BASE/v1/completions" \
    '{"model":"rb1","prompt":"jumlahkan | 2 3 9"}')
if [[ "$code" != "200" ]]; then fail_msg "completions status $code"; fi
expect "completions sentence" '"sentence":"jumlah 2+3+9 adalah 14"'

code=$(post "$BASE/v1/chat/completions" \
    '{"model":"rb1","messages":[{"role":"user","content":"jangan jumlahkan | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat negasi status $code"; fi
expect "chat negasi sentence" '"sentence":"UNKNOWN"'

code=$(curl -sS -m 5 -o "$TMP/sse" -w '%{http_code}' \
    -X POST -H 'Content-Type: application/json' \
    --data-binary '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}' \
    "$BASE/v1/chat/completions" 2>&1) || code="000"
if [[ "$code" != "200" ]]; then fail_msg "sse status $code"; fi
if ! grep -qF '"sentence":"jumlah 2+3+9 adalah 14"' "$TMP/sse"; then
    fail_msg "sse sentence tidak ada -> $(head -c 400 "$TMP/sse" 2>/dev/null)"
fi

kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T21 OK"
