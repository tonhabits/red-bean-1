#!/usr/bin/env bash
# Tes penerimaan T22: batas nilai 10^12 untuk data nyata + guard overflow square sum.
set -uo pipefail

RB1="$1"
MODEL="$2"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
fail_msg() { echo "GAGAL T22: $*"; fail=1; }

expect_ok() {
    local desc="$1"; shift
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then fail_msg "$desc (exit $rc) -> $out"; return 1; fi
    printf '%s\n' "$out"
}

# 1) Nilai mentah populasi (> 1.000.000) diterima dan dijumlahkan benar.
out=$(expect_ok "sum besar" "$RB1" ask "$MODEL" jumlahkan "281190067 336755052")
grep -q 'RESULT=617945119 ' <<<"$out" || fail_msg "sum besar salah -> $out"
out=$(expect_ok "sum besar kalimat" "$RB1" ask "$MODEL" jumlahkan "281190067 336755052" --sentence)
grep -q 'SENTENCE=jumlah 281190067+336755052 adalah 617945119' <<<"$out" || fail_msg "kalimat besar salah -> $out"

# 2) Nilai di atas 10^12 tetap ditolak.
out=$("$RB1" ask "$MODEL" jumlahkan "1000000000001 1" 2>&1) || true
grep -q 'Input value outside supported range' <<<"$out" || fail_msg "batas atas tidak ditegakkan -> $out"

# 3) Square sum atas nilai besar tidak overflow diam-diam: harus error jelas.
out=$("$RB1" ask "$MODEL" energi "4000000000 4000000000 4000000000" 2>&1) || true
if grep -q 'RESULT=' <<<"$out"; then fail_msg "square sum overflow seharusnya ditolak -> $out"; fi
grep -q 'overflow' <<<"$out" || fail_msg "pesan overflow tidak muncul -> $out"

# 4) Agregat data nyata World Bank (file repo) cocok dengan hitungan awk terpisah.
DATA="$ROOT/data/worldbank_population_2023.txt"
VALS=$(awk '!/^#/ && NF >= 2 { printf "%.0f ", $NF }' "$DATA")
EXPECT=$(awk -v vals="$VALS" 'BEGIN { n = split(vals, a, " "); s = 0; for (i = 1; i <= n; i++) s += a[i]; printf "%.0f\n", s }')
out=$(expect_ok "sum worldbank" "$RB1" ask "$MODEL" jumlahkan "$VALS")
grep -q "RESULT=$EXPECT " <<<"$out" || fail_msg "sum worldbank salah (harap $EXPECT) -> $out"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T22 OK"
