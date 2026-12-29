#!/usr/bin/env bash
# Tes penerimaan T87: rb1 vault compact (deduplikasi dataset fakta, slice B3 RB2).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T87: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM >/dev/null 2>&1 || { fail_msg "derive gagal"; exit 1; }

printf '# komentar\nadd | 21 31 41 | 93\njumlahkan | 7 8 | 15\nadd | 21 31 41 | 93\nadd | 15 16 17 | 48\njumlahkan | 7 8 | 15\nadd | 21 31 41 | 93\njumlahkan | 1 2 | 3\n' > "$V/facts.txt"

# 1) Compact teks: 5 fakta -> 3 unik, removed=2, komentar dipertahankan.
out=$("$RB1" vault compact "$V/vault.idx" "$V/facts.txt" 2>&1) || { fail_msg "compact gagal -> $out"; out=""; }
echo "$out" | grep -q '^COMPACT file=facts.txt before=7 after=4 removed=3$' || fail_msg "keluaran compact salah: $out"
[[ $(grep -vc '^#' "$V/facts.txt") -eq 4 ]] || fail_msg "facts.txt bukan 4 baris fakta"
grep -q '^# komentar$' "$V/facts.txt" || fail_msg "komentar hilang"
[[ $(grep -c '^add | 21 31 41 | 93$' "$V/facts.txt") -eq 1 ]] || fail_msg "duplikat add masih ada"
if [[ -e "$V/facts.txt.tmp" ]]; then fail_msg "berkas sementara tertinggal"; fi

# 2) Compact ulang: removed=0, berkas tidak berubah.
before=$(cat "$V/facts.txt")
out=$("$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --json 2>&1) || { fail_msg "compact ulang gagal -> $out"; out=""; }
echo "$out" | grep -q '^{"file":"facts.txt","before":4,"after":4,"removed":0}$' || fail_msg "JSON compact ulang salah: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "berkas berubah saat removed=0"

# 3) Path relatif terhadap direktori vault.
out=$("$RB1" vault compact "$V/vault.idx" facts.txt --json 2>&1) || { fail_msg "compact path relatif gagal -> $out"; out=""; }
echo "$out" | grep -q '"removed":0' || fail_msg "path relatif gagal: $out"

# 4) Dataset tidak valid ditolak tanpa mengubah berkas (konflik, instruksi asing, baris rusak, desimal).
printf 'add | 21 31 41 | 93\nadd | 21 31 41 | 999\n' > "$V/conflict.txt"
if "$RB1" vault compact "$V/vault.idx" "$V/conflict.txt" >/dev/null 2>&1; then fail_msg "konflik diterima"; fi
[[ $(grep -c '999' "$V/conflict.txt") -eq 1 ]] || fail_msg "conflict.txt berubah"
printf 'add | 21 31 41 | 93\nhalo | 1 2 | 3\n' > "$V/unknown.txt"
if "$RB1" vault compact "$V/vault.idx" "$V/unknown.txt" >/dev/null 2>&1; then fail_msg "instruksi asing diterima"; fi
[[ $(grep -c 'halo' "$V/unknown.txt") -eq 1 ]] || fail_msg "unknown.txt berubah"
printf 'tanpa pemisah\n' > "$V/broken.txt"
if "$RB1" vault compact "$V/vault.idx" "$V/broken.txt" >/dev/null 2>&1; then fail_msg "baris rusak diterima"; fi
printf 'add | 1.5 2.5 | 4\n' > "$V/decimal.txt"
if "$RB1" vault compact "$V/vault.idx" "$V/decimal.txt" >/dev/null 2>&1; then fail_msg "baris desimal diterima"; fi

# 5) Berkas kosong/komentar saja -> before=0 after=0 removed=0.
printf '# hanya komentar\n\n' > "$V/empty.txt"
out=$("$RB1" vault compact "$V/vault.idx" "$V/empty.txt" --json 2>&1) || { fail_msg "compact kosong gagal -> $out"; out=""; }
echo "$out" | grep -q '"before":0,"after":0,"removed":0' || fail_msg "compact kosong salah: $out"

# 6) Berkas hilang / di luar vault / opsi asing ditolak.
if "$RB1" vault compact "$V/vault.idx" "$V/hilang.txt" >/dev/null 2>&1; then fail_msg "berkas hilang diterima"; fi
if "$RB1" vault compact "$V/vault.idx" "$TMP/luar.txt" >/dev/null 2>&1; then fail_msg "berkas di luar vault diterima"; fi
if "$RB1" vault compact "$V/vault.idx" "$V/facts.txt" --nope >/dev/null 2>&1; then fail_msg "opsi asing diterima"; fi

# 7) Hasil compact tetap valid untuk vault facts dan vault derive.
"$RB1" vault facts "$V/vault.idx" "$V/facts.txt" >/dev/null 2>&1 || fail_msg "facts hasil compact tidak valid"
"$RB1" vault derive "$V/vault.idx" "$V/facts.txt" data/validation.txt "$V/from_compact.rbn" SUM >/dev/null 2>&1 || fail_msg "derive dari facts compact gagal"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T87 OK"
