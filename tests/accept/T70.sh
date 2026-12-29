#!/usr/bin/env bash
# Tes penerimaan T70: endpoint GET /v1/vault pada rb1 serve.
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
fail_msg() { echo "GAGAL T70: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
cp "$MODEL" "$V/base.rbn"
"$RB1" pack "$V/base.rbn" "$V/link.rbn1" >/dev/null 2>&1 || { fail_msg "pack gagal"; exit 1; }
SIZE=$(stat -c %s "$V/link.rbn1")
printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM %s\n' "$SIZE" > "$V/vault.idx"

# 1) Tanpa --vault: 404.
"$RB1" serve "$MODEL" --port 0 >"$TMP/s1.out" 2>"$TMP/s1.err" &
SERVER_PID=$!
P1=""
for _ in $(seq 1 300); do P1=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/s1.out" | head -n 1); [[ -n "$P1" ]] && break; sleep 0.1; done
[[ -n "$P1" ]] || { fail_msg "server 1 gagal start"; exit 1; }
code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$P1/v1/vault" 2>&1) || code="000"
[[ "$code" == "404" ]] || fail_msg "tanpa --vault -> $code (harus 404)"
kill "$SERVER_PID" 2>/dev/null || true; wait "$SERVER_PID" 2>/dev/null || true; SERVER_PID=""

# 2) Dengan --vault: 200 dan sama dengan CLI.
"$RB1" serve "$MODEL" --port 0 --vault "$V/vault.idx" >"$TMP/s2.out" 2>"$TMP/s2.err" &
SERVER_PID=$!
P2=""
for _ in $(seq 1 300); do P2=$(sed -nE 's/^LISTENING port=([0-9]+)$/\1/p' "$TMP/s2.out" | head -n 1); [[ -n "$P2" ]] && break; sleep 0.1; done
[[ -n "$P2" ]] || { fail_msg "server 2 gagal start"; exit 1; }

http=$(curl -sS -m 5 "http://127.0.0.1:$P2/v1/vault" 2>&1) || http=""
cli=$("$RB1" vault "$V/vault.idx" --json 2>&1) || cli=""

python3 - "$http" "$cli" <<'PY' || fail_msg "vault HTTP dan CLI tidak identik"
import json
import sys
http = json.loads(sys.argv[1])
cli = json.loads(sys.argv[2])
assert http == cli, (http, cli)
assert http["base"] == "base.rbn", http
assert len(http["links"]) == 1, http
PY

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T70 OK"
