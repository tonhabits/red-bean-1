#!/usr/bin/env bash
# Tes penerimaan T40: inspect/rbn --json (manifest JSON sejajar keluaran teks).
set -uo pipefail

RB1="$1"
MODEL="$2"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
fail_msg() { echo "GAGAL T40: $*"; fail=1; }

"$RB1" pack "$MODEL" "$TMP/model.rbn1" >/dev/null

out=$("$RB1" inspect "$MODEL" --json 2>&1) || { fail_msg "inspect teks gagal -> $out"; out=""; }
grep -qF '"profile":"RB1_ROUTER_LAB_V1"' <<<"$out" || fail_msg "profil teks -> $out"
grep -qF '"valid":true' <<<"$out" || fail_msg "valid teks -> $out"
grep -qE '"features":[0-9]+' <<<"$out" || fail_msg "features teks -> $out"
grep -qE '"nonzero_weights":[0-9]+' <<<"$out" || fail_msg "weights teks -> $out"

out=$("$RB1" inspect "$TMP/model.rbn1" --json 2>&1) || { fail_msg "inspect biner gagal -> $out"; out=""; }
grep -qF '"profile":"RB1W2"' <<<"$out" || fail_msg "profil biner -> $out"
grep -qF '"version":2' <<<"$out" || fail_msg "versi biner -> $out"

out=$("$RB1" rbn "$ROOT/tests/accept/rbn3core_sample.rbn" --json 2>&1) || { fail_msg "rbn3core gagal -> $out"; out=""; }
grep -qF '"profile":"RBN3CORE"' <<<"$out" || fail_msg "profil rbn3core -> $out"
grep -qF '"blocks":2' <<<"$out" || fail_msg "blocks -> $out"
grep -qF '"tip_hash":"a5c461b68359a8b317aabf7c2797b8bfb06bcb5c173960351c2844bb279b9f0d"' <<<"$out" || fail_msg "tip_hash -> $out"

if "$RB1" inspect "$MODEL" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T40 OK"
