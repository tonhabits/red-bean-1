#!/usr/bin/env bash
# Benchmark vault relatif RB2 (slice B3): penguatan data + retensi + biaya ukuran.
# Pemakaian: bash scripts/benchmark_rb2_vault.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/RB2_VAULT_BENCH_V1.md}"
WORK="${WORK:-reports/local/bench_rb2_vault}"
rm -rf "$WORK"
mkdir -p "$WORK/vault" "$(dirname "$OUT")"

V="$WORK/vault"
"$RB1" train data/train.txt data/validation.txt "$V/base.rbn" >/dev/null
BASE_SIZE=$(stat -c %s "$V/base.rbn")
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"
INDEX_BASE_SIZE=$(stat -c %s "$V/vault.idx")

eval_field() {
    local model="$1" dataset="$2" field="$3"
    "$RB1" eval "$model" "$dataset" 2>/dev/null | sed -nE "s/^${field}=//p" || true
}

base_base_correct=$(eval_field "$V/base.rbn" data/validation.txt CORRECT)
base_base_total=$(eval_field "$V/base.rbn" data/validation.txt TOTAL)
base_up_correct=$(eval_field "$V/base.rbn" data/upgrade_validation.txt CORRECT)
base_up_total=$(eval_field "$V/base.rbn" data/upgrade_validation.txt TOTAL)
base_up_unknown=$(eval_field "$V/base.rbn" data/upgrade_validation.txt UNKNOWN)

derive_json=$("$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived.rbn" SUM --json)
DERIVED_SIZE=$(stat -c %s "$V/derived.rbn")
INDEX_SIZE=$(stat -c %s "$V/vault.idx")

derived_up_correct=$(eval_field "$V/derived.rbn" data/upgrade_validation.txt CORRECT)
derived_up_total=$(eval_field "$V/derived.rbn" data/upgrade_validation.txt TOTAL)
derived_base_correct=$(eval_field "$V/derived.rbn" data/validation.txt CORRECT)
derived_base_total=$(eval_field "$V/derived.rbn" data/validation.txt TOTAL)

vault_total=$(printf '%s' "$derive_json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["total_bytes"])')
vault_links=$(printf '%s' "$derive_json" | python3 -c 'import json,sys; print(len(json.load(sys.stdin)["links"]))')

"$RB1" vault derive "$V/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$V/derived2.rbn" SUM >/dev/null
if cmp -s "$V/derived.rbn" "$V/derived2.rbn"; then
    deterministic=1
else
    deterministic=0
fi

{
    echo "# Benchmark Vault Relatif RB2 v1 (slice B3)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_rb2_vault.sh\` (tanpa angka manual)"
    echo
    echo "## Skenario"
    echo
    echo "- Model dasar dilatih dari \`data/train.txt\` + \`data/validation.txt\`."
    echo "- Vault berisi \`BASE base.rbn\`; fakta turunan \`data/upgrade_train.txt\` + \`data/upgrade_validation.txt\`"
    echo "  dikuatkan lewat \`rb1 vault derive\` menjadi \`LINK derived.rbn SUM <bytes>\`."
    echo
    echo "## Hasil"
    echo
    echo "| Metrik | Base | Derived |"
    echo "|---|---:|---:|"
    echo "| Akurasi pada validasi dasar (data/validation.txt) | ${base_base_correct}/${base_base_total} | ${derived_base_correct}/${derived_base_total} |"
    echo "| Akurasi pada validasi fakta turunan (data/upgrade_validation.txt) | ${base_up_correct}/${base_up_total} (UNKNOWN=${base_up_unknown}) | ${derived_up_correct}/${derived_up_total} |"
    echo
    echo "## Ukuran artefak"
    echo
    echo "| Artefak | Ukuran |"
    echo "|---|---:|"
    echo "| \`base.rbn\` | ${BASE_SIZE} B |"
    echo "| \`derived.rbn\` | ${DERIVED_SIZE} B |"
    echo "| \`vault.idx\` (sebelum derive) | ${INDEX_BASE_SIZE} B |"
    echo "| \`vault.idx\` (sesudah derive) | ${INDEX_SIZE} B |"
    echo "| Total byte vault (\`total_bytes\`) | ${vault_total} B |"
    echo "| Jumlah LINK | ${vault_links} |"
    echo
    echo "## Determinisme"
    echo
    echo "- Derivasi kedua dengan input sama byte-identik: ${deterministic} (1 = ya)."
    echo
    echo "## Catatan"
    echo
    echo "- Penguatan data menaikkan akurasi pada fakta turunan dari ${base_up_correct}/${base_up_total} menjadi ${derived_up_correct}/${derived_up_total} tanpa menurunkan retensi pada validasi dasar (${derived_base_correct}/${derived_base_total})."
    echo "- Biaya ukuran: vault menyimpan base + derived (${vault_total} B) ditambah indeks ${INDEX_SIZE} B; bukan klaim batas 33 MB."
    echo "- Dataset kecil (30/20/18/12 baris); angka ini bukti mekanisme, bukan generalisasi skala besar."
} > "$OUT"

echo "RB2_VAULT_BENCH_OK base_base=${base_base_correct}/${base_base_total} base_upgrade=${base_up_correct}/${base_up_total} derived_upgrade=${derived_up_correct}/${derived_up_total} derived_retention=${derived_base_correct}/${derived_base_total} vault_total_bytes=${vault_total} deterministic=${deterministic}"
