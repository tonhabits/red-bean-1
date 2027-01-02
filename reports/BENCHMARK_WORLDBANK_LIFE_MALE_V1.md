# Benchmark Tugas Data Nyata v29 — 110 tugas Harapan Hidup Laki-laki 2 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `SP.DYN.LE00.MA.IN` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_life_expectancy_male_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 358.49 | 358.49 | OK |
| Brazil | MAX | 72.76 | 72.76 | OK |
| Brazil | MIN | 69.81 | 69.81 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 2.95 | 2.95 | OK |
| Brazil | MEAN | 71.70 | 71.70 | OK |
| Brazil | MEDIAN | 71.73 | 71.73 | OK |
| Brazil | DIFF | 0.11 | 0.11 | OK |
| Brazil | PERCENT | 100.00 | 100.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 3.00 | 3.00 | OK |
| China | SUM | 376.71 | 376.71 | OK |
| China | MAX | 75.49 | 75.49 | OK |
| China | MIN | 75.20 | 75.20 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 0.29 | 0.29 | OK |
| China | MEAN | 75.34 | 75.34 | OK |
| China | MEDIAN | 75.30 | 75.30 | OK |
| China | DIFF | -0.10 | -0.10 | OK |
| China | PERCENT | 100.00 | 100.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 4.00 | 4.00 | OK |
| France | SUM | 397.80 | 397.80 | OK |
| France | MAX | 80.10 | 80.10 | OK |
| France | MIN | 79.20 | 79.20 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 0.90 | 0.90 | OK |
| France | MEAN | 79.56 | 79.56 | OK |
| France | MEDIAN | 79.30 | 79.30 | OK |
| France | DIFF | 0.20 | 0.20 | OK |
| France | PERCENT | 100.00 | 100.00 | OK |
| France | MODE | 79.30 | 79.30 | OK |
| France | RANK | 8.00 | 8.00 | OK |
| Germany | SUM | 393.13 | 393.13 | OK |
| Germany | MAX | 79.00 | 79.00 | OK |
| Germany | MIN | 78.33 | 78.33 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 0.67 | 0.67 | OK |
| Germany | MEAN | 78.63 | 78.63 | OK |
| Germany | MEDIAN | 78.70 | 78.70 | OK |
| Germany | DIFF | -0.30 | -0.30 | OK |
| Germany | PERCENT | 100.00 | 100.00 | OK |
| Germany | MODE | 78.70 | 78.70 | OK |
| Germany | RANK | 6.00 | 6.00 | OK |
| India | SUM | 344.47 | 344.47 | OK |
| India | MAX | 70.52 | 70.52 | OK |
| India | MIN | 65.87 | 65.87 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 4.65 | 4.65 | OK |
| India | MEAN | 68.89 | 68.89 | OK |
| India | MEDIAN | 69.31 | 69.31 | OK |
| India | DIFF | 1.21 | 1.21 | OK |
| India | PERCENT | 102.00 | 102.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 2.00 | 2.00 | OK |
| Indonesia | SUM | 338.43 | 338.43 | OK |
| Indonesia | MAX | 69.04 | 69.04 | OK |
| Indonesia | MIN | 65.55 | 65.55 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 3.49 | 3.49 | OK |
| Indonesia | MEAN | 67.69 | 67.69 | OK |
| Indonesia | MEDIAN | 68.33 | 68.33 | OK |
| Indonesia | DIFF | 0.71 | 0.71 | OK |
| Indonesia | PERCENT | 101.00 | 101.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 1.00 | 1.00 | OK |
| Japan | SUM | 406.58 | 406.58 | OK |
| Japan | MAX | 81.56 | 81.56 | OK |
| Japan | MIN | 81.05 | 81.05 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 0.51 | 0.51 | OK |
| Japan | MEAN | 81.32 | 81.32 | OK |
| Japan | MEDIAN | 81.41 | 81.41 | OK |
| Japan | DIFF | -0.32 | -0.32 | OK |
| Japan | PERCENT | 100.00 | 100.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 9.00 | 9.00 | OK |
| Nigeria | SUM | 266.60 | 266.60 | OK |
| Nigeria | MAX | 54.18 | 54.18 | OK |
| Nigeria | MIN | 52.71 | 52.71 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 1.47 | 1.47 | OK |
| Nigeria | MEAN | 53.32 | 53.32 | OK |
| Nigeria | MEDIAN | 53.16 | 53.16 | OK |
| Nigeria | DIFF | 1.41 | 1.41 | OK |
| Nigeria | PERCENT | 103.00 | 103.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 0.00 | 0.00 | OK |
| United Kingdom | SUM | 395.09 | 395.09 | OK |
| United Kingdom | MAX | 79.55 | 79.55 | OK |
| United Kingdom | MIN | 78.36 | 78.36 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 1.19 | 1.19 | OK |
| United Kingdom | MEAN | 79.02 | 79.02 | OK |
| United Kingdom | MEDIAN | 79.10 | 79.10 | OK |
| United Kingdom | DIFF | -0.19 | -0.19 | OK |
| United Kingdom | PERCENT | 100.00 | 100.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 7.00 | 7.00 | OK |
| United States | SUM | 374.60 | 374.60 | OK |
| United States | MAX | 76.30 | 76.30 | OK |
| United States | MIN | 73.50 | 73.50 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 2.80 | 2.80 | OK |
| United States | MEAN | 74.92 | 74.92 | OK |
| United States | MEDIAN | 74.80 | 74.80 | OK |
| United States | DIFF | -0.50 | -0.50 | OK |
| United States | PERCENT | 99.00 | 99.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 5.00 | 5.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based harapan hidup laki-laki 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
