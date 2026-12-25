#!/usr/bin/env bash
# Substrate Scaling v0 — engine dibekukan, substrat RBN diperbesar (alias instruksi).
# Pemakaian: bash scripts/substrate_scaling.sh
# Env opsional: RB1=<biner> OUT=<laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/SUBSTRATE_SCALING_V0.md}"
WORK="${WORK:-reports/local/substrate}"
rm -rf "$WORK"
mkdir -p "$WORK/models" "$(dirname "$OUT")"

"$RB1" train data/train.txt data/validation.txt "$WORK/models/base.rbn" >/dev/null
ENGINE_BYTES=$(stat -c %s "$RB1")
BASE_BYTES=$(stat -c %s "$WORK/models/base.rbn")

awk -v work="$WORK" '
function next_rand() {
    seed = (seed * 48271) % 2147483647
    return seed
}
function pair(   a, b) {
    a = (next_rand() % 2001) - 1000
    b = (next_rand() % 2001) - 1000
    if (a == b) b = a + 1
    return a " " b
}
function expected(e, a, b) {
    if (e == "SUM") return a + b
    if (e == "MAX") return (a > b ? a : b)
    if (e == "MIN") return (a < b ? a : b)
    if (e == "COUNT") return 2
    if (e == "RANGE") return (a > b ? a - b : b - a)
    return a * a + b * b
}
function emit(file, prefix, i, e, off,   k, p, a, b) {
    for (k = 0; k < 2; k++) {
        p = pair()
        split(p, v, " ")
        a = v[1] + 0 + off; b = v[2] + 0
        print prefix i " | " a " " b " | " expected(e, a, b) > file
    }
}
BEGIN {
    seed = 20261225
    split("SUM MAX MIN COUNT RANGE SQUARE_SUM", exps, " ")
    split("10 100 500 1000 2000", sizes, " ")
    for (s = 1; s <= 5; s++) {
        n = sizes[s] + 0
        m = (n < 200 ? n : 200)
        for (i = 1; i <= n; i++) {
            e = exps[(i - 1) % 6 + 1]
            emit(work "/train_" n ".txt", "alias", i, e, 0)
        }
        for (i = 1; i <= m; i++) {
            e = exps[(i - 1) % 6 + 1]
            emit(work "/val_" n ".txt", "alias", i, e, 1001)
        }
    }
}
'

echo "| Alias | Contoh latih | Contoh validasi | Ukuran RBN (B) | Fitur | Akurasi validasi | Coverage | Capability/KB | Engine:Substrat |" >"$WORK/table.md"
echo "|---:|---:|---:|---:|---:|---:|---:|---:|---:|" >>"$WORK/table.md"

for n in 10 100 500 1000 2000; do
    train_n=$(grep -c '|' "$WORK/train_$n.txt")
    val_n=$(grep -c '|' "$WORK/val_$n.txt")
    $RB1 upgrade "$WORK/models/base.rbn" "$WORK/train_$n.txt" "$WORK/val_$n.txt" "$WORK/models/m_$n.rbn" >"$WORK/upgrade_$n.log" 2>&1 || true
    if [[ ! -f "$WORK/models/m_$n.rbn" ]]; then
        echo "| $n | $train_n | $val_n | GAGAL | - | - | - | - | - |" >>"$WORK/table.md"
        continue
    fi
    $RB1 eval "$WORK/models/m_$n.rbn" "$WORK/val_$n.txt" >"$WORK/eval_$n.log" 2>&1 || true
    bytes=$(stat -c %s "$WORK/models/m_$n.rbn")
    feats=$($RB1 inspect "$WORK/models/m_$n.rbn" | sed -nE 's/^FEATURES=([0-9]+)/\1/p')
    acc=$(sed -nE 's/^ACCURACY=//p' "$WORK/eval_$n.log" | head -1)
    cov=$(sed -nE 's/^COVERAGE=//p' "$WORK/eval_$n.log" | head -1)
    cap_kb=$(awk -v a="$acc" -v b="$bytes" 'BEGIN { printf "%.4f", (b ? a * 1000 / b : 0) }')
    ratio=$(awk -v e="$ENGINE_BYTES" -v s="$bytes" 'BEGIN { printf "%.1f", (s ? e / s : 0) }')
    echo "| $n | $train_n | $val_n | $bytes | $feats | $acc | $cov | $cap_kb | ${ratio}:1 |" >>"$WORK/table.md"
done

{
    echo "# Substrate Scaling v0 — Engine Dibekukan, Substrat RBN Diperbesar"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Engine: \`$RB1\` ($ENGINE_BYTES byte, tidak berubah untuk semua baris)"
    echo "- Substrat dasar: \`base.rbn\` ($BASE_BYTES byte, 7 fitur)"
    echo "- Generator: \`scripts/substrate_scaling.sh\` (LCG seed 20261225, deterministik)"
    echo
    echo "## Kurva scaling"
    echo
    cat "$WORK/table.md"
    echo
    echo "## Catatan"
    echo
    echo "- Eksperimen ini menguji *routing substrate*: menambah alias instruksi di \`.rbn\` sementara biner engine tetap."
    echo "- Validasi memakai token alias yang sama dengan latih tetapi deret angka berbeda (hold-out input, bukan hold-out kosakata)."
    echo "- Capability/KB = akurasi × 1000 / ukuran RBN (byte). Engine:Substrat = byte engine : byte RBN."
    echo "- Ini belum menguji *knowledge substrate* RB3 (fakta/aturan Horn di vault); itu langkah berikutnya."
} >"$OUT"

cat "$OUT"
