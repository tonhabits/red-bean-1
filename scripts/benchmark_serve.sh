#!/usr/bin/env bash
# Benchmark latency/throughput rb1 serve (T18).
# Pemakaian: bash scripts/benchmark_serve.sh [model.rbn] [iterations]
# Env opsional: RB1=<bin> OUT=<laporan.md>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
MODEL="${1:-releases/v0.2.0/rb1-v0.2.0-experts15.rbn}"
N="${2:-100}"
OUT="${OUT:-reports/SERVE_BENCH_V2.md}"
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

# Batas request per koneksi dibuat tinggi agar mode keep-alive tidak diputus di tengah run (T44).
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

BASE="http://127.0.0.1:$PORT"
CHAT_BODY='{"model":"rb1","messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}'

# Smoke check before measuring.
CHAT_ONE=$(curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
    --data-binary "$CHAT_BODY" "$BASE/v1/chat/completions")
if ! grep -q 'EXPERT=SUM RESULT=14 ROUTER_MARGIN=1' <<<"$CHAT_ONE"; then
    echo "smoke chat gagal: $CHAT_ONE" >&2
    exit 1
fi

rows_file="$WORK/rows.txt"
: > "$rows_file"

bench() {
    local name="$1"
    local method="$2"
    local path="$3"
    local body="${4:-}"
    local times="$WORK/times.txt"
    : > "$times"

    # Warmup.
    for _ in 1 2 3; do
        if [[ -n "$body" ]]; then
            curl -sS -o /dev/null -X "$method" -H 'Content-Type: application/json' \
                --data-binary "$body" "$BASE$path"
        else
            curl -sS -o /dev/null -X "$method" "$BASE$path"
        fi
    done

    local start end
    start=$(date +%s%N)
    for ((i = 0; i < N; i++)); do
        if [[ -n "$body" ]]; then
            curl -sS -o "$WORK/last_body" -w '%{time_total}\n' \
                -X "$method" -H 'Content-Type: application/json' \
                --data-binary "$body" "$BASE$path" >>"$times"
        else
            curl -sS -o "$WORK/last_body" -w '%{time_total}\n' \
                -X "$method" "$BASE$path" >>"$times"
        fi
    done
    end=$(date +%s%N)

    local p50 p95 avg count elapsed_s rps
    read -r count p50 p95 avg <<<"$(sort -n "$times" | awk '
        { a[NR] = $1; sum += $1 }
        END {
            printf "%d %.2f %.2f %.2f",
                NR,
                a[int((NR - 1) * 0.50) + 1] * 1000,
                a[int((NR - 1) * 0.95) + 1] * 1000,
                (sum / NR) * 1000
        }
    ')"
    elapsed_s=$(awk -v s="$start" -v e="$end" 'BEGIN { printf "%.6f", (e - s) / 1000000000 }')
    rps=$(awk -v n="$count" -v t="$elapsed_s" 'BEGIN { printf "%.2f", n / t }')

    printf '| %s | %s %s | %d | %.2f | %.2f | %.2f | %s | %s |\n' \
        "$name" "$method" "$path" "$count" "$p50" "$p95" "$avg" "$rps" "$elapsed_s" >>"$rows_file"
}

bench "health" GET /health
bench "models" GET /v1/models
bench "chat" POST /v1/chat/completions "$CHAT_BODY"

{
    echo "# Benchmark Latensi/Throughput \`rb1 serve\` v2"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Biner: $RB1 ($(stat -c %s "$RB1") byte)"
    echo "- Model: $MODEL ($(stat -c %s "$MODEL") byte)"
    echo "- Metode: $N request berurutan per endpoint (curl, koneksi baru tiap request), 3 warmup"
    echo
    echo "| Endpoint | Request | N | p50 (ms) | p95 (ms) | avg (ms) | req/detik | total (s) |"
    echo "|---|---|---:|---:|---:|---:|---:|---:|"
    cat "$rows_file"
    echo
    echo "## Catatan"
    echo
    echo "- Server single-threaded (satu koneksi pada satu waktu); klien berurutan, tanpa keep-alive."
    echo "- Latensi termasuk pembukaan koneksi TCP lokal dan pembuatan proses curl (overhead klien)."
    echo "- Angka dihasilkan oleh \`scripts/benchmark_serve.sh\`; tidak ada angka yang ditulis manual."
} > "$OUT"

cat "$OUT"
