#!/usr/bin/env bash
# Tes penerimaan T89: rb1 vault compact --out (tulis hasil deduplikasi ke berkas lain, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T89: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

printf '# komentar\nadd | 21 31 41 | 93\njumlahkan | 7 8 | 15\nadd | 21 31 41 | 93\njumlahkan | 7 8 | 15\nadd | 15 16 17 | 48\njumlahkan | 1 2 | 3\n' > "$V/facts.txt"
before=$(cat "$V/facts.txt")

# 1) --out menulis hasil ke berkas lain, sumber tidak berubah.
out=$("$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --out "$V/clean.txt" 2>&1) || { fail_msg "compact --out gagal -> $out"; out=""; }
echo "$out" | grep -q '^COMPACT file=clean.txt source=facts.txt before=6 after=4 removed=2$' || fail_msg "keluaran --out salah: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "sumber facts.txt berubah"
[[ -f "$V/clean.txt" ]] || fail_msg "clean.txt tidak dibuat"
[[ $(grep -vc '^#' "$V/clean.txt") -eq 4 ]] || fail_msg "clean.txt bukan 4 baris fakta"
grep -q '^# komentar$' "$V/clean.txt" || fail_msg "komentar tidak disalin"
if [[ -e "$V/clean.txt.tmp" || -e "$V/facts.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

# 2) --out --json: field source ada.
out=$("$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --out "$V/clean2.txt" --json 2>&1) || { fail_msg "compact --out json gagal -> $out"; out=""; }
echo "$out" | grep -q '^{"file":"clean2.txt","before":6,"after":4,"removed":2,"source":"facts.txt"}$' || fail_msg "JSON --out salah: $out"

# 3) Tanpa duplikat: --out tetap menulis salinan (removed=0), sumber tidak berubah.
out=$("$RB1" vault compact "$V/vault.idx" "$V/clean.txt" --out "$V/copy.txt" --json 2>&1) || { fail_msg "compact --out tanpa duplikat gagal -> $out"; out=""; }
echo "$out" | grep -q '"removed":0' || fail_msg "copy bukan removed=0: $out"
[[ -f "$V/copy.txt" ]] || fail_msg "copy.txt tidak dibuat"
[[ "$(cat "$V/copy.txt")" == "$(cat "$V/clean.txt")" ]] || fail_msg "salinan berbeda dari sumber"

# 4) --out di luar vault ditolak, tidak ada berkas dibuat.
if "$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --out "$TMP/luar.txt" >/dev/null 2>&1; then fail_msg "out di luar vault diterima"; fi
[[ ! -e "$TMP/luar.txt" ]] || fail_msg "berkas luar vault dibuat"

# 5) --check dan --out tidak bisa digabung; dataset tidak valid ditolak tanpa menulis out.
if "$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --check --out "$V/x.txt" >/dev/null 2>&1; then fail_msg "--check --out diterima"; fi
[[ ! -e "$V/x.txt" ]] || fail_msg "x.txt dibuat saat --check --out"
printf 'add | 21 31 41 | 93\nadd | 21 31 41 | 999\n' > "$V/conflict.txt"
if "$RB1" vault compact "$V/vault.idx" "$V/conflict.txt" --out "$V/out.txt" >/dev/null 2>&1; then fail_msg "konflik diterima"; fi
[[ ! -e "$V/out.txt" ]] || fail_msg "out.txt dibuat untuk dataset tidak valid"

# 6) --out tanpa nilai / opsi asing ditolak.
if "$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --out >/dev/null 2>&1; then fail_msg "--out tanpa nilai diterima"; fi
if "$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi

# 7) Berkas hasil --out lolos vault facts dan bisa dipakai vault derive.
"$RB1" vault facts "$V/vault.idx" "$V/clean.txt" >/dev/null 2>&1 || fail_msg "clean.txt tidak valid menurut vault facts"
"$RB1" vault derive "$V/vault.idx" "$V/clean.txt" data/validation.txt "$V/from_out.rbn" SUM >/dev/null 2>&1 || fail_msg "derive dari clean.txt gagal"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T89 OK"
