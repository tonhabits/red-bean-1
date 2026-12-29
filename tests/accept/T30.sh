#!/usr/bin/env bash
# Tes penerimaan T30: endpoint HTTP POST /v1/explain.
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

fail_msg() { echo "GAGAL T30: $*"; fail=1; }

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

post() {
    local url="$1" body="$2"
    local code
    code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
        -X POST -H 'Content-Type: application/json' \
        --data-binary "$body" "$url" 2>&1) || code="000"
    printf '%s' "$code"
}

# 1) Server dengan --synonyms sebagai default.
start_server "$TMP/server1.log" --synonyms

code=$(post "$BASE/v1/explain" '{"prompt":"tambah | 2 3 9"}')
if [[ "$code" != "200" ]]; then fail_msg "explain synonyms status $code"; fi
body=$(cat "$TMP/body")
expect_grep "explain token" '"token":"tambah","normalized":"tambah","feature":"jumlahkan"' "$body"
expect_grep "explain features" '"features":\["jumlahkan"\]' "$body"
expect_grep "explain scores" '"scores":\{"SUM":1,"MIN":-1,.*"RANK":0\}' "$body"
expect_grep "explain decision" '"expert":"SUM","margin":1,"known":true' "$body"

code=$(post "$BASE/v1/explain" '{"prompt":"tambah | 2 3 9","synonyms":false}')
if [[ "$code" != "200" ]]; then fail_msg "explain synonyms false status $code"; fi
body=$(cat "$TMP/body")
expect_grep "explain synonyms false feature" '"feature":""' "$body"
expect_grep "explain synonyms false features" '"features":\[\]' "$body"
expect_grep "explain synonyms false decision" '"expert":"","margin":0,"known":false' "$body"

code=$(post "$BASE/v1/explain" '{"prompt":"jumlahan | 2 3 9","fuzzy":true}')
if [[ "$code" != "200" ]]; then fail_msg "explain fuzzy status $code"; fi
body=$(cat "$TMP/body")
expect_grep "explain fuzzy feature" '"token":"jumlahan","normalized":"jumlahan","feature":"jumlahkan"' "$body"
expect_grep "explain fuzzy decision" '"expert":"SUM","margin":1,"known":true' "$body"

code=$(post "$BASE/v1/explain" '{"prompt":"jangan jumlahkan | 2 3 9"}')
if [[ "$code" != "200" ]]; then fail_msg "explain negasi status $code"; fi
expect_grep "explain negasi" '"expert":"","margin":0,"known":false' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/explain" '{"prompt":"jumlahkan terbesar | 2 3 9"}')
if [[ "$code" != "200" ]]; then fail_msg "explain konflik status $code"; fi
expect_grep "explain konflik" '"expert":"","margin":0,"known":false' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/explain" '{"prompt":"invalid"}')
if [[ "$code" != "400" ]]; then fail_msg "explain prompt invalid status $code"; fi
expect_grep "explain prompt invalid error" '"error"' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/explain" '{}')
if [[ "$code" != "400" ]]; then fail_msg "explain missing prompt status $code"; fi
expect_grep "explain missing prompt error" '"error"' "$(cat "$TMP/body")"

stop_server

# 2) Server default tanpa --synonyms; override per request.
start_server "$TMP/server2.log"

code=$(post "$BASE/v1/explain" '{"prompt":"tambah | 2 3 9"}')
if [[ "$code" != "200" ]]; then fail_msg "explain default status $code"; fi
expect_grep "explain default unknown" '"expert":"","margin":0,"known":false' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/explain" '{"prompt":"tambah | 2 3 9","synonyms":true}')
if [[ "$code" != "200" ]]; then fail_msg "explain override status $code"; fi
expect_grep "explain override" '"expert":"SUM","margin":1,"known":true' "$(cat "$TMP/body")"

stop_server

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T30 OK"
