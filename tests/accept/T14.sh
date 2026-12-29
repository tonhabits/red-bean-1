#!/usr/bin/env bash
# Tes penerimaan T14 (SSE streaming + API key opsional). Pemakaian: T14.sh <rb1> <model.rbn>
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
PIDS=()
cleanup() {
    for pid in "${PIDS[@]}"; do
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
    done
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0

fail_msg() {
    echo "GAGAL T14: $*"
    fail=1
}

SERVER_PORT=""

start_server() {
    local log="$1"
    shift
    "$RB1" serve "$MODEL" --port 0 "$@" >"$log" 2>&1 &
    local pid=$!
    PIDS+=("$pid")
    local port=""
    for _ in $(seq 1 300); do
        port=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$log" | head -n 1)
        [[ -n "$port" ]] && break
        if ! kill -0 "$pid" 2>/dev/null; then
            break
        fi
        sleep 0.1
    done
    if [[ -z "$port" ]]; then
        fail_msg "server gagal start ($log)"
        return 1
    fi
    SERVER_PORT="$port"
}

request() {
    local method="$1"
    local url="$2"
    local body="${3:-}"
    local out
    if [[ -n "$body" ]]; then
        out=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
            -X "$method" -H 'Content-Type: application/json' \
            --data-binary "$body" "$url" 2>&1) || out="000"
    else
        out=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
            -X "$method" "$url" 2>&1) || out="000"
    fi
    printf '%s' "$out"
}

expect_status() {
    local desc="$1" expected="$2" actual="$3"
    if [[ "$actual" != "$expected" ]]; then
        fail_msg "$desc: status $actual != $expected ($(cat "$TMP/body" 2>/dev/null))"
    fi
}

expect_body() {
    local desc="$1" pattern="$2"
    if ! grep -qE -- "$pattern" "$TMP/body"; then
        fail_msg "$desc: body tidak cocok /$pattern/ -> $(head -c 400 "$TMP/body" 2>/dev/null)"
    fi
}

# --- 1. Server tanpa API key: SSE streaming ---------------------------------
start_server "$TMP/server1.log" || { cat "$TMP/server1.log"; exit 1; }
PORT="$SERVER_PORT"
BASE="http://127.0.0.1:$PORT"

code=$(request POST "$BASE/v1/chat/completions" \
    '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}')
expect_status "SSE status" 200 "$code"
expect_body "SSE chunk object" '"object":"chat.completion.chunk"'
expect_body "SSE content" '"content":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"'
expect_body "SSE finish" '"finish_reason":"stop"'
expect_body "SSE DONE" '^data: \[DONE\]$'

# Header SSE diperiksa dengan -D - terpisah.
hdr=$(curl -sS -m 5 -D - -o /dev/null -X POST -H 'Content-Type: application/json' \
    --data-binary '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"terbesar | 2 3 9"}]}' \
    "$BASE/v1/chat/completions" 2>&1)
if ! grep -qi '^content-type: text/event-stream' <<<"$hdr"; then
    fail_msg "SSE content-type -> $hdr"
fi

# Non-stream tetap bekerja.
code=$(request POST "$BASE/v1/chat/completions" \
    '{"model":"rb1","messages":[{"role":"user","content":"terkecil | 5 1 9"}]}')
expect_status "non-stream status" 200 "$code"
expect_body "non-stream content" '"content":"EXPERT=MIN RESULT=1 ROUTER_MARGIN=1"'
expect_body "non-stream object" '"object":"chat.completion"'

# --- 2. Server dengan --api-key ---------------------------------------------
start_server "$TMP/server2.log" --api-key testkey123 || { cat "$TMP/server2.log"; exit 1; }
PORT2="$SERVER_PORT"
BASE2="http://127.0.0.1:$PORT2"

# /health tetap terbuka tanpa key.
code=$(request GET "$BASE2/health")
expect_status "health tanpa key" 200 "$code"
expect_body "health tanpa key" '"status":"ok"'

# /v1/models tanpa key -> 401.
code=$(request GET "$BASE2/v1/models")
expect_status "models tanpa key" 401 "$code"
expect_body "models tanpa key" 'invalid_request_error'

# /v1/models dengan key benar -> 200.
code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
    -H 'Authorization: Bearer testkey123' "$BASE2/v1/models")
expect_status "models dengan key" 200 "$code"
expect_body "models dengan key" '"id":"rb1"'

# Key salah -> 401.
code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
    -H 'Authorization: Bearer wrongkey' "$BASE2/v1/models")
expect_status "models key salah" 401 "$code"

# Chat tanpa key -> 401; dengan key -> 200 + SSE.
code=$(request POST "$BASE2/v1/chat/completions" \
    '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}')
expect_status "chat tanpa key" 401 "$code"

code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
    -X POST -H 'Content-Type: application/json' \
    -H 'Authorization: Bearer testkey123' \
    --data-binary '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"energi | 3 4"}]}' \
    "$BASE2/v1/chat/completions")
expect_status "chat dengan key" 200 "$code"
expect_body "chat dengan key SSE" '"content":"EXPERT=SQUARE_SUM RESULT=25 ROUTER_MARGIN=1"'
expect_body "chat dengan key DONE" '^data: \[DONE\]$'

exit $fail
