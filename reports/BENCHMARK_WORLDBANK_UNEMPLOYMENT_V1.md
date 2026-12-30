# Benchmark Tugas Data Nyata v5 — 110 tugas Tingkat Pengangguran 2 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `SL.UEM.TOTL.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_unemployment_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 55.98 | 55.98 | OK |
| Brazil | MAX | 13.70 | 13.70 | OK |
| Brazil | MIN | 7.95 | 7.95 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 5.75 | 5.75 | OK |
| Brazil | MEAN | 11.20 | 11.20 | OK |
| Brazil | MEDIAN | 11.94 | 11.94 | OK |
| Brazil | DIFF | -3.99 | -3.99 | OK |
| Brazil | PERCENT | 67.00 | 67.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 9.00 | 9.00 | OK |
| China | SUM | 23.76 | 23.76 | OK |
| China | MAX | 5.00 | 5.00 | OK |
| China | MIN | 4.55 | 4.55 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 0.45 | 0.45 | OK |
| China | MEAN | 4.75 | 4.75 | OK |
| China | MEDIAN | 4.67 | 4.67 | OK |
| China | DIFF | 0.11 | 0.11 | OK |
| China | PERCENT | 102.00 | 102.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 7.00 | 7.00 | OK |
| Germany | SUM | 16.84 | 16.84 | OK |
| Germany | MAX | 3.88 | 3.88 | OK |
| Germany | MIN | 3.07 | 3.07 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 0.81 | 0.81 | OK |
| Germany | MEAN | 3.37 | 3.37 | OK |
| Germany | MEDIAN | 3.16 | 3.16 | OK |
| Germany | DIFF | -0.09 | -0.09 | OK |
| Germany | PERCENT | 97.00 | 97.00 | OK |
| Germany | MODE | 0.00 | 0.00 | OK |
| Germany | RANK | 1.00 | 1.00 | OK |
| France | SUM | 38.94 | 38.94 | OK |
| France | MAX | 8.42 | 8.42 | OK |
| France | MIN | 7.30 | 7.30 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 1.12 | 1.12 | OK |
| France | MEAN | 7.79 | 7.79 | OK |
| France | MEDIAN | 7.87 | 7.87 | OK |
| France | DIFF | -1.08 | -1.08 | OK |
| France | PERCENT | 87.00 | 87.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 8.00 | 8.00 | OK |
| United Kingdom | SUM | 20.79 | 20.79 | OK |
| United Kingdom | MAX | 4.86 | 4.86 | OK |
| United Kingdom | MIN | 3.66 | 3.66 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 1.20 | 1.20 | OK |
| United Kingdom | MEAN | 4.16 | 4.16 | OK |
| United Kingdom | MEDIAN | 4.03 | 4.03 | OK |
| United Kingdom | DIFF | 0.37 | 0.37 | OK |
| United Kingdom | PERCENT | 110.00 | 110.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 5.00 | 5.00 | OK |
| Indonesia | SUM | 18.45 | 18.45 | OK |
| Indonesia | MAX | 4.26 | 4.26 | OK |
| Indonesia | MIN | 3.31 | 3.31 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 0.95 | 0.95 | OK |
| Indonesia | MEAN | 3.69 | 3.69 | OK |
| Indonesia | MEDIAN | 3.59 | 3.59 | OK |
| Indonesia | DIFF | -0.28 | -0.28 | OK |
| Indonesia | PERCENT | 92.00 | 92.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 3.00 | 3.00 | OK |
| India | SUM | 29.74 | 29.74 | OK |
| India | MAX | 7.86 | 7.86 | OK |
| India | MIN | 4.17 | 4.17 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 3.69 | 3.69 | OK |
| India | MEAN | 5.95 | 5.95 | OK |
| India | MEDIAN | 6.38 | 6.38 | OK |
| India | DIFF | -2.34 | -2.34 | OK |
| India | PERCENT | 64.00 | 64.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 6.00 | 6.00 | OK |
| Japan | SUM | 13.18 | 13.18 | OK |
| Japan | MAX | 2.81 | 2.81 | OK |
| Japan | MIN | 2.35 | 2.35 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 0.46 | 0.46 | OK |
| Japan | MEAN | 2.64 | 2.64 | OK |
| Japan | MEDIAN | 2.61 | 2.61 | OK |
| Japan | DIFF | 0.25 | 0.25 | OK |
| Japan | PERCENT | 111.00 | 111.00 | OK |
| Japan | MODE | 2.81 | 2.81 | OK |
| Japan | RANK | 0.00 | 0.00 | OK |
| Nigeria | SUM | 23.22 | 23.22 | OK |
| Nigeria | MAX | 5.71 | 5.71 | OK |
| Nigeria | MIN | 3.07 | 3.07 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 2.64 | 2.64 | OK |
| Nigeria | MEAN | 4.64 | 4.64 | OK |
| Nigeria | MEDIAN | 5.21 | 5.21 | OK |
| Nigeria | DIFF | -2.14 | -2.14 | OK |
| Nigeria | PERCENT | 59.00 | 59.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 1.00 | 1.00 | OK |
| United States | SUM | 24.37 | 24.37 | OK |
| United States | MAX | 8.06 | 8.06 | OK |
| United States | MIN | 3.64 | 3.64 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 4.42 | 4.42 | OK |
| United States | MEAN | 4.87 | 4.87 | OK |
| United States | MEDIAN | 3.67 | 3.67 | OK |
| United States | DIFF | -0.03 | -0.03 | OK |
| United States | PERCENT | 99.00 | 99.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 4.00 | 4.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based PDB per kapita 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
