# Benchmark Tugas Data Nyata v4 — 110 tugas PDB per kapita 2 desimal (World Bank 2019-2023)

Tanggal: 2026-12-28. Sumber: World Bank API `NY.GDP.PCAP.CD` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_gdp_per_capita_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 43735.48 | 43735.48 | OK |
| Brazil | MAX | 10377.59 | 10377.59 | OK |
| Brazil | MIN | 7074.19 | 7074.19 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 3303.40 | 3303.40 | OK |
| Brazil | MEAN | 8747.10 | 8747.10 | OK |
| Brazil | MEDIAN | 9029.83 | 9029.83 | OK |
| Brazil | DIFF | 1347.76 | 1347.76 | OK |
| Brazil | PERCENT | 115.00 | 115.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 3.00 | 3.00 | OK |
| China | SUM | 59779.59 | 59779.59 | OK |
| China | MAX | 12970.61 | 12970.61 | OK |
| China | MIN | 10342.90 | 10342.90 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 2627.71 | 2627.71 | OK |
| China | MEAN | 11955.92 | 11955.92 | OK |
| China | MEDIAN | 12887.44 | 12887.44 | OK |
| China | DIFF | 2608.28 | 2608.28 | OK |
| China | PERCENT | 125.00 | 125.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 4.00 | 4.00 | OK |
| Germany | SUM | 254496.42 | 254496.42 | OK |
| Germany | MAX | 55239.20 | 55239.20 | OK |
| Germany | MIN | 47765.03 | 47765.03 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 7474.17 | 7474.17 | OK |
| Germany | MEAN | 50899.28 | 50899.28 | OK |
| Germany | MEDIAN | 50775.42 | 50775.42 | OK |
| Germany | DIFF | 7308.83 | 7308.83 | OK |
| Germany | PERCENT | 115.00 | 115.00 | OK |
| Germany | MODE | 0.00 | 0.00 | OK |
| Germany | RANK | 8.00 | 8.00 | OK |
| France | SUM | 208898.29 | 208898.29 | OK |
| France | MAX | 44697.43 | 44697.43 | OK |
| France | MIN | 39169.86 | 39169.86 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 5527.57 | 5527.57 | OK |
| France | MEAN | 41779.66 | 41779.66 | OK |
| France | MEDIAN | 40940.97 | 40940.97 | OK |
| France | DIFF | 4289.15 | 4289.15 | OK |
| France | PERCENT | 111.00 | 111.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 6.00 | 6.00 | OK |
| United Kingdom | SUM | 229608.33 | 229608.33 | OK |
| United Kingdom | MAX | 50178.74 | 50178.74 | OK |
| United Kingdom | MIN | 40949.77 | 40949.77 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 9228.97 | 9228.97 | OK |
| United Kingdom | MEAN | 45921.67 | 45921.67 | OK |
| United Kingdom | MEDIAN | 47213.52 | 47213.52 | OK |
| United Kingdom | DIFF | 6817.44 | 6817.44 | OK |
| United Kingdom | PERCENT | 116.00 | 116.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 7.00 | 7.00 | OK |
| Indonesia | SUM | 21854.95 | 21854.95 | OK |
| Indonesia | MAX | 4876.30 | 4876.30 | OK |
| Indonesia | MIN | 3853.70 | 3853.70 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 1022.60 | 1022.60 | OK |
| Indonesia | MEAN | 4370.99 | 4370.99 | OK |
| Indonesia | MEDIAN | 4287.17 | 4287.17 | OK |
| Indonesia | DIFF | 769.35 | 769.35 | OK |
| Indonesia | PERCENT | 119.00 | 119.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 2.00 | 2.00 | OK |
| India | SUM | 10915.20 | 10915.20 | OK |
| India | MAX | 2441.96 | 2441.96 | OK |
| India | MIN | 1907.04 | 1907.04 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 534.92 | 534.92 | OK |
| India | MEAN | 2183.04 | 2183.04 | OK |
| India | MEDIAN | 2239.61 | 2239.61 | OK |
| India | DIFF | 400.53 | 400.53 | OK |
| India | PERCENT | 120.00 | 120.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 1.00 | 1.00 | OK |
| Japan | SUM | 194867.84 | 194867.84 | OK |
| Japan | MAX | 41580.74 | 41580.74 | OK |
| Japan | MIN | 35215.00 | 35215.00 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 6365.74 | 6365.74 | OK |
| Japan | MEAN | 38973.57 | 38973.57 | OK |
| Japan | MEDIAN | 41098.97 | 41098.97 | OK |
| Japan | DIFF | -6209.87 | -6209.87 | OK |
| Japan | PERCENT | 85.00 | 85.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 5.00 | 5.00 | OK |
| Nigeria | SUM | 13812.40 | 13812.40 | OK |
| Nigeria | MAX | 3189.81 | 3189.81 | OK |
| Nigeria | MIN | 2138.76 | 2138.76 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 1051.05 | 1051.05 | OK |
| Nigeria | MEAN | 2762.48 | 2762.48 | OK |
| Nigeria | MEDIAN | 2797.18 | 2797.18 | OK |
| Nigeria | DIFF | -1051.05 | -1051.05 | OK |
| Nigeria | PERCENT | 67.00 | 67.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 0.00 | 0.00 | OK |
| United States | SUM | 361729.96 | 361729.96 | OK |
| United States | MAX | 82586.78 | 82586.78 | OK |
| United States | MIN | 64465.30 | 64465.30 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 18121.48 | 18121.48 | OK |
| United States | MEAN | 72345.99 | 72345.99 | OK |
| United States | MEDIAN | 71441.23 | 71441.23 | OK |
| United States | DIFF | 17358.82 | 17358.82 | OK |
| United States | PERCENT | 127.00 | 127.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 9.00 | 9.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based PDB per kapita 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
