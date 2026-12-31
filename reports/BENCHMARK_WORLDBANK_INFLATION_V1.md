# Benchmark Tugas Data Nyata v14 — 110 tugas Inflasi 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `FP.CPI.TOTL.ZG` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_inflation_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 29.1 | 29.1 | OK |
| Brazil | MAX | 9.3 | 9.3 | OK |
| Brazil | MIN | 3.2 | 3.2 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 6.1 | 6.1 | OK |
| Brazil | MEAN | 5.8 | 5.8 | OK |
| Brazil | MEDIAN | 4.6 | 4.6 | OK |
| Brazil | DIFF | 0.9 | 0.9 | OK |
| Brazil | PERCENT | 124.0 | 124.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 4.0 | 4.0 | OK |
| China | SUM | 8.5 | 8.5 | OK |
| China | MAX | 2.9 | 2.9 | OK |
| China | MIN | 0.2 | 0.2 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 2.7 | 2.7 | OK |
| China | MEAN | 1.7 | 1.7 | OK |
| China | MEDIAN | 2.0 | 2.0 | OK |
| China | DIFF | -2.7 | -2.7 | OK |
| China | PERCENT | 7.0 | 7.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 0.0 | 0.0 | OK |
| Germany | SUM | 17.4 | 17.4 | OK |
| Germany | MAX | 6.9 | 6.9 | OK |
| Germany | MIN | 0.1 | 0.1 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 6.8 | 6.8 | OK |
| Germany | MEAN | 3.5 | 3.5 | OK |
| Germany | MEDIAN | 3.1 | 3.1 | OK |
| Germany | DIFF | 4.5 | 4.5 | OK |
| Germany | PERCENT | 421.0 | 421.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 7.0 | 7.0 | OK |
| France | SUM | 13.3 | 13.3 | OK |
| France | MAX | 5.2 | 5.2 | OK |
| France | MIN | 0.5 | 0.5 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 4.7 | 4.7 | OK |
| France | MEAN | 2.7 | 2.7 | OK |
| France | MEDIAN | 1.6 | 1.6 | OK |
| France | DIFF | 3.8 | 3.8 | OK |
| France | PERCENT | 445.0 | 445.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 5.0 | 5.0 | OK |
| United Kingdom | SUM | 19.9 | 19.9 | OK |
| United Kingdom | MAX | 7.9 | 7.9 | OK |
| United Kingdom | MIN | 1.0 | 1.0 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 6.9 | 6.9 | OK |
| United Kingdom | MEAN | 4.0 | 4.0 | OK |
| United Kingdom | MEDIAN | 2.5 | 2.5 | OK |
| United Kingdom | DIFF | 5.1 | 5.1 | OK |
| United Kingdom | PERCENT | 400.0 | 400.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 8.0 | 8.0 | OK |
| Indonesia | SUM | 14.4 | 14.4 | OK |
| Indonesia | MAX | 4.2 | 4.2 | OK |
| Indonesia | MIN | 1.6 | 1.6 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 2.6 | 2.6 | OK |
| Indonesia | MEAN | 2.9 | 2.9 | OK |
| Indonesia | MEDIAN | 3.0 | 3.0 | OK |
| Indonesia | DIFF | 0.7 | 0.7 | OK |
| Indonesia | PERCENT | 123.0 | 123.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 2.0 | 2.0 | OK |
| India | SUM | 27.7 | 27.7 | OK |
| India | MAX | 6.7 | 6.7 | OK |
| India | MIN | 3.7 | 3.7 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 3.0 | 3.0 | OK |
| India | MEAN | 5.5 | 5.5 | OK |
| India | MEDIAN | 5.6 | 5.6 | OK |
| India | DIFF | 1.9 | 1.9 | OK |
| India | PERCENT | 151.0 | 151.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 6.0 | 6.0 | OK |
| Japan | SUM | 6.1 | 6.1 | OK |
| Japan | MAX | 3.3 | 3.3 | OK |
| Japan | MIN | -0.2 | -0.2 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 3.5 | 3.5 | OK |
| Japan | MEAN | 1.2 | 1.2 | OK |
| Japan | MEDIAN | 0.5 | 0.5 | OK |
| Japan | DIFF | 2.8 | 2.8 | OK |
| Japan | PERCENT | 660.0 | 660.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 1.0 | 1.0 | OK |
| Nigeria | SUM | 85.1 | 85.1 | OK |
| Nigeria | MAX | 24.7 | 24.7 | OK |
| Nigeria | MIN | 11.4 | 11.4 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 13.3 | 13.3 | OK |
| Nigeria | MEAN | 17.0 | 17.0 | OK |
| Nigeria | MEDIAN | 17.0 | 17.0 | OK |
| Nigeria | DIFF | 13.3 | 13.3 | OK |
| Nigeria | PERCENT | 217.0 | 217.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United States | SUM | 19.8 | 19.8 | OK |
| United States | MAX | 8.0 | 8.0 | OK |
| United States | MIN | 1.2 | 1.2 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 6.8 | 6.8 | OK |
| United States | MEAN | 4.0 | 4.0 | OK |
| United States | MEDIAN | 4.1 | 4.1 | OK |
| United States | DIFF | 2.3 | 2.3 | OK |
| United States | PERCENT | 228.0 | 228.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 3.0 | 3.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based inflasi 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
