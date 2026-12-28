#!/usr/bin/env bash
# Tes penerimaan T45: header observability pada rb1 serve.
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
fail_msg() { echo "GAGAL T45: $*"; fail=1; }

"$RB1" serve "$MODEL" --port 0 --idle-timeout 7 --max-requests 5 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 100); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    sleep 0.1
done
[[ -n "$PORT" ]] || { fail_msg "server gagal start"; exit 1; }

head_of() { sed -n '/^\r$/q;p' | tr -d '\r'; }

got=$(curl -sS -D - -o /dev/null -H 'X-Request-Id: abc-123' "http://127.0.0.1:$PORT/health" | head_of) || got=""
grep -qx 'X-Request-Id: abc-123' <<<"$got" || fail_msg "id client tidak diteruskan -> $got"

got=$(curl -sS -D - -o /dev/null -H 'X-Request-Id: bad id!!' "http://127.0.0.1:$PORT/health" | head_of) || got=""
id=$(sed -nE 's/^X-Request-Id: (.*)$/\1/p' <<<"$got")
[[ "$id" =~ ^rb1-[0-9]+$ ]] || fail_msg "id tidak valid tidak diganti otomatis -> $got"

long_id=$(printf 'a%.0s' $(seq 1 65))
got=$(curl -sS -D - -o /dev/null -H "X-Request-Id: $long_id" "http://127.0.0.1:$PORT/health" | head_of) || got=""
id=$(sed -nE 's/^X-Request-Id: (.*)$/\1/p' <<<"$got")
[[ "$id" =~ ^rb1-[0-9]+$ ]] || fail_msg "id 65 karakter harus diganti otomatis -> ${id:0:20}"

reuse_out=$(python3 - "$PORT" <<'PY'
import socket, sys

port = int(sys.argv[1])
sock = socket.create_connection(("127.0.0.1", port), timeout=5)
rows = []
for _ in range(2):
    sock.sendall(b"GET /health HTTP/1.1\r\nHost: x\r\n\r\n")
    data = b""
    while b"\r\n\r\n" not in data:
        chunk = sock.recv(4096)
        if not chunk:
            break
        data += chunk
    head = data.split(b"\r\n\r\n")[0].decode("latin-1").lower()
    keep_alive = "keep-alive: timeout=7, max=5" in head
    has_id = "x-request-id: rb1-" in head
    rows.append(f"{str(keep_alive).lower()}/{str(has_id).lower()}")
sock.close()
print("|".join(rows))
PY
) || reuse_out=""
[[ "$reuse_out" == "true/true|true/true" ]] || fail_msg "header keep-alive/request-id pada koneksi berulang -> $reuse_out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T45 OK"
