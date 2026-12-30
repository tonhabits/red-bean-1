#!/usr/bin/env bash
# Tes penerimaan T75: endpoint POST /v1/vault/ask pada rb1 serve --vault.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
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
fail_msg() { echo "GAGAL T75: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

start_server() {
    : > "$TMP/server.out"
    : > "$TMP/server.err"
    "$RB1" serve "$V/base.rbn" --port 0 "$@" >"$TMP/server.out" 2>"$TMP/server.err" &
    SERVER_PID=$!
    PORT=""
    for _ in $(seq 1 300); do
        PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.out" | head -n 1)
        [[ -n "$PORT" ]] && break
        kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server berhenti sebelum siap"; return 1; }
        sleep 0.1
    done
    [[ -n "$PORT" ]] || { fail_msg "server gagal start"; return 1; }
    for _ in $(seq 1 300); do
        if [[ "$(curl -sS -m 1 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/health" 2>/dev/null)" == "200" ]]; then
            return 0
        fi
        kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server berhenti sebelum siap"; return 1; }
        sleep 0.1
    done
    fail_msg "server tidak siap"
    return 1
}

stop_server() {
    if [[ -n "$SERVER_PID" ]]; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
        SERVER_PID=""
    fi
}

# 1) Tanpa --vault: 404.
start_server || exit 1
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST \
    -H 'Content-Type: application/json' \
    --data-binary '{"prompt":"add | 21 31 41"}' \
    "http://127.0.0.1:$PORT/v1/vault/ask" 2>&1) || code="000"
[[ "$code" == "404" ]] || fail_msg "tanpa --vault -> $code (harus 404)"
stop_server

# 2) Dengan --vault: paritas dengan CLI.
start_server --vault "$V/vault.idx" || exit 1

vault_http() {
    curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
        --data-binary "$1" "http://127.0.0.1:$PORT/v1/vault/ask" 2>&1
}

check_pair() {
    local instruction="$1"
    local numbers="$2"
    shift 2
    local cli http
    if [[ $# -gt 0 ]]; then
        cli=$("$RB1" vault ask "$V/vault.idx" "$instruction" "$numbers" "$@" --json 2>&1) || { fail_msg "cli gagal: $instruction"; return; }
    else
        cli=$("$RB1" vault ask "$V/vault.idx" "$instruction" "$numbers" --json 2>&1) || { fail_msg "cli gagal: $instruction"; return; }
    fi
    local decimals=0
    while [[ $# -gt 0 ]]; do
        if [[ "$1" == "--decimals" ]]; then decimals="$2"; shift 2; else shift; fi
    done
    if [[ "$decimals" == "0" ]]; then
        http=$(vault_http "{\"prompt\":\"$instruction | $numbers\"}")
    else
        http=$(vault_http "{\"prompt\":\"$instruction | $numbers\",\"decimals\":$decimals}")
    fi
    python3 - "$cli" "$http" "$instruction" <<'PY' || fail_msg "HTTP vs CLI beda untuk $instruction"
import json
import sys
cli = json.loads(sys.argv[1])
http = json.loads(sys.argv[2])
assert cli == http, (sys.argv[3], cli, http)
PY
}

check_pair "add" "21 31 41"
check_pair "jumlahkan" "2 3 4"
check_pair "halo" "1 2"

http=$(vault_http '{"prompt":"add | 21 31 41"}')
python3 - "$http" <<'PY' || fail_msg "respons vault ask salah"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["known"] is True, obj
assert obj["expert"] == "SUM", obj
assert obj["result"] == "93", obj
assert obj["source"] == "derived.rbn", obj
PY

# 3) Negatif: body tanpa prompt / prompt tanpa angka / decimals di luar 0..6 -> 400.
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST "http://127.0.0.1:$PORT/v1/vault/ask" -d '{}' 2>&1) || code="000"
[[ "$code" == "400" ]] || fail_msg "tanpa prompt -> $code (harus 400)"
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST "http://127.0.0.1:$PORT/v1/vault/ask" -d '{"prompt":"tanpa angka"}' 2>&1) || code="000"
[[ "$code" == "400" ]] || fail_msg "prompt tanpa angka -> $code (harus 400)"
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST "http://127.0.0.1:$PORT/v1/vault/ask" -d '{"prompt":"add | 1 2","decimals":9}' 2>&1) || code="000"
[[ "$code" == "400" ]] || fail_msg "decimals 9 -> $code (harus 400)"

stop_server

# 4) Vault rusak -> 500.
cp "$V/vault.idx" "$V/broken.idx"
printf 'VERSION 1\nBASE hilang.rbn\n' > "$V/broken.idx"
start_server --vault "$V/broken.idx" || exit 1
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST \
    -H 'Content-Type: application/json' \
    --data-binary '{"prompt":"add | 1 2"}' \
    "http://127.0.0.1:$PORT/v1/vault/ask" 2>&1) || code="000"
[[ "$code" == "500" ]] || fail_msg "vault rusak -> $code (harus 500)"
stop_server

if [[ $fail -ne 0 ]]; then
    echo "--- server stderr"; cat "$TMP/server.err"
    exit 1
fi
echo "T75 OK"
