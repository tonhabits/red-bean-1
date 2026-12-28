#!/usr/bin/env bash
# Tes penerimaan T42: keep-alive HTTP/1.1 pada rb1 serve.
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
fail_msg() { echo "GAGAL T42: $*"; fail=1; }

"$RB1" serve "$MODEL" --port 0 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 100); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    sleep 0.1
done
[[ -n "$PORT" ]] || { fail_msg "server gagal start"; exit 1; }

reuse_out=$(python3 - "$PORT" <<'PY'
import socket, sys

port = int(sys.argv[1])
requests = [
    "GET /health HTTP/1.1\r\nHost: x\r\n\r\n",
    "GET /v1/version HTTP/1.1\r\nHost: x\r\n\r\n",
    "GET /v1/models HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n",
]
sock = socket.create_connection(("127.0.0.1", port), timeout=5)
lines = []
for payload in requests:
    sock.sendall(payload.encode())
    data = b""
    while b"\r\n\r\n" not in data:
        chunk = sock.recv(4096)
        if not chunk:
            break
        data += chunk
    head, _, rest = data.partition(b"\r\n\r\n")
    header_text = head.decode("latin-1")
    length = 0
    keep = False
    for row in header_text.split("\r\n")[1:]:
        name, _, value = row.partition(":")
        name = name.strip().lower()
        value = value.strip()
        if name == "content-length":
            length = int(value)
        if name == "connection":
            keep = value.lower() == "keep-alive"
    while len(rest) < length:
        chunk = sock.recv(4096)
        if not chunk:
            break
        rest += chunk
    status = header_text.split("\r\n")[0]
    lines.append(f"{status} keep={str(keep).lower()} body={str(len(rest) > 0).lower()}")
sock.close()
print("|".join(lines))
PY
) || reuse_out=""

expected="HTTP/1.1 200 OK keep=true body=true|HTTP/1.1 200 OK keep=true body=true|HTTP/1.1 200 OK keep=false body=true"
[[ "$reuse_out" == "$expected" ]] || fail_msg "reuse tiga request pada satu koneksi -> $reuse_out"

close_out=$(python3 - "$PORT" <<'PY'
import socket, sys

port = int(sys.argv[1])
sock = socket.create_connection(("127.0.0.1", port), timeout=5)
sock.sendall(b"GET /health HTTP/1.0\r\n\r\n")
data = b""
while True:
    chunk = sock.recv(4096)
    if not chunk:
        break
    data += chunk
sock.close()
head = data.split(b"\r\n\r\n")[0].decode("latin-1")
keep = "connection: keep-alive" in head.lower()
print(f"keep={str(keep).lower()} closed=true")
PY
) || close_out=""
[[ "$close_out" == "keep=false closed=true" ]] || fail_msg "HTTP/1.0 harus menutup koneksi -> $close_out"

# Request tanpa Connection pada HTTP/1.1 tetap dijawab 404 tanpa menggantung.
notfound=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' "http://127.0.0.1:$PORT/tidak-ada" 2>&1) || notfound="000"
[[ "$notfound" == "404" ]] || fail_msg "404 -> $notfound"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T42 OK"
