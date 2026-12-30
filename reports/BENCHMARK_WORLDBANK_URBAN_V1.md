# Benchmark Tugas Data Nyata — Populasi Urban 110 tugas per negara (World Bank 2019-2023)

Tanggal: 2026-12-29. Sumber: World Bank API `SP.URB.TOTL` 2019-2023 (lastupdated 2026-12-16),
disalin apa adanya ke `data/worldbank_urban_population_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk; model RB1 v3 (15 expert) menjalankan instruksi yang sama.

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 912460284 | 912460284 | OK |
| Brazil | MAX | 184993000 | 184993000 | OK |
| Brazil | MIN | 179821975 | 179821975 | OK |
| Brazil | COUNT | 5 | 5 | OK |
| Brazil | RANGE | 5171025 | 5171025 | OK |
| Brazil | MEAN | 182492056 | 182492056 | OK |
| Brazil | MEDIAN | 182593908 | 182593908 | OK |
| Brazil | DIFF | 5171025 | 5171025 | OK |
| Brazil | PERCENT | 103 | 103 | OK |
| Brazil | MODE | 0 | 0 | OK |
| Brazil | RANK | 6 | 6 | OK |
| China | SUM | 4538696779 | 4538696779 | OK |
| China | MAX | 924440306 | 924440306 | OK |
| China | MIN | 882795695 | 882795695 | OK |
| China | COUNT | 5 | 5 | OK |
| China | RANGE | 41644611 | 41644611 | OK |
| China | MEAN | 907739355 | 907739355 | OK |
| China | MEDIAN | 914094603 | 914094603 | OK |
| China | DIFF | 41644611 | 41644611 | OK |
| China | PERCENT | 105 | 105 | OK |
| China | MODE | 0 | 0 | OK |
| China | RANK | 9 | 9 | OK |
| France | SUM | 267472622 | 267472622 | OK |
| France | MAX | 54006076 | 54006076 | OK |
| France | MIN | 53022323 | 53022323 | OK |
| France | COUNT | 5 | 5 | OK |
| France | RANGE | 983753 | 983753 | OK |
| France | MEAN | 53494524 | 53494524 | OK |
| France | MEDIAN | 53470037 | 53470037 | OK |
| France | DIFF | 983753 | 983753 | OK |
| France | PERCENT | 102 | 102 | OK |
| France | MODE | 0 | 0 | OK |
| France | RANK | 0 | 0 | OK |
| Germany | SUM | 339468939 | 339468939 | OK |
| Germany | MAX | 68215139 | 68215139 | OK |
| Germany | MIN | 67559064 | 67559064 | OK |
| Germany | COUNT | 5 | 5 | OK |
| Germany | RANGE | 656075 | 656075 | OK |
| Germany | MEAN | 67893787 | 67893787 | OK |
| Germany | MEDIAN | 67915111 | 67915111 | OK |
| Germany | DIFF | 656075 | 656075 | OK |
| Germany | PERCENT | 101 | 101 | OK |
| Germany | MODE | 0 | 0 | OK |
| Germany | RANK | 2 | 2 | OK |
| India | SUM | 2435180573 | 2435180573 | OK |
| India | MAX | 504297814 | 504297814 | OK |
| India | MIN | 469686125 | 469686125 | OK |
| India | COUNT | 5 | 5 | OK |
| India | RANGE | 34611689 | 34611689 | OK |
| India | MEAN | 487036114 | 487036114 | OK |
| India | MEDIAN | 487087908 | 487087908 | OK |
| India | DIFF | 34611689 | 34611689 | OK |
| India | PERCENT | 107 | 107 | OK |
| India | MODE | 0 | 0 | OK |
| India | RANK | 8 | 8 | OK |
| Indonesia | SUM | 787683043 | 787683043 | OK |
| Indonesia | MAX | 163421861 | 163421861 | OK |
| Indonesia | MIN | 151880690 | 151880690 | OK |
| Indonesia | COUNT | 5 | 5 | OK |
| Indonesia | RANGE | 11541171 | 11541171 | OK |
| Indonesia | MEAN | 157536608 | 157536608 | OK |
| Indonesia | MEDIAN | 157409381 | 157409381 | OK |
| Indonesia | DIFF | 11541171 | 11541171 | OK |
| Indonesia | PERCENT | 108 | 108 | OK |
| Indonesia | MODE | 0 | 0 | OK |
| Indonesia | RANK | 5 | 5 | OK |
| Japan | SUM | 577241003 | 577241003 | OK |
| Japan | MAX | 116143255 | 116143255 | OK |
| Japan | MIN | 114658281 | 114658281 | OK |
| Japan | COUNT | 5 | 5 | OK |
| Japan | RANGE | 1484974 | 1484974 | OK |
| Japan | MEAN | 115448200 | 115448200 | OK |
| Japan | MEDIAN | 115468839 | 115468839 | OK |
| Japan | DIFF | -1484974 | -1484974 | OK |
| Japan | PERCENT | 99 | 99 | OK |
| Japan | MODE | 0 | 0 | OK |
| Japan | RANK | 3 | 3 | OK |
| Nigeria | SUM | 662414190 | 662414190 | OK |
| Nigeria | MAX | 141685483 | 141685483 | OK |
| Nigeria | MIN | 123515077 | 123515077 | OK |
| Nigeria | COUNT | 5 | 5 | OK |
| Nigeria | RANGE | 18170406 | 18170406 | OK |
| Nigeria | MEAN | 132482838 | 132482838 | OK |
| Nigeria | MEDIAN | 132362871 | 132362871 | OK |
| Nigeria | DIFF | 18170406 | 18170406 | OK |
| Nigeria | PERCENT | 115 | 115 | OK |
| Nigeria | MODE | 0 | 0 | OK |
| Nigeria | RANK | 4 | 4 | OK |
| United Kingdom | SUM | 279168153 | 279168153 | OK |
| United Kingdom | MAX | 56986354 | 56986354 | OK |
| United Kingdom | MIN | 55081329 | 55081329 | OK |
| United Kingdom | COUNT | 5 | 5 | OK |
| United Kingdom | RANGE | 1905025 | 1905025 | OK |
| United Kingdom | MEAN | 55833630 | 55833630 | OK |
| United Kingdom | MEDIAN | 55584133 | 55584133 | OK |
| United Kingdom | DIFF | 1905025 | 1905025 | OK |
| United Kingdom | PERCENT | 103 | 103 | OK |
| United Kingdom | MODE | 0 | 0 | OK |
| United Kingdom | RANK | 1 | 1 | OK |
| United States | SUM | 1332521467 | 1332521467 | OK |
| United States | MAX | 269645027 | 269645027 | OK |
| United States | MIN | 264611859 | 264611859 | OK |
| United States | COUNT | 5 | 5 | OK |
| United States | RANGE | 5033168 | 5033168 | OK |
| United States | MEAN | 266504293 | 266504293 | OK |
| United States | MEDIAN | 265704962 | 265704962 | OK |
| United States | DIFF | 5033168 | 5033168 | OK |
| United States | PERCENT | 102 | 102 | OK |
| United States | MODE | 0 | 0 | OK |
| United States | RANK | 7 | 7 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based populasi urban 2023 antar 10 negara).
- Tetap aritmetika deterministik; bukan benchmark penalaran atau bahasa umum.
