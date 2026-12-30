#!/usr/bin/env bash
# Tes penerimaan T92: record_facts per permintaan pada POST /v1/vault/ask (slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() {
    if declare -F stop_server >/dev/null; then stop_server; fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T92: $*"; fail=1; }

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

ask_http() {
    curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
        --data-binary "$1" "http://127.0.0.1:$PORT/v1/vault/ask" 2>&1
}

ask_code() {
    curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST \
        -H 'Content-Type: application/json' \
        --data-binary "$1" "http://127.0.0.1:$PORT/v1/vault/ask" 2>&1
}

# 1) Tanpa --vault: 404.
start_server || exit 1
[[ "$(ask_code '{"prompt":"add | 21 31 41","record_facts":"facts.txt"}')" == "404" ]] || fail_msg "tanpa --vault bukan 404"
stop_server

# 2) Dengan --vault tanpa --record-facts global: record_facts per permintaan merekam fakta.
start_server --vault "$V/vault.idx" || exit 1
out=$(ask_http '{"prompt":"add | 21 31 41","record_facts":"facts.txt"}') || { fail_msg "ask record_facts gagal -> $out"; out=""; }
python3 - "$out" <<'PY' || fail_msg "JSON ask salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["known"] is True, obj
assert obj["expert"] == "SUM", obj
assert obj["result"] == "93", obj
assert obj["source"] == "derived.rbn", obj
PY
[[ "$(cat "$V/facts.txt")" == "add | 21 31 41 | 93" ]] || fail_msg "facts.txt salah: $(cat "$V/facts.txt" 2>/dev/null)"

# 3) Idempoten: permintaan ulang tidak menambah baris.
ask_http '{"prompt":"add | 21 31 41","record_facts":"facts.txt"}' >/dev/null || fail_msg "ask ulang gagal"
[[ $(wc -l < "$V/facts.txt") -eq 1 ]] || fail_msg "baris duplikat ditambahkan"

# 4) Tanpa record_facts: tidak merekam berkas baru.
out=$(ask_http '{"prompt":"jumlahkan | 7 8"}') || { fail_msg "ask biasa gagal -> $out"; out=""; }
echo "$out" | grep -q '"result":"15"' || fail_msg "jawaban ask biasa salah: $out"
[[ ! -e "$V/none.txt" ]] || fail_msg "berkas tak diminta dibuat"

# 5) UNKNOWN dengan record_facts: tidak merekam dan tidak membuat berkas.
out=$(ask_http '{"prompt":"halo | 1 2","record_facts":"unknown.txt"}') || { fail_msg "ask unknown gagal -> $out"; out=""; }
echo "$out" | grep -q '"known":false' || fail_msg "jawaban unknown salah: $out"
[[ ! -e "$V/unknown.txt" ]] || fail_msg "berkas dibuat untuk jawaban UNKNOWN"

# 6) Path di luar vault: jawaban tetap 200 dan berkas luar tidak dibuat (paritas T80).
out=$(ask_http '{"prompt":"add | 1 2","record_facts":"../luar.txt"}') || { fail_msg "ask path luar gagal -> $out"; out=""; }
echo "$out" | grep -q '"result":"3"' || fail_msg "jawaban path luar salah: $out"
[[ ! -e "$TMP/luar.txt" ]] || fail_msg "berkas luar vault dibuat"

# 7) Override: --record-facts global dipakai bila record_facts tidak ada, dan record_facts menang bila keduanya ada.
stop_server
start_server --vault "$V/vault.idx" --record-facts global.txt || exit 1
ask_http '{"prompt":"jumlahkan | 1 2"}' >/dev/null || fail_msg "ask global gagal"
grep -q '^jumlahkan | 1 2 | 3$' "$V/global.txt" || fail_msg "global record-facts tidak merekam"
ask_http '{"prompt":"jumlahkan | 7 8","record_facts":"per_request.txt"}' >/dev/null || fail_msg "ask override gagal"
grep -q '^jumlahkan | 7 8 | 15$' "$V/per_request.txt" || fail_msg "record_facts per permintaan tidak merekam"
[[ $(wc -l < "$V/global.txt") -eq 1 ]] || fail_msg "global ikut merekam saat record_facts diberikan"

stop_server

if [[ "$fail" -eq 0 ]]; then echo "T92 OK"; else exit 1; fi
