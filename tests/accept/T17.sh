#!/usr/bin/env bash
# Tes penerimaan T17 (legacy /v1/completions + batas body + graceful shutdown).
# Pemakaian: T17.sh <rb1> <model.rbn>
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
    echo "GAGAL T17: $*"
    fail=1
}

"$RB1" serve "$MODEL" --port 0 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        break
    fi
    sleep 0.1
done

if [[ -z "$PORT" ]]; then
    echo "GAGAL T17: server tidak mencetak LISTENING port=..."
    cat "$TMP/server.log" 2>/dev/null || true
    exit 1
fi

BASE="http://127.0.0.1:$PORT"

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

# 1. Legacy /v1/completions valid.
code=$(request POST "$BASE/v1/completions" \
    '{"model":"rb1","prompt":"jumlahkan | 2 3 9"}')
expect_status "completions valid" 200 "$code"
expect_body "completions object" '"object":"text_completion"'
expect_body "completions text" '"text":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"'
expect_body "completions finish" '"finish_reason":"stop"'

# 2. Negasi lewat /v1/completions -> UNKNOWN.
code=$(request POST "$BASE/v1/completions" \
    '{"model":"rb1","prompt":"jangan jumlahkan | 2 3 9"}')
expect_status "completions negasi" 200 "$code"
expect_body "completions negasi" '"text":"UNKNOWN"'

# 3. Tanpa prompt -> 400; prompt rusak -> 400.
code=$(request POST "$BASE/v1/completions" '{"model":"rb1"}')
expect_status "completions tanpa prompt" 400 "$code"
expect_body "completions tanpa prompt" 'invalid_request_error'

code=$(request POST "$BASE/v1/completions" \
    '{"model":"rb1","prompt":"jumlahkan | x y"}')
expect_status "completions prompt rusak" 400 "$code"
expect_body "completions prompt rusak" 'Invalid integer'

# 4. Body > 1 MiB -> 413 JSON (uji header Content-Length besar via /dev/tcp).
exec 3<>"/dev/tcp/127.0.0.1/$PORT"
printf 'POST /v1/completions HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Type: application/json\r\nContent-Length: 2000000\r\n\r\n' >&3
timeout 3 cat <&3 >"$TMP/big_resp.txt" 2>/dev/null || true
exec 3>&-
if ! grep -q '^HTTP/1.1 413 Payload Too Large' "$TMP/big_resp.txt"; then
    fail_msg "body terlalu besar: respons bukan 413 -> $(head -c 300 "$TMP/big_resp.txt")"
fi
if ! grep -q '"type":"invalid_request_error"' "$TMP/big_resp.txt"; then
    fail_msg "body terlalu besar: JSON error tidak ada -> $(head -c 400 "$TMP/big_resp.txt")"
fi

# 5. Server tetap hidup setelah request besar.
code=$(request GET "$BASE/health")
expect_status "health setelah 413" 200 "$code"
expect_body "health setelah 413" '"status":"ok"'

# 6. Graceful shutdown saat SIGTERM.
kill -TERM "$SERVER_PID" 2>/dev/null || true
exited=0
for _ in $(seq 1 300); do
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        exited=1
        break
    fi
    sleep 0.1
done
if [[ $exited -ne 1 ]]; then
    fail_msg "server tidak berhenti setelah SIGTERM"
    kill -KILL "$SERVER_PID" 2>/dev/null || true
fi
wait "$SERVER_PID" 2>/dev/null
rc=$?
if [[ $rc -ne 0 ]]; then
    fail_msg "exit code setelah SIGTERM = $rc (harus 0)"
fi
SERVER_PID=""

# 7. Port sudah tertutup setelah shutdown.
code=$(request GET "$BASE/health")
if [[ "$code" != "000" ]]; then
    fail_msg "server masih menjawab setelah shutdown (status $code)"
fi

exit $fail
