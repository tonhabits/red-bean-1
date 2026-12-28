#!/usr/bin/env bash
# Tes penerimaan T41: rb1 version --json sejajar teks dan GET /v1/version.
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
fail_msg() { echo "GAGAL T41: $*"; fail=1; }

out=$("$RB1" version 2>&1) || { fail_msg "version teks gagal -> $out"; out=""; }
ver=$(sed -nE 's/^Red Bean 1 v([0-9.]+)$/\1/p' <<<"$out" | head -n 1)
[[ -n "$ver" ]] || fail_msg "versi teks tidak terbaca -> $out"

out=$("$RB1" version --json 2>&1) || { fail_msg "version json gagal -> $out"; out=""; }
grep -qF "\"version\":\"$ver\"" <<<"$out" || fail_msg "version json -> $out"
grep -qF '"experts":15' <<<"$out" || fail_msg "experts json -> $out"
grep -qF '"runtime":"C++20 CPU"' <<<"$out" || fail_msg "runtime json -> $out"
grep -qF '"profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"]' <<<"$out" || fail_msg "profiles json -> $out"

if "$RB1" version --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi

# Paritas dengan HTTP /v1/version.
"$RB1" serve "$MODEL" --port 0 >"$TMP/server.log" 2>&1 &
SERVER_PID=$!
PORT=""
for _ in $(seq 1 100); do
    PORT=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/server.log" | head -n 1)
    [[ -n "$PORT" ]] && break
    sleep 0.1
done
if [[ -z "$PORT" ]]; then
    fail_msg "server gagal start"
else
    body=$(curl -sS -m 5 "http://127.0.0.1:$PORT/v1/version" 2>&1) || body=""
    grep -qF "\"version\":\"$ver\"" <<<"$body" || fail_msg "http version -> $body"
    grep -qF '"experts":15' <<<"$body" || fail_msg "http experts -> $body"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T41 OK"
