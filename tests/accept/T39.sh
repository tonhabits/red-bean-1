#!/usr/bin/env bash
# Tes penerimaan T39: HTTP GET /v1/experts (daftar 15 expert + jumlah).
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
fail_msg() { echo "GAGAL T39: $*"; fail=1; }

"$RB1" serve "$MODEL" --port 0 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 100); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then break; fi
    sleep 0.1
done

if [[ -z "$PORT" ]]; then
    echo "GAGAL T39: server tidak mencetak LISTENING port=..."
    cat "$TMP/server.log" 2>/dev/null || true
    exit 1
fi

BASE="http://127.0.0.1:$PORT"

code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' "$BASE/v1/experts" 2>&1) || code="000"
[[ "$code" == "200" ]] || fail_msg "status $code"
grep -qF '"experts":["SUM","MIN","MAX","COUNT","RANGE","SQUARE_SUM"' "$TMP/body" || fail_msg "urutan expert -> $(head -c 300 "$TMP/body")"
grep -qF '"expert_15"' "$TMP/body" && fail_msg "expert berlebih"
grep -qF '"count":15' "$TMP/body" || fail_msg "count -> $(head -c 300 "$TMP/body")"
grep -qF '"LCM"' "$TMP/body" || fail_msg "LCM tidak ada -> $(head -c 300 "$TMP/body")"

# Menghormati --api-key: tanpa key harus 401 saat key diset.
kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
"$RB1" serve "$MODEL" --port 0 --api-key secret >"$TMP/server2.log" 2>&1 &
SERVER_PID=$!
PORT2=""
for _ in $(seq 1 100); do
    PORT2=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server2.log" | head -n 1)
    [[ -n "$PORT2" ]] && break
    sleep 0.1
done
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT2/v1/experts" 2>&1) || code="000"
[[ "$code" == "401" ]] || fail_msg "tanpa key harus 401, dapat $code"
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -H 'Authorization: Bearer secret' "http://127.0.0.1:$PORT2/v1/experts" 2>&1) || code="000"
[[ "$code" == "200" ]] || fail_msg "dengan key harus 200, dapat $code"

kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T39 OK"
