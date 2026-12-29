#!/usr/bin/env bash
# Tes penerimaan T37: endpoint HTTP GET /v1/version.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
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

fail_msg() { echo "GAGAL T37: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

start_server() {
    local log="$1"; shift
    : >"$log"
    "$RB1" serve "$MODEL" --port 0 "$@" >"$log" 2>&1 &
    SERVER_PID=$!
    PORT=""
    for _ in $(seq 1 300); do
        PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$log" | head -n 1)
        [[ -n "$PORT" ]] && break
        if ! kill -0 "$SERVER_PID" 2>/dev/null; then break; fi
        sleep 0.1
    done
    if [[ -z "$PORT" ]]; then
        fail_msg "server tidak mencetak LISTENING port=..."
        cat "$log" 2>/dev/null || true
        exit 1
    fi
    BASE="http://127.0.0.1:$PORT"
}

stop_server() {
    if [[ -n "$SERVER_PID" ]]; then
        kill -TERM "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
        SERVER_PID=""
    fi
}

version=$("$RB1" version | sed -nE 's/^Red Bean 1 v([0-9.]+)$/\1/p')
if [[ -z "$version" ]]; then fail_msg "rb1 version tidak mencetak versi"; fi

# 1) Tanpa API key.
start_server "$TMP/server1.log"
body=$(curl -sS -m 5 "$BASE/v1/version")
expect_grep "version field" "\"version\":\"$version\"" "$body"
expect_grep "profiles field" '"profiles":\["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"\]' "$body"
expect_grep "experts field" '"experts":15' "$body"
expect_grep "runtime field" '"runtime":"C\+\+20 CPU"' "$body"
stop_server

# 2) Dengan API key: tanpa key 401, dengan key 200.
start_server "$TMP/server2.log" --api-key secret
code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' "$BASE/v1/version" 2>&1) || code="000"
if [[ "$code" != "401" ]]; then fail_msg "version tanpa key harus 401, dapat $code"; fi
code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' -H 'Authorization: Bearer secret' "$BASE/v1/version" 2>&1) || code="000"
if [[ "$code" != "200" ]]; then fail_msg "version dengan key harus 200, dapat $code"; fi
expect_grep "version auth field" "\"version\":\"$version\"" "$(cat "$TMP/body")"
stop_server

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T37 OK"
