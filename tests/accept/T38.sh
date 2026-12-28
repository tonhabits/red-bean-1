#!/usr/bin/env bash
# Tes penerimaan T38: rb1 stream menerima --sentence dan --json (satu baris per input).
set -uo pipefail

RB1="$1"
MODEL="$2"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
fail_msg() { echo "GAGAL T38: $*"; fail=1; }

run_stream() {
    printf '%s' "$1" | "$RB1" stream "$MODEL" "${@:2}" 2>&1
}

# 1) Default tetap satu baris per input.
out=$(run_stream 'jumlahkan | 2 3 9
')
grep -q '^EXPERT=SUM RESULT=14 ROUTER_MARGIN=1$' <<<"$out" || fail_msg "default -> $out"

# 2) --sentence menambahkan SENTENCE= pada baris yang sama.
out=$(run_stream 'jumlahkan | 2 3 9
' --sentence)
grep -q '^EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 SENTENCE=jumlah 2+3+9 adalah 14$' <<<"$out" || fail_msg "--sentence -> $out"

# 3) --json menghasilkan JSON satu baris dengan field answer/sentence/result.
out=$(run_stream 'jumlahkan | 2 3 9
' --json)
grep -q '"expert":"SUM"' <<<"$out" || fail_msg "--json expert -> $out"
grep -q '"result":"14"' <<<"$out" || fail_msg "--json result -> $out"
grep -q '"sentence":"jumlah 2+3+9 adalah 14"' <<<"$out" || fail_msg "--json sentence -> $out"
grep -q '"known":true' <<<"$out" || fail_msg "--json known -> $out"

# 4) Banyak baris: satu baris keluaran per input.
out=$(run_stream 'jumlahkan | 2 3 9
jangan jumlahkan | 2 3 9
' --json)
lines=$(wc -l <<<"$out")
[[ "$lines" -eq 2 ]] || fail_msg "jumlah baris $lines -> $out"
grep -q '"known":false' <<<"$out" || fail_msg "negasi known:false -> $out"

# 5) Baris rusak tetap satu baris JSON error (tidak crash).
out=$(run_stream 'jumlahkan | x y
' --json)
grep -q '"error"' <<<"$out" || fail_msg "error json -> $out"
lines=$(wc -l <<<"$out")
[[ "$lines" -eq 1 ]] || fail_msg "error lines $lines -> $out"

# 6) Opsi tak dikenal ditolak.
if printf 'jumlahkan | 2 3 9\n' | "$RB1" stream "$MODEL" --nope >/dev/null 2>&1; then
    fail_msg "opsi tak dikenal diterima"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T38 OK"
