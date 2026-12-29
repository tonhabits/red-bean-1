#!/usr/bin/env bash
# Tes penerimaan T91: rb1 vault ask --record (rekam otomatis jawaban known ke berkas fakta, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T91: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

# 1) ask --record: jawaban tetap dicetak, fakta terekam.
out=$("$RB1" vault ask "$V/vault.idx" add "21 31 41" --record "$V/facts.txt" 2>&1) || { fail_msg "ask --record gagal -> $out"; out=""; }
echo "$out" | grep -q '^EXPERT=SUM RESULT=93 ' || fail_msg "keluaran ask salah: $out"
echo "$out" | grep -q 'SOURCE=derived.rbn' || fail_msg "SOURCE salah: $out"
[[ "$(cat "$V/facts.txt")" == "add | 21 31 41 | 93" ]] || fail_msg "facts.txt salah: $(cat "$V/facts.txt" 2>/dev/null)"

# 2) Idempoten: rekam ulang tidak menambah baris.
"$RB1" vault ask "$V/vault.idx" add "21 31 41" --record "$V/facts.txt" >/dev/null 2>&1 || fail_msg "ask --record ulang gagal"
[[ $(wc -l < "$V/facts.txt") -eq 1 ]] || fail_msg "baris duplikat ditambahkan"

# 3) Mode --json: JSON ask tetap sama dan fakta terekam.
j=$("$RB1" vault ask "$V/vault.idx" jumlahkan "7 8" --json --record "$V/facts.txt" 2>&1) || { fail_msg "ask --record --json gagal -> $j"; j=""; }
python3 - "$j" <<'PY' || fail_msg "JSON ask salah: $j"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["known"] is True, obj
assert obj["expert"] == "SUM", obj
assert obj["result"] == "15", obj
assert obj["source"] == "base.rbn", obj
PY
grep -q '^jumlahkan | 7 8 | 15$' "$V/facts.txt" || fail_msg "fakta jumlahkan tidak terekam"
[[ $(wc -l < "$V/facts.txt") -eq 2 ]] || fail_msg "jumlah baris facts.txt bukan 2"

# 4) UNKNOWN: tidak merekam, berkas tidak dibuat.
out=$("$RB1" vault ask "$V/vault.idx" halo "1 2" --record "$V/unknown.txt" 2>&1) || { fail_msg "ask unknown gagal -> $out"; out=""; }
[[ "$out" == "UNKNOWN" ]] || fail_msg "keluaran unknown salah: $out"
[[ ! -e "$V/unknown.txt" ]] || fail_msg "berkas dibuat untuk jawaban UNKNOWN"

# 5) --record + --decimals ditolak.
out=$("$RB1" vault ask "$V/vault.idx" add "1.5 2" --decimals 2 --record "$V/facts.txt" 2>&1) && fail_msg "record+decimals tidak ditolak"
echo "$out" | grep -q 'Cannot combine --record with --decimals' || fail_msg "pesan record+decimals salah: $out"

# 6) --record di luar vault ditolak dan tidak menulis.
out=$("$RB1" vault ask "$V/vault.idx" add "1 2" --record "$TMP/luar.txt" 2>&1) && fail_msg "record di luar vault tidak ditolak"
echo "$out" | grep -q 'Facts file must be inside vault directory' || fail_msg "pesan luar vault salah: $out"
[[ ! -e "$TMP/luar.txt" ]] || fail_msg "berkas luar vault dibuat"

# 7) --record tanpa nilai ditolak.
out=$("$RB1" vault ask "$V/vault.idx" add "1 2" --record 2>&1) && fail_msg "record tanpa nilai tidak ditolak"
echo "$out" | grep -q 'Missing record facts file' || fail_msg "pesan record tanpa nilai salah: $out"

# 8) Konflik hasil ditolak dan berkas tidak berubah.
cp "$V/facts.txt" "$V/conflict.txt"
printf 'add | 21 31 41 | 999\n' >> "$V/conflict.txt"
before=$(cat "$V/conflict.txt")
out=$("$RB1" vault ask "$V/vault.idx" add "21 31 41" --record "$V/conflict.txt" 2>&1) && fail_msg "konflik tidak ditolak"
echo "$out" | grep -q 'Conflicting fact' || fail_msg "pesan konflik salah: $out"
[[ "$(cat "$V/conflict.txt")" == "$before" ]] || fail_msg "conflict.txt berubah"

# 9) Dataset hasil --record (4 fakta) bisa dipakai vault derive.
"$RB1" vault ask "$V/vault.idx" add "15 16 17" --record "$V/facts.txt" >/dev/null 2>&1 || fail_msg "record add kedua gagal"
"$RB1" vault ask "$V/vault.idx" jumlahkan "1 2" --record "$V/facts.txt" >/dev/null 2>&1 || fail_msg "record jumlahkan kedua gagal"
[[ $(wc -l < "$V/facts.txt") -eq 4 ]] || fail_msg "jumlah baris facts.txt bukan 4"
"$RB1" vault derive "$V/vault.idx" "$V/facts.txt" data/validation.txt "$V/from_ask.rbn" SUM --json > "$TMP/derive.json" 2>&1 || fail_msg "derive dari facts.txt gagal"
python3 - "$(cat "$TMP/derive.json")" <<'PY' || fail_msg "derive tidak menambah LINK"
import json, sys
obj = json.loads(sys.argv[1])
assert len(obj["links"]) == 2, obj
assert obj["links"][1]["path"] == "from_ask.rbn", obj
PY
if [[ -e "$V/facts.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

if [[ "$fail" -eq 0 ]]; then echo "T91 OK"; else exit 1; fi
