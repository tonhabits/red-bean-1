#!/usr/bin/env bash
# Tes penerimaan T88: rb1 vault compact --check (mode periksa tanpa menulis, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T88: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

printf '# komentar\nadd | 21 31 41 | 93\njumlahkan | 7 8 | 15\nadd | 21 31 41 | 93\njumlahkan | 7 8 | 15\n' > "$V/facts.txt"
before=$(cat "$V/facts.txt")

# 1) --check teks: melaporkan duplikat tanpa mengubah berkas.
out=$("$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --check 2>&1) || { fail_msg "compact --check gagal -> $out"; out=""; }
echo "$out" | grep -q '^CHECK file=facts.txt before=4 after=2 removed=2$' || fail_msg "keluaran CHECK salah: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "berkas berubah pada --check"
if [[ -e "$V/facts.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal pada --check"; fi

# 2) --check --json: field check=true, angka sama.
out=$("$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --check --json 2>&1) || { fail_msg "compact --check --json gagal -> $out"; out=""; }
echo "$out" | grep -q '^{"file":"facts.txt","before":4,"after":2,"removed":2,"check":true}$' || fail_msg "JSON CHECK salah: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "berkas berubah pada --check --json"

# 3) Urutan opsi bebas (--json --check) dan tanpa duplikat -> removed=0.
printf 'add | 21 31 41 | 93\njumlahkan | 7 8 | 15\n' > "$V/clean.txt"
out=$("$RB1" vault compact "$V/vault.idx" "$V/clean.txt" --json --check 2>&1) || { fail_msg "urutan opsi gagal -> $out"; out=""; }
echo "$out" | grep -q '"removed":0' || fail_msg "clean bukan removed=0: $out"

# 4) Dataset tidak valid tetap ditolak pada --check.
printf 'add | 21 31 41 | 93\nadd | 21 31 41 | 999\n' > "$V/conflict.txt"
if "$RB1" vault compact "$V/vault.idx" "$V/conflict.txt" --check >/dev/null 2>&1; then fail_msg "konflik diterima pada --check"; fi
[[ $(grep -c '999' "$V/conflict.txt") -eq 1 ]] || fail_msg "conflict.txt berubah pada --check"

# 5) Opsi asing / argumen kurang ditolak.
if "$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi
if "$RB1" vault compact "$V/vault.idx" >/dev/null 2>&1; then fail_msg "argumen kurang diterima"; fi

# 6) Setelah --check, compact biasa tetap menghapus duplikat.
out=$("$RB1" vault compact "$V/vault.idx" "$V/facts.txt" 2>&1) || { fail_msg "compact biasa gagal -> $out"; out=""; }
echo "$out" | grep -q '^COMPACT file=facts.txt before=4 after=2 removed=2$' || fail_msg "compact setelah check salah: $out"
[[ $(grep -vc '^#' "$V/facts.txt") -eq 2 ]] || fail_msg "facts.txt bukan 2 baris fakta"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T88 OK"
