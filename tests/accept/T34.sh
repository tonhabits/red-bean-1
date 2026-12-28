#!/usr/bin/env bash
# Tes penerimaan T34: keluaran JSON pada perintah explain (CLI) dan paritas HTTP.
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

fail_msg() { echo "GAGAL T34: $*"; fail=1; }

expect_grep() {
    local desc="$1" pattern="$2" text="$3"
    if ! grep -qE -- "$pattern" <<<"$text"; then
        fail_msg "$desc: tidak cocok /$pattern/ -> $text"
    fi
}

"$RB1" train "$ROOT/data/experts_v3_train.txt" "$ROOT/data/experts_v3_validation.txt" "$TMP/v3.rbn" >/dev/null
MODEL="$TMP/v3.rbn"

# 1) CLI explain --json dengan --synonyms.
out=$("$RB1" explain "$MODEL" tambah --synonyms --json 2>&1)
expect_grep "explain json token" '"token":"tambah","normalized":"tambah","feature":"jumlahkan"' "$out"
expect_grep "explain json features" '"features":\["jumlahkan"\]' "$out"
expect_grep "explain json scores" '"scores":\{"SUM":1,"MIN":-1,.*"RANK":0\}' "$out"
expect_grep "explain json decision" '"expert":"SUM","margin":1,"known":true' "$out"

# 2) CLI explain --json dengan --fuzzy.
out=$("$RB1" explain "$MODEL" jumlahan --fuzzy --json 2>&1)
expect_grep "explain json fuzzy" '"token":"jumlahan","normalized":"jumlahan","feature":"jumlahkan"' "$out"
expect_grep "explain json fuzzy decision" '"expert":"SUM","margin":1,"known":true' "$out"

# 3) Default tertutup: tanpa opt-in tetap UNKNOWN.
out=$("$RB1" explain "$MODEL" tambah --json 2>&1)
expect_grep "explain json default feature" '"feature":""' "$out"
expect_grep "explain json default decision" '"expert":"","margin":0,"known":false' "$out"

# 4) Negasi tetap UNKNOWN.
out=$("$RB1" explain "$MODEL" "jangan jumlahkan" --json 2>&1)
expect_grep "explain json negasi" '"expert":"","margin":0,"known":false' "$out"

# 5) Opsi tidak dikenal ditolak.
rc=0
out=$("$RB1" explain "$MODEL" tambah --json --bogus 2>&1) || rc=$?
if [[ $rc -eq 0 ]]; then fail_msg "explain --json --bogus harus gagal"; fi
expect_grep "explain json opsi asing" 'Unknown explain option' "$out"

# 6) Paritas HTTP: body /v1/explain sama dengan CLI --json.
"$RB1" serve "$MODEL" --port 0 --synonyms >"$TMP/server.log" 2>&1 &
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
else
    curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
        --data-binary '{"prompt":"tambah | 2 3 9"}' \
        "http://127.0.0.1:$PORT/v1/explain" >"$TMP/http.json"
    "$RB1" explain "$MODEL" tambah --synonyms --json >"$TMP/cli.json"
    if ! cmp -s "$TMP/http.json" <(printf '%s' "$(cat "$TMP/cli.json")"); then
        fail_msg "paritas HTTP vs CLI berbeda: $(cat "$TMP/http.json") vs $(cat "$TMP/cli.json")"
    fi
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T34 OK"
