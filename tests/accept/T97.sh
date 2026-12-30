#!/usr/bin/env bash
# Tes penerimaan T97: path relatif berkas fakta pada vault ask --record / vault record (cwd = direktori vault).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T97: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

# 1) vault ask --record dengan nama relatif saat cwd = direktori vault.
out=$(cd "$V" && "$RB1" vault ask vault.idx add "21 31 41" --record rekam.txt 2>&1) || { fail_msg "ask --record relatif gagal -> $out"; out=""; }
echo "$out" | grep -q '^EXPERT=SUM RESULT=93 ' || fail_msg "keluaran ask salah: $out"
[[ "$(cat "$V/rekam.txt")" == "add | 21 31 41 | 93" ]] || fail_msg "rekam.txt salah: $(cat "$V/rekam.txt" 2>/dev/null)"

# 2) Idempoten saat relatif diulang.
(cd "$V" && "$RB1" vault ask vault.idx add "21 31 41" --record rekam.txt >/dev/null 2>&1) || fail_msg "ask --record relatif ulang gagal"
[[ $(wc -l < "$V/rekam.txt") -eq 1 ]] || fail_msg "baris duplikat ditambahkan"

# 3) vault record dengan nama relatif saat cwd = direktori vault.
out=$(cd "$V" && "$RB1" vault record vault.idx rekam.txt jumlahkan "7 8" 2>&1) || { fail_msg "record relatif gagal -> $out"; out=""; }
echo "$out" | grep -q '^RECORD_APPENDED=1$' || fail_msg "RECORD_APPENDED salah: $out"
grep -q '^jumlahkan | 7 8 | 15$' "$V/rekam.txt" || fail_msg "fakta record relatif tidak tertulis"

# 4) Path dengan komponen direktori tetap ditolak bila keluar vault.
out=$(cd "$V" && "$RB1" vault ask vault.idx add "1 2" --record ../luar.txt 2>&1) && fail_msg "path luar vault tidak ditolak"
echo "$out" | grep -q 'Facts file must be inside vault directory' || fail_msg "pesan luar vault salah: $out"
[[ ! -e "$TMP/luar.txt" ]] || fail_msg "berkas luar vault dibuat"

# 5) HTTP record_facts relatif tetap bekerja (paritas).
"$RB1" serve "$V/base.rbn" --port 0 --vault "$V/vault.idx" >"$TMP/server.out" 2>"$TMP/server.err" &
SERVER_PID=$!
cleanup_server() {
    if [[ -n "${SERVER_PID:-}" ]]; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
    fi
    rm -rf "$TMP"
}
trap cleanup_server EXIT
PORT=""
for _ in $(seq 1 300); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.out" | head -n 1)
    [[ -n "$PORT" ]] && break
    kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server berhenti sebelum siap"; exit 1; }
    sleep 0.1
done
[[ -n "$PORT" ]] || { fail_msg "server gagal start"; exit 1; }
for _ in $(seq 1 300); do
    if [[ "$(curl -sS -m 1 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/health" 2>/dev/null)" == "200" ]]; then
        break
    fi
    kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server berhenti sebelum siap"; exit 1; }
    sleep 0.1
done
out=$(curl -sS -m 5 -X POST -H 'Content-Type: application/json' --data-binary '{"prompt":"add | 15 16 17","record_facts":"http_rel.txt"}' "http://127.0.0.1:$PORT/v1/vault/ask" 2>&1) || { fail_msg "HTTP record_facts gagal -> $out"; out=""; }
echo "$out" | grep -q '"result":"48"' || fail_msg "jawaban HTTP salah: $out"
grep -q '^add | 15 16 17 | 48$' "$V/http_rel.txt" || fail_msg "http_rel.txt tidak tertulis"

if [[ "$fail" -eq 0 ]]; then echo "T97 OK"; else exit 1; fi
