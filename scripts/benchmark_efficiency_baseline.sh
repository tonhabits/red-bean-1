#!/usr/bin/env bash
# Baseline efisiensi RB1 (T0 "red-bean tiny model"): ukur artefak, waktu latih CPU, latensi
# inferensi CLI, dan kemampuan terverifikasi (lintas sumber v23) lalu hitung metrik
# kemampuan/byte, kemampuan/detik-latih, dan estimasi FLOP latih. Tanpa angka manual.
# Pemakaian: bash scripts/benchmark_efficiency_baseline.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
#               EFFICIENCY_SKIP_CROSSSOURCE=1 (mode cepat: benchmark PM2.5 110 tugas saja)
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/EFFICIENCY_BASELINE_V1.md}"
WORK="${WORK:-reports/local/bench_efficiency}"
SKIP_CROSS="${EFFICIENCY_SKIP_CROSSSOURCE:-0}"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"

# 1) Ukuran artefak B4 (terukur dari berkas)
size_out=$(RB1="$RB1" OUT="$WORK/size.md" WORK="$WORK/size_work" bash scripts/benchmark_artifact_size.sh 2>&1)
size_line=$(grep -m1 '^RB2_ARTIFACT_SIZE_OK ' <<<"$size_out")
[[ -n "$size_line" ]] || { echo "GAGAL: benchmark_artifact_size tidak menghasilkan ringkasan" >&2; exit 1; }
TOTAL_BYTES=$(sed -nE 's/^RB2_ARTIFACT_SIZE_OK total=([0-9]+) .*/\1/p' <<<"$size_line")
BUDGET_BYTES=$(sed -nE 's/^RB2_ARTIFACT_SIZE_OK total=[0-9]+ budget=([0-9]+) .*/\1/p' <<<"$size_line")
row_bytes() { grep -F "| $1" "$WORK/size.md" | head -n1 | awk -F'|' '{ gsub(/ /, "", $3); print $3 }'; }
BIN_BYTES=$(row_bytes 'Biner Linux `rb1`')
MODEL_BYTES=$(row_bytes 'Model 15 expert (.rbn + .rbn1)')
DATA_BYTES=$(row_bytes 'Data (alias')
SRC_BYTES=$(row_bytes 'Source (src/main.cpp + CMakeLists.txt)')
VAULT_BYTES=$(row_bytes 'Vault contoh (BASE + turunan + LINK + fakta)')

# 2) Latih model 15 expert (deterministik, CPU) — ukur waktu dinding & parse keluaran
t0=$(date +%s%N)
train_out=$("$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/v3.rbn" 2>&1)
t1=$(date +%s%N)
train_ns=$((t1 - t0))
epochs=$(sed -nE 's/^TRAINING_CONVERGED ([0-9]+) epochs$/\1/p' <<<"$train_out" | head -n1)
epochs="${epochs:-0}"
train_acc=$(sed -nE 's/^ACCURACY=([0-9.]+)$/\1/p' <<<"$train_out" | head -n1)
train_cov=$(sed -nE 's/^COVERAGE=([0-9.]+)$/\1/p' <<<"$train_out" | head -n1)
train_feat=$(sed -nE 's/^FEATURES=([0-9]+)$/\1/p' <<<"$train_out" | head -n1)
train_w=$(sed -nE 's/^NONZERO_WEIGHTS=([0-9]+)$/\1/p' <<<"$train_out" | head -n1)
[[ -s "$WORK/v3.rbn" ]] || { echo "GAGAL: model hasil latih tidak ada" >&2; exit 1; }
MODEL_V3_BYTES=$(wc -c < "$WORK/v3.rbn" | tr -d ' ')

# 3) Latensi inferensi CLI (100 pemanggilan, termasuk startup proses)
N=100
t2=$(date +%s%N)
for _ in $(seq 1 "$N"); do
    "$RB1" ask "$WORK/v3.rbn" jumlahkan "2 3 4" >/dev/null
done
t3=$(date +%s%N)
infer_ns=$((t3 - t2))

# 4) Kemampuan terverifikasi
if [[ "$SKIP_CROSS" == "1" ]]; then
    cap_out=$(RB1="$RB1" OUT="$WORK/cap.md" WORK="$WORK/cap_work" bash scripts/benchmark_worldbank_pm25_tasks.sh 2>&1)
    cap_line=$(grep -m1 '^Lulus: ' "$WORK/cap.md")
    CAP_PASS=$(sed -nE 's/^Lulus: ([0-9]+)\/([0-9]+)$/\1/p' <<<"$cap_line")
    CAP_TOTAL=$(sed -nE 's/^Lulus: ([0-9]+)\/([0-9]+)$/\2/p' <<<"$cap_line")
    CAP_SOURCES=1
    CAP_LABEL="benchmark PM2.5 World Bank (mode cepat)"
