# Benchmark Tugas Data Nyata v28 — 110 tugas Harapan Hidup Perempuan 2 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `SP.DYN.LE00.FE.IN` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_life_expectancy_female_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 390.09 | 390.09 | OK |
| Brazil | MAX | 79.02 | 79.02 | OK |
| Brazil | MIN | 76.40 | 76.40 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 2.62 | 2.62 | OK |
| Brazil | MEAN | 78.02 | 78.02 | OK |
| Brazil | MEDIAN | 78.09 | 78.09 | OK |
| Brazil | DIFF | -0.04 | -0.04 | OK |
| Brazil | PERCENT | 100.00 | 100.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 3.00 | 3.00 | OK |
| China | SUM | 404.72 | 404.72 | OK |
| China | MAX | 81.13 | 81.13 | OK |
| China | MIN | 80.75 | 80.75 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 0.38 | 0.38 | OK |
| China | MEAN | 80.94 | 80.94 | OK |
| China | MEDIAN | 80.93 | 80.93 | OK |
| China | DIFF | 0.18 | 0.18 | OK |
| China | PERCENT | 100.00 | 100.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 4.00 | 4.00 | OK |
| France | SUM | 427.50 | 427.50 | OK |
| France | MAX | 85.90 | 85.90 | OK |
| France | MIN | 85.10 | 85.10 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 0.80 | 0.80 | OK |
| France | MEAN | 85.50 | 85.50 | OK |
| France | MEDIAN | 85.50 | 85.50 | OK |
| France | DIFF | -0.20 | -0.20 | OK |
| France | PERCENT | 100.00 | 100.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 8.00 | 8.00 | OK |
| Germany | SUM | 417.00 | 417.00 | OK |
| Germany | MAX | 83.70 | 83.70 | OK |
| Germany | MIN | 83.00 | 83.00 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 0.70 | 0.70 | OK |
| Germany | MEAN | 83.40 | 83.40 | OK |
| Germany | MEDIAN | 83.50 | 83.50 | OK |
| Germany | DIFF | -0.20 | -0.20 | OK |
| Germany | PERCENT | 100.00 | 100.00 | OK |
| Germany | MODE | 83.50 | 83.50 | OK |
| Germany | RANK | 7.00 | 7.00 | OK |
| India | SUM | 359.94 | 359.94 | OK |
| India | MAX | 73.60 | 73.60 | OK |
| India | MIN | 68.84 | 68.84 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 4.76 | 4.76 | OK |
| India | MEAN | 71.99 | 71.99 | OK |
| India | MEDIAN | 72.29 | 72.29 | OK |
| India | DIFF | 1.31 | 1.31 | OK |
| India | PERCENT | 102.00 | 102.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 2.00 | 2.00 | OK |
| Indonesia | SUM | 359.18 | 359.18 | OK |
| Indonesia | MAX | 73.27 | 73.27 | OK |
| Indonesia | MIN | 69.44 | 69.44 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 3.83 | 3.83 | OK |
| Indonesia | MEAN | 71.84 | 71.84 | OK |
| Indonesia | MEDIAN | 72.39 | 72.39 | OK |
| Indonesia | DIFF | 0.88 | 0.88 | OK |
| Indonesia | PERCENT | 101.00 | 101.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 1.00 | 1.00 | OK |
| Japan | SUM | 436.96 | 436.96 | OK |
| Japan | MAX | 87.71 | 87.71 | OK |
| Japan | MIN | 87.09 | 87.09 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 0.62 | 0.62 | OK |
| Japan | MEAN | 87.39 | 87.39 | OK |
| Japan | MEDIAN | 87.45 | 87.45 | OK |
| Japan | DIFF | -0.31 | -0.31 | OK |
| Japan | PERCENT | 100.00 | 100.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 9.00 | 9.00 | OK |
| Nigeria | SUM | 269.53 | 269.53 | OK |
| Nigeria | MAX | 54.74 | 54.74 | OK |
| Nigeria | MIN | 53.24 | 53.24 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 1.50 | 1.50 | OK |
| Nigeria | MEAN | 53.91 | 53.91 | OK |
| Nigeria | MEDIAN | 53.74 | 53.74 | OK |
| Nigeria | DIFF | 1.50 | 1.50 | OK |
| Nigeria | PERCENT | 103.00 | 103.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 0.00 | 0.00 | OK |
| United Kingdom | SUM | 414.58 | 414.58 | OK |
| United Kingdom | MAX | 83.28 | 83.28 | OK |
| United Kingdom | MIN | 82.40 | 82.40 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 0.88 | 0.88 | OK |
| United Kingdom | MEAN | 82.92 | 82.92 | OK |
| United Kingdom | MEDIAN | 83.02 | 83.02 | OK |
| United Kingdom | DIFF | -0.07 | -0.07 | OK |
| United Kingdom | PERCENT | 100.00 | 100.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 6.00 | 6.00 | OK |
| United States | SUM | 401.90 | 401.90 | OK |
| United States | MAX | 81.40 | 81.40 | OK |
| United States | MIN | 79.30 | 79.30 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 2.10 | 2.10 | OK |
| United States | MEAN | 80.38 | 80.38 | OK |
| United States | MEDIAN | 80.20 | 80.20 | OK |
| United States | DIFF | -0.30 | -0.30 | OK |
| United States | PERCENT | 100.00 | 100.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 5.00 | 5.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based harapan hidup perempuan 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
