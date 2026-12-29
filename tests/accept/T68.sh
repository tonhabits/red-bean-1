#!/usr/bin/env bash
# Tes penerimaan T68: pemeriksa drift OpenAPI vs rute di src/main.cpp.
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T68: $*"; fail=1; }

out=$(python3 scripts/check_openapi.py 2>&1) || { fail_msg "check_openapi gagal di repo: $out"; out=""; }
[[ "$out" == OPENAPI_OK* ]] || fail_msg "keluaran tak terduga: $out"
paths=$(sed -nE 's/^OPENAPI_OK paths=([0-9]+).*/\1/p' <<<"$out")
[[ -n "$paths" && "$paths" -ge 11 ]] || fail_msg "jumlah path $paths (harus >= 11)"

# Negatif: OpenAPI tanpa salah satu path harus ditolak.
grep -v '^  /v1/ask:' docs/research/RB1_OPENAPI.yaml > "$TMP/openapi_missing.yaml"
if python3 scripts/check_openapi.py src/main.cpp "$TMP/openapi_missing.yaml" CMakeLists.txt >/dev/null 2>&1; then
    fail_msg "drift path tidak terdeteksi"
fi

# Negatif: versi OpenAPI tidak sinkron dengan CMakeLists harus ditolak.
sed -E 's/^(  version: ).*/\10.0.0/' docs/research/RB1_OPENAPI.yaml > "$TMP/openapi_oldver.yaml"
if python3 scripts/check_openapi.py src/main.cpp "$TMP/openapi_oldver.yaml" CMakeLists.txt >/dev/null 2>&1; then
    fail_msg "drift versi tidak terdeteksi"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T68 OK"
