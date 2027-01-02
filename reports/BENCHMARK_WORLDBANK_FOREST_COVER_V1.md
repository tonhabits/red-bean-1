# Benchmark Tugas Data Nyata v30 — 110 tugas Tutupan Hutan 2 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `AG.LND.FRST.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_forest_cover_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 298.52 | 298.52 | OK |
| Brazil | MAX | 60.42 | 60.42 | OK |
| Brazil | MIN | 58.94 | 58.94 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 1.48 | 1.48 | OK |
| Brazil | MEAN | 59.70 | 59.70 | OK |
| Brazil | MEDIAN | 59.72 | 59.72 | OK |
| Brazil | DIFF | -1.48 | -1.48 | OK |
| Brazil | PERCENT | 98.00 | 98.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 8.00 | 8.00 | OK |
| China | SUM | 117.53 | 117.53 | OK |
| China | MAX | 23.85 | 23.85 | OK |
| China | MIN | 23.15 | 23.15 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 0.70 | 0.70 | OK |
| China | MEAN | 23.51 | 23.51 | OK |
| China | MEDIAN | 23.51 | 23.51 | OK |
| China | DIFF | 0.70 | 0.70 | OK |
| China | PERCENT | 103.00 | 103.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 2.00 | 2.00 | OK |
| France | SUM | 161.75 | 161.75 | OK |
| France | MAX | 32.69 | 32.69 | OK |
| France | MIN | 32.00 | 32.00 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 0.69 | 0.69 | OK |
| France | MEAN | 32.35 | 32.35 | OK |
| France | MEDIAN | 32.35 | 32.35 | OK |
| France | DIFF | 0.69 | 0.69 | OK |
| France | PERCENT | 102.00 | 102.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 4.00 | 4.00 | OK |
| Germany | SUM | 164.03 | 164.03 | OK |
| Germany | MAX | 32.83 | 32.83 | OK |
| Germany | MIN | 32.78 | 32.78 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 0.05 | 0.05 | OK |
| Germany | MEAN | 32.81 | 32.81 | OK |
| Germany | MEDIAN | 32.81 | 32.81 | OK |
| Germany | DIFF | 0.05 | 0.05 | OK |
| Germany | PERCENT | 100.00 | 100.00 | OK |
| Germany | MODE | 0.00 | 0.00 | OK |
| Germany | RANK | 5.00 | 5.00 | OK |
| India | SUM | 121.68 | 121.68 | OK |
| India | MAX | 24.41 | 24.41 | OK |
| India | MIN | 24.22 | 24.22 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 0.19 | 0.19 | OK |
| India | MEAN | 24.34 | 24.34 | OK |
| India | MEDIAN | 24.35 | 24.35 | OK |
| India | DIFF | 0.19 | 0.19 | OK |
| India | PERCENT | 101.00 | 101.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 3.00 | 3.00 | OK |
| Indonesia | SUM | 253.49 | 253.49 | OK |
| Indonesia | MAX | 50.90 | 50.90 | OK |
| Indonesia | MIN | 50.54 | 50.54 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 0.36 | 0.36 | OK |
| Indonesia | MEAN | 50.70 | 50.70 | OK |
| Indonesia | MEDIAN | 50.63 | 50.63 | OK |
| Indonesia | DIFF | -0.21 | -0.21 | OK |
| Indonesia | PERCENT | 100.00 | 100.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 7.00 | 7.00 | OK |
| Japan | SUM | 341.80 | 341.80 | OK |
| Japan | MAX | 68.38 | 68.38 | OK |
| Japan | MIN | 68.35 | 68.35 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 0.03 | 0.03 | OK |
| Japan | MEAN | 68.36 | 68.36 | OK |
| Japan | MEDIAN | 68.36 | 68.36 | OK |
| Japan | DIFF | -0.03 | -0.03 | OK |
| Japan | PERCENT | 100.00 | 100.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 9.00 | 9.00 | OK |
| Nigeria | SUM | 96.83 | 96.83 | OK |
| Nigeria | MAX | 19.64 | 19.64 | OK |
| Nigeria | MIN | 19.09 | 19.09 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 0.55 | 0.55 | OK |
| Nigeria | MEAN | 19.37 | 19.37 | OK |
| Nigeria | MEDIAN | 19.37 | 19.37 | OK |
| Nigeria | DIFF | -0.55 | -0.55 | OK |
| Nigeria | PERCENT | 97.00 | 97.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 1.00 | 1.00 | OK |
| United Kingdom | SUM | 66.71 | 66.71 | OK |
| United Kingdom | MAX | 13.45 | 13.45 | OK |
| United Kingdom | MIN | 13.24 | 13.24 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 0.21 | 0.21 | OK |
| United Kingdom | MEAN | 13.34 | 13.34 | OK |
| United Kingdom | MEDIAN | 13.34 | 13.34 | OK |
| United Kingdom | DIFF | 0.21 | 0.21 | OK |
| United Kingdom | PERCENT | 102.00 | 102.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 0.00 | 0.00 | OK |
| United States | SUM | 169.01 | 169.01 | OK |
| United States | MAX | 33.83 | 33.83 | OK |
| United States | MIN | 33.78 | 33.78 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 0.05 | 0.05 | OK |
| United States | MEAN | 33.80 | 33.80 | OK |
| United States | MEDIAN | 33.80 | 33.80 | OK |
| United States | DIFF | -0.05 | -0.05 | OK |
| United States | PERCENT | 100.00 | 100.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 6.00 | 6.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based tutupan hutan 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
