#!/usr/bin/env bash
# Benchmark lintas sumber RB2 v31 (B2): agregat repo + 34 dataset World Bank nyata (populasi, PDB
# per kapita integer, PDB per kapita 2 desimal, populasi urban, populasi rural, harapan hidup 1 desimal,
# tingkat pengangguran 2 desimal, partisipasi angkatan kerja 1 desimal, partisipasi angkatan kerja perempuan 1 desimal,
# pengangguran usia muda 2 desimal, partisipasi angkatan kerja laki-laki 1 desimal, pengguna internet 1 desimal,
# emisi CO2 per kapita 1 desimal, akses listrik 1 desimal, luas hutan 1 desimal, inflasi 1 desimal, belanja kesehatan 1 desimal, pertumbuhan PDB 1 desimal, langganan seluler 1 desimal, penggunaan energi 1 desimal, tingkat fertilitas 1 desimal, broadband tetap 2 desimal, lahan pertanian 2 desimal, kematian balita 1 desimal, populasi usia 65+ 1 desimal, PM2.5 polusi udara 1 desimal, kematian bayi 1 desimal, tingkat kelahiran kasar 1 desimal, populasi usia 0-14 tahun 2 desimal, pengeluaran kesehatan out-of-pocket 2 desimal, harapan hidup perempuan 2 desimal, harapan hidup laki-laki 2 desimal, tutupan hutan 2 desimal, tingkat kematian kasar 1 desimal).
# Setiap sumber dijalankan lewat skripnya sendiri (ekspektasi diverifikasi terpisah),
# lalu hasilnya diagregasi ke satu laporan.
# Pemakaian: bash scripts/benchmark_rb2_crosssource_v31.sh
# Env opsional: RB1=<path biner> OUT=<path laporan>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/RB2_CROSSSOURCE_BENCH_V31.md}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$(dirname "$OUT")"

run_source() {
    local key="$1" label="$2" script="$3"
    local out="$WORK/$key.md"
    RB1="$RB1" OUT="$out" WORK="$WORK/$key" bash "$script" >/dev/null
    local line pass total
    line=$(grep -m1 '^Lulus: ' "$out" || true)
    pass=$(sed -nE 's/^Lulus: ([0-9]+)\/([0-9]+)$/\1/p' <<<"$line")
    total=$(sed -nE 's/^Lulus: ([0-9]+)\/([0-9]+)$/\2/p' <<<"$line")
    if [[ -z "$pass" || -z "$total" ]]; then
        echo "GAGAL: tidak bisa parse ringkasan $script" >&2
        exit 1
    fi
    printf '%s\t%s\t%s\t%s\n' "$key" "$label" "$pass" "$total"
}

RESULTS=""
GRAND_PASS=0
GRAND_TOTAL=0
SOURCES=0

add_source() {
    local key="$1" label="$2" script="$3"
    local row pass total
    row=$(run_source "$key" "$label" "$script")
    IFS=$'\t' read -r _ _ pass total <<<"$row"
    GRAND_PASS=$((GRAND_PASS + pass))
    GRAND_TOTAL=$((GRAND_TOTAL + total))
    SOURCES=$((SOURCES + 1))
    RESULTS+="| $label | $pass | $total | $([[ "$pass" == "$total" ]] && echo OK || echo GAGAL) |"$'\n'
}

