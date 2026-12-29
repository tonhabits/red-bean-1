#!/usr/bin/env bash
# Tes penerimaan T52: rotasi berkas log berantai pada rb1 serve.
set -uo pipefail

RB1="$1"
MODEL="$2"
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
fail_msg() { echo "GAGAL T52: $*"; fail=1; }

start_server() {
    local out="$1"
    local err="$2"
    shift 2
    "$RB1" serve "$MODEL" --port 0 "$@" >"$out" 2>"$err" &
    SERVER_PID=$!
    PORT=""
    for _ in $(seq 1 300); do
        PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$out" | head -n 1)
        [[ -n "$PORT" ]] && break
        sleep 0.1
    done
    [[ -n "$PORT" ]]
}

stop_server() {
    if [[ -n "$SERVER_PID" ]]; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
        SERVER_PID=""
    fi
}

hit() {
    curl -sS -m 5 -o /dev/null "http://127.0.0.1:$PORT/health" >/dev/null 2>&1
}

# 1) Tanpa --log-max-bytes: tidak ada rotasi sama sekali.
start_server "$TMP/out1.log" "$TMP/err1.log" --log-file "$TMP/a.log" \
    || { fail_msg "server tanpa rotasi gagal start"; exit 1; }
for _ in $(seq 1 20); do hit || fail_msg "curl gagal (tanpa rotasi)"; done
sleep 0.2
stop_server
[[ ! -f "$TMP/a.log.1" ]] || fail_msg "rotasi terjadi padahal --log-max-bytes tidak dipakai"
lines=$(grep -c '^REQUEST ' "$TMP/a.log" || true)
[[ "$lines" == "20" ]] || fail_msg "tanpa rotasi harus 20 baris -> $lines"

# 2) --log-max-bytes kecil dengan rantai arsip: .1, .2, .3 terisi dan tidak ada baris hilang.
start_server "$TMP/out2.log" "$TMP/err2.log" --log-file "$TMP/b.log" --log-max-bytes 300 --log-keep 3 \
    || { fail_msg "server rotasi gagal start"; exit 1; }
for _ in $(seq 1 60); do hit || fail_msg "curl gagal (rotasi)"; done
sleep 0.2
stop_server
[[ -f "$TMP/b.log.1" ]] || fail_msg "arsip .1 tidak dibuat"
[[ -f "$TMP/b.log.2" ]] || fail_msg "arsip .2 tidak dibuat"
for f in "$TMP/b.log" "$TMP/b.log.1" "$TMP/b.log.2"; do
    size=$(stat -c %s "$f")
    [[ "$size" -le 800 ]] || fail_msg "$(basename "$f") melebihi batas ($size B)"
done
total=0
for f in "$TMP/b.log" "$TMP/b.log.1" "$TMP/b.log.2"; do
    [[ -f "$f" ]] || continue
    n=$(grep -c '^REQUEST ' "$f" || true)
    [[ "$n" -ge 1 ]] || fail_msg "$(basename "$f") kosong"
    total=$((total + n))
done
# Rantai menyimpan paling banyak log_keep+1 berkas; pastikan ketiganya terisi
# dan total baris lebih banyak daripada satu berkas saja.
active=$(grep -c '^REQUEST ' "$TMP/b.log" || true)
[[ "$total" -gt "$active" ]] || fail_msg "arsip tidak menambah baris (aktif $active, total $total)"
[[ "$total" -ge 9 ]] || fail_msg "total baris tersimpan hanya $total"

# 3) Baris terbaru ada di berkas aktif, bukan di arsip.
start_server "$TMP/out3.log" "$TMP/err3.log" --log-file "$TMP/c.log" --log-max-bytes 250 --log-keep 2 \
    || { fail_msg "server rotasi (urutan) gagal start"; exit 1; }
curl -sS -m 5 -o /dev/null -H 'X-Request-Id: last-line' "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 \
    || fail_msg "curl terakhir gagal"
sleep 0.2
stop_server
grep -q 'id=last-line' "$TMP/c.log" || fail_msg "baris terbaru tidak ada di berkas aktif"

# 4) Rotasi tetap berlaku untuk --log-format json.
start_server "$TMP/out4.log" "$TMP/err4.log" --log-file "$TMP/d.jsonl" --log-max-bytes 200 --log-format json \
    || { fail_msg "server rotasi json gagal start"; exit 1; }
for _ in $(seq 1 20); do hit || fail_msg "curl gagal (rotasi json)"; done
sleep 0.2
stop_server
[[ -f "$TMP/d.jsonl.1" ]] || fail_msg "arsip json .1 tidak dibuat"
grep -q '^{' "$TMP/d.jsonl" || fail_msg "berkas aktif json tidak valid"

# 5) Nilai tidak valid ditolak.
if "$RB1" serve "$MODEL" --port 0 --log-max-bytes -1 >"$TMP/out5.log" 2>"$TMP/err5.log"; then
    fail_msg "--log-max-bytes -1 diterima"
fi
grep -q 'Invalid log max bytes' "$TMP/err5.log" || fail_msg "pesan error log max bytes tidak sesuai"
if "$RB1" serve "$MODEL" --port 0 --log-keep 0 >"$TMP/out6.log" 2>"$TMP/err6.log"; then
    fail_msg "--log-keep 0 diterima"
fi
grep -q 'Invalid log keep' "$TMP/err6.log" || fail_msg "pesan error log keep tidak sesuai"

# 6) --quiet menang atas rotasi.
start_server "$TMP/out7.log" "$TMP/err7.log" --quiet --log-file "$TMP/e.log" --log-max-bytes 100 \
    || { fail_msg "server quiet+rotasi gagal start"; exit 1; }
for _ in $(seq 1 10); do hit || fail_msg "curl gagal (quiet)"; done
sleep 0.2
stop_server
quiet_lines=$(grep -c '^REQUEST ' "$TMP/e.log" 2>/dev/null || true)
[[ "$quiet_lines" == "0" ]] || fail_msg "--quiet masih menulis $quiet_lines baris"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T52 OK"
