#!/usr/bin/env bash
# Tes penerimaan T78: rb1 vault record --batch (perekaman fakta turunan batch, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T78: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

# 1) Batch JSONL: 4 fakta unik + 1 duplikat dalam batch.
out=$(printf '# komentar\nadd | 21 31 41\nadd | 15 16 17\njumlahkan | 7 8\njumlahkan | 1 2\nadd | 21 31 41\n' | \
    "$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch --json 2>&1) || { fail_msg "batch json gagal -> $out"; out=""; }

python3 - "$out" <<'PY' || fail_msg "JSONL batch tidak valid"
import json
import sys

lines = [l for l in sys.argv[1].splitlines() if l.strip()]
assert len(lines) == 5, lines
objs = [json.loads(l) for l in lines]
assert [o["instruction"] for o in objs] == ["add", "add", "jumlahkan", "jumlahkan", "add"], objs
assert [o["result"] for o in objs] == ["93", "48", "15", "3", "93"], objs
assert [o["appended"] for o in objs] == [True, True, True, True, False], objs
assert objs[0]["source"] == "derived.rbn", objs[0]
assert objs[0]["file"] == "facts.txt", objs[0]
PY

[[ $(wc -l < "$V/facts.txt") -eq 4 ]] || fail_msg "facts.txt bukan 4 baris"
grep -q '^add | 21 31 41 | 93$' "$V/facts.txt" || fail_msg "baris add tidak ada"
grep -q '^jumlahkan | 1 2 | 3$' "$V/facts.txt" || fail_msg "baris jumlahkan tidak ada"

# 2) Batch ulang: semua appended=false, berkas tidak berubah.
before=$(cat "$V/facts.txt")
again=$(printf 'add | 21 31 41\njumlahkan | 7 8\n' | "$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch 2>&1) || { fail_msg "batch ulang gagal -> $again"; again=""; }
echo "$again" | grep -q '^RECORDED add | 21 31 41 | 93 EXPERT=SUM SOURCE=derived.rbn APPENDED=0$' || fail_msg "keluaran teks batch salah: $again"
echo "$again" | grep -q 'APPENDED=0$' || fail_msg "batch ulang menandai appended"
after=$(cat "$V/facts.txt")
[[ "$before" == "$after" ]] || fail_msg "facts.txt berubah saat batch ulang"

# 3) Batch dengan satu baris gagal (instruksi asing) -> seluruh batch ditolak, berkas tidak berubah.
if printf 'jumlahkan | 5 6\nhalo | 1 2\n' | "$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch >/dev/null 2>&1; then fail_msg "batch dengan instruksi asing diterima"; fi
[[ "$(cat "$V/facts.txt")" == "$after" ]] || fail_msg "facts.txt berubah setelah batch gagal"

# 4) Batch dengan konflik hasil -> ditolak, berkas tidak berubah.
cp "$V/facts.txt" "$V/conflict.txt"
printf 'add | 21 31 41 | 999\n' >> "$V/conflict.txt"
conflict_before=$(cat "$V/conflict.txt")
if printf 'jumlahkan | 9 9\nadd | 21 31 41\n' | "$RB1" vault record "$V/vault.idx" "$V/conflict.txt" --batch >/dev/null 2>&1; then fail_msg "batch konflik diterima"; fi
[[ "$(cat "$V/conflict.txt")" == "$conflict_before" ]] || fail_msg "conflict.txt berubah setelah batch gagal"

# 5) Baris batch tidak valid ditolak.
if printf 'tanpa pemisah\n' | "$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch >/dev/null 2>&1; then fail_msg "baris tanpa pemisah diterima"; fi
if printf ' | 1 2\n' | "$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch >/dev/null 2>&1; then fail_msg "instruksi kosong diterima"; fi
if "$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi

# 6) Stdin kosong -> tidak ada output, berkas tidak berubah.
empty=$(printf '' | "$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch 2>&1) || fail_msg "batch kosong gagal"
[[ -z "$empty" ]] || fail_msg "batch kosong menghasilkan output: $empty"
[[ "$(cat "$V/facts.txt")" == "$after" ]] || fail_msg "facts.txt berubah setelah batch kosong"
if [[ -e "$V/facts.txt.tmp" || -e "$V/conflict.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

# 7) End-to-end: facts.txt hasil batch bisa dipakai vault derive.
"$RB1" vault derive "$V/vault.idx" "$V/facts.txt" data/validation.txt "$V/from_facts.rbn" SUM --json > "$TMP/derive.json" 2>&1 || fail_msg "derive dari facts batch gagal"
python3 - "$(cat "$TMP/derive.json")" <<'PY' || fail_msg "derive dari facts batch tidak menambah LINK"
import json
import sys
obj = json.loads(sys.argv[1])
assert len(obj["links"]) == 2, obj
assert obj["links"][1]["path"] == "from_facts.rbn", obj
PY

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T78 OK"
