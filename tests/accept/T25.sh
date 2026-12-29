#!/usr/bin/env bash
# Tes penerimaan T25: parsing masukan desimal (fixed-point) dengan --decimals N.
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

fail_msg() { echo "GAGAL T25: $*"; fail=1; }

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

# 1) CLI ask: expert linear, produk, kuadrat, median, persen, peringkat, modus, selisih, gcd/lcm.
out=$(expect_ok "mean desimal" "$RB1" ask "$MODEL" mean "1.5 2.5" --decimals 2 --sentence)
expect_grep "mean desimal" 'EXPERT=MEAN RESULT=2\.00 ' "$out"
expect_grep "kalimat mean desimal" 'SENTENCE=rata-rata data 1\.5, 2\.5 adalah 2\.00' "$out"

out=$(expect_ok "sum desimal" "$RB1" ask "$MODEL" jumlahkan "1.25 2.5" --decimals 2 --sentence)
expect_grep "sum desimal" 'EXPERT=SUM RESULT=3\.75 ' "$out"
expect_grep "kalimat sum desimal" 'SENTENCE=jumlah 1\.25\+2\.5 adalah 3\.75' "$out"

out=$(expect_ok "product desimal" "$RB1" ask "$MODEL" product "1.5 2.5" --decimals 2)
expect_grep "product desimal" 'EXPERT=PRODUCT RESULT=3\.75 ' "$out"

out=$(expect_ok "square sum desimal" "$RB1" ask "$MODEL" energi "1.5 2.5" --decimals 2)
expect_grep "square sum desimal" 'EXPERT=SQUARE_SUM RESULT=8\.50 ' "$out"

out=$(expect_ok "median desimal" "$RB1" ask "$MODEL" median "1.5 2.5" --decimals 1 --sentence)
expect_grep "median desimal" 'EXPERT=MEDIAN RESULT=2\.0 ' "$out"
expect_grep "kalimat median desimal" 'SENTENCE=median data 1\.5, 2\.5 adalah 2\.0' "$out"

out=$(expect_ok "persen desimal" "$RB1" ask "$MODEL" persen "1.5 4.5" --decimals 2)
expect_grep "persen desimal" 'EXPERT=PERCENT RESULT=33\.00 ' "$out"

out=$(expect_ok "peringkat desimal" "$RB1" ask "$MODEL" peringkat "30.5 10.2 20.1" --decimals 1)
expect_grep "peringkat desimal" 'EXPERT=RANK RESULT=2\.0 ' "$out"

out=$(expect_ok "modus desimal" "$RB1" ask "$MODEL" modus "1.5 2.5 2.5" --decimals 1)
expect_grep "modus desimal" 'EXPERT=MODE RESULT=2\.5 ' "$out"

out=$(expect_ok "selisih desimal" "$RB1" ask "$MODEL" selisih "4.5 9.25" --decimals 2)
expect_grep "selisih desimal" 'EXPERT=DIFF RESULT=-4\.75 ' "$out"

out=$(expect_ok "gcd desimal" "$RB1" ask "$MODEL" gcd "1.5 2.5" --decimals 1)
expect_grep "gcd desimal" 'EXPERT=GCD RESULT=0\.5 ' "$out"

out=$(expect_ok "lcm desimal" "$RB1" ask "$MODEL" lcm "1.5 2.5" --decimals 1)
expect_grep "lcm desimal" 'EXPERT=LCM RESULT=7\.5 ' "$out"

out=$(expect_ok "mean negatif desimal" "$RB1" ask "$MODEL" mean "-1.5 -2.5" --decimals 2)
expect_grep "mean negatif desimal" 'EXPERT=MEAN RESULT=-2\.00 ' "$out"

out=$(expect_ok "tanpa nol depan" "$RB1" ask "$MODEL" mean ".5 1.5" --decimals 2)
expect_grep "tanpa nol depan" 'EXPERT=MEAN RESULT=1\.00 ' "$out"

out=$(expect_ok "tanda plus" "$RB1" ask "$MODEL" mean "+1.5 2.5" --decimals 2)
expect_grep "tanda plus" 'EXPERT=MEAN RESULT=2\.00 ' "$out"

out=$(expect_ok "enam desimal" "$RB1" ask "$MODEL" mean "0.000001 0.000003" --decimals 6)
expect_grep "enam desimal" 'EXPERT=MEAN RESULT=0\.000002 ' "$out"

