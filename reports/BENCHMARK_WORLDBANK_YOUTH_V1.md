# Benchmark Tugas Data Nyata v8 — 110 tugas Tingkat Pengangguran Usia Muda 2 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `SL.UEM.1524.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_youth_unemployment_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 124.35 | 124.35 | OK |
| Brazil | MAX | 30.27 | 30.27 | OK |
| Brazil | MIN | 17.94 | 17.94 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 12.33 | 12.33 | OK |
| Brazil | MEAN | 24.87 | 24.87 | OK |
| Brazil | MEDIAN | 27.10 | 27.10 | OK |
| Brazil | DIFF | -9.16 | -9.16 | OK |
| Brazil | PERCENT | 66.00 | 66.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 9.00 | 9.00 | OK |
| China | SUM | 65.96 | 65.96 | OK |
| China | MAX | 15.56 | 15.56 | OK |
| China | MIN | 10.68 | 10.68 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 4.88 | 4.88 | OK |
| China | MEAN | 13.19 | 13.19 | OK |
| China | MEDIAN | 12.65 | 12.65 | OK |
| China | DIFF | 4.88 | 4.88 | OK |
| China | PERCENT | 146.00 | 146.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 6.00 | 6.00 | OK |
| Germany | SUM | 32.46 | 32.46 | OK |
| Germany | MAX | 7.86 | 7.86 | OK |
| Germany | MIN | 5.86 | 5.86 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 2.00 | 2.00 | OK |
| Germany | MEAN | 6.49 | 6.49 | OK |
| Germany | MEDIAN | 6.05 | 6.05 | OK |
| Germany | DIFF | 0.16 | 0.16 | OK |
| Germany | PERCENT | 103.00 | 103.00 | OK |
| Germany | MODE | 0.00 | 0.00 | OK |
| Germany | RANK | 2.00 | 2.00 | OK |
| France | SUM | 94.86 | 94.86 | OK |
| France | MAX | 20.40 | 20.40 | OK |
| France | MIN | 17.42 | 17.42 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 2.98 | 2.98 | OK |
| France | MEAN | 18.97 | 18.97 | OK |
| France | MEDIAN | 19.25 | 19.25 | OK |
| France | DIFF | -2.51 | -2.51 | OK |
| France | PERCENT | 87.00 | 87.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 8.00 | 8.00 | OK |
| United Kingdom | SUM | 59.48 | 59.48 | OK |
| United Kingdom | MAX | 13.37 | 13.37 | OK |
| United Kingdom | MIN | 10.59 | 10.59 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 2.78 | 2.78 | OK |
| United Kingdom | MEAN | 11.90 | 11.90 | OK |
| United Kingdom | MEDIAN | 11.94 | 11.94 | OK |
| United Kingdom | DIFF | 1.25 | 1.25 | OK |
| United Kingdom | PERCENT | 112.00 | 112.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 4.00 | 4.00 | OK |
| Indonesia | SUM | 69.22 | 69.22 | OK |
| Indonesia | MAX | 14.77 | 14.77 | OK |
| Indonesia | MIN | 13.02 | 13.02 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 1.75 | 1.75 | OK |
| Indonesia | MEAN | 13.84 | 13.84 | OK |
| Indonesia | MEDIAN | 13.80 | 13.80 | OK |
| Indonesia | DIFF | -0.56 | -0.56 | OK |
| Indonesia | PERCENT | 96.00 | 96.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 5.00 | 5.00 | OK |
| India | SUM | 101.77 | 101.77 | OK |
| India | MAX | 24.67 | 24.67 | OK |
| India | MIN | 15.60 | 15.60 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 9.07 | 9.07 | OK |
| India | MEAN | 20.35 | 20.35 | OK |
| India | MEDIAN | 20.82 | 20.82 | OK |
| India | DIFF | -7.35 | -7.35 | OK |
| India | PERCENT | 68.00 | 68.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 7.00 | 7.00 | OK |
| Japan | SUM | 21.88 | 21.88 | OK |
| Japan | MAX | 4.71 | 4.71 | OK |
| Japan | MIN | 3.94 | 3.94 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 0.77 | 0.77 | OK |
| Japan | MEAN | 4.38 | 4.38 | OK |
| Japan | MEDIAN | 4.43 | 4.43 | OK |
| Japan | DIFF | 0.18 | 0.18 | OK |
| Japan | PERCENT | 105.00 | 105.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 0.00 | 0.00 | OK |
| Nigeria | SUM | 41.40 | 41.40 | OK |
| Nigeria | MAX | 10.84 | 10.84 | OK |
| Nigeria | MIN | 5.13 | 5.13 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 5.71 | 5.71 | OK |
| Nigeria | MEAN | 8.28 | 8.28 | OK |
| Nigeria | MEDIAN | 8.99 | 8.99 | OK |
| Nigeria | DIFF | -5.29 | -5.29 | OK |
| Nigeria | PERCENT | 49.00 | 49.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 1.00 | 1.00 | OK |
| United States | SUM | 49.03 | 49.03 | OK |
| United States | MAX | 14.89 | 14.89 | OK |
| United States | MIN | 7.95 | 7.95 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 6.94 | 6.94 | OK |
| United States | MEAN | 9.81 | 9.81 | OK |
| United States | MEDIAN | 8.38 | 8.38 | OK |
| United States | DIFF | -0.43 | -0.43 | OK |
| United States | PERCENT | 95.00 | 95.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 3.00 | 3.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based PDB per kapita 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
