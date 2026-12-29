#!/usr/bin/env bash
# Tes penerimaan T66: alias --version/-v dan --help/-h pada rb1.
set -uo pipefail

RB1="$1"
MODEL="$2"
fail=0
fail_msg() { echo "GAGAL T66: $*"; fail=1; }

version=$("$RB1" version 2>&1) || { fail_msg "version gagal"; version=""; }
long=$("$RB1" --version 2>&1) || { fail_msg "--version gagal"; long=""; }
short=$("$RB1" -v 2>&1) || { fail_msg "-v gagal"; short=""; }
[[ -n "$version" ]] || fail_msg "versi kosong"
first_line=$(head -n 1 <<<"$version")
[[ "$long" == "$first_line" ]] || fail_msg "--version ($long) != baris pertama version ($first_line)"
[[ "$short" == "$first_line" ]] || fail_msg "-v ($short) != baris pertama version ($first_line)"

help_long=$("$RB1" --help 2>&1) || { fail_msg "--help gagal"; help_long=""; }
help_short=$("$RB1" -h 2>&1) || { fail_msg "-h gagal"; help_short=""; }
grep -q '^Commands:' <<<"$help_long" || fail_msg "--help tanpa daftar Commands"
grep -q 'rb1 serve <model.rbn>' <<<"$help_long" || fail_msg "--help tanpa baris serve"
[[ "$help_long" == "$help_short" ]] || fail_msg "-h dan --help berbeda"

# Alias hanya untuk argc == 2: dengan argumen tambahan perilakunya sama seperti perintah asing.
if "$RB1" --version --json >/dev/null 2>&1; then
    fail_msg "--version --json diterima (harus ditolak)"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T66 OK"
