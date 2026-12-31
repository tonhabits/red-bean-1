# Benchmark Tugas Data Nyata v16 — 110 tugas Seluler 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-31. Sumber: World Bank API `IT.CEL.SETS.P2` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_mobile_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 503.0 | 503.0 | OK |
| Brazil | MAX | 104.8 | 104.8 | OK |
| Brazil | MIN | 97.4 | 97.4 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 7.4 | 7.4 | OK |
| Brazil | MEAN | 100.6 | 100.6 | OK |
| Brazil | MEDIAN | 101.0 | 101.0 | OK |
| Brazil | DIFF | 3.6 | 3.6 | OK |
| Brazil | PERCENT | 104.0 | 104.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 2.0 | 2.0 | OK |
| China | SUM | 617.1 | 617.1 | OK |
| China | MAX | 128.2 | 128.2 | OK |
| China | MIN | 120.5 | 120.5 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 7.7 | 7.7 | OK |
| China | MEAN | 123.4 | 123.4 | OK |
| China | MEDIAN | 122.7 | 122.7 | OK |
| China | DIFF | 5.5 | 5.5 | OK |
| China | PERCENT | 104.0 | 104.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 8.0 | 8.0 | OK |
| Germany | SUM | 632.7 | 632.7 | OK |
| Germany | MAX | 128.4 | 128.4 | OK |
| Germany | MIN | 124.2 | 124.2 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 4.2 | 4.2 | OK |
| Germany | MEAN | 126.5 | 126.5 | OK |
| Germany | MEDIAN | 127.1 | 127.1 | OK |
| Germany | DIFF | -3.6 | -3.6 | OK |
| Germany | PERCENT | 97.0 | 97.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 6.0 | 6.0 | OK |
| France | SUM | 564.9 | 564.9 | OK |
| France | MAX | 116.0 | 116.0 | OK |
| France | MIN | 109.6 | 109.6 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 6.4 | 6.4 | OK |
| France | MEAN | 113.0 | 113.0 | OK |
| France | MEDIAN | 114.0 | 114.0 | OK |
| France | DIFF | 5.3 | 5.3 | OK |
| France | PERCENT | 105.0 | 105.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 4.0 | 4.0 | OK |
| United Kingdom | SUM | 598.1 | 598.1 | OK |
| United Kingdom | MAX | 122.8 | 122.8 | OK |
| United Kingdom | MIN | 117.3 | 117.3 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 5.5 | 5.5 | OK |
| United Kingdom | MEAN | 119.6 | 119.6 | OK |
| United Kingdom | MEDIAN | 119.8 | 119.8 | OK |
| United Kingdom | DIFF | 2.5 | 2.5 | OK |
| United Kingdom | PERCENT | 102.0 | 102.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 5.0 | 5.0 | OK |
| Indonesia | SUM | 634.9 | 634.9 | OK |
| Indonesia | MAX | 132.2 | 132.2 | OK |
| Indonesia | MIN | 122.9 | 122.9 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 9.3 | 9.3 | OK |
| Indonesia | MEAN | 127.0 | 127.0 | OK |
| Indonesia | MEDIAN | 125.2 | 125.2 | OK |
| Indonesia | DIFF | 0.0 | 0.0 | OK |
| Indonesia | PERCENT | 100.0 | 100.0 | OK |
| Indonesia | MODE | 125.2 | 125.2 | OK |
| Indonesia | RANK | 7.0 | 7.0 | OK |
| India | SUM | 407.6 | 407.6 | OK |
| India | MAX | 82.9 | 82.9 | OK |
| India | MIN | 80.2 | 80.2 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 2.7 | 2.7 | OK |
| India | MEAN | 81.5 | 81.5 | OK |
| India | MEDIAN | 81.6 | 81.6 | OK |
| India | DIFF | -2.3 | -2.3 | OK |
| India | PERCENT | 97.0 | 97.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 0.0 | 0.0 | OK |
| Japan | SUM | 808.1 | 808.1 | OK |
| Japan | MAX | 178.4 | 178.4 | OK |
| Japan | MIN | 147.2 | 147.2 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 31.2 | 31.2 | OK |
| Japan | MEAN | 161.6 | 161.6 | OK |
| Japan | MEDIAN | 159.5 | 159.5 | OK |
| Japan | DIFF | 31.2 | 31.2 | OK |
| Japan | PERCENT | 121.0 | 121.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 9.0 | 9.0 | OK |
| Nigeria | SUM | 470.9 | 470.9 | OK |
| Nigeria | MAX | 99.6 | 99.6 | OK |
| Nigeria | MIN | 88.1 | 88.1 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 11.5 | 11.5 | OK |
| Nigeria | MEAN | 94.2 | 94.2 | OK |
| Nigeria | MEDIAN | 95.4 | 95.4 | OK |
| Nigeria | DIFF | 10.4 | 10.4 | OK |
| Nigeria | PERCENT | 112.0 | 112.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 1.0 | 1.0 | OK |
| United States | SUM | 536.7 | 536.7 | OK |
| United States | MAX | 112.4 | 112.4 | OK |
| United States | MIN | 103.9 | 103.9 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 8.5 | 8.5 | OK |
| United States | MEAN | 107.3 | 107.3 | OK |
| United States | MEDIAN | 106.3 | 106.3 | OK |
| United States | DIFF | 7.1 | 7.1 | OK |
| United States | PERCENT | 107.0 | 107.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 3.0 | 3.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based langganan seluler 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
