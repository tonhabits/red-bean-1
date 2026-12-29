# Benchmark Tugas Data Nyata — 110 tugas Harapan Hidup 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `SP.DYN.LE00.IN` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_life_expectancy_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 374.0 | 374.0 | OK |
| Brazil | MAX | 75.8 | 75.8 | OK |
| Brazil | MIN | 73.0 | 73.0 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 2.8 | 2.8 | OK |
| Brazil | MEAN | 74.8 | 74.8 | OK |
| Brazil | MEDIAN | 74.9 | 74.9 | OK |
| Brazil | DIFF | 0.0 | 0.0 | OK |
| Brazil | PERCENT | 100.0 | 100.0 | OK |
| Brazil | MODE | 75.8 | 75.8 | OK |
| Brazil | RANK | 3.0 | 3.0 | OK |
| China | SUM | 390.2 | 390.2 | OK |
| China | MAX | 78.2 | 78.2 | OK |
| China | MIN | 77.9 | 77.9 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 0.3 | 0.3 | OK |
| China | MEAN | 78.0 | 78.0 | OK |
| China | MEDIAN | 78.0 | 78.0 | OK |
| China | DIFF | 0.1 | 0.1 | OK |
| China | PERCENT | 100.0 | 100.0 | OK |
| China | MODE | 78.0 | 78.0 | OK |
| China | RANK | 4.0 | 4.0 | OK |
| France | SUM | 412.2 | 412.2 | OK |
| France | MAX | 82.8 | 82.8 | OK |
| France | MIN | 82.1 | 82.1 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 0.7 | 0.7 | OK |
| France | MEAN | 82.4 | 82.4 | OK |
| France | MEDIAN | 82.3 | 82.3 | OK |
| France | DIFF | 0.0 | 0.0 | OK |
| France | PERCENT | 100.0 | 100.0 | OK |
| France | MODE | 82.8 | 82.8 | OK |
| France | RANK | 8.0 | 8.0 | OK |
| Germany | SUM | 404.7 | 404.7 | OK |
| Germany | MAX | 81.3 | 81.3 | OK |
| Germany | MIN | 80.6 | 80.6 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 0.7 | 0.7 | OK |
| Germany | MEAN | 80.9 | 80.9 | OK |
| Germany | MEDIAN | 81.0 | 81.0 | OK |
| Germany | DIFF | -0.3 | -0.3 | OK |
| Germany | PERCENT | 100.0 | 100.0 | OK |
| Germany | MODE | 81.0 | 81.0 | OK |
| Germany | RANK | 6.0 | 6.0 | OK |
| India | SUM | 351.9 | 351.9 | OK |
| India | MAX | 72.0 | 72.0 | OK |
| India | MIN | 67.3 | 67.3 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 4.7 | 4.7 | OK |
| India | MEAN | 70.4 | 70.4 | OK |
| India | MEDIAN | 70.7 | 70.7 | OK |
| India | DIFF | 1.3 | 1.3 | OK |
| India | PERCENT | 102.0 | 102.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 2.0 | 2.0 | OK |
| Indonesia | SUM | 348.6 | 348.6 | OK |
| Indonesia | MAX | 71.1 | 71.1 | OK |
| Indonesia | MIN | 67.5 | 67.5 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 3.6 | 3.6 | OK |
| Indonesia | MEAN | 69.7 | 69.7 | OK |
| Indonesia | MEDIAN | 70.3 | 70.3 | OK |
| Indonesia | DIFF | 0.8 | 0.8 | OK |
| Indonesia | PERCENT | 101.0 | 101.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 1.0 | 1.0 | OK |
| Japan | SUM | 421.4 | 421.4 | OK |
| Japan | MAX | 84.6 | 84.6 | OK |
| Japan | MIN | 84.0 | 84.0 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 0.6 | 0.6 | OK |
| Japan | MEAN | 84.3 | 84.3 | OK |
| Japan | MEDIAN | 84.4 | 84.4 | OK |
| Japan | DIFF | -0.4 | -0.4 | OK |
| Japan | PERCENT | 100.0 | 100.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 9.0 | 9.0 | OK |
| Nigeria | SUM | 268.2 | 268.2 | OK |
| Nigeria | MAX | 54.5 | 54.5 | OK |
| Nigeria | MIN | 53.0 | 53.0 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 1.5 | 1.5 | OK |
| Nigeria | MEAN | 53.6 | 53.6 | OK |
| Nigeria | MEDIAN | 53.5 | 53.5 | OK |
| Nigeria | DIFF | 1.5 | 1.5 | OK |
| Nigeria | PERCENT | 103.0 | 103.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 0.0 | 0.0 | OK |
| United Kingdom | SUM | 404.5 | 404.5 | OK |
| United Kingdom | MAX | 81.4 | 81.4 | OK |
| United Kingdom | MIN | 80.3 | 80.3 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 1.1 | 1.1 | OK |
| United Kingdom | MEAN | 80.9 | 80.9 | OK |
| United Kingdom | MEDIAN | 81.0 | 81.0 | OK |
| United Kingdom | DIFF | -0.2 | -0.2 | OK |
| United Kingdom | PERCENT | 100.0 | 100.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 7.0 | 7.0 | OK |
| United States | SUM | 387.9 | 387.9 | OK |
| United States | MAX | 78.8 | 78.8 | OK |
| United States | MIN | 76.3 | 76.3 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 2.5 | 2.5 | OK |
| United States | MEAN | 77.6 | 77.6 | OK |
| United States | MEDIAN | 77.4 | 77.4 | OK |
| United States | DIFF | -0.4 | -0.4 | OK |
| United States | PERCENT | 99.0 | 99.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 5.0 | 5.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based harapan hidup 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
