#!/usr/bin/env bash
# Tes penerimaan T44: batas koneksi keep-alive pada rb1 serve.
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
fail_msg() { echo "GAGAL T44: $*"; fail=1; }

start_server() {
    local log="$1"
    shift
    "$RB1" serve "$MODEL" --port 0 "$@" >"$log" 2>&1 &
    SERVER_PID=$!
    PORT=""
    for _ in $(seq 1 300); do
        PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$log" | head -n 1)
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

# 1) Batas jumlah request per koneksi menutup socket.
start_server "$TMP/limit.log" --max-requests 3 || { fail_msg "server gagal start (max-requests)"; exit 1; }
limit_out=$(python3 - "$PORT" <<'PY'
import socket, sys

port = int(sys.argv[1])
sock = socket.create_connection(("127.0.0.1", port), timeout=5)
served = 0
closed = False
for _ in range(10):
    try:
        sock.sendall(b"GET /health HTTP/1.1\r\nHost: x\r\n\r\n")
        data = b""
        while b"\r\n\r\n" not in data:
            chunk = sock.recv(4096)
            if not chunk:
                closed = True
                break
            data += chunk
        if closed:
            break
        served += 1
    except OSError:
        closed = True
        break
sock.close()
print(f"served={served} closed={str(closed).lower()}")
PY
) || limit_out=""
stop_server
[[ "$limit_out" == "served=3 closed=true" ]] || fail_msg "batas 3 request -> $limit_out"

# 2) Idle timeout menutup koneksi yang diam.
start_server "$TMP/idle.log" --idle-timeout 1 || { fail_msg "server gagal start (idle)"; exit 1; }
idle_out=$(python3 - "$PORT" <<'PY'
import socket, sys, time

port = int(sys.argv[1])
sock = socket.create_connection(("127.0.0.1", port), timeout=10)
sock.sendall(b"GET /health HTTP/1.1\r\nHost: x\r\n\r\n")
data = b""
while b"\r\n\r\n" not in data:
    data += sock.recv(4096)
start = time.time()
closed = False
while time.time() - start < 8:
    try:
        sock.sendall(b"GET /health HTTP/1.1\r\nHost: x\r\n\r\n")
    except OSError:
        closed = True
        break
    try:
        sock.settimeout(5)
        chunk = sock.recv(4096)
        if not chunk:
            closed = True
            break
    except OSError:
        closed = True
        break
    time.sleep(2.0)
sock.close()
print(f"closed={str(closed).lower()}")
PY
) || idle_out=""
stop_server
[[ "$idle_out" == "closed=true" ]] || fail_msg "idle timeout 1 detik -> $idle_out"

# 3) Opsi tidak valid ditolak.
if "$RB1" serve "$MODEL" --port 0 --idle-timeout 0 >/dev/null 2>&1; then
    fail_msg "idle-timeout 0 diterima"
fi
if "$RB1" serve "$MODEL" --port 0 --max-requests 0 >/dev/null 2>&1; then
    fail_msg "max-requests 0 diterima"
fi

# 4) Default: koneksi tetap hidup untuk beberapa request berurutan.
start_server "$TMP/default.log" || { fail_msg "server gagal start (default)"; exit 1; }
default_out=$(python3 - "$PORT" <<'PY'
import socket, sys

port = int(sys.argv[1])
sock = socket.create_connection(("127.0.0.1", port), timeout=5)
served = 0
for _ in range(5):
    sock.sendall(b"GET /health HTTP/1.1\r\nHost: x\r\n\r\n")
    data = b""
    while b"\r\n\r\n" not in data:
        chunk = sock.recv(4096)
        if not chunk:
            break
        data += chunk
    if b"200 OK" in data:
        served += 1
sock.close()
print(f"served={served}")
PY
) || default_out=""
stop_server
[[ "$default_out" == "served=5" ]] || fail_msg "default 5 request -> $default_out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T44 OK"
