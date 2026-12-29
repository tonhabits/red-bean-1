#!/usr/bin/env bash
# Tes penerimaan T49: opsi --log-file pada rb1 serve.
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
fail_msg() { echo "GAGAL T49: $*"; fail=1; }

start_server() {
    local out="$1"
    local err="$2"
    shift 2
    "$RB1" serve "$MODEL" --port 0 "$@" >"$out" 2>"$err" &
    SERVER_PID=$!
    PORT=""
    for _ in $(seq 1 300); do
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

# 1) --log-file: baris REQUEST masuk berkas, stderr bersih.
start_server "$TMP/out1.log" "$TMP/err1.log" --log-file "$TMP/access.log" \
    || { fail_msg "server --log-file gagal start"; exit 1; }
for path in /health /v1/version /tidak-ada; do
    code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -H 'X-Request-Id: logfile-1' "http://127.0.0.1:$PORT$path" 2>&1) || code="000"
    [[ "$code" =~ ^(200|404)$ ]] || fail_msg "GET $path -> $code"
done
sleep 0.2
stop_server
[[ -f "$TMP/access.log" ]] || fail_msg "berkas log tidak dibuat"
file_count=$(grep -c '^REQUEST ' "$TMP/access.log" || true)
[[ "$file_count" == "3" ]] || fail_msg "berkas log harus 3 baris -> $file_count"
grep -qE '^REQUEST id=logfile-1 method=GET path=/health status=200 duration_ms=[0-9]+\.[0-9]{3}$' "$TMP/access.log" \
    || fail_msg "format baris berkas log tidak sesuai"
grep -q 'path=/tidak-ada status=404' "$TMP/access.log" || fail_msg "baris 404 tidak tercatat"
stderr_count=$(grep -c '^REQUEST ' "$TMP/err1.log" || true)
[[ "$stderr_count" == "0" ]] || fail_msg "stderr harus bersih saat --log-file dipakai -> $stderr_count"

# 2) --log-file ditambahkan (append), bukan menimpa.
start_server "$TMP/out2.log" "$TMP/err2.log" --log-file "$TMP/access.log" \
    || { fail_msg "server --log-file kedua gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 || fail_msg "curl kedua gagal"
sleep 0.2
stop_server
total=$(grep -c '^REQUEST ' "$TMP/access.log" || true)
[[ "$total" == "4" ]] || fail_msg "append harus menambah baris (total $total, harus 4)"

# 3) --quiet mengalahkan --log-file.
start_server "$TMP/out3.log" "$TMP/err3.log" --quiet --log-file "$TMP/quiet.log" \
    || { fail_msg "server --quiet --log-file gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 || fail_msg "curl quiet gagal"
sleep 0.2
stop_server
quiet_count=$(grep -c '^REQUEST ' "$TMP/quiet.log" 2>/dev/null || true)
[[ "$quiet_count" == "0" ]] || fail_msg "--quiet masih menulis $quiet_count baris ke berkas"

# 4) Path tidak bisa dibuka -> error.
if "$RB1" serve "$MODEL" --port 0 --log-file "$TMP/tidak-ada-dir/access.log" >"$TMP/out4.log" 2>"$TMP/err4.log"; then
    fail_msg "path log tidak valid diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T49 OK"
