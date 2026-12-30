#!/usr/bin/env bash
# Tes penerimaan T53: endpoint GET /v1/stats pada rb1 serve.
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
fail_msg() { echo "GAGAL T53: $*"; fail=1; }

: > "$TMP/server.out"
: > "$TMP/server.err"
"$RB1" serve "$MODEL" --port 0 --max-requests 100 >"$TMP/server.out" 2>"$TMP/server.err" &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.out" | head -n 1)
    [[ -n "$PORT" ]] && break
    kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server berhenti sebelum siap"; exit 1; }
    sleep 0.1
done
[[ -n "$PORT" ]] || { fail_msg "server gagal start"; exit 1; }

curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/health" || fail_msg "health gagal"
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/no-such-route" || fail_msg "404 gagal"
curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/v1/experts" || fail_msg "experts gagal"

stats=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/stats") || stats=""
python3 - "$stats" <<'PY' || fail_msg "stats JSON/schema/counters invalid"
import json
import sys

obj = json.loads(sys.argv[1])
assert set(obj) == {
    "uptime_seconds", "requests_total", "requests_by_status",
    "bytes_sent_total", "keep_alive_connections"
}, obj
assert isinstance(obj["uptime_seconds"], int) and obj["uptime_seconds"] >= 0, obj
assert obj["requests_total"] == 3, obj
assert obj["requests_by_status"] == {"200": 2, "404": 1}, obj
assert obj["bytes_sent_total"] > 0, obj
assert obj["keep_alive_connections"] == 0, obj
PY

stats2=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/stats") || stats2=""
python3 - "$stats2" <<'PY' || fail_msg "counter tidak naik pada request stats"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["requests_total"] == 4, obj
assert obj["requests_by_status"].get("200") == 3, obj
assert obj["requests_by_status"].get("404") == 1, obj
PY

python3 - "$PORT" <<'PY' || fail_msg "stats pada koneksi keep-alive tidak sesuai"
import json
import socket
import sys

port = int(sys.argv[1])
s = socket.create_connection(("127.0.0.1", port), timeout=5)
s.settimeout(5)


def exchange(path, close=False):
    request = (
        f"GET {path} HTTP/1.1\r\nHost: test\r\n"
        f"Connection: {'close' if close else 'keep-alive'}\r\n\r\n"
    )
    s.sendall(request.encode())
    data = b""
    while b"\r\n\r\n" not in data:
        data += s.recv(4096)
    head, _, body = data.partition(b"\r\n\r\n")
    length = next(
        int(line.split(b":", 1)[1])
        for line in head.split(b"\r\n")
        if line.lower().startswith(b"content-length:")
    )
    while len(body) < length:
        body += s.recv(4096)
    return json.loads(body[:length]) if path == "/v1/stats" else None


exchange("/health")
obj = exchange("/v1/stats", close=True)
s.close()
assert obj["requests_total"] == 6, obj
assert obj["keep_alive_connections"] == 0, obj
PY

stats3=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/stats") || stats3=""
python3 - "$stats3" <<'PY' || fail_msg "koneksi keep-alive selesai tidak tercatat"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["requests_total"] == 7, obj
assert obj["requests_by_status"].get("200") == 6, obj
assert obj["requests_by_status"].get("404") == 1, obj
assert obj["keep_alive_connections"] == 1, obj
PY

if [[ $fail -ne 0 ]]; then
    echo "--- server stdout"; cat "$TMP/server.out"
    echo "--- server stderr"; cat "$TMP/server.err"
    exit 1
fi
echo "T53 OK"
