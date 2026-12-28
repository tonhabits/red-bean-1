#!/usr/bin/env bash
# Benchmark biaya logging rb1 serve (T50).
# Mode: default (log ke stderr), --log-file (log ke berkas), --quiet (tanpa log).
# Pemakaian: bash scripts/benchmark_logging.sh [model.rbn] [requests] [runs]
# Env opsional: RB1=<bin> OUT=<laporan.md>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
MODEL="${1:-releases/v0.16.0/rb1-v0.16.0-experts15.rbn}"
N="${2:-2000}"
RUNS="${3:-3}"
OUT="${OUT:-reports/LOG_COST_BENCH_V1.md}"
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

measure() {
    local label="$1"
    shift
    "$RB1" serve "$MODEL" --port 0 --max-requests 1000000 "$@" \
        >"$WORK/out-$label.log" 2>"$WORK/err-$label.log" &
    SERVER_PID=$!
    local port=""
    for _ in $(seq 1 100); do
        port=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$WORK/out-$label.log" 2>/dev/null | head -n 1 || true)
        [[ -n "$port" ]] && break
        sleep 0.1
    done
    if [[ -z "$port" ]]; then
        echo "server mode $label tidak mencetak LISTENING port=..." >&2
        exit 1
    fi
    python3 - "$port" "$N" "$RUNS" >"$WORK/result-$label.txt" <<'PY'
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


def run(n):
    start = time.perf_counter()
    sock = socket.create_connection(("127.0.0.1", port), timeout=10)
    try:
        for i in range(n):
            sock.sendall(REQ_CLOSE if i == n - 1 else REQ)
            head = read_response(sock)
            if not head.startswith(b"HTTP/1.1 200"):
                raise RuntimeError(head.split(b"\r\n")[0].decode())
    finally:
        sock.close()
    return time.perf_counter() - start


times = [run(count) for _ in range(runs)]
best = min(times)
print(f"TIMES=" + ",".join(f"{v:.4f}" for v in times))
print(f"BEST={best:.4f}")
print(f"RPS={count / best:.2f}")
print(f"PER_REQUEST_MS={best / count * 1000:.4f}")
PY
    kill -TERM "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
    SERVER_PID=""
    cat "$WORK/result-$label.txt"
}

echo "== mode quiet"
measure quiet --quiet
echo "== mode log-file"
measure logfile --log-file "$WORK/access.log"
echo "== mode default (stderr)"
measure default

declare -A RPS PER
for label in quiet logfile default; do
    RPS[$label]=$(sed -n 's/^RPS=//p' "$WORK/result-$label.txt")
    PER[$label]=$(sed -n 's/^PER_REQUEST_MS=//p' "$WORK/result-$label.txt")
done

{
    echo "# Benchmark biaya logging serve v1 (T50)"
    echo
    echo "- Tanggal: $(date -u '+%Y-%m-%d %H:%M UTC')"
    echo "- Biner: \`$RB1\` ($(stat -c %s "$RB1") B)"
    echo "- Model: \`$MODEL\` ($(stat -c %s "$MODEL") B)"
    echo "- Endpoint: \`GET /v1/version\` pada satu koneksi keep-alive; $N request, best of $RUNS run"
    echo "- Ketiga mode memakai biner yang sama; hanya tujuan log yang berbeda."
    echo
    echo "| Mode | req/s | per request | relatif ke \`--quiet\` |"
    echo "| --- | --- | --- | --- |"
    q="${RPS[quiet]}"
    for label in quiet logfile default; do
        rps="${RPS[$label]}"
        pct=$(python3 -c "print(f'{(float('$rps')/float('$q')-1)*100:+.1f}%')")
        name="$label"
        [[ "$label" == "logfile" ]] && name="\`--log-file\`"
        [[ "$label" == "default" ]] && name="default (stderr)"
        [[ "$label" == "quiet" ]] && name="\`--quiet\` (tanpa log)"
        echo "| $name | $rps | ${PER[$label]} ms | $pct |"
    done
    echo
    echo "Baris log yang ditulis: mode default menulis $(wc -l < "$WORK/err-default.log") baris ke stderr,"
    echo "mode log-file menulis $(wc -l < "$WORK/access.log") baris ke berkas, mode \`--quiet\` menulis 0 baris."
    echo
    echo "Catatan: pengukuran loopback satu mesin tanpa kontrol beban; selisih di bawah beberapa persen"
    echo "berada dalam derau antar-run."
} > "$OUT"

echo "LAPORAN=$OUT"
cat "$OUT"