# 2) Regresi: masukan integer dengan --decimals tetap sama.
out=$(expect_ok "integer d2" "$RB1" ask "$MODEL" mean "1 2" --decimals 2 --sentence)
expect_grep "integer d2" 'EXPERT=MEAN RESULT=1\.50 ' "$out"
expect_grep "kalimat integer d2" 'SENTENCE=rata-rata data 1, 2 adalah 1\.50' "$out"

# 3) Error domain.
out=$("$RB1" ask "$MODEL" mean "1.5 2.5" 2>&1) || true
expect_grep "desimal tanpa --decimals" 'Decimal input requires --decimals N \(1\.\.6\)' "$out"

out=$("$RB1" ask "$MODEL" mean "1.5 2.5" --decimals 0 2>&1) || true
expect_grep "desimal dengan decimals 0" 'Decimal input requires --decimals N \(1\.\.6\)' "$out"

out=$("$RB1" ask "$MODEL" mean "1.555 2.5" --decimals 2 2>&1) || true
expect_grep "terlalu banyak digit" 'Too many decimal digits \(max 2\)' "$out"

out=$("$RB1" ask "$MODEL" mean "1.5 2.5" --decimals 7 2>&1) || true
expect_grep "decimals di luar batas" 'Invalid decimals \(0\.\.6\)' "$out"

out=$("$RB1" ask "$MODEL" mean "1. 2.5" --decimals 2 2>&1) || true
expect_grep "titik tanpa digit" 'Invalid number' "$out"

out=$("$RB1" ask "$MODEL" mean "10000000000.5 1" --decimals 2 2>&1) || true
expect_grep "batas nilai" 'Input value outside supported range' "$out"

# 4) stream dan core.
out=$(printf 'mean | 1.5 2.5\njumlahkan | 1.25 2.5\n' | "$RB1" stream "$MODEL" --decimals 2 2>&1)
expect_grep "stream mean desimal" 'EXPERT=MEAN RESULT=2\.00 ' "$out"
expect_grep "stream sum desimal" 'EXPERT=SUM RESULT=3\.75 ' "$out"

out=$(expect_ok "core mean desimal" "$RB1" core MEAN "1.5 2.5" --decimals 2)
expect_grep "core mean desimal" '^2\.00$' "$out"

# 5) HTTP: prompt dengan/tanpa bar, override decimals, error 400, SSE.
"$RB1" serve "$MODEL" --port 0 --decimals 2 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 300); do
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

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"mean | 1.5 2.5"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat bar status $code"; fi
expect_grep "chat bar" 'RESULT=2\.00 ' "$(cat "$TMP/body")"
expect_grep "chat bar sentence" '"sentence":"rata-rata data 1\.5, 2\.5 adalah 2\.00"' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"mean 1.5 2.5"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat tanpa bar status $code"; fi
expect_grep "chat tanpa bar" 'RESULT=2\.00 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/completions" '{"model":"rb1","prompt":"jumlahkan | 1.25 2.5"}')
if [[ "$code" != "200" ]]; then fail_msg "completions status $code"; fi
expect_grep "completions desimal" 'RESULT=3\.75 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","decimals":1,"messages":[{"role":"user","content":"mean | 1.5 2.5"}]}')
if [[ "$code" != "200" ]]; then fail_msg "override status $code"; fi
expect_grep "override d1" 'RESULT=2\.0 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"mean | 1.555 2.5"}]}')
if [[ "$code" != "400" ]]; then fail_msg "digit berlebih harus 400, dapat $code"; fi
expect_grep "pesan digit berlebih" 'Too many decimal digits \(max 2\)' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","decimals":0,"messages":[{"role":"user","content":"mean | 1.5 2.5"}]}')
if [[ "$code" != "400" ]]; then fail_msg "decimals 0 desimal harus 400, dapat $code"; fi
expect_grep "pesan butuh decimals" 'Decimal input requires --decimals N \(1\.\.6\)' "$(cat "$TMP/body")"

code=$(curl -sS -m 5 -o "$TMP/sse" -w '%{http_code}' \
    -X POST -H 'Content-Type: application/json' \
    --data-binary '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"mean | 1.5 2.5"}]}' \
    "$BASE/v1/chat/completions" 2>&1) || code="000"
if [[ "$code" != "200" ]]; then fail_msg "sse status $code"; fi
expect_grep "sse sentence desimal" '"sentence":"rata-rata data 1\.5, 2\.5 adalah 2\.00"' "$(cat "$TMP/sse")"

kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T25 OK"
