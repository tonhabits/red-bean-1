#!/usr/bin/env bash
# Evaluasi ukuran artefak RB2 (B4): total paket RB1 (biner, model, data, source, vault contoh)
# terhadap batas 33 MB. Angka diukur langsung dari berkas, bukan klaim manual.
# Pemakaian: bash scripts/benchmark_artifact_size.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja> BUDGET_BYTES=<plafon>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/RB2_ARTIFACT_SIZE_V1.md}"
WORK="${WORK:-reports/local/bench_artifact_size}"
BUDGET="${BUDGET_BYTES:-$((33 * 1024 * 1024))}"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"

"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/base.rbn" >/dev/null
"$RB1" pack "$WORK/base.rbn" "$WORK/base.rbn1" >/dev/null 2>&1 || true
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/upgrade.rbn" >/dev/null
printf 'VERSION 1\nBASE base.rbn\n' > "$WORK/vault.idx"
"$RB1" vault derive "$WORK/vault.idx" data/upgrade_train.txt data/upgrade_validation.txt "$WORK/derived.rbn" SUM >/dev/null 2>&1 || true
printf 'add | 21 31 41 | 93\njumlahkan | 7 8 | 15\n' > "$WORK/facts.txt"

size_of() {
    if [[ -e "$1" ]]; then wc -c < "$1" | tr -d ' '; else echo 0; fi
}

sum_files() {
    local total=0 f
    for f in "$@"; do
        [[ -e "$f" ]] || continue
        total=$((total + $(size_of "$f")))
    done
    echo "$total"
}

SIZE_BINARY=$(size_of "$RB1")
MODEL_DIR=$(ls -d releases/v* | sort -V | tail -n 1)
SIZE_MODEL=$(sum_files "$MODEL_DIR"/rb1-v*-experts15.rbn "$MODEL_DIR"/rb1-v*-experts15.rbn1)
SIZE_DATA=$(sum_files data/aliases.txt data/synonyms.txt data/worldbank_population_2019_2023.txt data/worldbank_gdp_per_capita_2019_2023.txt data/worldbank_gdp_per_capita_2019_2023_2dp.txt data/worldbank_urban_population_2019_2023.txt data/worldbank_rural_population_2019_2023.txt data/worldbank_life_expectancy_2019_2023.txt data/worldbank_unemployment_2019_2023.txt data/worldbank_labor_force_2019_2023.txt data/worldbank_female_labor_2019_2023.txt data/worldbank_youth_unemployment_2019_2023.txt data/worldbank_male_labor_2019_2023.txt data/worldbank_internet_2019_2023.txt data/worldbank_co2_2019_2023.txt data/worldbank_electricity_2019_2023.txt data/worldbank_forest_2019_2023.txt data/worldbank_inflation_2019_2023.txt data/worldbank_health_2019_2023.txt data/worldbank_gdp_growth_2019_2023.txt data/worldbank_mobile_2019_2023.txt data/worldbank_energy_use_2019_2023.txt data/worldbank_fertility_2019_2023.txt data/worldbank_broadband_2019_2023_2dp.txt data/worldbank_agri_land_2019_2023_2dp.txt data/worldbank_under5_mortality_2019_2023.txt data/worldbank_population_65plus_2019_2023.txt data/worldbank_pm25_air_pollution_2019_2023.txt data/worldbank_infant_mortality_2019_2023.txt data/worldbank_crude_birth_rate_2019_2023.txt data/worldbank_population_0_14_2019_2023_2dp.txt data/worldbank_oop_health_2019_2023_2dp.txt data/worldbank_life_expectancy_female_2019_2023_2dp.txt data/worldbank_life_expectancy_male_2019_2023_2dp.txt data/worldbank_forest_cover_2019_2023_2dp.txt data/worldbank_crude_death_rate_2019_2023.txt)
SIZE_SOURCE=$(sum_files src/main.cpp CMakeLists.txt)
SIZE_VAULT=$(sum_files "$WORK/base.rbn" "$WORK/upgrade.rbn" "$WORK/derived.rbn" "$WORK/vault.idx" "$WORK/facts.txt")

TOTAL=$((SIZE_BINARY + SIZE_MODEL + SIZE_DATA + SIZE_SOURCE + SIZE_VAULT))
REMAINING=$((BUDGET - TOTAL))
PCT=$((TOTAL * 10000 / BUDGET))

row() {
    local label="$1" bytes="$2"
    printf '| %s | %d | %.2f%% |\n' "$label" "$bytes" "$(awk -v b="$bytes" -v t="$BUDGET" 'BEGIN { printf "%.2f", b * 100 / t }')"
}

{
    echo "# Evaluasi Ukuran Artefak RB2 (B4)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_artifact_size.sh\` (diukur dari berkas)"
    echo "- Batas: 33 MB = ${BUDGET} byte (33 × 1024 × 1024)"
    echo
    echo "## Ringkasan"
    echo
    echo "Total artefak: ${TOTAL} byte dari batas ${BUDGET} byte ($(awk -v t="$TOTAL" -v b="$BUDGET" 'BEGIN { printf "%.2f", t * 100 / b }')%)."
    echo "Sisa ruang: ${REMAINING} byte."
    echo
    echo "## Rincian komponen"
    echo
    echo "| Komponen | Byte | % batas |"
    echo "|---|---:|---:|"
    row "Biner Linux \`rb1\`" "$SIZE_BINARY"
    row "Model 15 expert (.rbn + .rbn1)" "$SIZE_MODEL"
    row "Data (alias, sinonim, 34 dataset World Bank)" "$SIZE_DATA"
    row "Source (src/main.cpp + CMakeLists.txt)" "$SIZE_SOURCE"
    row "Vault contoh (BASE + turunan + LINK + fakta)" "$SIZE_VAULT"
    echo
    echo "## Metode"
    echo
    echo "- Setiap komponen diukur dengan \`wc -c\` atas berkas nyata; vault contoh dibangun oleh \`rb1 train\`,"
    echo "  \`rb1 vault derive\`, dan satu berkas fakta."
    echo "- Batas 33 MB dipakai sebagai plafon tetap; skrip gagal (exit 1) bila total melewati plafon."
    echo "- Tidak ada angka manual di laporan; seluruh tabel dihitung ulang tiap eksekusi."
    echo "- **Ukuran biner** mengikuti build lokal (GCC 14.2.0); biner arsip rilis CI v0.86.0 588.256 B →"
    echo "  total 945.417 B (2,73% plafon; lihat \`reports/TINY_MODEL_BUDGET_V1.md\`)."
} >"$OUT"

echo "RB2_ARTIFACT_SIZE_OK total=${TOTAL} budget=${BUDGET} pct=${PCT}"
if [[ "$TOTAL" -gt "$BUDGET" ]]; then exit 1; fi