else
    cap_out=$(RB1="$RB1" OUT="$WORK/cross.md" WORK="$WORK/cross_work" bash scripts/benchmark_rb2_crosssource_v23.sh 2>&1)
    cap_line=$(grep -m1 '^RB2_CROSSSOURCE_BENCH_V23_OK ' <<<"$cap_out")
    CAP_PASS=$(sed -nE 's/^RB2_CROSSSOURCE_BENCH_V23_OK total=([0-9]+)\/([0-9]+) sources=([0-9]+)$/\1/p' <<<"$cap_line")
    CAP_TOTAL=$(sed -nE 's/^RB2_CROSSSOURCE_BENCH_V23_OK total=([0-9]+)\/([0-9]+) sources=([0-9]+)$/\2/p' <<<"$cap_line")
    CAP_SOURCES=$(sed -nE 's/^RB2_CROSSSOURCE_BENCH_V23_OK total=([0-9]+)\/([0-9]+) sources=([0-9]+)$/\3/p' <<<"$cap_line")
    CAP_LABEL="lintas sumber v23 (repo + 26 indikator World Bank)"
fi
[[ -n "${CAP_PASS:-}" && -n "${CAP_TOTAL:-}" && "$CAP_TOTAL" != "0" ]] || { echo "GAGAL: kemampuan tidak terbaca" >&2; exit 1; }

# 5) Hitung metrik (python, tanpa pembulatan manual)
METRICS=$(python3 - "$TOTAL_BYTES" "$BUDGET_BYTES" "$BIN_BYTES" "$MODEL_BYTES" "$DATA_BYTES" "$SRC_BYTES" "$VAULT_BYTES" "$MODEL_V3_BYTES" "$train_ns" "$epochs" "$N" "$infer_ns" "$CAP_PASS" "$CAP_TOTAL" "$CAP_SOURCES" "$train_feat" "$train_w" <<'PY'
import sys
(total, budget, binary, model, data, src, vault, v3, train_ns, epochs, n, infer_ns, cp, ct, cs, feat, nw) = sys.argv[1:]
total=int(total); budget=int(budget); binary=int(binary); model=int(model); data=int(data)
src=int(src); vault=int(vault); v3=int(v3); train_ns=int(train_ns); epochs=int(epochs)
n=int(n); infer_ns=int(infer_ns); cp=int(cp); ct=int(ct); cs=int(cs); feat=int(feat); nw=int(nw)
cap = cp / ct * 100.0
train_s = train_ns / 1e9
infer_ms = infer_ns / 1e6 / n
per_mb = cap / (total / 1e6) if total else 0.0
model_per_mb = cap / (model / 1e6) if model else 0.0
cap_per_train_s = cap / train_s if train_s > 0 else 0.0
# Estimasi kasar FLOP latih perceptron: epochs x 30 contoh x 15 expert x feat fitur x 2 operasi
flop_est = epochs * 30 * 15 * feat * 2 if epochs and feat else 0
print(f"CAP={cap:.2f}")
print(f"PER_MB={per_mb:.2f}")
print(f"MODEL_PER_MB={model_per_mb:.1f}")
print(f"TRAIN_S={train_s:.4f}")
print(f"TRAIN_MS={train_ns/1e6:.1f}")
print(f"CAP_PER_TRAIN_S={cap_per_train_s:.1f}")
print(f"INFER_MS={infer_ms:.2f}")
print(f"FLOP_EST={flop_est}")
print(f"PCT_BUDGET={total*100.0/budget:.2f}")
PY
)
getm() { sed -nE "s/^$1=(.*)$/\1/p" <<<"$METRICS"; }
CAP=$(getm CAP); PER_MB=$(getm PER_MB); MODEL_PER_MB=$(getm MODEL_PER_MB)
TRAIN_S=$(getm TRAIN_S); TRAIN_MS=$(getm TRAIN_MS); CAP_PER_TRAIN_S=$(getm CAP_PER_TRAIN_S)
INFER_MS=$(getm INFER_MS); FLOP_EST=$(getm FLOP_EST); PCT_BUDGET=$(getm PCT_BUDGET)

