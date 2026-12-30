#!/usr/bin/env bash
# Tes penerimaan T80: serve --record-facts (perekaman otomatis jawaban vault, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() {
    if declare -F stop_server >/dev/null; then stop_server; fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T80: $*"; fail=1; }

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

# 1) --record-facts tanpa --vault ditolak.
if "$RB1" serve "$V/base.rbn" --port 0 --record-facts "$V/facts.txt" >/dev/null 2>&1; then fail_msg "record-facts tanpa vault diterima"; fi

# 2) Dengan --vault + --record-facts: jawaban known terekam.
start_server --vault "$V/vault.idx" --record-facts facts.txt || exit 1

out=$(ask_http '{"prompt":"add | 21 31 41"}') || { fail_msg "ask gagal -> $out"; out=""; }
echo "$out" | grep -q '"result":"93"' || fail_msg "jawaban add salah: $out"
[[ $(wc -l < "$V/facts.txt") -eq 1 ]] || fail_msg "facts.txt bukan 1 baris setelah ask pertama"
grep -q '^add | 21 31 41 | 93$' "$V/facts.txt" || fail_msg "baris add tidak terekam"

# 3) Ask ulang: tidak menambah baris.
ask_http '{"prompt":"add | 21 31 41"}' >/dev/null 2>&1 || fail_msg "ask ulang gagal"
[[ $(wc -l < "$V/facts.txt") -eq 1 ]] || fail_msg "ask ulang menambah baris"

# 4) Prompt tanpa pemisah '|' tetap terekam dengan numbers ternormalisasi.
out=$(ask_http '{"prompt":"add 15 16 17"}') || { fail_msg "ask tanpa bar gagal -> $out"; out=""; }
echo "$out" | grep -q '"result":"48"' || fail_msg "jawaban add kedua salah: $out"
[[ $(wc -l < "$V/facts.txt") -eq 2 ]] || fail_msg "facts.txt bukan 2 baris"
grep -q '^add | 15 16 17 | 48$' "$V/facts.txt" || fail_msg "baris add kedua tidak terekam"

# 5) UNKNOWN tidak terekam.
out=$(ask_http '{"prompt":"halo | 1 2"}') || { fail_msg "ask unknown gagal -> $out"; out=""; }
echo "$out" | grep -q '"known":false' || fail_msg "unknown tidak unknown: $out"
[[ $(wc -l < "$V/facts.txt") -eq 2 ]] || fail_msg "unknown terekam"

# 6) Prompt desimal tidak terekam (fakta hanya integer), jawaban tetap 200.
before=$(cat "$V/facts.txt")
out=$(ask_http '{"prompt":"add | 1.5 2.5","decimals":2}') || { fail_msg "ask desimal gagal -> $out"; out=""; }
echo "$out" | grep -q '"result":"4.00"' || fail_msg "jawaban desimal salah: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "fakta desimal terekam"
stop_server

# 7) Tanpa --record-facts: tidak ada berkas fakta dibuat.
rm -f "$V/facts.txt"
start_server --vault "$V/vault.idx" || exit 1
ask_http '{"prompt":"add | 21 31 41"}' >/dev/null 2>&1 || fail_msg "ask tanpa record-facts gagal"
[[ ! -e "$V/facts.txt" ]] || fail_msg "facts.txt dibuat tanpa --record-facts"
stop_server

# 8) Fakta hasil serve --record-facts bisa dipakai vault derive (2 fakta add + 2 jumlahkan).
start_server --vault "$V/vault.idx" --record-facts facts.txt || exit 1
ask_http '{"prompt":"add | 21 31 41"}' >/dev/null 2>&1
ask_http '{"prompt":"add | 15 16 17"}' >/dev/null 2>&1
ask_http '{"prompt":"jumlahkan | 7 8"}' >/dev/null 2>&1
ask_http '{"prompt":"jumlahkan | 1 2"}' >/dev/null 2>&1
stop_server
[[ $(wc -l < "$V/facts.txt") -eq 4 ]] || fail_msg "facts.txt bukan 4 baris"
"$RB1" vault derive "$V/vault.idx" "$V/facts.txt" data/validation.txt "$V/from_serve.rbn" SUM --json > "$TMP/derive.json" 2>&1 || fail_msg "derive dari facts serve gagal"
python3 - "$(cat "$TMP/derive.json")" <<'PY' || fail_msg "derive tidak menambah LINK"
import json
import sys
obj = json.loads(sys.argv[1])
assert len(obj["links"]) == 2, obj
assert obj["links"][1]["path"] == "from_serve.rbn", obj
PY
if [[ -e "$V/facts.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

if [[ "$fail" -eq 0 ]]; then echo "T80 OK"; else exit 1; fi