add_source "realdata" "Agregat repo nyata (7 tugas)" "scripts/benchmark_realdata.sh"
add_source "wb_population" "World Bank \`SP.POP.TOTL\` 2019-2023" "scripts/benchmark_worldbank_tasks_v2.sh"
add_source "wb_gdp" "World Bank \`NY.GDP.PCAP.CD\` 2019-2023 (integer)" "scripts/benchmark_worldbank_gdp_tasks.sh"
add_source "wb_gdp_decimal" "World Bank \`NY.GDP.PCAP.CD\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_gdp_decimal_tasks.sh"
add_source "wb_urban" "World Bank \`SP.URB.TOTL\` 2019-2023" "scripts/benchmark_worldbank_urban_tasks.sh"
add_source "wb_rural" "World Bank \`SP.RUR.TOTL\` 2019-2023" "scripts/benchmark_worldbank_rural_tasks.sh"
add_source "wb_life" "World Bank \`SP.DYN.LE00.IN\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_life_decimal_tasks.sh"
add_source "wb_unemployment" "World Bank \`SL.UEM.TOTL.ZS\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_unemployment_tasks.sh"
add_source "wb_labor" "World Bank \`SL.TLF.CACT.ZS\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_labor_tasks.sh"
add_source "wb_female_labor" "World Bank \`SL.TLF.CACT.FE.ZS\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_female_labor_tasks.sh"
add_source "wb_youth" "World Bank \`SL.UEM.1524.ZS\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_youth_tasks.sh"
add_source "wb_male_labor" "World Bank \`SL.TLF.CACT.MA.ZS\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_male_labor_tasks.sh"
add_source "wb_internet" "World Bank \`IT.NET.USER.ZS\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_internet_tasks.sh"
add_source "wb_co2" "World Bank \`EN.GHG.CO2.PC.CE.AR5\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_co2_tasks.sh"
add_source "wb_electricity" "World Bank \`EG.ELC.ACCS.ZS\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_electricity_tasks.sh"
add_source "wb_forest" "World Bank \`AG.LND.FRST.K2\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_forest_tasks.sh"
add_source "wb_inflation" "World Bank \`FP.CPI.TOTL.ZG\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_inflation_tasks.sh"
add_source "wb_health" "World Bank \`SH.XPD.CHEX.GD.ZS\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_health_tasks.sh"
add_source "wb_gdp_growth" "World Bank \`NY.GDP.MKTP.KD.ZG\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_gdp_growth_tasks.sh"
add_source "wb_mobile" "World Bank \`IT.CEL.SETS.P2\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_mobile_tasks.sh"
add_source "wb_energy_use" "World Bank \`EG.USE.PCAP.KG.OE\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_energy_use_tasks.sh"
add_source "wb_fertility" "World Bank \`SP.DYN.TFRT.IN\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_fertility_tasks.sh"
add_source "wb_broadband" "World Bank \`IT.NET.BBND.P2\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_broadband_decimal_tasks.sh"
add_source "wb_agri_land" "World Bank \`AG.LND.AGRI.ZS\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_agri_land_decimal_tasks.sh"
add_source "wb_under5_mortality" "World Bank \`SH.DYN.MORT\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_under5_mortality_tasks.sh"
add_source "wb_pop65" "World Bank \`SP.POP.65UP.TO.ZS\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_pop65_tasks.sh"
add_source "wb_pm25" "World Bank \`EN.ATM.PM25.MC.M3\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_pm25_tasks.sh"
add_source "wb_infant_mortality" "World Bank \`SP.DYN.IMRT.IN\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_infant_mortality_tasks.sh"
add_source "wb_crude_birth_rate" "World Bank \`SP.DYN.CBRT.IN\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_crude_birth_rate_tasks.sh"
add_source "wb_pop0_14" "World Bank \`SP.POP.0014.TO.ZS\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh"
add_source "wb_oop_health" "World Bank \`SH.XPD.OOPC.CH.ZS\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_oop_health_decimal_tasks.sh"
add_source "wb_life_female" "World Bank \`SP.DYN.LE00.FE.IN\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_life_female_decimal_tasks.sh"
add_source "wb_life_male" "World Bank \`SP.DYN.LE00.MA.IN\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_life_male_decimal_tasks.sh"
add_source "wb_forest_cover" "World Bank \`AG.LND.FRST.ZS\` 2019-2023 (2 desimal)" "scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh"
add_source "wb_crude_death_rate" "World Bank \`SP.DYN.CDRT.IN\` 2019-2023 (1 desimal)" "scripts/benchmark_worldbank_crude_death_rate_tasks.sh"

