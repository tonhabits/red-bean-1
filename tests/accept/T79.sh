#!/usr/bin/env bash
# Tes penerimaan T79: POST /v1/vault/record (perekaman fakta lewat HTTP, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() {
    if declare -F stop_server >/dev/null; then stop_server; fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T79: $*"; fail=1; }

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

# 1) Tanpa --vault: 404.
start_server || exit 1
code=$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"}]}') || code="000"
[[ "$code" == "404" ]] || fail_msg "tanpa --vault -> $code (harus 404)"
stop_server

# 2) Dengan --vault: batch 2 unik + 1 duplikat -> 200, JSON sesuai.
start_server --vault "$V/vault.idx" || exit 1

out=$(record_http '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"},{"instruction":"jumlahkan","numbers":"7 8"},{"instruction":"add","numbers":"15 16 17"},{"instruction":"jumlahkan","numbers":"1 2"},{"instruction":"add","numbers":"21 31 41"}]}') || { fail_msg "record http gagal -> $out"; out=""; }

python3 - "$out" <<'PY' || fail_msg "JSON respons record salah: $out"
import json
import sys

obj = json.loads(sys.argv[1])
assert obj["file"] == "facts.txt", obj
assert obj["count"] == 5, obj
facts = obj["facts"]
assert [f["result"] for f in facts] == ["93", "15", "48", "3", "93"], facts
assert [f["appended"] for f in facts] == [True, True, True, True, False], facts
assert facts[0]["source"] == "derived.rbn", facts[0]
assert facts[0]["file"] == "facts.txt", facts[0]
assert facts[0]["expert"] == "SUM", facts[0]
PY

[[ $(wc -l < "$V/facts.txt") -eq 4 ]] || fail_msg "facts.txt bukan 4 baris"
grep -q '^add | 21 31 41 | 93$' "$V/facts.txt" || fail_msg "baris add tidak ada"
grep -q '^add | 15 16 17 | 48$' "$V/facts.txt" || fail_msg "baris add kedua tidak ada"
grep -q '^jumlahkan | 7 8 | 15$' "$V/facts.txt" || fail_msg "baris jumlahkan tidak ada"
grep -q '^jumlahkan | 1 2 | 3$' "$V/facts.txt" || fail_msg "baris jumlahkan kedua tidak ada"
after=$(cat "$V/facts.txt")

# 3) POST ulang -> semua appended=false, berkas tidak berubah.
again=$(record_http '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"}]}') || { fail_msg "record ulang gagal -> $again"; again=""; }
echo "$again" | grep -q '"appended":false' || fail_msg "record ulang menandai appended: $again"
[[ "$(cat "$V/facts.txt")" == "$after" ]] || fail_msg "facts.txt berubah saat record ulang"

# 4) Body invalid -> 400.
[[ "$(record_code '{"facts":[{"instruction":"add","numbers":"21 31 41"}]}')" == "400" ]] || fail_msg "tanpa facts_file bukan 400"
[[ "$(record_code '{"facts_file":"facts.txt"}')" == "400" ]] || fail_msg "tanpa facts bukan 400"
[[ "$(record_code '{"facts_file":"facts.txt","facts":[]}')" == "400" ]] || fail_msg "facts kosong bukan 400"
[[ "$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"add"}]}')" == "400" ]] || fail_msg "entri tanpa numbers bukan 400"
[[ "$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"","numbers":"1 2"}]}')" == "400" ]] || fail_msg "instruksi kosong bukan 400"
[[ "$(record_code 'bukan json')" == "400" ]] || fail_msg "body bukan JSON bukan 400"

# 5) Validasi isi -> 400 dan berkas tidak berubah.
[[ "$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"jumlahkan","numbers":"5 6"},{"instruction":"halo","numbers":"1 2"}]}')" == "400" ]] || fail_msg "instruksi asing bukan 400"
[[ "$(cat "$V/facts.txt")" == "$after" ]] || fail_msg "facts.txt berubah setelah instruksi asing"
cp "$V/facts.txt" "$V/conflict.txt"
printf 'add | 21 31 41 | 999\n' >> "$V/conflict.txt"
conflict_before=$(cat "$V/conflict.txt")
[[ "$(record_code '{"facts_file":"conflict.txt","facts":[{"instruction":"jumlahkan","numbers":"9 9"},{"instruction":"add","numbers":"21 31 41"}]}')" == "400" ]] || fail_msg "konflik bukan 400"
[[ "$(cat "$V/conflict.txt")" == "$conflict_before" ]] || fail_msg "conflict.txt berubah setelah konflik"
[[ "$(record_code '{"facts_file":"../luar.txt","facts":[{"instruction":"add","numbers":"21 31 41"}]}')" == "400" ]] || fail_msg "facts_file di luar vault bukan 400"
[[ ! -e "$TMP/luar.txt" ]] || fail_msg "berkas luar vault dibuat"

# 6) Vault rusak -> 500.
stop_server
printf 'VERSION 1\nBASE hilang.rbn\n' > "$V/broken.idx"
start_server --vault "$V/broken.idx" || exit 1
code=$(record_code '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"}]}') || code="000"
[[ "$code" == "500" ]] || fail_msg "vault rusak -> $code (harus 500)"
stop_server

# 7) Fakta hasil HTTP bisa dipakai vault derive.
"$RB1" vault derive "$V/vault.idx" "$V/facts.txt" data/validation.txt "$V/from_http.rbn" SUM --json > "$TMP/derive.json" 2>&1 || fail_msg "derive dari facts.txt gagal"
python3 - "$(cat "$TMP/derive.json")" <<'PY' || fail_msg "derive dari facts HTTP tidak menambah LINK"
import json
import sys
obj = json.loads(sys.argv[1])
assert len(obj["links"]) == 2, obj
assert obj["links"][1]["path"] == "from_http.rbn", obj
PY
if [[ -e "$V/facts.txt.tmp" || -e "$V/conflict.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

if [[ "$fail" -eq 0 ]]; then echo "T79 OK"; else exit 1; fi
