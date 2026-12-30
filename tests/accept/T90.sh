#!/usr/bin/env bash
# Tes penerimaan T90: isi fakta invalid pada POST /v1/vault/record -> 400 (bukan 500).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() {
    if declare -F stop_server >/dev/null; then stop_server; fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T90: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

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

record_http() {
    curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
        --data-binary "$1" "http://127.0.0.1:$PORT/v1/vault/record" 2>&1
}

record_code() {
    curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST \
        -H 'Content-Type: application/json' \
        --data-binary "$1" "http://127.0.0.1:$PORT/v1/vault/record" 2>&1
}

start_server --vault "$V/vault.idx" || exit 1

# 1) Isi angka invalid dari klien -> 400 (bukan 500), berkas tidak dibuat.
code=$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"bukan"}]}') || code="000"
[[ "$code" == "400" ]] || fail_msg "angka bukan bilangan -> $code (harus 400)"
[[ ! -e "$V/facts.txt" ]] || fail_msg "facts.txt dibuat untuk angka invalid"

# 2) Angka desimal tanpa --decimals -> 400.
code=$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"1.5 2"}]}') || code="000"
[[ "$code" == "400" ]] || fail_msg "angka desimal -> $code (harus 400)"
[[ ! -e "$V/facts.txt" ]] || fail_msg "facts.txt dibuat untuk angka desimal"

# 3) Batch campuran valid + invalid -> 400 dan atomik (tidak ada yang ditulis).
code=$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"1 2"},{"instruction":"add","numbers":"bukan"}]}') || code="000"
[[ "$code" == "400" ]] || fail_msg "batch campuran -> $code (harus 400)"
[[ ! -e "$V/facts.txt" ]] || fail_msg "facts.txt ditulis sebagian untuk batch campuran"

# 4) Body invalid lama tetap 400.
[[ "$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":""}]}')" == "400" ]] || fail_msg "numbers kosong bukan 400"

# 5) Fakta valid tetap 200 dan tercatat.
out=$(record_http '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"}]}') || { fail_msg "record valid gagal -> $out"; out=""; }
echo "$out" | grep -q '"result":"93"' || fail_msg "respons valid salah: $out"
echo "$out" | grep -q '"appended":true' || fail_msg "appended bukan true: $out"
[[ -e "$V/facts.txt" ]] || fail_msg "facts.txt tidak dibuat untuk fakta valid"

stop_server

if [[ "$fail" -eq 0 ]]; then echo "T90 OK"; else exit 1; fi
