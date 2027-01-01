# Benchmark Tugas Data Nyata v20 — 110 tugas Lahan Pertanian 2 desimal (World Bank 2019-2023)

Tanggal: 2027-01-01. Sumber: World Bank API `AG.LND.AGRI.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_agri_land_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 141.68 | 141.68 | OK |
| Brazil | MAX | 28.35 | 28.35 | OK |
| Brazil | MIN | 28.33 | 28.33 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 0.02 | 0.02 | OK |
| Brazil | MEAN | 28.34 | 28.34 | OK |
| Brazil | MEDIAN | 28.33 | 28.33 | OK |
| Brazil | DIFF | 0.01 | 0.01 | OK |
| Brazil | PERCENT | 100.00 | 100.00 | OK |
| Brazil | MODE | 28.33 | 28.33 | OK |
| Brazil | RANK | 1.00 | 1.00 | OK |
| China | SUM | 208.68 | 208.68 | OK |
| China | MAX | 41.80 | 41.80 | OK |
| China | MIN | 41.64 | 41.64 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 0.16 | 0.16 | OK |
| China | MEAN | 41.74 | 41.74 | OK |
| China | MEDIAN | 41.74 | 41.74 | OK |
| China | DIFF | -0.06 | -0.06 | OK |
| China | PERCENT | 100.00 | 100.00 | OK |
| China | MODE | 41.74 | 41.74 | OK |
| China | RANK | 3.00 | 3.00 | OK |
| France | SUM | 264.52 | 264.52 | OK |
| France | MAX | 53.05 | 53.05 | OK |
| France | MIN | 52.73 | 52.73 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 0.32 | 0.32 | OK |
| France | MEAN | 52.90 | 52.90 | OK |
| France | MEDIAN | 52.92 | 52.92 | OK |
| France | DIFF | -0.05 | -0.05 | OK |
| France | PERCENT | 100.00 | 100.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 6.00 | 6.00 | OK |
| Germany | SUM | 237.66 | 237.66 | OK |
| Germany | MAX | 47.70 | 47.70 | OK |
| Germany | MIN | 47.47 | 47.47 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 0.23 | 0.23 | OK |
| Germany | MEAN | 47.53 | 47.53 | OK |
| Germany | MEDIAN | 47.50 | 47.50 | OK |
| Germany | DIFF | -0.23 | -0.23 | OK |
| Germany | PERCENT | 100.00 | 100.00 | OK |
| Germany | MODE | 47.50 | 47.50 | OK |
| Germany | RANK | 5.00 | 5.00 | OK |
| India | SUM | 300.44 | 300.44 | OK |
| India | MAX | 60.22 | 60.22 | OK |
| India | MIN | 60.05 | 60.05 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 0.17 | 0.17 | OK |
| India | MEAN | 60.09 | 60.09 | OK |
| India | MEDIAN | 60.06 | 60.06 | OK |
| India | DIFF | -0.16 | -0.16 | OK |
| India | PERCENT | 100.00 | 100.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 7.00 | 7.00 | OK |
| Indonesia | SUM | 144.59 | 144.59 | OK |
| Indonesia | MAX | 29.01 | 29.01 | OK |
| Indonesia | MIN | 28.75 | 28.75 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 0.26 | 0.26 | OK |
| Indonesia | MEAN | 28.92 | 28.92 | OK |
| Indonesia | MEDIAN | 28.96 | 28.96 | OK |
| Indonesia | DIFF | 0.16 | 0.16 | OK |
| Indonesia | PERCENT | 101.00 | 101.00 | OK |
| Indonesia | MODE | 28.96 | 28.96 | OK |
| Indonesia | RANK | 2.00 | 2.00 | OK |
| Japan | SUM | 63.92 | 63.92 | OK |
| Japan | MAX | 12.94 | 12.94 | OK |
| Japan | MIN | 12.64 | 12.64 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 0.30 | 0.30 | OK |
| Japan | MEAN | 12.78 | 12.78 | OK |
| Japan | MEDIAN | 12.78 | 12.78 | OK |
| Japan | DIFF | -0.30 | -0.30 | OK |
| Japan | PERCENT | 98.00 | 98.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 0.00 | 0.00 | OK |
| Nigeria | SUM | 378.19 | 378.19 | OK |
| Nigeria | MAX | 77.08 | 77.08 | OK |
| Nigeria | MIN | 74.89 | 74.89 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 2.19 | 2.19 | OK |
| Nigeria | MEAN | 75.64 | 75.64 | OK |
| Nigeria | MEDIAN | 75.11 | 75.11 | OK |
| Nigeria | DIFF | 1.97 | 1.97 | OK |
| Nigeria | PERCENT | 103.00 | 103.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 9.00 | 9.00 | OK |
| United Kingdom | SUM | 357.21 | 357.21 | OK |
| United Kingdom | MAX | 72.42 | 72.42 | OK |
| United Kingdom | MIN | 70.31 | 70.31 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 2.11 | 2.11 | OK |
| United Kingdom | MEAN | 71.44 | 71.44 | OK |
| United Kingdom | MEDIAN | 71.34 | 71.34 | OK |
| United Kingdom | DIFF | -2.11 | -2.11 | OK |
| United Kingdom | PERCENT | 97.00 | 97.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 8.00 | 8.00 | OK |
| United States | SUM | 231.16 | 231.16 | OK |
| United States | MAX | 46.46 | 46.46 | OK |
| United States | MIN | 46.08 | 46.08 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 0.38 | 0.38 | OK |
| United States | MEAN | 46.23 | 46.23 | OK |
| United States | MEDIAN | 46.21 | 46.21 | OK |
| United States | DIFF | -0.38 | -0.38 | OK |
| United States | PERCENT | 99.00 | 99.00 | OK |
| United States | MODE | 46.08 | 46.08 | OK |
| United States | RANK | 4.00 | 4.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based lahan pertanian 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
