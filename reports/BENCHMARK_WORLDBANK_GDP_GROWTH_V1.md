# Benchmark Tugas Data Nyata v16 — 110 tugas Pertumbuhan PDB 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-31. Sumber: World Bank API `NY.GDP.MKTP.KD.ZG` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_gdp_growth_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 8.9 | 8.9 | OK |
| Brazil | MAX | 4.8 | 4.8 | OK |
| Brazil | MIN | -3.3 | -3.3 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 8.1 | 8.1 | OK |
| Brazil | MEAN | 1.8 | 1.8 | OK |
| Brazil | MEDIAN | 3.0 | 3.0 | OK |
| Brazil | DIFF | 2.0 | 2.0 | OK |
| Brazil | PERCENT | 267.0 | 267.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 5.0 | 5.0 | OK |
| China | SUM | 25.5 | 25.5 | OK |
| China | MAX | 8.6 | 8.6 | OK |
| China | MIN | 2.3 | 2.3 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 6.3 | 6.3 | OK |
| China | MEAN | 5.1 | 5.1 | OK |
| China | MEDIAN | 5.4 | 5.4 | OK |
| China | DIFF | -0.7 | -0.7 | OK |
| China | PERCENT | 89.0 | 89.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 8.0 | 8.0 | OK |
| Germany | SUM | 2.0 | 2.0 | OK |
| Germany | MAX | 4.0 | 4.0 | OK |
| Germany | MIN | -4.0 | -4.0 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 8.0 | 8.0 | OK |
| Germany | MEAN | 0.4 | 0.4 | OK |
| Germany | MEDIAN | 1.1 | 1.1 | OK |
| Germany | DIFF | -2.1 | -2.1 | OK |
| Germany | PERCENT | -91.0 | -91.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 0.0 | 0.0 | OK |
| France | SUM | 5.8 | 5.8 | OK |
| France | MAX | 6.9 | 6.9 | OK |
| France | MIN | -7.4 | -7.4 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 14.3 | 14.3 | OK |
| France | MEAN | 1.2 | 1.2 | OK |
| France | MEDIAN | 2.0 | 2.0 | OK |
| France | DIFF | -0.4 | -0.4 | OK |
| France | PERCENT | 80.0 | 80.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 3.0 | 3.0 | OK |
| United Kingdom | SUM | 5.2 | 5.2 | OK |
| United Kingdom | MAX | 8.5 | 8.5 | OK |
| United Kingdom | MIN | -10.0 | -10.0 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 18.5 | 18.5 | OK |
| United Kingdom | MEAN | 1.0 | 1.0 | OK |
| United Kingdom | MEDIAN | 1.3 | 1.3 | OK |
| United Kingdom | DIFF | -1.0 | -1.0 | OK |
| United Kingdom | PERCENT | 23.0 | 23.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 1.0 | 1.0 | OK |
| Indonesia | SUM | 16.9 | 16.9 | OK |
| Indonesia | MAX | 5.3 | 5.3 | OK |
| Indonesia | MIN | -2.1 | -2.1 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 7.4 | 7.4 | OK |
| Indonesia | MEAN | 3.4 | 3.4 | OK |
| Indonesia | MEDIAN | 5.0 | 5.0 | OK |
| Indonesia | DIFF | 0.0 | 0.0 | OK |
| Indonesia | PERCENT | 100.0 | 100.0 | OK |
| Indonesia | MODE | 5.0 | 5.0 | OK |
| Indonesia | RANK | 7.0 | 7.0 | OK |
| India | SUM | 23.0 | 23.0 | OK |
| India | MAX | 9.7 | 9.7 | OK |
| India | MIN | -5.8 | -5.8 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 15.5 | 15.5 | OK |
| India | MEAN | 4.6 | 4.6 | OK |
| India | MEDIAN | 7.3 | 7.3 | OK |
| India | DIFF | 3.4 | 3.4 | OK |
| India | PERCENT | 187.0 | 187.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 9.0 | 9.0 | OK |
| Japan | SUM | 1.0 | 1.0 | OK |
| Japan | MAX | 3.6 | 3.6 | OK |
| Japan | MIN | -4.3 | -4.3 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 7.9 | 7.9 | OK |
| Japan | MEAN | 0.2 | 0.2 | OK |
| Japan | MEDIAN | 0.7 | 0.7 | OK |
| Japan | DIFF | 1.0 | 1.0 | OK |
| Japan | PERCENT | -233.0 | -233.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 2.0 | 2.0 | OK |
| Nigeria | SUM | 4.5 | 4.5 | OK |
| Nigeria | MAX | 4.3 | 4.3 | OK |
| Nigeria | MIN | -6.4 | -6.4 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 10.7 | 10.7 | OK |
| Nigeria | MEAN | 0.9 | 0.9 | OK |
| Nigeria | MEDIAN | 2.2 | 2.2 | OK |
| Nigeria | DIFF | 1.1 | 1.1 | OK |
| Nigeria | PERCENT | 150.0 | 150.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 6.0 | 6.0 | OK |
| United States | SUM | 12.1 | 12.1 | OK |
| United States | MAX | 6.2 | 6.2 | OK |
| United States | MIN | -2.1 | -2.1 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 8.3 | 8.3 | OK |
| United States | MEAN | 2.4 | 2.4 | OK |
| United States | MEDIAN | 2.6 | 2.6 | OK |
| United States | DIFF | 0.3 | 0.3 | OK |
| United States | PERCENT | 112.0 | 112.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 4.0 | 4.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based pertumbuhan PDB 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; 11 nilai negatif (termasuk 2020)
  diuji pada SUM/DIFF/PERCENT/RANK; pembulatan PERCENT untuk nilai negatif memakai half-up
  simetris (pembagi negatif ditangani). Tetap aritmetika deterministik, bukan benchmark
  penalaran atau bahasa umum.
