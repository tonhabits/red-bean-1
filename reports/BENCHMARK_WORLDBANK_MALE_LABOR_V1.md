# Benchmark Tugas Data Nyata v9 — 110 tugas Partisipasi Angkatan Kerja Laki-laki 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `SL.TLF.CACT.MA.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_male_labor_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 365.7 | 365.7 | OK |
| Brazil | MAX | 74.9 | 74.9 | OK |
| Brazil | MIN | 71.1 | 71.1 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 3.8 | 3.8 | OK |
| Brazil | MEAN | 73.1 | 73.1 | OK |
| Brazil | MEDIAN | 73.1 | 73.1 | OK |
| Brazil | DIFF | -1.8 | -1.8 | OK |
| Brazil | PERCENT | 98.0 | 98.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 6.0 | 6.0 | OK |
| China | SUM | 360.5 | 360.5 | OK |
| China | MAX | 73.3 | 73.3 | OK |
| China | MIN | 71.3 | 71.3 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 2.0 | 2.0 | OK |
| China | MEAN | 72.1 | 72.1 | OK |
| China | MEDIAN | 71.6 | 71.6 | OK |
| China | DIFF | -2.0 | -2.0 | OK |
| China | PERCENT | 97.0 | 97.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 4.0 | 4.0 | OK |
| Germany | SUM | 331.9 | 331.9 | OK |
| Germany | MAX | 67.1 | 67.1 | OK |
| Germany | MIN | 66.0 | 66.0 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 1.1 | 1.1 | OK |
| Germany | MEAN | 66.4 | 66.4 | OK |
| Germany | MEDIAN | 66.3 | 66.3 | OK |
| Germany | DIFF | -0.6 | -0.6 | OK |
| Germany | PERCENT | 99.0 | 99.0 | OK |
| Germany | MODE | 66.0 | 66.0 | OK |
| Germany | RANK | 1.0 | 1.0 | OK |
| France | SUM | 298.8 | 298.8 | OK |
| France | MAX | 60.2 | 60.2 | OK |
| France | MIN | 58.9 | 58.9 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 1.3 | 1.3 | OK |
| France | MEAN | 59.8 | 59.8 | OK |
| France | MEDIAN | 59.9 | 59.9 | OK |
| France | DIFF | 0.4 | 0.4 | OK |
| France | PERCENT | 101.0 | 101.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 0.0 | 0.0 | OK |
| United Kingdom | SUM | 333.5 | 333.5 | OK |
| United Kingdom | MAX | 67.5 | 67.5 | OK |
| United Kingdom | MIN | 66.1 | 66.1 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 1.4 | 1.4 | OK |
| United Kingdom | MEAN | 66.7 | 66.7 | OK |
| United Kingdom | MEDIAN | 66.5 | 66.5 | OK |
| United Kingdom | DIFF | -1.0 | -1.0 | OK |
| United Kingdom | PERCENT | 99.0 | 99.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 1.0 | 1.0 | OK |
| Indonesia | SUM | 407.9 | 407.9 | OK |
| Indonesia | MAX | 82.6 | 82.6 | OK |
| Indonesia | MIN | 79.7 | 79.7 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 2.9 | 2.9 | OK |
| Indonesia | MEAN | 81.6 | 81.6 | OK |
| Indonesia | MEDIAN | 81.7 | 81.7 | OK |
| Indonesia | DIFF | -0.2 | -0.2 | OK |
| Indonesia | PERCENT | 100.0 | 100.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 8.0 | 8.0 | OK |
| India | SUM | 381.9 | 381.9 | OK |
| India | MAX | 77.1 | 77.1 | OK |
| India | MIN | 75.7 | 75.7 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 1.4 | 1.4 | OK |
| India | MEAN | 76.4 | 76.4 | OK |
| India | MEDIAN | 76.5 | 76.5 | OK |
| India | DIFF | 0.5 | 0.5 | OK |
| India | PERCENT | 101.0 | 101.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 7.0 | 7.0 | OK |
| Japan | SUM | 356.8 | 356.8 | OK |
| Japan | MAX | 71.5 | 71.5 | OK |
| Japan | MIN | 71.2 | 71.2 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 0.3 | 0.3 | OK |
| Japan | MEAN | 71.4 | 71.4 | OK |
| Japan | MEDIAN | 71.4 | 71.4 | OK |
| Japan | DIFF | 0.2 | 0.2 | OK |
| Japan | PERCENT | 100.0 | 100.0 | OK |
| Japan | MODE | 71.4 | 71.4 | OK |
| Japan | RANK | 5.0 | 5.0 | OK |
| Nigeria | SUM | 423.2 | 423.2 | OK |
| Nigeria | MAX | 85.5 | 85.5 | OK |
| Nigeria | MIN | 83.7 | 83.7 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 1.8 | 1.8 | OK |
| Nigeria | MEAN | 84.6 | 84.6 | OK |
| Nigeria | MEDIAN | 84.4 | 84.4 | OK |
| Nigeria | DIFF | -0.9 | -0.9 | OK |
| Nigeria | PERCENT | 99.0 | 99.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United States | SUM | 338.8 | 338.8 | OK |
| United States | MAX | 68.8 | 68.8 | OK |
| United States | MIN | 67.4 | 67.4 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 1.4 | 1.4 | OK |
| United States | MEAN | 67.8 | 67.8 | OK |
| United States | MEDIAN | 67.6 | 67.6 | OK |
| United States | DIFF | -1.2 | -1.2 | OK |
| United States | PERCENT | 98.0 | 98.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 3.0 | 3.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based harapan hidup 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
