# Benchmark Tugas Data Nyata v18 — 110 tugas Tingkat Fertilitas 1 desimal (World Bank 2019-2023)

Tanggal: 2027-01-01. Sumber: World Bank API `SP.DYN.TFRT.IN` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal (ROUND_HALF_UP) ke `data/worldbank_fertility_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 8.2 | 8.2 | OK |
| Brazil | MAX | 1.7 | 1.7 | OK |
| Brazil | MIN | 1.6 | 1.6 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 0.1 | 0.1 | OK |
| Brazil | MEAN | 1.6 | 1.6 | OK |
| Brazil | MEDIAN | 1.6 | 1.6 | OK |
| Brazil | DIFF | -0.1 | -0.1 | OK |
| Brazil | PERCENT | 94.0 | 94.0 | OK |
| Brazil | MODE | 1.6 | 1.6 | OK |
| Brazil | RANK | 3.0 | 3.0 | OK |
| China | SUM | 5.8 | 5.8 | OK |
| China | MAX | 1.5 | 1.5 | OK |
| China | MIN | 1.0 | 1.0 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 0.5 | 0.5 | OK |
| China | MEAN | 1.2 | 1.2 | OK |
| China | MEDIAN | 1.1 | 1.1 | OK |
| China | DIFF | -0.5 | -0.5 | OK |
| China | PERCENT | 67.0 | 67.0 | OK |
| China | MODE | 1.0 | 1.0 | OK |
| China | RANK | 0.0 | 0.0 | OK |
| France | SUM | 9.0 | 9.0 | OK |
| France | MAX | 1.9 | 1.9 | OK |
| France | MIN | 1.7 | 1.7 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 0.2 | 0.2 | OK |
| France | MEAN | 1.8 | 1.8 | OK |
| France | MEDIAN | 1.8 | 1.8 | OK |
| France | DIFF | -0.2 | -0.2 | OK |
| France | PERCENT | 89.0 | 89.0 | OK |
| France | MODE | 1.8 | 1.8 | OK |
| France | RANK | 6.0 | 6.0 | OK |
| Germany | SUM | 7.5 | 7.5 | OK |
| Germany | MAX | 1.6 | 1.6 | OK |
| Germany | MIN | 1.4 | 1.4 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 0.2 | 0.2 | OK |
| Germany | MEAN | 1.5 | 1.5 | OK |
| Germany | MEDIAN | 1.5 | 1.5 | OK |
| Germany | DIFF | -0.1 | -0.1 | OK |
| Germany | PERCENT | 93.0 | 93.0 | OK |
| Germany | MODE | 1.5 | 1.5 | OK |
| Germany | RANK | 2.0 | 2.0 | OK |
| India | SUM | 10.1 | 10.1 | OK |
| India | MAX | 2.1 | 2.1 | OK |
| India | MIN | 2.0 | 2.0 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 0.1 | 0.1 | OK |
| India | MEAN | 2.0 | 2.0 | OK |
| India | MEDIAN | 2.0 | 2.0 | OK |
| India | DIFF | -0.1 | -0.1 | OK |
| India | PERCENT | 95.0 | 95.0 | OK |
| India | MODE | 2.0 | 2.0 | OK |
| India | RANK | 7.0 | 7.0 | OK |
| Indonesia | SUM | 10.8 | 10.8 | OK |
| Indonesia | MAX | 2.2 | 2.2 | OK |
| Indonesia | MIN | 2.1 | 2.1 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 0.1 | 0.1 | OK |
| Indonesia | MEAN | 2.2 | 2.2 | OK |
| Indonesia | MEDIAN | 2.2 | 2.2 | OK |
| Indonesia | DIFF | -0.1 | -0.1 | OK |
| Indonesia | PERCENT | 95.0 | 95.0 | OK |
| Indonesia | MODE | 2.2 | 2.2 | OK |
| Indonesia | RANK | 8.0 | 8.0 | OK |
| Japan | SUM | 6.5 | 6.5 | OK |
| Japan | MAX | 1.4 | 1.4 | OK |
| Japan | MIN | 1.2 | 1.2 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 0.2 | 0.2 | OK |
| Japan | MEAN | 1.3 | 1.3 | OK |
| Japan | MEDIAN | 1.3 | 1.3 | OK |
| Japan | DIFF | -0.2 | -0.2 | OK |
| Japan | PERCENT | 86.0 | 86.0 | OK |
| Japan | MODE | 1.3 | 1.3 | OK |
| Japan | RANK | 1.0 | 1.0 | OK |
| Nigeria | SUM | 23.3 | 23.3 | OK |
| Nigeria | MAX | 4.9 | 4.9 | OK |
| Nigeria | MIN | 4.5 | 4.5 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 0.4 | 0.4 | OK |
| Nigeria | MEAN | 4.7 | 4.7 | OK |
| Nigeria | MEDIAN | 4.6 | 4.6 | OK |
| Nigeria | DIFF | -0.4 | -0.4 | OK |
| Nigeria | PERCENT | 92.0 | 92.0 | OK |
| Nigeria | MODE | 4.6 | 4.6 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United Kingdom | SUM | 8.0 | 8.0 | OK |
| United Kingdom | MAX | 1.6 | 1.6 | OK |
| United Kingdom | MIN | 1.6 | 1.6 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.0 | 0.0 | OK |
| United Kingdom | MEAN | 1.6 | 1.6 | OK |
| United Kingdom | MEDIAN | 1.6 | 1.6 | OK |
| United Kingdom | DIFF | 0.0 | 0.0 | OK |
| United Kingdom | PERCENT | 100.0 | 100.0 | OK |
| United Kingdom | MODE | 1.6 | 1.6 | OK |
| United Kingdom | RANK | 3.0 | 3.0 | OK |
| United States | SUM | 8.3 | 8.3 | OK |
| United States | MAX | 1.7 | 1.7 | OK |
| United States | MIN | 1.6 | 1.6 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 0.1 | 0.1 | OK |
| United States | MEAN | 1.7 | 1.7 | OK |
| United States | MEDIAN | 1.7 | 1.7 | OK |
| United States | DIFF | -0.1 | -0.1 | OK |
| United States | PERCENT | 94.0 | 94.0 | OK |
| United States | MODE | 1.7 | 1.7 | OK |
| United States | RANK | 3.0 | 3.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based tingkat fertilitas 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
