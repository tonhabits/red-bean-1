#!/usr/bin/env bash
# Tes penerimaan T51: opsi --log-format pada rb1 serve.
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
fail_msg() { echo "GAGAL T51: $*"; fail=1; }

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

# 1) Default = format teks (tidak berubah).
start_server "$TMP/out1.log" "$TMP/err1.log" || { fail_msg "server default gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null -H 'X-Request-Id: fmt-a' "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 || fail_msg "curl default gagal"
sleep 0.2
stop_server
grep -qE '^REQUEST id=fmt-a method=GET path=/health status=200 duration_ms=[0-9]+\.[0-9]{3}$' "$TMP/err1.log" \
    || fail_msg "default bukan format teks -> $(cat "$TMP/err1.log")"

# 2) --log-format json: satu objek JSON per baris.
start_server "$TMP/out2.log" "$TMP/err2.log" --log-format json || { fail_msg "server json gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null -H 'X-Request-Id: fmt-json' "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 || fail_msg "curl json gagal"
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/tidak-ada" >/dev/null 2>&1 || fail_msg "curl json 404 gagal"
sleep 0.2
stop_server
lines=$(grep -c '^{' "$TMP/err2.log" || true)
[[ "$lines" == "2" ]] || fail_msg "format json harus 2 baris objek -> $lines"
python3 - "$TMP/err2.log" <<'PY' || fail_msg "baris JSON tidak valid"
import json
import sys

rows = [json.loads(line) for line in open(sys.argv[1]) if line.strip()]
assert len(rows) == 2, rows
assert set(rows[0]) == {"id", "method", "path", "status", "duration_ms"}, rows[0]
assert rows[0]["id"] == "fmt-json" and rows[0]["method"] == "GET", rows[0]
assert rows[0]["path"] == "/health" and rows[0]["status"] == 200, rows[0]
assert isinstance(rows[0]["duration_ms"], float), rows[0]
assert rows[1]["status"] == 404, rows[1]
assert rows[1]["id"].startswith("rb1-"), rows[1]
PY

# 3) --log-format text eksplisit sama dengan default.
start_server "$TMP/out3.log" "$TMP/err3.log" --log-format text || { fail_msg "server text gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 || fail_msg "curl text gagal"
sleep 0.2
stop_server
grep -qE '^REQUEST id=rb1-[0-9]+ method=GET path=/health status=200 ' "$TMP/err3.log" \
    || fail_msg "--log-format text bukan format teks"

# 4) --log-format json dengan --log-file menulis JSON ke berkas.
start_server "$TMP/out4.log" "$TMP/err4.log" --log-format json --log-file "$TMP/access.jsonl" \
    || { fail_msg "server json+log-file gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/v1/version" >/dev/null 2>&1 || fail_msg "curl json+file gagal"
sleep 0.2
stop_server
grep -q '"path":"/v1/version"' "$TMP/access.jsonl" || fail_msg "JSON tidak masuk berkas"
stderr_json=$(grep -c '^{' "$TMP/err4.log" || true)
[[ "$stderr_json" == "0" ]] || fail_msg "stderr harus bersih saat --log-file dipakai"

# 5) Nilai format tak dikenal ditolak.
if "$RB1" serve "$MODEL" --port 0 --log-format xml >"$TMP/out5.log" 2>"$TMP/err5.log"; then
    fail_msg "--log-format xml diterima"
fi
grep -q 'Unknown log format' "$TMP/err5.log" || fail_msg "pesan error format tidak sesuai"

# 6) --quiet menang atas --log-format json.
start_server "$TMP/out6.log" "$TMP/err6.log" --quiet --log-format json || { fail_msg "server quiet+json gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 || fail_msg "curl quiet+json gagal"
sleep 0.2
stop_server
quiet_lines=$(wc -l < "$TMP/err6.log")
[[ "$quiet_lines" == "0" ]] || fail_msg "--quiet masih menulis $quiet_lines baris"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T51 OK"
