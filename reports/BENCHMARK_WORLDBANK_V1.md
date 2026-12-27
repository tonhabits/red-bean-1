# Benchmark Data Nyata Eksternal v1 — populasi 10 negara (World Bank 2023)

Tanggal: 2026-12-28. Sumber: World Bank API `SP.POP.TOTL` 2023 (lastupdated 2026-12-16),
disalin apa adanya ke `data/worldbank_population_2023.txt`. Nilai: `211140729 1410710000 83287273 68552653 68526000 281190067 1438069596 124516650 227882945 336755052 `

Ekspektasi dihitung terpisah dengan awk; model RB1 menjalankan instruksi yang sama.

## Hasil

| Agregat | Instruksi | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| SUM | jumlahkan | 4250630965 | 4250630965 | OK |
| MIN | terkecil | 68526000 | 68526000 | OK |
| MAX | terbesar | 1438069596 | 1438069596 | OK |
| COUNT | banyaknya | 10 | 10 | OK |
| RANGE | rentang | 1369543596 | 1369543596 | OK |
| MEAN | mean | 425063096 | 425063096 | OK |
| MEDIAN | median | 219511837 | 219511837 | OK |

Lulus: 7/7

## Catatan

- Data eksternal nyata (10 negara), tetapi tugasnya 7 agregat aritmetika; bukan benchmark
  penalaran atau bahasa umum, dan bukan AA/Epoch-style.
- Nilai mentah dari API dipakai langsung (tanpa penskalaan) setelah batas nilai RB1 dinaikkan
  ke 10^12 (T22).