{
    echo "# Baseline Efisiensi RB1 (T0 — red-bean tiny model)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_efficiency_baseline.sh\` (terukur; tanpa angka manual)"
    echo "- Kemampuan: $CAP_LABEL — ${CAP_PASS}/${CAP_TOTAL} tugas, ${CAP_SOURCES} sumber"
    echo
    echo "## Ringkasan metrik"
    echo
    echo "| Metrik | Nilai | Status |"
    echo "|---|---:|---|"
    echo "| Kemampuan terverifikasi | ${CAP} poin (${CAP_PASS}/${CAP_TOTAL}) | FAKTA (benchmark) |"
    echo "| Ukuran artefak B4 | ${TOTAL_BYTES} byte (${PCT_BUDGET}% dari plafon ${BUDGET_BYTES}) | FAKTA (wc -c) |"
    echo "| Kemampuan / byte (artefak) | ${PER_MB} poin per MB | FAKTA (turunan) |"
    echo "| Kemampuan / byte (model .rbn + .rbn1) | ${MODEL_PER_MB} poin per MB | FAKTA (turunan) |"
    echo "| Waktu latih model 15 expert | ${TRAIN_S} dtk (${TRAIN_MS} ms; ${epochs} epoch; CPU) | FAKTA (terukur) |"
    echo "| Kemampuan / detik latih | ${CAP_PER_TRAIN_S} poin per detik | FAKTA (turunan) |"
    echo "| Latensi inferensi CLI | ${INFER_MS} ms/kueri (${N} pemanggilan, termasuk startup) | FAKTA (terukur) |"
    echo "| Estimasi FLOP latih | ${FLOP_EST} FLOP | ESTIMASI KASAR (epochs × 30 × 15 × fitur × 2) |"
    echo "| Biaya latih (listrik/GPU) | \$0 (CPU lokal; listrik diabaikan) | ASUMSI |"
    echo
    echo "## Komponen artefak (terukur)"
    echo
    echo "| Komponen | Byte | % artefak |"
    echo "|---|---:|---:|"
    for pair in "Biner Linux \`rb1\`:$BIN_BYTES" "Model 15 expert (.rbn + .rbn1):$MODEL_BYTES" "Data (alias, sinonim, dataset World Bank):$DATA_BYTES" "Source (src/main.cpp + CMakeLists.txt):$SRC_BYTES" "Vault contoh:$VAULT_BYTES"; do
        label="${pair%%:*}"; val="${pair##*:}"
        pct=$(awk -v v="$val" -v t="$TOTAL_BYTES" 'BEGIN { if (t > 0) printf "%.2f", v * 100 / t; else print "0.00" }')
        echo "| $label | $val | ${pct}% |"
    done
    echo "| **Total** | **${TOTAL_BYTES}** | **100.00%** |"
    echo
    echo "## Latih & inferensi (terukur)"
    echo
    echo "- Latih: \`rb1 train data/experts_v3_train.txt data/experts_v3_validation.txt\` → ${epochs} epoch,"
    echo "  ACCURACY=${train_acc} COVERAGE=${train_cov} FEATURES=${train_feat} NONZERO_WEIGHTS=${train_w};"
    echo "  model v3 ${MODEL_V3_BYTES} byte; waktu dinding ${TRAIN_MS} ms di CPU (termasuk startup proses)."
    echo "- Inferensi: ${N}× \`rb1 ask <model> jumlahkan \"2 3 4\"\` → ${INFER_MS} ms/kueri (termasuk startup)."
    echo "- Tidak ada GPU, tidak ada RNG, tidak ada jaringan pada jalur latih/inferensi."
    echo
    echo "## Metode & kejujuran"
    echo
    echo "- **Kemampuan** = persentase tugas lulus benchmark yang bisa dijalankan ulang (bukan opini)."
    echo "- **Kemampuan/byte** = kemampuan ÷ (byte artefak / 10^6); dihitung untuk artefak total dan model saja."
    echo "- **Kemampuan/detik latih** = kemampuan ÷ waktu latih dinding (detik)."
    echo "- **FLOP latih** hanya ESTIMASI KASAR dari jumlah epoch × contoh × expert × fitur; bukan hitungan"
    echo "  hardware counter. Biaya \$0 adalah asumsi CPU lokal tanpa listrik/amortisasi."
    echo "- **Batas:** RB1 bukan LLM (tidak ada bahasa bebas/generasi teks umum); skor hanya berlaku untuk"
    echo "  benchmark tertutup yang disertakan. Bandingkan metrik ini hanya pada benchmark yang sama."
    echo "- Target konsep radikal (owner 2 Jan 2027): artefak ≤1 MB, latih <30 hari, benchmark pemulihan"
    echo "  perilaku; laporan ini adalah titik nol (T0). Lihat \`docs/INSIGHTS-AI.md\`."
    echo "- **Ukuran biner** mengikuti build lokal (GCC 14.2.0 di mesin ini); biner arsip rilis CI dapat"
    echo "  berbeda — bandingkan di \`reports/TINY_MODEL_BUDGET_V1.md\` bagian Perbandingan biner."
} >"$OUT"

echo "EFFICIENCY_BASELINE_OK total_bytes=${TOTAL_BYTES} capability=${CAP_PASS}/${CAP_TOTAL} sources=${CAP_SOURCES} per_MB=${PER_MB} model_per_MB=${MODEL_PER_MB} train_s=${TRAIN_S} infer_ms=${INFER_MS} flop_est=${FLOP_EST}"
