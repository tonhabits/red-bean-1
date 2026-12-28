# Benchmark Tugas Data Nyata v2 — 110 tugas per negara (World Bank 2019-2023)

Tanggal: 2026-12-28. Sumber: World Bank API `SP.POP.TOTL` 2019-2023 (lastupdated 2026-12-16),
disalin apa adanya ke `data/worldbank_population_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk; model RB1 v3 (15 expert) menjalankan instruksi yang sama.

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 1047113739 | 1047113739 | OK |
| Brazil | MAX | 211140729 | 211140729 | OK |
| Brazil | MIN | 207455459 | 207455459 | OK |
| Brazil | COUNT | 5 | 5 | OK |
| Brazil | RANGE | 3685270 | 3685270 | OK |
| Brazil | MEAN | 209422747 | 209422747 | OK |
| Brazil | MEDIAN | 209550294 | 209550294 | OK |
| Brazil | DIFF | 3685270 | 3685270 | OK |
| Brazil | PERCENT | 102 | 102 | OK |
| Brazil | MODE | 0 | 0 | OK |
| Brazil | RANK | 4 | 4 | OK |
| China | SUM | 7054090000 | 7054090000 | OK |
| China | MAX | 1412360000 | 1412360000 | OK |
| China | MIN | 1407745000 | 1407745000 | OK |
| China | COUNT | 5 | 5 | OK |
| China | RANGE | 4615000 | 4615000 | OK |
| China | MEAN | 1410818000 | 1410818000 | OK |
| China | MEDIAN | 1411100000 | 1411100000 | OK |
| China | DIFF | 2965000 | 2965000 | OK |
| China | PERCENT | 100 | 100 | OK |
| China | MODE | 0 | 0 | OK |
| China | RANK | 8 | 8 | OK |
| Germany | SUM | 415914997 | 415914997 | OK |
| Germany | MAX | 83287273 | 83287273 | OK |
| Germany | MIN | 83092962 | 83092962 | OK |
| Germany | COUNT | 5 | 5 | OK |
| Germany | RANGE | 194311 | 194311 | OK |
| Germany | MEAN | 83182999 | 83182999 | OK |
| Germany | MEDIAN | 83177813 | 83177813 | OK |
| Germany | DIFF | 194311 | 194311 | OK |
| Germany | PERCENT | 100 | 100 | OK |
| Germany | MODE | 0 | 0 | OK |
| Germany | RANK | 2 | 2 | OK |
| France | SUM | 339709813 | 339709813 | OK |
| France | MAX | 68552653 | 68552653 | OK |
| France | MIN | 67382061 | 67382061 | OK |
| France | COUNT | 5 | 5 | OK |
| France | RANGE | 1170592 | 1170592 | OK |
| France | MEAN | 67941962 | 67941962 | OK |
| France | MEDIAN | 67910136 | 67910136 | OK |
| France | DIFF | 1170592 | 1170592 | OK |
| France | PERCENT | 102 | 102 | OK |
| France | MODE | 0 | 0 | OK |
| France | RANK | 1 | 1 | OK |
| United Kingdom | SUM | 336508000 | 336508000 | OK |
| United Kingdom | MAX | 68526000 | 68526000 | OK |
| United Kingdom | MIN | 66628000 | 66628000 | OK |
| United Kingdom | COUNT | 5 | 5 | OK |
| United Kingdom | RANGE | 1898000 | 1898000 | OK |
| United Kingdom | MEAN | 67301600 | 67301600 | OK |
| United Kingdom | MEDIAN | 66978000 | 66978000 | OK |
| United Kingdom | DIFF | 1898000 | 1898000 | OK |
| United Kingdom | PERCENT | 103 | 103 | OK |
| United Kingdom | MODE | 0 | 0 | OK |
| United Kingdom | RANK | 0 | 0 | OK |
| Indonesia | SUM | 1384082896 | 1384082896 | OK |
| Indonesia | MAX | 281190067 | 281190067 | OK |
| Indonesia | MIN | 272489381 | 272489381 | OK |
| Indonesia | COUNT | 5 | 5 | OK |
| Indonesia | RANGE | 8700686 | 8700686 | OK |
| Indonesia | MEAN | 276816579 | 276816579 | OK |
| Indonesia | MEDIAN | 276758053 | 276758053 | OK |
| Indonesia | DIFF | 8700686 | 8700686 | OK |
| Indonesia | PERCENT | 103 | 103 | OK |
| Indonesia | MODE | 0 | 0 | OK |
| Indonesia | RANK | 6 | 6 | OK |
| India | SUM | 7069344711 | 7069344711 | OK |
| India | MAX | 1438069596 | 1438069596 | OK |
| India | MIN | 1389030312 | 1389030312 | OK |
| India | COUNT | 5 | 5 | OK |
| India | RANGE | 49039284 | 49039284 | OK |
| India | MEAN | 1413868942 | 1413868942 | OK |
| India | MEDIAN | 1414203896 | 1414203896 | OK |
| India | DIFF | 49039284 | 49039284 | OK |
| India | PERCENT | 104 | 104 | OK |
| India | MODE | 0 | 0 | OK |
| India | RANK | 9 | 9 | OK |
| Japan | SUM | 628217232 | 628217232 | OK |
| Japan | MAX | 126633000 | 126633000 | OK |
| Japan | MIN | 124516650 | 124516650 | OK |
| Japan | COUNT | 5 | 5 | OK |
| Japan | RANGE | 2116350 | 2116350 | OK |
| Japan | MEAN | 125643446 | 125643446 | OK |
| Japan | MEDIAN | 125681593 | 125681593 | OK |
| Japan | DIFF | -2116350 | -2116350 | OK |
| Japan | PERCENT | 98 | 98 | OK |
| Japan | MODE | 0 | 0 | OK |
| Japan | RANK | 3 | 3 | OK |
| Nigeria | SUM | 1093044949 | 1093044949 | OK |
| Nigeria | MAX | 227882945 | 227882945 | OK |
| Nigeria | MIN | 209485641 | 209485641 | OK |
| Nigeria | COUNT | 5 | 5 | OK |
| Nigeria | RANGE | 18397304 | 18397304 | OK |
| Nigeria | MEAN | 218608989 | 218608989 | OK |
| Nigeria | MEDIAN | 218529286 | 218529286 | OK |
| Nigeria | DIFF | 18397304 | 18397304 | OK |
| Nigeria | PERCENT | 109 | 109 | OK |
| Nigeria | MODE | 0 | 0 | OK |
| Nigeria | RANK | 5 | 5 | OK |
| United States | SUM | 1664655853 | 1664655853 | OK |
| United States | MAX | 336755052 | 336755052 | OK |
| United States | MIN | 330226227 | 330226227 | OK |
| United States | COUNT | 5 | 5 | OK |
| United States | RANGE | 6528825 | 6528825 | OK |
| United States | MEAN | 332931170 | 332931170 | OK |
| United States | MEDIAN | 332100166 | 332100166 | OK |
| United States | DIFF | 6528825 | 6528825 | OK |
| United States | PERCENT | 102 | 102 | OK |
| United States | MODE | 0 | 0 | OK |
| United States | RANK | 7 | 7 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based populasi 2023 antar 10 negara).
- Tetap aritmetika deterministik; bukan benchmark penalaran atau bahasa umum.
