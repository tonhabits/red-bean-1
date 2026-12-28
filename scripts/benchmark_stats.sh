#!/usr/bin/env bash
# Benchmark endpoint GET /v1/stats rb1 serve (T54).
# Membandingkan throughput /v1/stats dengan /v1/version pada biner dan run yang sama.
# Pemakaian: bash scripts/benchmark_stats.sh [model.rbn] [requests] [runs]
# Env opsional: RB1=<bin> OUT=<laporan.md>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
MODEL="${1:-releases/v0.17.0/rb1-v0.17.0-experts15.rbn}"
N="${2:-2000}"
RUNS="${3:-3}"
OUT="${OUT:-reports/SERVE_STATS_BENCH_V1.md}"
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
import socket
import sys
import time

port = int(sys.argv[1])
count = int(sys.argv[2])
runs = int(sys.argv[3])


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


def run(path, n):
    req = f"GET {path} HTTP/1.1\r\nHost: rb1\r\n\r\n".encode()
    req_close = (
        f"GET {path} HTTP/1.1\r\nHost: rb1\r\nConnection: close\r\n\r\n"
    ).encode()
    start = time.perf_counter()
    sock = socket.create_connection(("127.0.0.1", port), timeout=10)
    try:
        for i in range(n):
            sock.sendall(req_close if i == n - 1 else req)
            head, body = read_response(sock)
            if not head.startswith(b"HTTP/1.1 200"):
                raise RuntimeError(head.split(b"\r\n")[0].decode())
            if path == "/v1/stats" and b'"requests_total"' not in body:
                raise RuntimeError("body stats tidak sesuai")
    finally:
        sock.close()
    return time.perf_counter() - start


for endpoint, label in (("/v1/version", "VERSION"), ("/v1/stats", "STATS")):
    times = [run(endpoint, count) for _ in range(runs)]
    best = min(times)
    print(f"{label}_ENDPOINT={endpoint}")
    print(f"{label}_SECONDS=" + ",".join(f"{v:.4f}" for v in times))
    print(f"{label}_BEST={best:.4f}")
    print(f"{label}_RPS={count / best:.2f}")
    print(f"{label}_PER_REQUEST_MS={best / count * 1000:.4f}")

print(f"REQUESTS={count}")
print(f"RUNS={runs}")
PY

cat "$WORK/result.txt"

version_rps=$(sed -n 's/^VERSION_RPS=//p' "$WORK/result.txt")
stats_rps=$(sed -n 's/^STATS_RPS=//p' "$WORK/result.txt")
ratio=$(python3 -c "print(f'{float('$stats_rps')/float('$version_rps'):.2f}')")

{
    echo "# Benchmark endpoint stats serve v1 (T54)"
    echo
    echo "- Tanggal: $(date -u '+%Y-%m-%d %H:%M UTC')"
    echo "- Biner: \`$RB1\` ($(stat -c %s "$RB1") B)"
    echo "- Model: \`$MODEL\` ($(stat -c %s "$MODEL") B)"
    echo "- Mode: satu koneksi keep-alive, $(sed -n 's/^REQUESTS=//p' "$WORK/result.txt") request per run, best of $(sed -n 's/^RUNS=//p' "$WORK/result.txt") run"
    echo
    echo "| Endpoint | req/s | per request |"
    echo "| --- | --- | --- |"
    echo "| \`GET /v1/version\` | $(sed -n 's/^VERSION_RPS=//p' "$WORK/result.txt") | $(sed -n 's/^VERSION_PER_REQUEST_MS=//p' "$WORK/result.txt") ms |"
    echo "| \`GET /v1/stats\` | $(sed -n 's/^STATS_RPS=//p' "$WORK/result.txt") | $(sed -n 's/^STATS_PER_REQUEST_MS=//p' "$WORK/result.txt") ms |"
    echo
    echo "Rasio /v1/stats terhadap /v1/version: **${ratio}x** (keduanya diukur pada biner dan run yang sama)."
    echo
    echo "Catatan: pengukuran loopback pada satu mesin tanpa kontrol beban lain; /v1/stats mengembalikan"
    echo "objek lebih besar (counter per status) sehingga selisih kecil dianggap wajar."
} > "$OUT"

echo "LAPORAN=$OUT"