{
    echo "# Benchmark Lintas Sumber RB2 v31 (B2)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_rb2_crosssource_v31.sh\` (tanpa angka manual)"
    echo
    echo "## Ringkasan"
    echo
    echo "Lulus: ${GRAND_PASS}/${GRAND_TOTAL} tugas dari ${SOURCES} sumber data nyata."
    echo
    echo "## Rincian per sumber"
    echo
    echo "| Sumber | Lulus | Total | Status |"
    echo "|---|---:|---:|---|"
    printf '%s' "$RESULTS"
    echo
    echo "## Metodologi"
    echo
    echo "- Setiap sumber dijalankan oleh skripnya masing-masing: \`benchmark_realdata.sh\` (agregat berkas repo),"
    echo "  \`benchmark_worldbank_tasks_v2.sh\` (populasi \`SP.POP.TOTL\`), \`benchmark_worldbank_gdp_tasks.sh\` (PDB per kapita integer),"
    echo "  \`benchmark_worldbank_gdp_decimal_tasks.sh\` (PDB per kapita 2 desimal), \`benchmark_worldbank_urban_tasks.sh\` (populasi urban),"
    echo "  \`benchmark_worldbank_rural_tasks.sh\` (populasi rural), \`benchmark_worldbank_life_decimal_tasks.sh\` (harapan hidup 1 desimal),"
    echo "  \`benchmark_worldbank_unemployment_tasks.sh\` (pengangguran 2 desimal), \`benchmark_worldbank_labor_tasks.sh\` (angkatan kerja 1 desimal),"
    echo "  \`benchmark_worldbank_female_labor_tasks.sh\` (angkatan kerja perempuan 1 desimal), \`benchmark_worldbank_youth_tasks.sh\` (pengangguran usia muda 2 desimal),"
    echo "  \`benchmark_worldbank_male_labor_tasks.sh\` (angkatan kerja laki-laki 1 desimal), \`benchmark_worldbank_internet_tasks.sh\` (pengguna internet 1 desimal), \`benchmark_worldbank_co2_tasks.sh\` (emisi CO2 per kapita 1 desimal), \`benchmark_worldbank_electricity_tasks.sh\` (akses listrik 1 desimal, indikator \`EG.ELC.ACCS.ZS\`, data 2026-12-16), \`benchmark_worldbank_forest_tasks.sh\` (luas hutan 1 desimal, indikator \`AG.LND.FRST.K2\`, data 2026-12-16), \`benchmark_worldbank_inflation_tasks.sh\` (inflasi 1 desimal, indikator \`FP.CPI.TOTL.ZG\`, data 2026-12-16), dan \`benchmark_worldbank_health_tasks.sh\` (belanja kesehatan 1 desimal, indikator \`SH.XPD.CHEX.GD.ZS\`, data 2026-12-16), \`benchmark_worldbank_gdp_growth_tasks.sh\` (pertumbuhan PDB 1 desimal, indikator \`NY.GDP.MKTP.KD.ZG\`, data 2026-12-16), \`benchmark_worldbank_mobile_tasks.sh\` (langganan seluler 1 desimal, indikator \`IT.CEL.SETS.P2\`, data 2026-12-16), \`benchmark_worldbank_energy_use_tasks.sh\` (penggunaan energi 1 desimal, indikator \`EG.USE.PCAP.KG.OE\`, data 2026-12-16), \`benchmark_worldbank_fertility_tasks.sh\` (tingkat fertilitas 1 desimal, indikator \`SP.DYN.TFRT.IN\`, data 2026-12-16), serta \`benchmark_worldbank_broadband_decimal_tasks.sh\` (broadband tetap 2 desimal, indikator \`IT.NET.BBND.P2\`, data 2026-12-16), \`benchmark_worldbank_agri_land_decimal_tasks.sh\` (lahan pertanian 2 desimal, indikator \`AG.LND.AGRI.ZS\`, data 2026-12-16), \`benchmark_worldbank_under5_mortality_tasks.sh\` (kematian balita 1 desimal, indikator \`SH.DYN.MORT\`, data 2026-12-16), \`benchmark_worldbank_pop65_tasks.sh\` (populasi usia 65+ 1 desimal, indikator \`SP.POP.65UP.TO.ZS\`, data 2026-12-16), \`benchmark_worldbank_pm25_tasks.sh\` (PM2.5 polusi udara 1 desimal, indikator \`EN.ATM.PM25.MC.M3\`, data 2026-12-16), \`benchmark_worldbank_infant_mortality_tasks.sh\` (kematian bayi 1 desimal, indikator \`SP.DYN.IMRT.IN\`, data 2026-12-16), \`benchmark_worldbank_crude_birth_rate_tasks.sh\` (tingkat kelahiran kasar 1 desimal, indikator \`SP.DYN.CBRT.IN\`, data 2026-12-16), \`benchmark_worldbank_population_0_14_decimal_tasks.sh\` (populasi usia 0-14 tahun 2 desimal, indikator \`SP.POP.0014.TO.ZS\`, data 2026-12-16), \`benchmark_worldbank_oop_health_decimal_tasks.sh\` (pengeluaran kesehatan out-of-pocket 2 desimal, indikator \`SH.XPD.OOPC.CH.ZS\`, data 2026-12-16), \`benchmark_worldbank_life_female_decimal_tasks.sh\` (harapan hidup perempuan 2 desimal, indikator \`SP.DYN.LE00.FE.IN\`, data 2026-12-16), \`benchmark_worldbank_life_male_decimal_tasks.sh\` (harapan hidup laki-laki 2 desimal, indikator \`SP.DYN.LE00.MA.IN\`, data 2026-12-16), \`benchmark_worldbank_forest_cover_decimal_tasks.sh\` (tutupan hutan 2 desimal, indikator \`AG.LND.FRST.ZS\`, data 2026-12-16), dan \`benchmark_worldbank_crude_death_rate_tasks.sh\` (tingkat kematian kasar 1 desimal, indikator \`SP.DYN.CDRT.IN\`, data 2026-12-16)."
    echo "- Ekspektasi tiap tugas dihitung terpisah dari model (awk) lalu dibandingkan dengan keluaran RB1 v3."
    echo "- Dataset World Bank disimpan apa adanya di \`data/worldbank_*_2019_2023*.txt\` (10 negara x 5 tahun)."
    echo
    echo "## Catatan"
    echo
    echo "- Tiga puluh empat indikator World Bank berbeda + agregat repo; tetap aritmetika deterministik dan bukan"
    echo "  benchmark penalaran/bahasa umum."
    echo "- Hasil hanya berlaku untuk dataset yang disertakan; tidak mengklaim generalisasi di luar itu."
} > "$OUT"

echo "RB2_CROSSSOURCE_BENCH_V31_OK total=${GRAND_PASS}/${GRAND_TOTAL} sources=${SOURCES}"
if [[ "$GRAND_PASS" != "$GRAND_TOTAL" ]]; then exit 1; fi
