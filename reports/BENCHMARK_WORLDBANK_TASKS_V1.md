# Benchmark Tugas Data Nyata v1 — 70 agregat per negara (World Bank 2019-2023)

Tanggal: 2026-12-28. Sumber: World Bank API `SP.POP.TOTL` 2019-2023 (lastupdated 2026-12-16),
disalin apa adanya ke `data/worldbank_population_2019_2023.txt`. 10 negara x 7 agregat = 70 tugas.

Ekspektasi dihitung terpisah dengan awk; model RB1 menjalankan instruksi yang sama.

## Ringkasan

Lulus: 70/70

## Rincian

| Negara | Agregat | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 1047113739 | 1047113739 | OK |
| Brazil | MAX | 211140729 | 211140729 | OK |
| Brazil | MIN | 207455459 | 207455459 | OK |
| Brazil | COUNT | 5 | 5 | OK |
| Brazil | RANGE | 3685270 | 3685270 | OK |
| Brazil | MEAN | 209422747 | 209422747 | OK |
| Brazil | MEDIAN | 209550294 | 209550294 | OK |
| China | SUM | 7054090000 | 7054090000 | OK |
| China | MAX | 1412360000 | 1412360000 | OK |
| China | MIN | 1407745000 | 1407745000 | OK |
| China | COUNT | 5 | 5 | OK |
| China | RANGE | 4615000 | 4615000 | OK |
| China | MEAN | 1410818000 | 1410818000 | OK |
| China | MEDIAN | 1411100000 | 1411100000 | OK |
| Germany | SUM | 415914997 | 415914997 | OK |
| Germany | MAX | 83287273 | 83287273 | OK |
| Germany | MIN | 83092962 | 83092962 | OK |
| Germany | COUNT | 5 | 5 | OK |
| Germany | RANGE | 194311 | 194311 | OK |
| Germany | MEAN | 83182999 | 83182999 | OK |
| Germany | MEDIAN | 83177813 | 83177813 | OK |
| France | SUM | 339709813 | 339709813 | OK |
| France | MAX | 68552653 | 68552653 | OK |
| France | MIN | 67382061 | 67382061 | OK |
| France | COUNT | 5 | 5 | OK |
| France | RANGE | 1170592 | 1170592 | OK |
| France | MEAN | 67941962 | 67941962 | OK |
| France | MEDIAN | 67910136 | 67910136 | OK |
| United Kingdom | SUM | 336508000 | 336508000 | OK |
| United Kingdom | MAX | 68526000 | 68526000 | OK |
| United Kingdom | MIN | 66628000 | 66628000 | OK |
| United Kingdom | COUNT | 5 | 5 | OK |
| United Kingdom | RANGE | 1898000 | 1898000 | OK |
| United Kingdom | MEAN | 67301600 | 67301600 | OK |
| United Kingdom | MEDIAN | 66978000 | 66978000 | OK |
| Indonesia | SUM | 1384082896 | 1384082896 | OK |
| Indonesia | MAX | 281190067 | 281190067 | OK |
| Indonesia | MIN | 272489381 | 272489381 | OK |
| Indonesia | COUNT | 5 | 5 | OK |
| Indonesia | RANGE | 8700686 | 8700686 | OK |
| Indonesia | MEAN | 276816579 | 276816579 | OK |
| Indonesia | MEDIAN | 276758053 | 276758053 | OK |
| India | SUM | 7069344711 | 7069344711 | OK |
| India | MAX | 1438069596 | 1438069596 | OK |
| India | MIN | 1389030312 | 1389030312 | OK |
| India | COUNT | 5 | 5 | OK |
| India | RANGE | 49039284 | 49039284 | OK |
| India | MEAN | 1413868942 | 1413868942 | OK |
| India | MEDIAN | 1414203896 | 1414203896 | OK |
| Japan | SUM | 628217232 | 628217232 | OK |
| Japan | MAX | 126633000 | 126633000 | OK |
| Japan | MIN | 124516650 | 124516650 | OK |
| Japan | COUNT | 5 | 5 | OK |
| Japan | RANGE | 2116350 | 2116350 | OK |
| Japan | MEAN | 125643446 | 125643446 | OK |
| Japan | MEDIAN | 125681593 | 125681593 | OK |
| Nigeria | SUM | 1093044949 | 1093044949 | OK |
| Nigeria | MAX | 227882945 | 227882945 | OK |
| Nigeria | MIN | 209485641 | 209485641 | OK |
| Nigeria | COUNT | 5 | 5 | OK |
| Nigeria | RANGE | 18397304 | 18397304 | OK |
| Nigeria | MEAN | 218608989 | 218608989 | OK |
| Nigeria | MEDIAN | 218529286 | 218529286 | OK |
| United States | SUM | 1664655853 | 1664655853 | OK |
| United States | MAX | 336755052 | 336755052 | OK |
| United States | MIN | 330226227 | 330226227 | OK |
| United States | COUNT | 5 | 5 | OK |
| United States | RANGE | 6528825 | 6528825 | OK |
| United States | MEAN | 332931170 | 332931170 | OK |
| United States | MEDIAN | 332100166 | 332100166 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun), tetapi semua tugas adalah agregat aritmetika
  dengan 7 expert; bukan benchmark penalaran atau bahasa umum.
