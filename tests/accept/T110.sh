#!/usr/bin/env bash
# Tes penerimaan T110: field opsional `round` dan `expect` di HTTP POST /v1/vault/ask (INSIGHTS P10: paritas audit vault HTTP).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T110: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"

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

post_ask() {
    local payload="$1"
    curl -sS -m 5 -w '\n%{http_code}' -X POST -H 'Content-Type: application/json' --data-binary "$payload" "http://127.0.0.1:$PORT/v1/vault/ask" 2>&1
}

# 1) Tanpa round/expect: default half-up 1.25 -> 1.3, source base, tanpa field expect/match.
raw=$(post_ask '{"prompt":"mean | 1 1 1 2","decimals":1}') || { fail_msg "ask default gagal"; raw=$'\n000'; }
code=$(printf '%s\n' "$raw" | tail -n 1)
body=$(printf '%s\n' "$raw" | sed '$d')
[[ "$code" == "200" ]] || fail_msg "ask default HTTP $code: $body"
python3 - "$body" <<'PY' || fail_msg "ask default salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.3", obj
assert obj["known"] is True and obj["source"] == "base.rbn", obj
assert "expect" not in obj and "match" not in obj, obj
PY

# 2) round half-up / half-even / trunc: 1.25 -> 1.3 / 1.2 / 1.2; 1.75 trunc -> 1.7.
for spec in 'half-up:1.3' 'half-even:1.2' 'trunc:1.2'; do
    mode="${spec%%:*}"; want="${spec##*:}"
    raw=$(post_ask "{\"prompt\":\"mean | 1 1 1 2\",\"decimals\":1,\"round\":\"$mode\"}") || { fail_msg "round $mode gagal"; raw=$'\n000'; }
    code=$(printf '%s\n' "$raw" | tail -n 1)
    body=$(printf '%s\n' "$raw" | sed '$d')
    [[ "$code" == "200" ]] || fail_msg "round $mode HTTP $code: $body"
    python3 - "$body" "$want" <<'PY' || fail_msg "round $mode salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == sys.argv[2], obj
PY
done
raw=$(post_ask '{"prompt":"mean | 1 1 1 4","decimals":1,"round":"trunc"}') || { fail_msg "round trunc 1.75 gagal"; raw=$'\n000'; }
body=$(printf '%s\n' "$raw" | sed '$d')
python3 - "$body" <<'PY' || fail_msg "trunc 1.75 salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.7", obj
PY

# 3) round + expect cocok: half-even 1.25 -> 1.2, expect 1.2 -> match true.
raw=$(post_ask '{"prompt":"mean | 1 1 1 2","decimals":1,"round":"half-even","expect":1.2}') || { fail_msg "expect cocok gagal"; raw=$'\n000'; }
code=$(printf '%s\n' "$raw" | tail -n 1)
body=$(printf '%s\n' "$raw" | sed '$d')
[[ "$code" == "200" ]] || fail_msg "expect cocok HTTP $code: $body"
python3 - "$body" <<'PY' || fail_msg "expect cocok salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.2", obj
assert obj["expect"] == "1.2", obj
assert obj["match"] is True, obj
assert obj["source"] == "base.rbn", obj
PY

# 4) expect beda: half-even 1.25 -> 1.2, expect 1.3 -> match false (tetap HTTP 200).
raw=$(post_ask '{"prompt":"mean | 1 1 1 2","decimals":1,"round":"half-even","expect":1.3}') || { fail_msg "expect beda gagal"; raw=$'\n000'; }
code=$(printf '%s\n' "$raw" | tail -n 1)
body=$(printf '%s\n' "$raw" | sed '$d')
[[ "$code" == "200" ]] || fail_msg "expect beda HTTP $code: $body"
python3 - "$body" <<'PY' || fail_msg "expect beda salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.2", obj
assert obj["expect"] == "1.3", obj
assert obj["match"] is False, obj
PY

# 5) Default half-up + expect 1.3 -> match true; tanpa round.
raw=$(post_ask '{"prompt":"mean | 1 1 1 2","decimals":1,"expect":1.3}') || { fail_msg "expect default gagal"; raw=$'\n000'; }
body=$(printf '%s\n' "$raw" | sed '$d')
python3 - "$body" <<'PY' || fail_msg "expect default salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "1.3" and obj["match"] is True and obj["expect"] == "1.3", obj
PY

# 6) Normalisasi angka harapan: 15.0 dan -1.20 cocok dengan hasil 15 / -1.2.
raw=$(post_ask '{"prompt":"jumlahkan | 7 8","expect":15.0}') || { fail_msg "expect 15.0 gagal"; raw=$'\n000'; }
body=$(printf '%s\n' "$raw" | sed '$d')
python3 - "$body" <<'PY' || fail_msg "expect 15.0 salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "15" and obj["expect"] == "15.0" and obj["match"] is True, obj
PY
raw=$(post_ask '{"prompt":"mean | -1 -1 -1 -2","decimals":1,"round":"half-even","expect":-1.20}') || { fail_msg "expect -1.20 gagal"; raw=$'\n000'; }
body=$(printf '%s\n' "$raw" | sed '$d')
python3 - "$body" <<'PY' || fail_msg "expect -1.20 salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["result"] == "-1.2" and obj["expect"] == "-1.20" and obj["match"] is True, obj
PY

# 7) UNKNOWN + expect: known false, match false, expect tetap dikembalikan, source kosong.
raw=$(post_ask '{"prompt":"halo | 1 2","expect":1}') || { fail_msg "expect unknown gagal"; raw=$'\n000'; }
code=$(printf '%s\n' "$raw" | tail -n 1)
body=$(printf '%s\n' "$raw" | sed '$d')
[[ "$code" == "200" ]] || fail_msg "expect unknown HTTP $code: $body"
python3 - "$body" <<'PY' || fail_msg "expect unknown salah: $body"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["known"] is False and obj["match"] is False and obj["expect"] == "1", obj
assert obj["source"] == "", obj
PY

# 8) Nilai round invalid -> 400.
for bad in '"round":"half-away"' '"round":5' '"round":null'; do
    raw=$(post_ask "{\"prompt\":\"jumlahkan | 2 3\",$bad}") || { fail_msg "round invalid ($bad) gagal"; raw=$'\n000'; }
    code=$(printf '%s\n' "$raw" | tail -n 1)
    [[ "$code" == "400" ]] || fail_msg "round invalid ($bad) harus 400, dapat $code: $raw"
done

# 9) Nilai expect invalid -> 400.
for bad in '"expect":"abc"' '"expect":true' '"expect":null' '"expect":"1e2"'; do
    raw=$(post_ask "{\"prompt\":\"jumlahkan | 2 3\",$bad}") || { fail_msg "expect invalid ($bad) gagal"; raw=$'\n000'; }
    code=$(printf '%s\n' "$raw" | tail -n 1)
    [[ "$code" == "400" ]] || fail_msg "expect invalid ($bad) harus 400, dapat $code: $raw"
done

# 10) Server tetap hidup setelah semua request.
kill -0 "$SERVER_PID" 2>/dev/null || fail_msg "server mati sebelum selesai"

if [[ "$fail" -eq 0 ]]; then echo "T110 OK"; else exit 1; fi
