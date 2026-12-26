#!/usr/bin/env bash
# Tes penerimaan T12 (skor popcount native + LUT6). Pemakaian: T12.sh <rb1> <model.rbn>
set -uo pipefail

RB1="$1"
MODEL="$2"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

fail_msg() {
    echo "GAGAL T12: $*"
    fail=1
}

expect_ok() {
    local desc="$1"
    shift
    local out rc=0
    out=$("$@" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then
        fail_msg "$desc (exit $rc) -> $out"
        return 1
    fi
    printf '%s\n' "$out"
}

expect_grep() {
    local desc="$1"
    local pattern="$2"
    local text="$3"
    grep -qE -- "$pattern" <<<"$text" || fail_msg "$desc: tidak cocok /$pattern/ -> $text"
}

# 1) Bench pada model teks (indeks bit dibangun dari bobot ±1).
out=$(expect_ok "bench teks" "$RB1" bench "$MODEL" 1000)
expect_grep "uses popcount" '^BENCH_USES_POPCOUNT=1$' "$out"
expect_grep "scores identik" '^SCORES_IDENTICAL=1$' "$out"
expect_grep "prediksi identik" '^PREDICTIONS_IDENTICAL=1$' "$out"
expect_grep "instr loop ns" '^BENCH_INSTR_LOOP_NS=[0-9]' "$out"
expect_grep "instr popcount ns" '^BENCH_INSTR_POPCOUNT_NS=[0-9]' "$out"
expect_grep "instr speedup" '^BENCH_INSTR_SPEEDUP=[0-9]' "$out"
expect_grep "core loop ns" '^BENCH_CORE_LOOP_NS=[0-9]' "$out"
expect_grep "core popcount ns" '^BENCH_CORE_POPCOUNT_NS=[0-9]' "$out"
expect_grep "core speedup" '^BENCH_CORE_SPEEDUP=[0-9]' "$out"

# 2) Bench pada model RB1W1 terpacking.
expect_ok "pack" "$RB1" pack "$MODEL" "$TMP/upgraded.rbn1" >/dev/null
out=$(expect_ok "bench RB1W1" "$RB1" bench "$TMP/upgraded.rbn1" 1000)
expect_grep "uses popcount packed" '^BENCH_USES_POPCOUNT=1$' "$out"
expect_grep "scores identik packed" '^SCORES_IDENTICAL=1$' "$out"
expect_grep "prediksi identik packed" '^PREDICTIONS_IDENTICAL=1$' "$out"

# 3) Model dengan bobot non-±1 jatuh kembali ke skor loop.
printf 'RB1_ROUTER_LAB_V1\njumlahkan SUM 2\nEND_RB1\n' >"$TMP/wide.rbn"
out=$(expect_ok "bench fallback" "$RB1" bench "$TMP/wide.rbn" 100)
expect_grep "fallback loop" '^BENCH_USES_POPCOUNT=0$' "$out"
expect_grep "fallback scores identik" '^SCORES_IDENTICAL=1$' "$out"
out=$(expect_ok "ask fallback" "$RB1" ask "$TMP/wide.rbn" jumlahkan "2 3 9")
expect_grep "fallback ask" '^EXPERT=SUM RESULT=14 ' "$out"

# 4) Paritas probe teks vs RB1W1 (positif, campuran, negasi).
for q in "jumlahkan" "terbesar" "energi" "add minimum" "jumlahkan add" "tolong terbesar"; do
    a=$("$RB1" ask "$MODEL" "$q" "2 3 9" 2>&1)
    b=$("$RB1" ask "$TMP/upgraded.rbn1" "$q" "2 3 9" 2>&1)
    [[ "$a" == "$b" ]] || fail_msg "paritas '$q': teks='$a' packed='$b'"
done

for q in "jangan jumlahkan" "jumlahkan terbesar" "terbesar terkecil" "not maximum"; do
    a=$("$RB1" ask "$MODEL" "$q" "2 3 9" 2>&1)
    b=$("$RB1" ask "$TMP/upgraded.rbn1" "$q" "2 3 9" 2>&1)
    [[ "$a" == "$b" && "$a" == "UNKNOWN" ]] || fail_msg "penolakan '$q': teks='$a' packed='$b'"
done

# 5) Paritas eval pada kedua dataset validasi.
for ds in validation.txt upgrade_validation.txt; do
    a=$("$RB1" eval "$MODEL" "$ROOT/data/$ds" 2>&1)
    b=$("$RB1" eval "$TMP/upgraded.rbn1" "$ROOT/data/$ds" 2>&1)
    [[ "$a" == "$b" ]] || fail_msg "eval paritas $ds: teks='$a' packed='$b'"
done

# 6) Sintesis LUT upgraded (12 fitur, 4096 state).
out=$(expect_ok "lut upgraded" "$RB1" lut "$MODEL")
expect_grep "lut fitur" '^LUT_FEATURES=12$' "$out"
expect_grep "lut states" '^LUT_STATES=4096$' "$out"
expect_grep "lut table bytes" '^LUT_TABLE_BYTES=1536$' "$out"
expect_grep "lut6 count" '^LUT6_TABLE=192$' "$out"
expect_grep "lut equivalent" '^LUT_EQUIVALENT=1$' "$out"

# 7) Sintesis LUT base (7 fitur, 128 state).
expect_ok "train base" "$RB1" train "$ROOT/data/train.txt" "$ROOT/data/validation.txt" "$TMP/base.rbn" >/dev/null
out=$(expect_ok "lut base" "$RB1" lut "$TMP/base.rbn")
expect_grep "lut base fitur" '^LUT_FEATURES=7$' "$out"
expect_grep "lut base states" '^LUT_STATES=128$' "$out"
expect_grep "lut base table bytes" '^LUT_TABLE_BYTES=48$' "$out"
expect_grep "lut base lut6" '^LUT6_TABLE=6$' "$out"
expect_grep "lut base equivalent" '^LUT_EQUIVALENT=1$' "$out"

exit $fail
