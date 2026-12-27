# Benchmark Data Nyata Eksternal v1 — populasi 10 negara (World Bank 2023)

Tanggal: 2026-12-28. Sumber: World Bank API `SP.POP.TOTL` 2023 (lastupdated 2026-12-16),
disalin apa adanya ke `data/worldbank_population_2023.txt`. Nilai: `211 1410 83 68 68 281 1438 124 227 336 `

Ekspektasi dihitung terpisah dengan awk; model RB1 menjalankan instruksi yang sama.

## Hasil

| Agregat | Instruksi | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| SUM | jumlahkan | 4246 | 4246 | OK |
| MIN | terkecil | 68 | 68 | OK |
| MAX | terbesar | 1438 | 1438 | OK |
| COUNT | banyaknya | 10 | 10 | OK |
| RANGE | rentang | 1370 | 1370 | OK |
| MEAN | mean | 424 | 424 | OK |
| MEDIAN | median | 219 | 219 | OK |

Lulus: 7/7

## Catatan

- Data eksternal nyata (10 negara), tetapi tugasnya 7 agregat aritmetika; bukan benchmark
  penalaran atau bahasa umum, dan bukan AA/Epoch-style.
- Nilai populasi diskalakan ke juta jiwa (pembagian integer 10^6) karena parser RB1 membatasi
  nilai absolut <= 1.000.000; nilai mentah dari API ditolak (lihat catatan ledger).
