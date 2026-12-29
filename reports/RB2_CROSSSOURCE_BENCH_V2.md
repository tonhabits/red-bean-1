# Benchmark Lintas Sumber RB2 v2 (B2)

- Waktu (UTC): 2026-12-29T18:45:40Z
- Commit: 1d3c9d6
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_rb2_crosssource_v2.sh` (tanpa angka manual)

## Ringkasan

Lulus: 557/557 tugas dari 6 sumber data nyata.

## Rincian per sumber

| Sumber | Lulus | Total | Status |
|---|---:|---:|---|
| Agregat repo nyata (7 tugas) | 7 | 7 | OK |
| World Bank `SP.POP.TOTL` 2019-2023 | 110 | 110 | OK |
| World Bank `NY.GDP.PCAP.CD` 2019-2023 (integer) | 110 | 110 | OK |
| World Bank `NY.GDP.PCAP.CD` 2019-2023 (2 desimal) | 110 | 110 | OK |
| World Bank `SP.URB.TOTL` 2019-2023 | 110 | 110 | OK |
| World Bank `SP.RUR.TOTL` 2019-2023 | 110 | 110 | OK |

## Metodologi

- Setiap sumber dijalankan oleh skripnya masing-masing: `benchmark_realdata.sh` (agregat berkas repo),
  `benchmark_worldbank_tasks_v2.sh` (populasi), `benchmark_worldbank_gdp_tasks.sh` (PDB per kapita integer),
  `benchmark_worldbank_gdp_decimal_tasks.sh` (PDB per kapita 2 desimal), dan
  `benchmark_worldbank_urban_tasks.sh` (populasi urban, indikator `SP.URB.TOTL`, data 2026-12-29), dan
  `benchmark_worldbank_rural_tasks.sh` (populasi rural, indikator `SP.RUR.TOTL`, data baru 2026-12-30).
- Ekspektasi tiap tugas dihitung terpisah dari model (awk) lalu dibandingkan dengan keluaran RB1 v3.
- Dataset World Bank disimpan apa adanya di `data/worldbank_*_2019_2023*.txt` (10 negara x 5 tahun).

## Catatan

- Empat indikator World Bank berbeda + agregat repo; tetap aritmetika deterministik dan bukan
  benchmark penalaran/bahasa umum.
- Hasil hanya berlaku untuk dataset yang disertakan; tidak mengklaim generalisasi di luar itu.
