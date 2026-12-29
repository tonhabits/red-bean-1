#!/usr/bin/env bash
# Tes penerimaan T27: sinonim terkurasi opt-in (--synonyms) untuk 15 expert.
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

fail_msg() { echo "GAGAL T27: $*"; fail=1; }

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
for w in tambah min max hitung kali rata; do
    out=$(expect_ok "default $w" "$RB1" ask "$MODEL" "$w" "2 3 9")
    expect_grep "default $w UNKNOWN" '^UNKNOWN$' "$out"
done

# 2) --synonyms memetakan sinonim terkurasi ke expert yang benar.
check_syn() {
    local word="$1" vals="$2" expected="$3"
    local out
    out=$(expect_ok "synonyms $word" "$RB1" ask "$MODEL" "$word" "$vals" --synonyms)
    expect_grep "synonyms $word" "$expected" "$out"
}

check_syn tambah "2 3 9" '^EXPERT=SUM RESULT=14 '
check_syn min "2 3 9" '^EXPERT=MIN RESULT=2 '
check_syn max "2 3 9" '^EXPERT=MAX RESULT=9 '
check_syn hitung "2 3 9" '^EXPERT=COUNT RESULT=3 '
check_syn jarak "2 3 9" '^EXPERT=RANGE RESULT=7 '
check_syn kuadrat "2 3 9" '^EXPERT=SQUARE_SUM RESULT=94 '
check_syn kali "2 3 9" '^EXPERT=PRODUCT RESULT=54 '
check_syn rata "2 3 9" '^EXPERT=MEAN RESULT=4 '
check_syn tengah "2 3 9" '^EXPERT=MEDIAN RESULT=3 '
check_syn fpb "2 3 9" '^EXPERT=GCD RESULT=1 '
check_syn kpk "2 3 9" '^EXPERT=LCM RESULT=18 '
check_syn frekuensi "2 2 3" '^EXPERT=MODE RESULT=2 '
check_syn kurang "9 4" '^EXPERT=DIFF RESULT=5 '
check_syn rasio "1 4" '^EXPERT=PERCENT RESULT=25 '
check_syn rank "30 10 20 40" '^EXPERT=RANK RESULT=2 '

# 3) Imbuhan pada sinonim.
out=$(expect_ok "synonyms tambahnya" "$RB1" ask "$MODEL" tambahnya "2 3 9" --synonyms)
expect_grep "synonyms tambahnya" '^EXPERT=SUM RESULT=14 ' "$out"
out=$(expect_ok "synonyms kurangnya" "$RB1" ask "$MODEL" kurangnya "9 4" --synonyms)
expect_grep "synonyms kurangnya" '^EXPERT=DIFF RESULT=5 ' "$out"

# 4) Negasi, konflik, dan kata tak dikenal tetap ditolak.
out=$(expect_ok "synonyms negasi" "$RB1" ask "$MODEL" "jangan tambah" "2 3 9" --synonyms)
expect_grep "synonyms negasi" '^UNKNOWN$' "$out"
out=$(expect_ok "synonyms konflik" "$RB1" ask "$MODEL" "tambah max" "2 3 9" --synonyms)
expect_grep "synonyms konflik" '^UNKNOWN$' "$out"
out=$(expect_ok "synonyms asing" "$RB1" ask "$MODEL" zzzqqq "2 3 9" --synonyms)
expect_grep "synonyms asing" '^UNKNOWN$' "$out"
out=$(expect_ok "synonyms tak dipetakan" "$RB1" ask "$MODEL" pembagian "2 3 9" --synonyms)
expect_grep "synonyms tak dipetakan" '^UNKNOWN$' "$out"

# 5) Kombinasi --synonyms dan --fuzzy.
out=$(expect_ok "synonyms+fuzzy sinonim" "$RB1" ask "$MODEL" tambah "2 3 9" --synonyms --fuzzy)
expect_grep "synonyms+fuzzy sinonim" '^EXPERT=SUM RESULT=14 ' "$out"
out=$(expect_ok "synonyms+fuzzy typo" "$RB1" ask "$MODEL" jumlahan "2 3 9" --synonyms --fuzzy)
expect_grep "synonyms+fuzzy typo" '^EXPERT=SUM RESULT=14 ' "$out"
out=$(expect_ok "fuzzy saja sinonim" "$RB1" ask "$MODEL" tambah "2 3 9" --fuzzy)
expect_grep "fuzzy saja sinonim" '^UNKNOWN$' "$out"

# 6) Kalimat, desimal, dan stream.
out=$(expect_ok "synonyms sentence" "$RB1" ask "$MODEL" tambah "1.5 2.5" --decimals 2 --synonyms --sentence)
expect_grep "synonyms sentence" '^EXPERT=SUM RESULT=4\.00 ' "$out"
expect_grep "synonyms sentence text" 'SENTENCE=jumlah 1\.5\+2\.5 adalah 4\.00' "$out"

out=$(printf 'tambah | 2 3 9\nmax | 2 3 9\n' | "$RB1" stream "$MODEL" --synonyms 2>&1)
expect_grep "stream synonyms sum" 'EXPERT=SUM RESULT=14 ' "$out"
expect_grep "stream synonyms max" 'EXPERT=MAX RESULT=9 ' "$out"

# 7) HTTP: default server --synonyms, override per request, dan server tanpa --synonyms.
"$RB1" serve "$MODEL" --port 0 --synonyms >"$TMP/server.log" 2>&1 &
SERVER_PID=$!

PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then break; fi
    sleep 0.1
done
if [[ -z "$PORT" ]]; then
    fail_msg "server synonyms tidak mencetak LISTENING port=..."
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

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"tambah | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat synonyms status $code"; fi
expect_grep "chat synonyms" 'EXPERT=SUM RESULT=14 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","synonyms":false,"messages":[{"role":"user","content":"tambah | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat synonyms false status $code"; fi
expect_grep "chat synonyms false" 'UNKNOWN' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/completions" '{"model":"rb1","prompt":"max | 2 3 9"}')
if [[ "$code" != "200" ]]; then fail_msg "completions synonyms status $code"; fi
expect_grep "completions synonyms" 'EXPERT=MAX RESULT=9 ' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","fuzzy":true,"messages":[{"role":"user","content":"jumlahan | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat synonyms+fuzzy status $code"; fi
expect_grep "chat synonyms+fuzzy" 'EXPERT=SUM RESULT=14 ' "$(cat "$TMP/body")"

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

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","messages":[{"role":"user","content":"tambah | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat default status $code"; fi
expect_grep "chat default UNKNOWN" 'UNKNOWN' "$(cat "$TMP/body")"

code=$(post "$BASE/v1/chat/completions" '{"model":"rb1","synonyms":true,"messages":[{"role":"user","content":"tambah | 2 3 9"}]}')
if [[ "$code" != "200" ]]; then fail_msg "chat synonyms true status $code"; fi
expect_grep "chat synonyms true" 'EXPERT=SUM RESULT=14 ' "$(cat "$TMP/body")"

kill -TERM "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T27 OK"
