# Benchmark Tugas Data Nyata v10 — 110 tugas Pengguna Internet 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `IT.NET.USER.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_internet_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 400.6 | 400.6 | OK |
| Brazil | MAX | 84.2 | 84.2 | OK |
| Brazil | MIN | 73.9 | 73.9 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 10.3 | 10.3 | OK |
| Brazil | MEAN | 80.1 | 80.1 | OK |
| Brazil | MEDIAN | 80.7 | 80.7 | OK |
| Brazil | DIFF | 10.3 | 10.3 | OK |
| Brazil | PERCENT | 114.0 | 114.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 4.0 | 4.0 | OK |
| China | SUM | 360.4 | 360.4 | OK |
| China | MAX | 77.5 | 77.5 | OK |
| China | MIN | 64.1 | 64.1 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 13.4 | 13.4 | OK |
| China | MEAN | 72.1 | 72.1 | OK |
| China | MEDIAN | 73.1 | 73.1 | OK |
| China | DIFF | 13.4 | 13.4 | OK |
| China | PERCENT | 121.0 | 121.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 3.0 | 3.0 | OK |
| Germany | SUM | 453.4 | 453.4 | OK |
| Germany | MAX | 92.5 | 92.5 | OK |
| Germany | MIN | 88.1 | 88.1 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 4.4 | 4.4 | OK |
| Germany | MEAN | 90.7 | 90.7 | OK |
| Germany | MEDIAN | 91.4 | 91.4 | OK |
| Germany | DIFF | 4.4 | 4.4 | OK |
| Germany | PERCENT | 105.0 | 105.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 7.0 | 7.0 | OK |
| France | SUM | 426.2 | 426.2 | OK |
| France | MAX | 86.8 | 86.8 | OK |
| France | MIN | 83.3 | 83.3 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 3.5 | 3.5 | OK |
| France | MEAN | 85.2 | 85.2 | OK |
| France | MEDIAN | 85.3 | 85.3 | OK |
| France | DIFF | 3.5 | 3.5 | OK |
| France | PERCENT | 104.0 | 104.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 6.0 | 6.0 | OK |
| United Kingdom | SUM | 474.4 | 474.4 | OK |
| United Kingdom | MAX | 96.2 | 96.2 | OK |
| United Kingdom | MIN | 92.5 | 92.5 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 3.7 | 3.7 | OK |
| United Kingdom | MEAN | 94.9 | 94.9 | OK |
| United Kingdom | MEDIAN | 95.4 | 95.4 | OK |
| United Kingdom | DIFF | 2.9 | 2.9 | OK |
| United Kingdom | PERCENT | 103.0 | 103.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 9.0 | 9.0 | OK |
| Indonesia | SUM | 299.2 | 299.2 | OK |
| Indonesia | MAX | 69.2 | 69.2 | OK |
| Indonesia | MIN | 47.7 | 47.7 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 21.5 | 21.5 | OK |
| Indonesia | MEAN | 59.8 | 59.8 | OK |
| Indonesia | MEDIAN | 62.1 | 62.1 | OK |
| Indonesia | DIFF | 21.5 | 21.5 | OK |
| Indonesia | PERCENT | 145.0 | 145.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 2.0 | 2.0 | OK |
| India | SUM | 238.4 | 238.4 | OK |
| India | MAX | 60.3 | 60.3 | OK |
| India | MIN | 29.5 | 29.5 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 30.8 | 30.8 | OK |
| India | MEAN | 47.7 | 47.7 | OK |
| India | MEDIAN | 49.3 | 49.3 | OK |
| India | DIFF | 30.8 | 30.8 | OK |
| India | PERCENT | 204.0 | 204.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 1.0 | 1.0 | OK |
| Japan | SUM | 435.7 | 435.7 | OK |
| Japan | MAX | 92.7 | 92.7 | OK |
| Japan | MIN | 82.9 | 82.9 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 9.8 | 9.8 | OK |
| Japan | MEAN | 87.1 | 87.1 | OK |
| Japan | MEDIAN | 85.0 | 85.0 | OK |
| Japan | DIFF | -7.7 | -7.7 | OK |
| Japan | PERCENT | 92.0 | 92.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 5.0 | 5.0 | OK |
| Nigeria | SUM | 176.3 | 176.3 | OK |
| Nigeria | MAX | 40.1 | 40.1 | OK |
| Nigeria | MIN | 29.7 | 29.7 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 10.4 | 10.4 | OK |
| Nigeria | MEAN | 35.3 | 35.3 | OK |
| Nigeria | MEDIAN | 35.5 | 35.5 | OK |
| Nigeria | DIFF | 10.4 | 10.4 | OK |
| Nigeria | PERCENT | 135.0 | 135.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 0.0 | 0.0 | OK |
| United States | SUM | 457.2 | 457.2 | OK |
| United States | MAX | 93.5 | 93.5 | OK |
| United States | MIN | 89.4 | 89.4 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 4.1 | 4.1 | OK |
| United States | MEAN | 91.4 | 91.4 | OK |
| United States | MEDIAN | 91.3 | 91.3 | OK |
| United States | DIFF | 4.1 | 4.1 | OK |
| United States | PERCENT | 105.0 | 105.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 8.0 | 8.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based pengguna internet 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
