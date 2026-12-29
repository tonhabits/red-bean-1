#!/usr/bin/env bash
# Tes penerimaan T76: rb1 vault record (fakta turunan dari jawaban vault ke dataset, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T76: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

# 1) Rekam fakta dari LINK turunan (instruksi baru "add").
json=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" add "21 31 41" --json 2>&1) || { fail_msg "record json gagal -> $json"; json=""; }
python3 - "$json" <<'PY' || fail_msg "JSON record tidak valid"
import json
import sys

obj = json.loads(sys.argv[1])
assert obj["instruction"] == "add", obj
assert obj["numbers"] == "21 31 41", obj
assert obj["expert"] == "SUM", obj
assert obj["result"] == "93", obj
assert obj["source"] == "derived.rbn", obj
assert obj["file"] == "facts.txt", obj
assert obj["appended"] is True, obj
PY

[[ -f "$V/facts.txt" ]] || fail_msg "facts.txt tidak dibuat"
line=$(cat "$V/facts.txt")
[[ "$line" == "add | 21 31 41 | 93" ]] || fail_msg "isi facts.txt salah: $line"

# 2) Rekam ulang fakta sama -> tidak menambah baris.
again=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" add "21 31 41" --json 2>&1) || { fail_msg "record ulang gagal -> $again"; again=""; }
python3 - "$again" <<'PY' || fail_msg "record ulang tidak appended=false"
import json
import sys
obj = json.loads(sys.argv[1])
assert obj["appended"] is False, obj
PY
[[ $(wc -l < "$V/facts.txt") -eq 1 ]] || fail_msg "baris duplikat ditambahkan"

# 3) Rekam fakta dari BASE (instruksi dasar "jumlahkan"), keluaran teks.
"$RB1" vault record "$V/vault.idx" "$V/facts.txt" add "15 16 17" >/dev/null 2>&1 || fail_msg "record add kedua gagal"
text=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" jumlahkan "7 8" 2>&1) || { fail_msg "record teks gagal -> $text"; text=""; }
echo "$text" | grep -q '^RECORD_EXPERT=SUM$' || fail_msg "RECORD_EXPERT salah"
echo "$text" | grep -q '^RECORD_RESULT=15$' || fail_msg "RECORD_RESULT salah"
echo "$text" | grep -q '^RECORD_FILE=facts.txt$' || fail_msg "RECORD_FILE salah"
echo "$text" | grep -q '^RECORD_APPENDED=1$' || fail_msg "RECORD_APPENDED salah"
"$RB1" vault record "$V/vault.idx" "$V/facts.txt" jumlahkan "1 2" >/dev/null 2>&1 || fail_msg "record jumlahkan kedua gagal"
grep -q '^jumlahkan | 7 8 | 15$' "$V/facts.txt" || fail_msg "baris kedua tidak tertulis"
[[ $(wc -l < "$V/facts.txt") -eq 4 ]] || fail_msg "jumlah baris facts.txt bukan 4"

# 4) End-to-end: dataset hasil record bisa dipakai vault derive.
"$RB1" vault derive "$V/vault.idx" "$V/facts.txt" data/validation.txt "$V/from_facts.rbn" SUM --json > "$TMP/derive.json" 2>&1 || fail_msg "derive dari facts.txt gagal"
python3 - "$(cat "$TMP/derive.json")" <<'PY' || fail_msg "derive dari facts tidak menambah LINK"
import json
import sys
obj = json.loads(sys.argv[1])
assert len(obj["links"]) == 2, obj
assert obj["links"][1]["path"] == "from_facts.rbn", obj
PY

# 5) Negatif: tidak mengubah facts.txt.
before=$(cat "$V/facts.txt")
if "$RB1" vault record "$V/vault.idx" "$V/facts.txt" halo "1 2" >/dev/null 2>&1; then fail_msg "instruksi asing direkam"; fi
if "$RB1" vault record "$V/vault.idx" "$V/facts.txt" jumlahkan "1.5 2.5" >/dev/null 2>&1; then fail_msg "angka desimal direkam"; fi
if "$RB1" vault record "$V/vault.idx" "$TMP/outside.txt" jumlahkan "7 8" >/dev/null 2>&1; then fail_msg "facts di luar vault diterima"; fi
if "$RB1" vault record "$V/vault.idx" "$V/facts.txt" jumlahkan "7 8" --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi
if "$RB1" vault record "$V/vault.idx" "$V/facts.txt" jumlahkan >/dev/null 2>&1; then fail_msg "argumen kurang diterima"; fi
after=$(cat "$V/facts.txt")
[[ "$before" == "$after" ]] || fail_msg "facts.txt berubah setelah record gagal"

# 6) Konflik: fakta sama dengan hasil berbeda ditolak.
cp "$V/facts.txt" "$V/conflict.txt"
printf 'add | 21 31 41 | 999\n' >> "$V/conflict.txt"
conflict_before=$(cat "$V/conflict.txt")
if "$RB1" vault record "$V/vault.idx" "$V/conflict.txt" add "21 31 41" >/dev/null 2>&1; then fail_msg "konflik hasil diterima"; fi
conflict_after=$(cat "$V/conflict.txt")
[[ "$conflict_before" == "$conflict_after" ]] || fail_msg "conflict.txt berubah setelah record gagal"
if [[ -e "$V/facts.txt.tmp" || -e "$V/conflict.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T76 OK"
