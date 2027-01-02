# Benchmark Lintas Sumber RB2 v31 (B2)

- Waktu (UTC): 2027-01-02T19:39:20Z
- Commit: f60bb75
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_rb2_crosssource_v31.sh` (tanpa angka manual)

## Ringkasan

Lulus: 3747/3747 tugas dari 35 sumber data nyata.

## Rincian per sumber

| Sumber | Lulus | Total | Status |
|---|---:|---:|---|
| Agregat repo nyata (7 tugas) | 7 | 7 | OK |
| World Bank `SP.POP.TOTL` 2019-2023 | 110 | 110 | OK |
| World Bank `NY.GDP.PCAP.CD` 2019-2023 (integer) | 110 | 110 | OK |
| World Bank `NY.GDP.PCAP.CD` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SP.URB.TOTL` 2019-2023 | 110 | 110 | OK |
| World Bank `SP.RUR.TOTL` 2019-2023 | 110 | 110 | OK |
| World Bank `SP.DYN.LE00.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SL.UEM.TOTL.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SL.TLF.CACT.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SL.TLF.CACT.FE.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SL.UEM.1524.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SL.TLF.CACT.MA.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `IT.NET.USER.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `EN.GHG.CO2.PC.CE.AR5` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `EG.ELC.ACCS.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `AG.LND.FRST.K2` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `FP.CPI.TOTL.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SH.XPD.CHEX.GD.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `NY.GDP.MKTP.KD.ZG` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `IT.CEL.SETS.P2` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `EG.USE.PCAP.KG.OE` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SP.DYN.TFRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `IT.NET.BBND.P2` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `AG.LND.AGRI.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SH.DYN.MORT` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SP.POP.65UP.TO.ZS` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `EN.ATM.PM25.MC.M3` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SP.DYN.IMRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SP.DYN.CBRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |
| World Bank `SP.POP.0014.TO.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SH.XPD.OOPC.CH.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SP.DYN.LE00.FE.IN` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SP.DYN.LE00.MA.IN` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `AG.LND.FRST.ZS` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SP.DYN.CDRT.IN` 2019-2023 (1 desimal) | 110 | 110 | OK |

## Metodologi

- Setiap sumber dijalankan oleh skripnya masing-masing: `benchmark_realdata.sh` (agregat berkas repo),
  `benchmark_worldbank_tasks_v2.sh` (populasi `SP.POP.TOTL`), `benchmark_worldbank_gdp_tasks.sh` (PDB per kapita integer),
  `benchmark_worldbank_gdp_decimal_tasks.sh` (PDB per kapita 2 desimal), `benchmark_worldbank_urban_tasks.sh` (populasi urban),
  `benchmark_worldbank_rural_tasks.sh` (populasi rural), `benchmark_worldbank_life_decimal_tasks.sh` (harapan hidup 1 desimal),
  `benchmark_worldbank_unemployment_tasks.sh` (pengangguran 2 desimal), `benchmark_worldbank_labor_tasks.sh` (angkatan kerja 1 desimal),
  `benchmark_worldbank_female_labor_tasks.sh` (angkatan kerja perempuan 1 desimal), `benchmark_worldbank_youth_tasks.sh` (pengangguran usia muda 2 desimal),
  `benchmark_worldbank_male_labor_tasks.sh` (angkatan kerja laki-laki 1 desimal), `benchmark_worldbank_internet_tasks.sh` (pengguna internet 1 desimal), `benchmark_worldbank_co2_tasks.sh` (emisi CO2 per kapita 1 desimal), `benchmark_worldbank_electricity_tasks.sh` (akses listrik 1 desimal, indikator `EG.ELC.ACCS.ZS`, data 2026-12-16), `benchmark_worldbank_forest_tasks.sh` (luas hutan 1 desimal, indikator `AG.LND.FRST.K2`, data 2026-12-16), `benchmark_worldbank_inflation_tasks.sh` (inflasi 1 desimal, indikator `FP.CPI.TOTL.ZG`, data 2026-12-16), dan `benchmark_worldbank_health_tasks.sh` (belanja kesehatan 1 desimal, indikator `SH.XPD.CHEX.GD.ZS`, data 2026-12-16), `benchmark_worldbank_gdp_growth_tasks.sh` (pertumbuhan PDB 1 desimal, indikator `NY.GDP.MKTP.KD.ZG`, data 2026-12-16), `benchmark_worldbank_mobile_tasks.sh` (langganan seluler 1 desimal, indikator `IT.CEL.SETS.P2`, data 2026-12-16), `benchmark_worldbank_energy_use_tasks.sh` (penggunaan energi 1 desimal, indikator `EG.USE.PCAP.KG.OE`, data 2026-12-16), `benchmark_worldbank_fertility_tasks.sh` (tingkat fertilitas 1 desimal, indikator `SP.DYN.TFRT.IN`, data 2026-12-16), serta `benchmark_worldbank_broadband_decimal_tasks.sh` (broadband tetap 2 desimal, indikator `IT.NET.BBND.P2`, data 2026-12-16), `benchmark_worldbank_agri_land_decimal_tasks.sh` (lahan pertanian 2 desimal, indikator `AG.LND.AGRI.ZS`, data 2026-12-16), `benchmark_worldbank_under5_mortality_tasks.sh` (kematian balita 1 desimal, indikator `SH.DYN.MORT`, data 2026-12-16), `benchmark_worldbank_pop65_tasks.sh` (populasi usia 65+ 1 desimal, indikator `SP.POP.65UP.TO.ZS`, data 2026-12-16), `benchmark_worldbank_pm25_tasks.sh` (PM2.5 polusi udara 1 desimal, indikator `EN.ATM.PM25.MC.M3`, data 2026-12-16), `benchmark_worldbank_infant_mortality_tasks.sh` (kematian bayi 1 desimal, indikator `SP.DYN.IMRT.IN`, data 2026-12-16), `benchmark_worldbank_crude_birth_rate_tasks.sh` (tingkat kelahiran kasar 1 desimal, indikator `SP.DYN.CBRT.IN`, data 2026-12-16), `benchmark_worldbank_population_0_14_decimal_tasks.sh` (populasi usia 0-14 tahun 2 desimal, indikator `SP.POP.0014.TO.ZS`, data 2026-12-16), `benchmark_worldbank_oop_health_decimal_tasks.sh` (pengeluaran kesehatan out-of-pocket 2 desimal, indikator `SH.XPD.OOPC.CH.ZS`, data 2026-12-16), `benchmark_worldbank_life_female_decimal_tasks.sh` (harapan hidup perempuan 2 desimal, indikator `SP.DYN.LE00.FE.IN`, data 2026-12-16), `benchmark_worldbank_life_male_decimal_tasks.sh` (harapan hidup laki-laki 2 desimal, indikator `SP.DYN.LE00.MA.IN`, data 2026-12-16), `benchmark_worldbank_forest_cover_decimal_tasks.sh` (tutupan hutan 2 desimal, indikator `AG.LND.FRST.ZS`, data 2026-12-16), dan `benchmark_worldbank_crude_death_rate_tasks.sh` (tingkat kematian kasar 1 desimal, indikator `SP.DYN.CDRT.IN`, data 2026-12-16).
- Ekspektasi tiap tugas dihitung terpisah dari model (awk) lalu dibandingkan dengan keluaran RB1 v3.
- Dataset World Bank disimpan apa adanya di `data/worldbank_*_2019_2023*.txt` (10 negara x 5 tahun).

## Catatan

- Tiga puluh empat indikator World Bank berbeda + agregat repo; tetap aritmetika deterministik dan bukan
  benchmark penalaran/bahasa umum.
- Hasil hanya berlaku untuk dataset yang disertakan; tidak mengklaim generalisasi di luar itu.
