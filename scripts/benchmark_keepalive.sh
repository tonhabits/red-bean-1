#!/usr/bin/env bash
# Benchmark keep-alive rb1 serve (T43).
# Pemakaian: bash scripts/benchmark_keepalive.sh [model.rbn] [requests] [runs]
# Env opsional: RB1=<bin> OUT=<laporan.md>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
MODEL="${1:-releases/v0.2.0/rb1-v0.2.0-experts15.rbn}"
N="${2:-2000}"
RUNS="${3:-3}"
OUT="${OUT:-reports/KEEPALIVE_BENCH_V1.md}"
WORK="$(mktemp -d)"
SERVER_PID=""

cleanup() {
    if [[ -n "$SERVER_PID" ]]; then
        kill -TERM "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
    fi
    rm -rf "$WORK"
}
trap cleanup EXIT

# Batas request per koneksi harus >= jumlah request agar satu koneksi tidak diputus (T44).
"$RB1" serve "$MODEL" --port 0 --max-requests 1000000 >"$WORK/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 100); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$WORK/server.log" 2>/dev/null | head -n 1 || true)
    [[ -n "$PORT" ]] && break
    sleep 0.1
done

if [[ -z "$PORT" ]]; then
    echo "server tidak mencetak LISTENING port=..." >&2
    cat "$WORK/server.log" >&2 || true
    exit 1
fi

python3 - "$PORT" "$N" "$RUNS" > "$WORK/result.txt" <<'PY'
import socket
import sys
import time

port = int(sys.argv[1])
count = int(sys.argv[2])
runs = int(sys.argv[3])

REQ = b"GET /v1/version HTTP/1.1\r\nHost: rb1\r\n\r\n"
REQ_CLOSE = b"GET /v1/version HTTP/1.1\r\nHost: rb1\r\nConnection: close\r\n\r\n"


def read_response(sock):
    data = b""
    while b"\r\n\r\n" not in data:
        chunk = sock.recv(4096)
        if not chunk:
            raise RuntimeError("koneksi tertutup sebelum header")
        data += chunk
    head, _, rest = data.partition(b"\r\n\r\n")
    length = 0
    for row in head.split(b"\r\n")[1:]:
        name, _, value = row.partition(b":")
        if name.strip().lower() == b"content-length":
            length = int(value.strip())
    while len(rest) < length:
        chunk = sock.recv(4096)
        if not chunk:
            raise RuntimeError("koneksi tertutup sebelum body")
        rest += chunk
    return head


def run_keepalive(n):
    start = time.perf_counter()
    sock = socket.create_connection(("127.0.0.1", port), timeout=10)
    try:
        for i in range(n):
            payload = REQ_CLOSE if i == n - 1 else REQ
            sock.sendall(payload)
            head = read_response(sock)
            if not head.startswith(b"HTTP/1.1 200"):
                raise RuntimeError(head.split(b"\r\n")[0].decode())
    finally:
        sock.close()
    return time.perf_counter() - start


def run_close(n):
    start = time.perf_counter()
    for _ in range(n):
        sock = socket.create_connection(("127.0.0.1", port), timeout=10)
        try:
            sock.sendall(REQ_CLOSE)
            head = read_response(sock)
            if not head.startswith(b"HTTP/1.1 200"):
                raise RuntimeError(head.split(b"\r\n")[0].decode())
        finally:
            sock.close()
    return time.perf_counter() - start


keep = [run_keepalive(count) for _ in range(runs)]
close = [run_close(count) for _ in range(runs)]

best_keep = min(keep)
best_close = min(close)

print(f"REQUESTS={count}")
print(f"RUNS={runs}")
print(f"KEEPALIVE_SECONDS=" + ",".join(f"{v:.4f}" for v in keep))
print(f"CLOSE_SECONDS=" + ",".join(f"{v:.4f}" for v in close))
print(f"KEEPALIVE_BEST={best_keep:.4f}")
print(f"CLOSE_BEST={best_close:.4f}")
print(f"KEEPALIVE_RPS={count / best_keep:.2f}")
print(f"CLOSE_RPS={count / best_close:.2f}")
print(f"KEEPALIVE_P50_MS={best_keep / count * 1000:.4f}")
print(f"CLOSE_P50_MS={best_close / count * 1000:.4f}")
print(f"SPEEDUP={best_close / best_keep:.2f}")
PY

cat "$WORK/result.txt"

{
    echo "# Benchmark keep-alive serve v1 (T43)"
    echo
    echo "- Tanggal: $(date -u '+%Y-%m-%d %H:%M UTC')"
    echo "- Biner: \`$RB1\` ($(stat -c %s "$RB1") B)"
    echo "- Model: \`$MODEL\` ($(stat -c %s "$MODEL") B)"
    echo "- Endpoint: \`GET /v1/version\`; $(sed -n 's/^REQUESTS=//p' "$WORK/result.txt") request, best of $(sed -n 's/^RUNS=//p' "$WORK/result.txt") run"
    echo
    echo "| Mode | Detik (best) | req/s | rata-rata per request |"
    echo "| --- | --- | --- | --- |"
    keep=$(sed -n 's/^KEEPALIVE_BEST=//p' "$WORK/result.txt")
    close=$(sed -n 's/^CLOSE_BEST=//p' "$WORK/result.txt")
    echo "| keep-alive (satu koneksi) | $keep | $(sed -n 's/^KEEPALIVE_RPS=//p' "$WORK/result.txt") | $(sed -n 's/^KEEPALIVE_P50_MS=//p' "$WORK/result.txt") ms |"
    echo "| koneksi baru per request | $close | $(sed -n 's/^CLOSE_RPS=//p' "$WORK/result.txt") | $(sed -n 's/^CLOSE_P50_MS=//p' "$WORK/result.txt") ms |"
    echo
    echo "Rasio keep-alive vs koneksi baru: **$(sed -n 's/^SPEEDUP=//p' "$WORK/result.txt")x** lebih cepat."
    echo
    echo "Catatan: pengukuran loopback pada satu mesin, beban mesin lain tidak dikontrol; kedua mode memakai request dan respons identik."
} > "$OUT"

echo "LAPORAN=$OUT"
