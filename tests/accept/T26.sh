#!/usr/bin/env bash
# Tes penerimaan T26: pencocokan fuzzy opt-in (--fuzzy) untuk typo kata instruksi.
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

fail_msg() { echo "GAGAL T26: $*"; fail=1; }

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

# 1) Default tetap kosakata tertutup.
for w in jumlahan terbesarr banyaknye; do
    out=$(expect_ok "default $w" "$RB1" ask "$MODEL" "$w" "2 3 9")
    expect_grep "default $w UNKNOWN" '^UNKNOWN$' "$out"
done

# 2) --fuzzy memetakan typo ke expert yang benar.
check_fuzzy() {
    local word="$1" vals="$2" expected="$3"
    local out
    out=$(expect_ok "fuzzy $word" "$RB1" ask "$MODEL" "$word" "$vals" --fuzzy)
    expect_grep "fuzzy $word" "$expected" "$out"
}

check_fuzzy jumlahan "2 3 9" '^EXPERT=SUM RESULT=14 '
check_fuzzy terbesarr "2 3 9" '^EXPERT=MAX RESULT=9 '
check_fuzzy terkecill "2 3 9" '^EXPERT=MIN RESULT=2 '
check_fuzzy banyaknye "2 3 9" '^EXPERT=COUNT RESULT=3 '
check_fuzzy rentangg "2 3 9" '^EXPERT=RANGE RESULT=7 '
check_fuzzy energii "2 3 9" '^EXPERT=SQUARE_SUM RESULT=94 '
check_fuzzy productt "2 3 9" '^EXPERT=PRODUCT RESULT=54 '
check_fuzzy meann "2 3 9" '^EXPERT=MEAN RESULT=4 '
check_fuzzy mediann "2 3 9" '^EXPERT=MEDIAN RESULT=3 '
check_fuzzy gcdd "2 3 9" '^EXPERT=GCD RESULT=1 '
check_fuzzy lcmm "2 3 9" '^EXPERT=LCM RESULT=18 '
check_fuzzy moduss "2 2 3" '^EXPERT=MODE RESULT=2 '
check_fuzzy selisihh "9 4" '^EXPERT=DIFF RESULT=5 '
check_fuzzy persenn "1 4" '^EXPERT=PERCENT RESULT=25 '
check_fuzzy peringkatt "30 10 20 40" '^EXPERT=RANK RESULT=2 '

# 3) Kalimat, desimal, dan stream.
out=$(expect_ok "fuzzy sentence" "$RB1" ask "$MODEL" jumlahan "2 3 9" --fuzzy --sentence)
expect_grep "fuzzy sentence" 'SENTENCE=jumlah 2\+3\+9 adalah 14' "$out"

out=$(expect_ok "fuzzy desimal" "$RB1" ask "$MODEL" meann "1.5 2.5" --decimals 2 --fuzzy)
expect_grep "fuzzy desimal" '^EXPERT=MEAN RESULT=2\.00 ' "$out"

out=$(printf 'jumlahan | 2 3 9\nterbesarr | 2 3 9\n' | "$RB1" stream "$MODEL" --fuzzy 2>&1)
expect_grep "stream fuzzy sum" 'EXPERT=SUM RESULT=14 ' "$out"
expect_grep "stream fuzzy max" 'EXPERT=MAX RESULT=9 ' "$out"

# 4) Negasi, konflik, dan kata asing tetap ditolak.
out=$(expect_ok "fuzzy negasi" "$RB1" ask "$MODEL" "jangan jumlahan" "2 3 9" --fuzzy)
expect_grep "fuzzy negasi" '^UNKNOWN$' "$out"
out=$(expect_ok "fuzzy konflik" "$RB1" ask "$MODEL" "jumlahan terbesarr" "2 3 9" --fuzzy)
expect_grep "fuzzy konflik" '^UNKNOWN$' "$out"
out=$(expect_ok "fuzzy asing" "$RB1" ask "$MODEL" zzzqqq "2 3 9" --fuzzy)
expect_grep "fuzzy asing" '^UNKNOWN$' "$out"
out=$(expect_ok "fuzzy sinonim" "$RB1" ask "$MODEL" tambah "2 3 9" --fuzzy)
expect_grep "fuzzy sinonim" '^UNKNOWN$' "$out"

# 5) HTTP: default server --fuzzy, override per request, dan server tanpa --fuzzy.
"$RB1" serve "$MODEL" --port 0 --fuzzy >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then break; fi
    sleep 0.1
done
if [[ -z "$PORT" ]]; then
    fail_msg "server fuzzy tidak mencetak LISTENING port=..."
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

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"jumlahan | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat fuzzy status $code"; fi
expect_grep "chat fuzzy" 'EXPERT=SUM RESULT=14 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","fuzzy":false,"messages":[{"role":"user","content":"jumlahan | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat fuzzy false status $code"; fi
expect_grep "chat fuzzy false" 'UNKNOWN' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/completions" '{"model":"rb1","prompt":"terbesarr | 2 3 9"}')
if [[ "$code" != "200" ]]; then fail_msg "completions fuzzy status $code"; fi
expect_grep "completions fuzzy" 'EXPERT=MAX RESULT=9 ' "$(cat "$TMP/body")"

kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

"$RB1" serve "$MODEL" --port 0 >"$TMP/server2.log" 2>&1 &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server2.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then break; fi
    sleep 0.1
done
if [[ -z "$PORT" ]]; then
    fail_msg "server default tidak mencetak LISTENING port=..."
    exit 1
fi
BASE="http://127.0.0.1:$PORT"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"jumlahan | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat default status $code"; fi
expect_grep "chat default UNKNOWN" 'UNKNOWN' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","fuzzy":true,"messages":[{"role":"user","content":"jumlahan | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat fuzzy true status $code"; fi
expect_grep "chat fuzzy true" 'EXPERT=SUM RESULT=14 ' "$(cat "$TMP/body")"

kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T26 OK"
