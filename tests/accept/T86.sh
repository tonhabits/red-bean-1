#!/usr/bin/env bash
# Tes penerimaan T86: GET /v1/vault/facts (validasi dataset fakta lewat HTTP, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() {
    if declare -F stop_server >/dev/null; then stop_server; fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T86: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }
printf '# komentar\nadd | 21 31 41 | 93\nadd | 15 16 17 | 48\njumlahkan | 7 8 | 15\n' > "$V/facts.txt"

SERVER_PID=""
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

facts_code() {
    curl -sS -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/v1/vault/facts$1" 2>&1
}

# 1) Tanpa --vault: 404.
start_server || exit 1
[[ "$(facts_code '?file=facts.txt')" == "404" ]] || fail_msg "tanpa --vault bukan 404"
stop_server

# 2) Dengan --vault: 200, paritas dengan CLI --json.
start_server --vault "$V/vault.idx" || exit 1
http=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/vault/facts?file=facts.txt" 2>&1) || { fail_msg "GET facts gagal -> $http"; http=""; }
cli=$("$RB1" vault facts "$V/vault.idx" "$V/facts.txt" --json 2>&1) || { fail_msg "CLI facts gagal -> $cli"; cli=""; }
python3 - "$cli" "$http" <<'PY' || fail_msg "HTTP vs CLI beda"
import json
import sys

cli = json.loads(sys.argv[1])
http = json.loads(sys.argv[2])
assert cli == http, (cli, http)
assert http["file"] == "facts.txt", http
assert http["total"] == 3 and http["valid"] == 3 and http["invalid"] == 0, http
assert [f["status"] for f in http["facts"]] == ["OK", "OK", "OK"], http
PY

# 3) Konflik/UNKNOWN tetap 200 dengan status per baris.
printf 'add | 21 31 41 | 999\nhalo | 1 2 | 3\ntanpa pemisah\n' > "$V/mixed.txt"
out=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/vault/facts?file=mixed.txt" 2>&1) || { fail_msg "GET mixed gagal -> $out"; out=""; }
echo "$out" | grep -q '"status":"CONFLICT"' || fail_msg "CONFLICT tidak ada: $out"
echo "$out" | grep -q '"status":"UNKNOWN"' || fail_msg "UNKNOWN tidak ada: $out"
echo "$out" | grep -q '"status":"INVALID"' || fail_msg "INVALID tidak ada: $out"
echo "$out" | grep -q '"invalid":3' || fail_msg "invalid bukan 3: $out"

# 4) Parameter file hilang / berkas tidak ada / di luar vault -> 400/404/400.
[[ "$(facts_code '')" == "400" ]] || fail_msg "tanpa parameter file bukan 400"
[[ "$(facts_code '?file=')" == "400" ]] || fail_msg "file kosong bukan 400"
[[ "$(facts_code '?file=hilang.txt')" == "404" ]] || fail_msg "berkas hilang bukan 404"
[[ "$(facts_code '?file=../luar.txt')" == "400" ]] || fail_msg "berkas di luar vault bukan 400"
[[ "$(facts_code '?file=facts.txt&x=1')" == "200" ]] || fail_msg "parameter tambahan bukan 200"
stop_server

# 5) Vault rusak -> 500.
printf 'VERSION 1\nBASE hilang.rbn\n' > "$V/broken.idx"
start_server --vault "$V/broken.idx" || exit 1
[[ "$(facts_code '?file=facts.txt')" == "500" ]] || fail_msg "vault rusak bukan 500"
stop_server

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T86 OK"
