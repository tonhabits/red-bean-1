#!/usr/bin/env bash
# Tes penerimaan T85: rb1 vault facts (validasi dataset fakta terhadap jawaban vault, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T85: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

printf '# komentar\nadd | 21 31 41 | 93\nadd | 15 16 17 | 48\njumlahkan | 7 8 | 15\n' > "$V/facts.txt"

# 1) Semua fakta valid -> exit 0, teks & JSON sesuai.
out=$("$RB1" vault facts "$V/vault.idx" "$V/facts.txt" 2>&1) || { fail_msg "facts teks gagal -> $out"; out=""; }
echo "$out" | grep -q '^FACT add | 21 31 41 | 93 RESULT=93 EXPERT=SUM STATUS=OK$' || fail_msg "baris FACT add salah: $out"
echo "$out" | grep -q '^FACTS total=3 valid=3 invalid=0$' || fail_msg "ringkasan FACTS salah: $out"

out=$("$RB1" vault facts "$V/vault.idx" "$V/facts.txt" --json 2>&1) || { fail_msg "facts json gagal -> $out"; out=""; }
python3 - "$out" <<'PY' || fail_msg "JSON facts tidak valid: $out"
import json
import sys

obj = json.loads(sys.argv[1])
assert obj["file"] == "facts.txt", obj
assert obj["total"] == 3 and obj["valid"] == 3 and obj["invalid"] == 0, obj
facts = obj["facts"]
assert [f["status"] for f in facts] == ["OK", "OK", "OK"], facts
assert [f["expected"] for f in facts] == ["93", "48", "15"], facts
assert [f["result"] for f in facts] == ["93", "48", "15"], facts
assert facts[0]["expert"] == "SUM", facts[0]
PY

# 2) Path relatif terhadap direktori vault juga diterima.
out=$("$RB1" vault facts "$V/vault.idx" facts.txt --json 2>&1) || { fail_msg "facts path relatif gagal -> $out"; out=""; }
echo "$out" | grep -q '"valid":3' || fail_msg "path relatif tidak membaca berkas: $out"

# 3) Konflik hasil -> exit non-zero, status CONFLICT.
printf 'add | 21 31 41 | 999\n' >> "$V/facts.txt"
out=$("$RB1" vault facts "$V/vault.idx" "$V/facts.txt" --json 2>&1) && fail_msg "konflik dianggap valid"
echo "$out" | grep -q '"status":"CONFLICT"' || fail_msg "status CONFLICT tidak ada: $out"
echo "$out" | grep -q '"invalid":1' || fail_msg "invalid bukan 1: $out"

# 4) Instruksi asing -> UNKNOWN; baris rusak -> INVALID; angka desimal -> INVALID.
printf 'halo | 1 2 | 3\n' > "$V/unknown.txt"
out=$("$RB1" vault facts "$V/vault.idx" "$V/unknown.txt" --json 2>&1) && fail_msg "instruksi asing dianggap valid"
echo "$out" | grep -q '"status":"UNKNOWN"' || fail_msg "status UNKNOWN tidak ada: $out"
printf 'tanpa pemisah\n' > "$V/broken.txt"
out=$("$RB1" vault facts "$V/vault.idx" "$V/broken.txt" --json 2>&1) && fail_msg "baris rusak dianggap valid"
echo "$out" | grep -q '"status":"INVALID"' || fail_msg "status INVALID tidak ada: $out"
printf 'add | 1.5 2.5 | 4\n' > "$V/decimal.txt"
out=$("$RB1" vault facts "$V/vault.idx" "$V/decimal.txt" --json 2>&1) && fail_msg "baris desimal dianggap valid"
echo "$out" | grep -q '"status":"INVALID"' || fail_msg "baris desimal bukan INVALID: $out"

# 5) Berkas tidak ada / di luar vault / opsi asing ditolak.
if "$RB1" vault facts "$V/vault.idx" "$V/hilang.txt" >/dev/null 2>&1; then fail_msg "berkas hilang diterima"; fi
if "$RB1" vault facts "$V/vault.idx" "$TMP/luar.txt" >/dev/null 2>&1; then fail_msg "berkas di luar vault diterima"; fi
if "$RB1" vault facts "$V/vault.idx" "$V/facts.txt" --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi
if "$RB1" vault facts "$V/vault.idx" >/dev/null 2>&1; then fail_msg "argumen kurang diterima"; fi

# 6) Berkas kosong/komentar saja -> total 0, valid 0, exit 0.
printf '# hanya komentar\n\n' > "$V/empty.txt"
out=$("$RB1" vault facts "$V/vault.idx" "$V/empty.txt" --json 2>&1) || { fail_msg "berkas komentar gagal -> $out"; out=""; }
echo "$out" | grep -q '"total":0' || fail_msg "total bukan 0: $out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T85 OK"
