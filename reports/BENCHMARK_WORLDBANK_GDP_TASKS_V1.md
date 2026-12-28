# Benchmark Tugas Data Nyata v3 — 110 tugas PDB per kapita per negara (World Bank 2019-2023)

Tanggal: 2026-12-28. Sumber: World Bank API `NY.GDP.PCAP.CD` 2019-2023 (lastupdated 2026-12-16),
disalin dari API dan dibulatkan ke dolar AS terdekat ke `data/worldbank_gdp_per_capita_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk; model RB1 v3 (15 expert) menjalankan instruksi yang sama.

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 43736 | 43736 | OK |
| Brazil | MAX | 10378 | 10378 | OK |
| Brazil | MIN | 7074 | 7074 | OK |
| Brazil | COUNT | 5 | 5 | OK |
| Brazil | RANGE | 3304 | 3304 | OK |
| Brazil | MEAN | 8747 | 8747 | OK |
| Brazil | MEDIAN | 9030 | 9030 | OK |
| Brazil | DIFF | 1348 | 1348 | OK |
| Brazil | PERCENT | 115 | 115 | OK |
| Brazil | MODE | 0 | 0 | OK |
| Brazil | RANK | 3 | 3 | OK |
| China | SUM | 59779 | 59779 | OK |
| China | MAX | 12971 | 12971 | OK |
| China | MIN | 10343 | 10343 | OK |
| China | COUNT | 5 | 5 | OK |
| China | RANGE | 2628 | 2628 | OK |
| China | MEAN | 11955 | 11955 | OK |
| China | MEDIAN | 12887 | 12887 | OK |
| China | DIFF | 2608 | 2608 | OK |
| China | PERCENT | 125 | 125 | OK |
| China | MODE | 0 | 0 | OK |
| China | RANK | 4 | 4 | OK |
| Germany | SUM | 254495 | 254495 | OK |
| Germany | MAX | 55239 | 55239 | OK |
| Germany | MIN | 47765 | 47765 | OK |
| Germany | COUNT | 5 | 5 | OK |
| Germany | RANGE | 7474 | 7474 | OK |
| Germany | MEAN | 50899 | 50899 | OK |
| Germany | MEDIAN | 50775 | 50775 | OK |
| Germany | DIFF | 7309 | 7309 | OK |
| Germany | PERCENT | 115 | 115 | OK |
| Germany | MODE | 0 | 0 | OK |
| Germany | RANK | 8 | 8 | OK |
| France | SUM | 208898 | 208898 | OK |
| France | MAX | 44697 | 44697 | OK |
| France | MIN | 39170 | 39170 | OK |
| France | COUNT | 5 | 5 | OK |
| France | RANGE | 5527 | 5527 | OK |
| France | MEAN | 41779 | 41779 | OK |
| France | MEDIAN | 40941 | 40941 | OK |
| France | DIFF | 4289 | 4289 | OK |
| France | PERCENT | 111 | 111 | OK |
| France | MODE | 0 | 0 | OK |
| France | RANK | 6 | 6 | OK |
| United Kingdom | SUM | 229609 | 229609 | OK |
| United Kingdom | MAX | 50179 | 50179 | OK |
| United Kingdom | MIN | 40950 | 40950 | OK |
| United Kingdom | COUNT | 5 | 5 | OK |
| United Kingdom | RANGE | 9229 | 9229 | OK |
| United Kingdom | MEAN | 45921 | 45921 | OK |
| United Kingdom | MEDIAN | 47214 | 47214 | OK |
| United Kingdom | DIFF | 6818 | 6818 | OK |
| United Kingdom | PERCENT | 116 | 116 | OK |
| United Kingdom | MODE | 0 | 0 | OK |
| United Kingdom | RANK | 7 | 7 | OK |
| Indonesia | SUM | 21855 | 21855 | OK |
| Indonesia | MAX | 4876 | 4876 | OK |
| Indonesia | MIN | 3854 | 3854 | OK |
| Indonesia | COUNT | 5 | 5 | OK |
| Indonesia | RANGE | 1022 | 1022 | OK |
| Indonesia | MEAN | 4371 | 4371 | OK |
| Indonesia | MEDIAN | 4287 | 4287 | OK |
| Indonesia | DIFF | 769 | 769 | OK |
| Indonesia | PERCENT | 119 | 119 | OK |
| Indonesia | MODE | 0 | 0 | OK |
| Indonesia | RANK | 2 | 2 | OK |
| India | SUM | 10915 | 10915 | OK |
| India | MAX | 2442 | 2442 | OK |
| India | MIN | 1907 | 1907 | OK |
| India | COUNT | 5 | 5 | OK |
| India | RANGE | 535 | 535 | OK |
| India | MEAN | 2183 | 2183 | OK |
| India | MEDIAN | 2240 | 2240 | OK |
| India | DIFF | 401 | 401 | OK |
| India | PERCENT | 120 | 120 | OK |
| India | MODE | 0 | 0 | OK |
| India | RANK | 1 | 1 | OK |
| Japan | SUM | 194868 | 194868 | OK |
| Japan | MAX | 41581 | 41581 | OK |
| Japan | MIN | 35215 | 35215 | OK |
| Japan | COUNT | 5 | 5 | OK |
| Japan | RANGE | 6366 | 6366 | OK |
| Japan | MEAN | 38973 | 38973 | OK |
| Japan | MEDIAN | 41099 | 41099 | OK |
| Japan | DIFF | -6210 | -6210 | OK |
| Japan | PERCENT | 85 | 85 | OK |
| Japan | MODE | 0 | 0 | OK |
| Japan | RANK | 5 | 5 | OK |
| Nigeria | SUM | 13812 | 13812 | OK |
| Nigeria | MAX | 3190 | 3190 | OK |
| Nigeria | MIN | 2139 | 2139 | OK |
| Nigeria | COUNT | 5 | 5 | OK |
| Nigeria | RANGE | 1051 | 1051 | OK |
| Nigeria | MEAN | 2762 | 2762 | OK |
| Nigeria | MEDIAN | 2797 | 2797 | OK |
| Nigeria | DIFF | -1051 | -1051 | OK |
| Nigeria | PERCENT | 67 | 67 | OK |
| Nigeria | MODE | 0 | 0 | OK |
| Nigeria | RANK | 0 | 0 | OK |
| United States | SUM | 361730 | 361730 | OK |
| United States | MAX | 82587 | 82587 | OK |
| United States | MIN | 64465 | 64465 | OK |
| United States | COUNT | 5 | 5 | OK |
| United States | RANGE | 18122 | 18122 | OK |
| United States | MEAN | 72346 | 72346 | OK |
| United States | MEDIAN | 71441 | 71441 | OK |
| United States | DIFF | 17359 | 17359 | OK |
| United States | PERCENT | 127 | 127 | OK |
| United States | MODE | 0 | 0 | OK |
| United States | RANK | 9 | 9 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based PDB per kapita 2023 antar 10 negara).
- Nilai PDB per kapita dibulatkan ke dolar AS terdekat sebelum diuji; tetap aritmetika
  deterministik, bukan benchmark penalaran atau bahasa umum.
