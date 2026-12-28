#!/usr/bin/env bash
# Tes penerimaan T48: opsi --quiet pada rb1 serve.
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
fail_msg() { echo "GAGAL T48: $*"; fail=1; }

start_server() {
    local out="$1"
    local err="$2"
    shift 2
    "$RB1" serve "$MODEL" --port 0 "$@" >"$out" 2>"$err" &
    SERVER_PID=$!
    PORT=""
    for _ in $(seq 1 100); do
        PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$out" | head -n 1)
        [[ -n "$PORT" ]] && break
        sleep 0.1
    done
    [[ -n "$PORT" ]]
}

stop_server() {
    if [[ -n "$SERVER_PID" ]]; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
        SERVER_PID=""
    fi
}

# 1) Default: log request aktif di stderr.
start_server "$TMP/out1.log" "$TMP/err1.log" || { fail_msg "server default gagal start"; exit 1; }
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -H 'X-Request-Id: quiet-a' "http://127.0.0.1:$PORT/health" 2>&1) || code="000"
[[ "$code" == "200" ]] || fail_msg "health default -> $code"
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/v1/version" 2>&1) || code="000"
[[ "$code" == "200" ]] || fail_msg "version default -> $code"
sleep 0.2
stop_server
count=$(grep -c '^REQUEST ' "$TMP/err1.log" || true)
[[ "$count" == "2" ]] || fail_msg "default harus 2 baris REQUEST -> $count"
grep -q '^REQUEST id=quiet-a method=GET path=/health status=200 ' "$TMP/err1.log" \
    || fail_msg "baris REQUEST default tidak sesuai"

# 2) --quiet: tidak ada baris REQUEST, stdout tetap LISTENING, server tetap melayani.
start_server "$TMP/out2.log" "$TMP/err2.log" --quiet || { fail_msg "server --quiet gagal start"; exit 1; }
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -H 'X-Request-Id: quiet-b' "http://127.0.0.1:$PORT/health" 2>&1) || code="000"
[[ "$code" == "200" ]] || fail_msg "health --quiet -> $code"
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/tidak-ada" 2>&1) || code="000"
[[ "$code" == "404" ]] || fail_msg "404 --quiet -> $code"
body=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/version" 2>&1) || body=""
grep -qF '"experts":15' <<<"$body" || fail_msg "version body --quiet -> $body"
sleep 0.2
stop_server
quiet_count=$(grep -c '^REQUEST ' "$TMP/err2.log" || true)
[[ "$quiet_count" == "0" ]] || fail_msg "--quiet masih menulis $quiet_count baris REQUEST"
grep -qE '^LISTENING port=[0-9]+$' "$TMP/out2.log" || fail_msg "stdout --quiet tidak memuat LISTENING"

# 3) Header observability tetap ada meski --quiet.
start_server "$TMP/out3.log" "$TMP/err3.log" --quiet || { fail_msg "server --quiet (header) gagal start"; exit 1; }
head_out=$(curl -sS -D - -o /dev/null -H 'X-Request-Id: quiet-c' "http://127.0.0.1:$PORT/health" 2>&1) || head_out=""
grep -qE '^X-Request-Id: quiet-c' <<<"$head_out" || fail_msg "--quiet menghapus header X-Request-Id"
stop_server

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T48 OK"
