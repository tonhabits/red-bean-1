# Benchmark Lintas Sumber RB2 v9 (B2)

- Waktu (UTC): 2026-12-30T03:47:39Z
- Commit: 7bd1aaa
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_rb2_crosssource_v9.sh` (tanpa angka manual)

## Ringkasan

Lulus: 1327/1327 tugas dari 13 sumber data nyata.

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

## Metodologi

- Setiap sumber dijalankan oleh skripnya masing-masing: `benchmark_realdata.sh` (agregat berkas repo),
  `benchmark_worldbank_tasks_v2.sh` (populasi `SP.POP.TOTL`), `benchmark_worldbank_gdp_tasks.sh` (PDB per kapita integer),
  `benchmark_worldbank_gdp_decimal_tasks.sh` (PDB per kapita 2 desimal), `benchmark_worldbank_urban_tasks.sh` (populasi urban),
  `benchmark_worldbank_rural_tasks.sh` (populasi rural), `benchmark_worldbank_life_decimal_tasks.sh` (harapan hidup 1 desimal),
  `benchmark_worldbank_unemployment_tasks.sh` (pengangguran 2 desimal), `benchmark_worldbank_labor_tasks.sh` (angkatan kerja 1 desimal),
  `benchmark_worldbank_female_labor_tasks.sh` (angkatan kerja perempuan 1 desimal), `benchmark_worldbank_youth_tasks.sh` (pengangguran usia muda 2 desimal),
  `benchmark_worldbank_male_labor_tasks.sh` (angkatan kerja laki-laki 1 desimal), dan `benchmark_worldbank_internet_tasks.sh` (pengguna internet 1 desimal, indikator `IT.NET.USER.ZS`, data 2026-12-16).
- Ekspektasi tiap tugas dihitung terpisah dari model (awk) lalu dibandingkan dengan keluaran RB1 v3.
- Dataset World Bank disimpan apa adanya di `data/worldbank_*_2019_2023*.txt` (10 negara x 5 tahun).

## Catatan

- Dua belas indikator World Bank berbeda + agregat repo; tetap aritmetika deterministik dan bukan
  benchmark penalaran/bahasa umum.
- Hasil hanya berlaku untuk dataset yang disertakan; tidak mengklaim generalisasi di luar itu.
