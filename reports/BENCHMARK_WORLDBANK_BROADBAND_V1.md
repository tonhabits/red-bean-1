# Benchmark Tugas Data Nyata v19 — 110 tugas Broadband Tetap 2 desimal (World Bank 2019-2023)

Tanggal: 2027-01-01. Sumber: World Bank API `IT.NET.BBND.P2` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_broadband_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 96.49 | 96.49 | OK |
| Brazil | MAX | 22.42 | 22.42 | OK |
| Brazil | MIN | 15.86 | 15.86 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 6.56 | 6.56 | OK |
| Brazil | MEAN | 19.30 | 19.30 | OK |
| Brazil | MEDIAN | 19.84 | 19.84 | OK |
| Brazil | DIFF | 6.56 | 6.56 | OK |
| Brazil | PERCENT | 141.00 | 141.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 3.00 | 3.00 | OK |
| China | SUM | 189.13 | 189.13 | OK |
| China | MAX | 44.73 | 44.73 | OK |
| China | MIN | 31.56 | 31.56 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 13.17 | 13.17 | OK |
| China | MEAN | 37.83 | 37.83 | OK |
| China | MEDIAN | 37.56 | 37.56 | OK |
| China | DIFF | 13.17 | 13.17 | OK |
| China | PERCENT | 142.00 | 142.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 7.00 | 7.00 | OK |
| France | SUM | 236.31 | 236.31 | OK |
| France | MAX | 48.67 | 48.67 | OK |
| France | MIN | 45.28 | 45.28 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 3.39 | 3.39 | OK |
| France | MEAN | 47.26 | 47.26 | OK |
| France | MEDIAN | 47.64 | 47.64 | OK |
| France | DIFF | 3.39 | 3.39 | OK |
| France | PERCENT | 107.00 | 107.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 9.00 | 9.00 | OK |
| Germany | SUM | 219.48 | 219.48 | OK |
| Germany | MAX | 45.38 | 45.38 | OK |
| Germany | MIN | 42.12 | 42.12 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 3.26 | 3.26 | OK |
| Germany | MEAN | 43.90 | 43.90 | OK |
| Germany | MEDIAN | 44.06 | 44.06 | OK |
| Germany | DIFF | 3.26 | 3.26 | OK |
| Germany | PERCENT | 108.00 | 108.00 | OK |
| Germany | MODE | 0.00 | 0.00 | OK |
| Germany | RANK | 8.00 | 8.00 | OK |
| India | SUM | 10.07 | 10.07 | OK |
| India | MAX | 2.75 | 2.75 | OK |
| India | MIN | 1.38 | 1.38 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 1.37 | 1.37 | OK |
| India | MEAN | 2.01 | 2.01 | OK |
| India | MEDIAN | 1.95 | 1.95 | OK |
| India | DIFF | 1.37 | 1.37 | OK |
| India | PERCENT | 199.00 | 199.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 1.00 | 1.00 | OK |
| Indonesia | SUM | 21.83 | 21.83 | OK |
| Indonesia | MAX | 4.82 | 4.82 | OK |
| Indonesia | MIN | 3.77 | 3.77 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 1.05 | 1.05 | OK |
| Indonesia | MEAN | 4.37 | 4.37 | OK |
| Indonesia | MEDIAN | 4.49 | 4.49 | OK |
| Indonesia | DIFF | 1.05 | 1.05 | OK |
| Indonesia | PERCENT | 128.00 | 128.00 | OK |
| Indonesia | MODE | 4.82 | 4.82 | OK |
| Indonesia | RANK | 2.00 | 2.00 | OK |
| Japan | SUM | 179.80 | 179.80 | OK |
| Japan | MAX | 38.63 | 38.63 | OK |
| Japan | MIN | 33.55 | 33.55 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 5.08 | 5.08 | OK |
| Japan | MEAN | 35.96 | 35.96 | OK |
| Japan | MEDIAN | 35.94 | 35.94 | OK |
| Japan | DIFF | 5.08 | 5.08 | OK |
| Japan | PERCENT | 115.00 | 115.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 5.00 | 5.00 | OK |
| Nigeria | SUM | 0.19 | 0.19 | OK |
| Nigeria | MAX | 0.05 | 0.05 | OK |
| Nigeria | MIN | 0.03 | 0.03 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 0.02 | 0.02 | OK |
| Nigeria | MEAN | 0.04 | 0.04 | OK |
| Nigeria | MEDIAN | 0.04 | 0.04 | OK |
| Nigeria | DIFF | 0.01 | 0.01 | OK |
| Nigeria | PERCENT | 125.00 | 125.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 0.00 | 0.00 | OK |
| United Kingdom | SUM | 204.44 | 204.44 | OK |
| United Kingdom | MAX | 41.44 | 41.44 | OK |
| United Kingdom | MIN | 40.02 | 40.02 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 1.42 | 1.42 | OK |
| United Kingdom | MEAN | 40.89 | 40.89 | OK |
| United Kingdom | MEDIAN | 41.11 | 41.11 | OK |
| United Kingdom | DIFF | 1.42 | 1.42 | OK |
| United Kingdom | PERCENT | 104.00 | 104.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 6.00 | 6.00 | OK |
| United States | SUM | 182.15 | 182.15 | OK |
| United States | MAX | 38.09 | 38.09 | OK |
| United States | MIN | 33.84 | 33.84 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 4.25 | 4.25 | OK |
| United States | MEAN | 36.43 | 36.43 | OK |
| United States | MEDIAN | 37.01 | 37.01 | OK |
| United States | DIFF | 4.25 | 4.25 | OK |
| United States | PERCENT | 113.00 | 113.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 4.00 | 4.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based broadband tetap 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
