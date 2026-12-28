#!/usr/bin/env bash
# Tes penerimaan T24: format keluaran desimal (--decimals N) untuk CLI, stream, core, HTTP/SSE.
set -uo pipefail

RB1="$1"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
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

fail_msg() { echo "GAGAL T24: $*"; fail=1; }

expect_ok() {
    local desc="$1"; shift
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then fail_msg "$desc (exit $rc) -> $out"; return 1; fi
    printf '%s\n' "$out"
}

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

# 1) Default tetap integer (tanpa regresi).
out=$(expect_ok "mean default" "$RB1" ask "$MODEL" mean "1 2")
expect_grep "mean default" '^EXPERT=MEAN RESULT=1 ' "$out"

# 2) --decimals pada ask + kalimat.
out=$(expect_ok "mean d2" "$RB1" ask "$MODEL" mean "1 2" --decimals 2 --sentence)
expect_grep "mean d2" 'EXPERT=MEAN RESULT=1\.50 ' "$out"
expect_grep "kalimat mean d2" 'SENTENCE=rata-rata data 1, 2 adalah 1\.50' "$out"

out=$(expect_ok "urutan opsi" "$RB1" ask "$MODEL" mean "1 2" --sentence --decimals 2)
expect_grep "urutan opsi" 'RESULT=1\.50 ' "$out"

out=$(expect_ok "mean negatif" "$RB1" ask "$MODEL" mean "-1 -2" --decimals 2)
expect_grep "mean negatif" 'RESULT=-1\.50 ' "$out"

out=$(expect_ok "median d1" "$RB1" ask "$MODEL" median "1 2" --decimals 1 --sentence)
expect_grep "median d1" 'RESULT=1\.5 ' "$out"
expect_grep "kalimat median d1" 'SENTENCE=median data 1, 2 adalah 1\.5' "$out"

out=$(expect_ok "median ganjil" "$RB1" ask "$MODEL" median "1 2 3" --decimals 2)
expect_grep "median ganjil" 'RESULT=2\.00 ' "$out"

out=$(expect_ok "sum d2" "$RB1" ask "$MODEL" jumlahkan "2 3" --decimals 2 --sentence)
expect_grep "sum d2" 'RESULT=5\.00 ' "$out"
expect_grep "kalimat sum d2" 'SENTENCE=jumlah 2\+3 adalah 5\.00' "$out"

out=$(expect_ok "persen d2" "$RB1" ask "$MODEL" persen "1 4" --decimals 2 --sentence)
expect_grep "persen d2" 'RESULT=25\.00 ' "$out"
expect_grep "kalimat persen d2" 'SENTENCE=persentase 1 dari 4 adalah 25\.00%' "$out"

out=$(expect_ok "decimals 0" "$RB1" ask "$MODEL" mean "1 2" --decimals 0)
expect_grep "decimals 0" 'RESULT=1 ' "$out"

# 3) Batas dan overflow.
out=$("$RB1" ask "$MODEL" mean "1 2" --decimals 7 2>&1) || true
expect_grep "decimals di luar batas" 'Invalid decimals \(0\.\.6\)' "$out"

out=$("$RB1" ask "$MODEL" jumlahkan "1000000000000 1000000000000 1000000000000 1000000000000 1000000000000 1000000000000 1000000000000 1000000000000 1000000000000 1000000000000" --decimals 6 2>&1) || true
expect_grep "overflow format" 'Decimal formatting overflow' "$out"

# 4) stream dan core.
out=$(printf 'mean | 1 2\njumlahkan | 2 3\n' | "$RB1" stream "$MODEL" --decimals 2 2>&1)
expect_grep "stream mean" 'EXPERT=MEAN RESULT=1\.50 ' "$out"
expect_grep "stream sum" 'EXPERT=SUM RESULT=5\.00 ' "$out"

out=$(expect_ok "core mean d2" "$RB1" core MEAN "1 2" --decimals 2)
expect_grep "core mean d2" '^1\.50$' "$out"

# 5) HTTP: default server --decimals, override per request, error 400, SSE.
"$RB1" serve "$MODEL" --port 0 --decimals 2 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 100); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then break; fi
    sleep 0.1
done

if [[ -z "$PORT" ]]; then
    fail_msg "server tidak mencetak LISTENING port=..."
    cat "$TMP/server.log" 2>/dev/null || true
    exit 1
fi

BASE="http://127.0.0.1:$PORT"

post() {
    local url="$1" body="$2"
    local code
    code=$(curl -sS -m 5 -o "$TMP/body" -w '%{http_code}' \
        -X POST -H 'Content-Type: application/json' \
        --data-binary "$body" "$url" 2>&1) || code="000"
    printf '%s' "$code"
}

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"mean | 1 2"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat default status $code"; fi
expect_grep "chat default d2" 'RESULT=1\.50 ' "$(cat "$TMP/body")"
expect_grep "chat default sentence" '"sentence":"rata-rata data 1, 2 adalah 1\.50"' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","decimals":3,"messages":[{"role":"user","content":"mean | 1 2"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat override status $code"; fi
expect_grep "chat override d3" 'RESULT=1\.500 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/completions" '{"model":"rb1","decimals":1,"prompt":"median | 1 2"}')
if [[ "$code" != "200" ]]; then fail_msg "completions status $code"; fi
expect_grep "completions d1" 'RESULT=1\.5 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","decimals":9,"messages":[{"role":"user","content":"mean | 1 2"}]}')
if [[ "$code" != "400" ]]; then fail_msg "decimals invalid harus 400, dapat $code"; fi
expect_grep "pesan decimals invalid" 'Invalid decimals \(0\.\.6\)' "$(cat "$TMP/body")"

code=$(curl -sS -m 5 -o "$TMP/sse" -w '%{http_code}' \
    -X POST -H 'Content-Type: application/json' \
    --data-binary '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"mean | 1 2"}]}' \
    "$BASE/v1/chat/completions" 2>&1) || code="000"
if [[ "$code" != "200" ]]; then fail_msg "sse status $code"; fi
expect_grep "sse sentence d2" '"sentence":"rata-rata data 1, 2 adalah 1\.50"' "$(cat "$TMP/sse")"

kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T24 OK"
