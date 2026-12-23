#!/usr/bin/env bash
# Gerbang verifikasi RB1. Dipakai CI dan bisa dijalankan manual.
# Pemakaian: bash scripts/verify.sh [ID_TUGAS_AGEN]
set -euo pipefail
cd "$(dirname "$0")/.."
TASK="${1:-}"
OUT=reports/local
M=$OUT/models
rm -rf build "$OUT"
mkdir -p "$M"

cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2 2>&1 | tee "$OUT/build.log"
ctest --test-dir build -C Release --no-tests=error --output-on-failure
RB1=build/rb1

echo "== train + hold-out"
$RB1 train data/train.txt data/validation.txt "$M/base.rbn" | tee "$OUT/train.log"
$RB1 eval "$M/base.rbn" data/validation.txt | tee "$OUT/eval_base.log"

echo "== determinisme"
$RB1 train data/train.txt data/validation.txt "$M/base2.rbn" >/dev/null
cmp "$M/base.rbn" "$M/base2.rbn"
if grep -q $'\r' "$M/base.rbn"; then
    echo "GAGAL: model memuat byte CR (line ending tidak portabel)"
    exit 1
fi

echo "== gambar PBM"
$RB1 image "$M/base.rbn" jumlahkan data/sample.pbm | tee "$OUT/image.log"
grep -q 'RESULT=13 ' "$OUT/image.log"

echo "== upgrade"
$RB1 upgrade "$M/base.rbn" data/upgrade_train.txt data/upgrade_validation.txt "$M/upgraded.rbn" | tee "$OUT/upgrade.log"
$RB1 eval "$M/upgraded.rbn" data/upgrade_validation.txt | tee "$OUT/eval_upgraded.log"
$RB1 eval "$M/upgraded.rbn" data/validation.txt | tee "$OUT/eval_retention.log"

echo "== upgrade yang bertentangan harus ditolak (exit 2)"
rc=0
$RB1 upgrade "$M/base.rbn" tests/accept/conflict_train.txt data/validation.txt "$M/rejected.rbn" >"$OUT/conflict.log" 2>&1 || rc=$?
if [[ $rc -ne 2 || -e "$M/rejected.rbn" ]]; then
    cat "$OUT/conflict.log"
    echo "GAGAL: upgrade bertentangan tidak ditolak (exit $rc)"
    exit 1
fi

echo "== tes penerimaan"
ids=$(sed -nE 's/^- \[x\] (T[0-9]+) \(agent\).*/\1/p' PLAN_RB1.md)
for id in $ids $TASK; do
    if [[ -f tests/accept/$id.sh ]]; then
        bash "tests/accept/$id.sh" "$RB1" "$M/upgraded.rbn"
        echo "LULUS $id"
    fi
done
echo "VERIFIKASI LULUS"
