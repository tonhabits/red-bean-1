#!/usr/bin/env bash
# Tes penerimaan T93: POST /v1/vault/compact (deduplikasi dataset fakta lewat HTTP, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() {
    if declare -F stop_server >/dev/null; then stop_server; fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T93: $*"; fail=1; }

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

post() {
    curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
        --data-binary "$1" "http://127.0.0.1:$PORT/v1/vault/compact" 2>&1
}

post_code() {
    curl -sS -m 5 -o /dev/null -w '%{http_code}' -X POST \
        -H 'Content-Type: application/json' \
        --data-binary "$1" "http://127.0.0.1:$PORT/v1/vault/compact" 2>&1
}

# 1) Tanpa --vault: 404.
start_server || exit 1
[[ "$(post_code '{"file":"facts.txt"}')" == "404" ]] || fail_msg "tanpa --vault bukan 404"
stop_server

printf '# komentar\nadd | 21 31 41 | 93\njumlahkan | 7 8 | 15\nadd | 21 31 41 | 93\n' > "$V/facts.txt"
start_server --vault "$V/vault.idx" || exit 1

# 2) check:true -> 200, JSON check, berkas tidak berubah.
before=$(cat "$V/facts.txt")
out=$(post '{"file":"facts.txt","check":true}') || { fail_msg "compact check gagal -> $out"; out=""; }
python3 - "$out" <<'PY' || fail_msg "JSON check salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj == {"file":"facts.txt","before":3,"after":2,"removed":1,"check":True}, obj
PY
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "berkas berubah saat check"

# 3) Tanpa check -> 200, duplikat dihapus, komentar dipertahankan.
out=$(post '{"file":"facts.txt"}') || { fail_msg "compact gagal -> $out"; out=""; }
python3 - "$out" <<'PY' || fail_msg "JSON compact salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj == {"file":"facts.txt","before":3,"after":2,"removed":1}, obj
PY
[[ $(wc -l < "$V/facts.txt") -eq 3 ]] || fail_msg "jumlah baris facts.txt bukan 3"
grep -q '^# komentar$' "$V/facts.txt" || fail_msg "komentar hilang"
[[ $(grep -c '^add | 21 31 41 | 93$' "$V/facts.txt") -eq 1 ]] || fail_msg "duplikat tersisa"

# 4) Compact ulang -> removed=0, berkas tidak berubah.
out=$(post '{"file":"facts.txt"}') || { fail_msg "compact ulang gagal -> $out"; out=""; }
echo "$out" | grep -q '"removed":0' || fail_msg "compact ulang bukan removed=0: $out"

# 5) out: hasil ke berkas lain, sumber tidak berubah.
printf 'add | 15 16 17 | 48\nadd | 15 16 17 | 48\n' > "$V/dup.txt"
src_before=$(cat "$V/dup.txt")
out=$(post '{"file":"dup.txt","out":"out.txt"}') || { fail_msg "compact out gagal -> $out"; out=""; }
python3 - "$out" <<'PY' || fail_msg "JSON compact out salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj == {"file":"out.txt","before":2,"after":1,"removed":1,"source":"dup.txt"}, obj
PY
[[ "$(cat "$V/dup.txt")" == "$src_before" ]] || fail_msg "sumber berubah saat out"
[[ "$(cat "$V/out.txt")" == "add | 15 16 17 | 48" ]] || fail_msg "out.txt salah: $(cat "$V/out.txt" 2>/dev/null)"

# 6) Error: check+out -> 400; file hilang -> 400; berkas tidak ada -> 404; path luar -> 400; dataset invalid -> 400 tanpa ubah.
[[ "$(post_code '{"file":"facts.txt","check":true,"out":"z.txt"}')" == "400" ]] || fail_msg "check+out bukan 400"
[[ "$(post_code '{"check":true}')" == "400" ]] || fail_msg "tanpa file bukan 400"
[[ "$(post_code '{"file":"tidak_ada.txt"}')" == "404" ]] || fail_msg "berkas tidak ada bukan 404"
[[ "$(post_code '{"file":"../luar.txt"}')" == "400" ]] || fail_msg "path luar bukan 400"
[[ "$(post_code '{"file":"../luar.txt","out":"../luar_out.txt"}')" == "400" ]] || fail_msg "out luar bukan 400"
[[ ! -e "$TMP/luar_out.txt" ]] || fail_msg "berkas luar dibuat"
printf 'mul | 2 3 | 6\n' > "$V/bad.txt"
bad_before=$(cat "$V/bad.txt")
[[ "$(post_code '{"file":"bad.txt"}')" == "400" ]] || fail_msg "dataset invalid bukan 400"
[[ "$(cat "$V/bad.txt")" == "$bad_before" ]] || fail_msg "bad.txt berubah"
if [[ -e "$V/facts.txt.tmp" || -e "$V/out.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

stop_server

if [[ "$fail" -eq 0 ]]; then echo "T93 OK"; else exit 1; fi
