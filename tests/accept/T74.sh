#!/usr/bin/env bash
# Tes penerimaan T74: rb1 vault ask (routing lintas berkas vault, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T74: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }
"$RB1" vault derive "$V/vault.idx" data/experts_v3_train.txt data/experts_v3_validation.txt "$V/derived_v3.rbn" MEAN >/dev/null 2>&1 || { fail_msg "derive v3 gagal"; exit 1; }

# 1) Base saja tidak mengenal instruksi baru "add".
base_only=$("$RB1" ask "$V/base.rbn" add "21 31 41" 2>&1) || base_only=""
[[ "$base_only" == "UNKNOWN" ]] || fail_msg "base saja seharusnya UNKNOWN, dapat: $base_only"

# 2) Vault menjawab lewat LINK turunan.
text=$("$RB1" vault ask "$V/vault.idx" add "21 31 41" 2>&1) || { fail_msg "vault ask gagal -> $text"; text=""; }
echo "$text" | grep -q '^EXPERT=SUM RESULT=93 ROUTER_MARGIN=' || fail_msg "jawaban vault salah: $text"
echo "$text" | grep -q ' SOURCE=derived.rbn$' || fail_msg "sumber bukan derived.rbn: $text"

# 3) JSON sejajar dengan ask --json + field source.
json=$("$RB1" vault ask "$V/vault.idx" add "21 31 41" --json 2>&1) || { fail_msg "vault ask json gagal -> $json"; json=""; }
python3 - "$json" <<'PY' || fail_msg "JSON vault ask tidak valid"
import json
import sys

obj = json.loads(sys.argv[1])
assert obj["known"] is True, obj
assert obj["expert"] == "SUM", obj
assert obj["result"] == "93", obj
assert obj["source"] == "derived.rbn", obj
assert obj["answer"].startswith("EXPERT=SUM RESULT=93 ROUTER_MARGIN="), obj
assert obj["sentence"], obj
assert isinstance(obj["margin"], int), obj
PY

# 4) Instruksi dasar tetap benar (dari BASE atau LINK yang menang margin).
base_text=$("$RB1" vault ask "$V/vault.idx" jumlahkan "2 3 4" 2>&1) || base_text=""
echo "$base_text" | grep -q '^EXPERT=SUM RESULT=9 ROUTER_MARGIN=' || fail_msg "instruksi dasar salah: $base_text"
echo "$base_text" | grep -qE ' SOURCE=(base|derived)\.rbn$' || fail_msg "sumber tidak dikenal: $base_text"

# 5) Instruksi tak dikenal -> UNKNOWN di teks dan JSON.
unknown_text=$("$RB1" vault ask "$V/vault.idx" halo "1 2" 2>&1) || unknown_text=""
[[ "$unknown_text" == "UNKNOWN" ]] || fail_msg "instruksi asing bukan UNKNOWN: $unknown_text"
unknown_json=$("$RB1" vault ask "$V/vault.idx" halo "1 2" --json 2>&1) || unknown_json=""
python3 - "$unknown_json" <<'PY' || fail_msg "JSON UNKNOWN tidak valid"
import json
import sys

obj = json.loads(sys.argv[1])
assert obj["known"] is False, obj
assert obj["answer"] == "UNKNOWN", obj
assert obj["source"] == "", obj
PY

# 6) Opsi --decimals diteruskan.
dec=$("$RB1" vault ask "$V/vault.idx" mean "1 2" --decimals 2 2>&1) || dec=""
echo "$dec" | grep -q '^EXPERT=MEAN RESULT=1\.50 ' || fail_msg "decimals salah: $dec"

# 7) Determinisme.
again=$("$RB1" vault ask "$V/vault.idx" add "21 31 41" 2>&1) || again=""
[[ "$text" == "$again" ]] || fail_msg "vault ask tidak deterministik"

# 8) Negatif.
if "$RB1" vault ask "$V/vault.idx" add "21 31 41" --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi
if "$RB1" vault ask "$V/vault.idx" add >/dev/null 2>&1; then fail_msg "argumen kurang diterima"; fi
if "$RB1" vault ask "$V/missing.idx" add "21 31 41" >/dev/null 2>&1; then fail_msg "vault hilang diterima"; fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T74 OK"
