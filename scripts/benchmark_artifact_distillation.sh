#!/usr/bin/env bash
# Benchmark prototipe Artifact Distillation (T3 "red-bean tiny model"): siswa (RB1) mengueri bank
# artefak deterministik (frasa -> instruksi kanonik -> expert) saat inferensi, TANPA gradient update.
# Membandingkan akurasi RB1 tanpa bank (base) vs dengan bank pada tugas tertutup.
# Status bank: SIMULASI guru (disusun deterministik untuk prototipe; bukan output API frontier).
# Pemakaian: bash scripts/benchmark_artifact_distillation.sh
# Env opsional: RB1=<path biner> MODEL=<path model.rbn> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
MODEL="${MODEL:-releases/v0.85.0/rb1-v0.85.0-experts15.rbn}"
OUT="${OUT:-reports/ARTIFACT_DISTILLATION_V1.md}"
WORK="${WORK:-reports/local/bench_artifact_distillation}"
BANK="scripts/artifact_bank_v1.txt"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"

[[ -x "$RB1" ]] || { echo "GAGAL: biner tidak ada: $RB1" >&2; exit 1; }
[[ -f "$MODEL" ]] || { echo "GAGAL: model tidak ada: $MODEL" >&2; exit 1; }
[[ -f "$BANK" ]] || { echo "GAGAL: bank tidak ada: $BANK" >&2; exit 1; }

TASKS="$WORK/tasks.txt"
cat > "$TASKS" <<'T'
tambahin | 2 3 4 | SUM
totalin | 5 6 7 | SUM
angka paling gede | 8 9 4 | MAX
paling besar | 3 7 5 | MAX
nilai paling kecil | 8 9 4 | MIN
paling kecil | 4 6 2 | MIN
ratanya | 4 6 8 | MEAN
hitung rata | 2 4 6 | MEAN
nilai tengahnya | 1 2 3 4 5 | MEDIAN
mediannya | 1 2 3 4 5 | MEDIAN
selisihnya | 9 4 | DIFF
urutan naik | 5 1 3 | RANK
peringkatnya | 5 1 3 | RANK
bentang nilai | 2 3 4 | RANGE
rentangnya | 2 3 4 | RANGE
hasil kali | 2 3 4 | PRODUCT
kaliin | 2 3 4 | PRODUCT
fpb dua angka | 12 18 | GCD
kpk dua angka | 4 6 | LCM
nilai yang sering muncul | 1 2 2 3 | MODE
T

BANK_ENTRIES=$(grep -vc '^#' "$BANK" || true)
TOTAL=0; BASE_OK=0; BANK_OK=0
ROWS=""
while IFS='|' read -r phrase numbers expected; do
    phrase="$(printf '%s' "$phrase" | sed 's/^ *//; s/ *$//')"
    numbers="$(printf '%s' "$numbers" | sed 's/^ *//; s/ *$//')"
    expected="$(printf '%s' "$expected" | sed 's/^ *//; s/ *$//')"
    [[ -z "$phrase" ]] && continue
    TOTAL=$((TOTAL + 1))
    base_out=$("$RB1" ask "$MODEL" "$phrase" "$numbers" 2>&1 || true)
    base_exp=$(sed -nE 's/^EXPERT=([A-Z_]+) .*/\1/p' <<<"$base_out" | head -n1)
    base_exp="${base_exp:-UNKNOWN}"
    base_status="SALAH"
    if [[ "$base_exp" == "$expected" ]]; then base_status="BENAR"; BASE_OK=$((BASE_OK + 1)); fi
    canonical=$(awk -F'|' -v p="$phrase" '{ gsub(/^ +| +$/, "", $1); gsub(/^ +| +$/, "", $2); if ($1 == p) { print $2; exit } }' "$BANK")
    if [[ -z "$canonical" ]]; then
        echo "GAGAL: frasa tidak ada di bank: $phrase" >&2; exit 1
    fi
    bank_out=$("$RB1" ask "$MODEL" "$canonical" "$numbers" 2>&1 || true)
    bank_exp=$(sed -nE 's/^EXPERT=([A-Z_]+) .*/\1/p' <<<"$bank_out" | head -n1)
    bank_exp="${bank_exp:-UNKNOWN}"
    bank_status="SALAH"
    if [[ "$bank_exp" == "$expected" ]]; then bank_status="BENAR"; BANK_OK=$((BANK_OK + 1)); fi
    ROWS+="| $phrase | $expected | $base_exp ($base_status) | $canonical → $bank_exp ($bank_status) |"$'\n'
done < "$TASKS"

RECOVERY=$(python3 -c "print(f'{${BANK_OK}/${TOTAL}:.2f}')")
BASE_PCT=$(python3 -c "print(f'{${BASE_OK}*100/${TOTAL}:.1f}')")
BANK_PCT=$(python3 -c "print(f'{${BANK_OK}*100/${TOTAL}:.1f}')")

{
    echo "# Prototipe Artifact Distillation RB1 v1 (T3 — red-bean tiny model)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_artifact_distillation.sh\` (tanpa angka manual)"
    echo "- Bank: \`$BANK\` — $BANK_ENTRIES entri (frasa → instruksi kanonik → expert); status: SIMULASI guru"
    echo
    echo "## Ringkasan"
    echo
    echo "- Tugas tertutup: $TOTAL (parafrase instruksi di luar kosakata router)"
    echo "- RB1 tanpa bank (base): $BASE_OK/$TOTAL benar (${BASE_PCT}%)"
    echo "- RB1 dengan bank artefak: $BANK_OK/$TOTAL benar (${BANK_PCT}%)"
    echo "- Rasio pemulihan perilaku (dengan bank / target): ${RECOVERY}"
    echo "- Gradient update: 0 (bank dikueri saat inferensi)"
    echo
    echo "## Rincian"
    echo
    echo "| Frasa | Expert diharapkan | Base RB1 | Dengan bank |"
    echo "|---|---|---|---|"
    printf '%s' "$ROWS"
    echo
    echo "## Metode & kejujuran"
    echo
    echo "- Mekanisme yang diuji: guru mengeksternalisasi prosedur ke bank artefak; siswa (RB1) mengueri"
    echo "  bank saat inferensi lalu menjalankan instruksi kanonik lewat router + expert deterministik,"
    echo "  tanpa perubahan bobot (selaras \`docs/INSIGHTS-AI.md\` §3 Artifact Distillation)."
    echo "- **Status bank: SIMULASI guru** — entri disusun deterministik untuk membuktikan mekanisme,"
    echo "  BUKAN output API GPT/Claude (tidak ada panggilan API di benchmark ini). Produksi berikutnya:"
    echo "  bank ditulis dari guru frontier terbaru yang tersedia + audit lisensi."
    echo "- Tugas tertutup & kecil (20 tugas); hasil tidak mengklaim generalisasi bahasa umum."
    echo "- Bank prototipe di \`scripts/\` (di luar hitungan artefak B4); bila dipindah ke artefak rilis,"
    echo "  ukurannya masuk anggaran ≤1 MB (headroom T1 ±176 KB)."
} >"$OUT"

echo "ARTIFACT_DISTILLATION_OK tasks=${TOTAL} base=${BASE_OK} bank=${BANK_OK} recovery=${RECOVERY} bank_entries=${BANK_ENTRIES}"
if [[ "$BANK_OK" != "$TOTAL" ]]; then exit 1; fi
