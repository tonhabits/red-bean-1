#!/usr/bin/env bash
# Tes penerimaan T13 (server HTTP OpenAI-compatible minimal). Pemakaian: T13.sh <rb1> <model.rbn>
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

fail_msg() {
    echo "GAGAL T13: $*"
    fail=1
}

"$RB1" serve "$MODEL" --port 0 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 100); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        break
    fi
    sleep 0.1
done

if [[ -z "$PORT" ]]; then
    echo "GAGAL T13: server tidak mencetak LISTENING port=..."
    cat "$TMP/server.log" 2>/dev/null || true
    exit 1
fi

BASE="http://127.0.0.1:$PORT"

request() {
    local method="$1"
    local path="$2"
    local body="${3:-}"
    local out
    if [[ -n "$body" ]]; then
        out=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
            -X "$method" -H 'Content-Type: application/json' \
            --data-binary "$body" "$BASE$path" 2>&1) || out="000"
    else
        out=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
            -X "$method" "$BASE$path" 2>&1) || out="000"
    fi
    printf '%s' "$out"
}

expect_status() {
    local desc="$1"
    local expected="$2"
    local actual="$3"
    if [[ "$actual" != "$expected" ]]; then
        fail_msg "$desc: status $actual != $expected ($(cat "$TMP/body" 2>/dev/null))"
    fi
}

expect_body() {
    local desc="$1"
    local pattern="$2"
    if ! grep -qE -- "$pattern" "$TMP/body"; then
        fail_msg "$desc: body tidak cocok /$pattern/ -> $(cat "$TMP/body" 2>/dev/null)"
    fi
}

# 1. GET /health
code=$(request GET /health)
expect_status "/health" 200 "$code"
expect_body "/health" '"status":"ok"'

# 2. GET /v1/models
code=$(request GET /v1/models)
expect_status "/v1/models" 200 "$code"
expect_body "models" '"id":"rb1"'

# 3. Chat completion valid: SUM
code=$(request POST /v1/chat/completions \
    '{"model":"rb1","messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}')
expect_status "chat SUM" 200 "$code"
expect_body "chat SUM" 'EXPERT=SUM RESULT=14 ROUTER_MARGIN=1'
expect_body "chat SUM format" '"object":"chat.completion"'
expect_body "chat SUM finish" '"finish_reason":"stop"'

# 4. Chat completion valid: MAX + system message ignored
code=$(request POST /v1/chat/completions \
    '{"model":"rb1","messages":[{"role":"system","content":"system"},{"role":"user","content":"terbesar | 2 3 9"}]}')
expect_status "chat MAX" 200 "$code"
expect_body "chat MAX" 'EXPERT=MAX RESULT=9 '

# 5. Negasi -> UNKNOWN
code=$(request POST /v1/chat/completions \
    '{"model":"rb1","messages":[{"role":"user","content":"jangan jumlahkan | 2 3 9"}]}')
expect_status "chat UNKNOWN" 200 "$code"
expect_body "chat UNKNOWN" '"content":"UNKNOWN"'

# 6. Format tanpa pemisah pipa: angka di akhir pesan.
code=$(request POST /v1/chat/completions \
    '{"model":"rb1","messages":[{"role":"user","content":"jumlahkan 2 3 9"}]}')
expect_status "chat no-bar" 200 "$code"
expect_body "chat no-bar" 'EXPERT=SUM RESULT=14 '

# 7. JSON rusak -> 400
code=$(request POST /v1/chat/completions 'not json at all')
expect_status "chat bad json" 400 "$code"
expect_body "chat bad json" 'invalid_request_error'

# 8. Tanpa messages -> 400
code=$(request POST /v1/chat/completions '{"model":"rb1"}')
expect_status "chat no messages" 400 "$code"
expect_body "chat no messages" 'invalid_request_error'

# 9. Payload angka rusak -> 400
code=$(request POST /v1/chat/completions \
    '{"model":"rb1","messages":[{"role":"user","content":"jumlahkan | x y"}]}')
expect_status "chat bad payload" 400 "$code"
expect_body "chat bad payload" 'Invalid integer'

# 10. Route asing -> 404 JSON
code=$(request GET /does-not-exist)
expect_status "route asing" 404 "$code"
expect_body "route asing" 'invalid_request_error'

# 11. Server masih hidup setelah semua request buruk.
code=$(request GET /health)
expect_status "health setelah error" 200 "$code"
expect_body "health setelah error" '"status":"ok"'

# 12. Dua request berurutan tetap benar (loop accept).
code=$(request POST /v1/chat/completions \
    '{"model":"rb1","messages":[{"role":"user","content":"terkecil | 5 1 9"}]}')
expect_status "chat kedua" 200 "$code"
expect_body "chat kedua" 'EXPERT=MIN RESULT=1 '

exit $fail
