#!/usr/bin/env bash
# Benchmark throughput POST /v1/ask pada rb1 serve (T65).
# Pemakaian: bash scripts/benchmark_ask.sh [model.rbn] [requests] [runs]
# Env opsional: RB1=<bin> OUT=<laporan.md>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
MODEL="${1:-releases/v0.20.0/rb1-v0.20.0-experts15.rbn}"
N="${2:-2000}"
RUNS="${3:-3}"
OUT="${OUT:-reports/ASK_BENCH_V1.md}"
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
import json
import socket
import sys
import time

port = int(sys.argv[1])
count = int(sys.argv[2])
runs = int(sys.argv[3])

BODY = b'{"prompt":"jumlahkan | 2 3 9"}'
HEAD = (
    b"POST /v1/ask HTTP/1.1\r\n"
    b"Host: rb1\r\n"
    b"Content-Type: application/json\r\n"
    b"Content-Length: " + str(len(BODY)).encode() + b"\r\n"
)
REQ = HEAD + b"\r\n" + BODY
REQ_CLOSE = (
    b"POST /v1/ask HTTP/1.1\r\n"
    b"Host: rb1\r\n"
    b"Content-Type: application/json\r\n"
    b"Connection: close\r\n"
    b"Content-Length: " + str(len(BODY)).encode() + b"\r\n"
    b"\r\n" + BODY
)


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
    return head, rest[:length]


def run(n):
    start = time.perf_counter()
    sock = socket.create_connection(("127.0.0.1", port), timeout=10)
    try:
        for i in range(n):
            sock.sendall(REQ_CLOSE if i == n - 1 else REQ)
            head, body = read_response(sock)
            if not head.startswith(b"HTTP/1.1 200"):
                raise RuntimeError(head.split(b"\r\n")[0].decode())
            if i == 0:
                obj = json.loads(body)
                if obj.get("expert") != "SUM" or obj.get("result") != "14":
                    raise RuntimeError("jawaban ask tidak sesuai: " + repr(obj))
    finally:
        sock.close()
    return time.perf_counter() - start


times = [run(count) for _ in range(runs)]
best = min(times)
print(f"REQUESTS={count}")
print(f"RUNS={runs}")
print(f"SECONDS=" + ",".join(f"{v:.4f}" for v in times))
print(f"BEST={best:.4f}")
print(f"RPS={count / best:.2f}")
print(f"PER_REQUEST_MS={best / count * 1000:.4f}")
PY

cat "$WORK/result.txt"

{
    echo "# Benchmark throughput POST /v1/ask (T65)"
    echo
    echo "- Tanggal: $(date -u '+%Y-%m-%d %H:%M UTC')"
    echo "- Biner: \`$RB1\` ($(stat -c %s "$RB1") B)"
    echo "- Model: \`$MODEL\` ($(stat -c %s "$MODEL") B)"
    echo "- Prompt tetap \`jumlahkan | 2 3 9\`; satu koneksi keep-alive; $(sed -n 's/^REQUESTS=//p' "$WORK/result.txt") request per run, best of $(sed -n 's/^RUNS=//p' "$WORK/result.txt") run"
    echo
    echo "| Metrik | Nilai |"
    echo "| --- | --- |"
    echo "| req/s | $(sed -n 's/^RPS=//p' "$WORK/result.txt") |"
    echo "| per request | $(sed -n 's/^PER_REQUEST_MS=//p' "$WORK/result.txt") ms |"
    echo
    echo "Catatan: pengukuran loopback satu mesin tanpa kontrol beban; setiap respons divalidasi"
    echo "sekali per run (\`expert=SUM\`, \`result=14\`) agar bukan pengukuran respons error."
} > "$OUT"

echo "LAPORAN=$OUT"
