# Benchmark Tugas Data Nyata — Populasi Rural 110 tugas per negara (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `SP.RUR.TOTL` 2019-2023 (lastupdated 2026-12-16),
disalin apa adanya ke `data/worldbank_rural_population_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk; model RB1 v3 (15 expert) menjalankan instruksi yang sama.

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 134653455 | 134653455 | OK |
| Brazil | MAX | 27633484 | 27633484 | OK |
| Brazil | MIN | 26147729 | 26147729 | OK |
| Brazil | COUNT | 5 | 5 | OK |
| Brazil | RANGE | 1485755 | 1485755 | OK |
| Brazil | MEAN | 26930691 | 26930691 | OK |
| Brazil | MEDIAN | 26956386 | 26956386 | OK |
| Brazil | DIFF | -1485755 | -1485755 | OK |
| Brazil | PERCENT | 95 | 95 | OK |
| Brazil | MODE | 0 | 0 | OK |
| Brazil | RANK | 4 | 4 | OK |
| China | SUM | 2515393221 | 2515393221 | OK |
| China | MAX | 524949305 | 524949305 | OK |
| China | MIN | 486269694 | 486269694 | OK |
| China | COUNT | 5 | 5 | OK |
| China | RANGE | 38679611 | 38679611 | OK |
| China | MEAN | 503078644 | 503078644 | OK |
| China | MEDIAN | 498265397 | 498265397 | OK |
| China | DIFF | -38679611 | -38679611 | OK |
| China | PERCENT | 93 | 93 | OK |
| China | MODE | 0 | 0 | OK |
| China | RANK | 8 | 8 | OK |
| France | SUM | 72237191 | 72237191 | OK |
| France | MAX | 14546577 | 14546577 | OK |
| France | MIN | 14359738 | 14359738 | OK |
| France | COUNT | 5 | 5 | OK |
| France | RANGE | 186839 | 186839 | OK |
| France | MEAN | 14447438 | 14447438 | OK |
| France | MEDIAN | 14440099 | 14440099 | OK |
| France | DIFF | 186839 | 186839 | OK |
| France | PERCENT | 101 | 101 | OK |
| France | MODE | 0 | 0 | OK |
| France | RANK | 2 | 2 | OK |
| Germany | SUM | 76446058 | 76446058 | OK |
| Germany | MAX | 15533898 | 15533898 | OK |
| Germany | MIN | 15072134 | 15072134 | OK |
| Germany | COUNT | 5 | 5 | OK |
| Germany | RANGE | 461764 | 461764 | OK |
| Germany | MEAN | 15289211 | 15289211 | OK |
| Germany | MEDIAN | 15280967 | 15280967 | OK |
| Germany | DIFF | -461764 | -461764 | OK |
| Germany | PERCENT | 97 | 97 | OK |
| Germany | MODE | 0 | 0 | OK |
| Germany | RANK | 3 | 3 | OK |
| India | SUM | 4634164138 | 4634164138 | OK |
| India | MAX | 933771782 | 933771782 | OK |
| India | MIN | 919344187 | 919344187 | OK |
| India | COUNT | 5 | 5 | OK |
| India | RANGE | 14427595 | 14427595 | OK |
| India | MEAN | 926832827 | 926832827 | OK |
| India | MEDIAN | 927115988 | 927115988 | OK |
| India | DIFF | 14427595 | 14427595 | OK |
| India | PERCENT | 102 | 102 | OK |
| India | MODE | 0 | 0 | OK |
| India | RANK | 9 | 9 | OK |
| Indonesia | SUM | 596399853 | 596399853 | OK |
| Indonesia | MAX | 120608691 | 120608691 | OK |
| Indonesia | MIN | 117768206 | 117768206 | OK |
| Indonesia | COUNT | 5 | 5 | OK |
| Indonesia | RANGE | 2840485 | 2840485 | OK |
| Indonesia | MEAN | 119279970 | 119279970 | OK |
| Indonesia | MEDIAN | 119348672 | 119348672 | OK |
| Indonesia | DIFF | -2840485 | -2840485 | OK |
| Indonesia | PERCENT | 98 | 98 | OK |
| Indonesia | MODE | 0 | 0 | OK |
| Indonesia | RANK | 7 | 7 | OK |
| Japan | SUM | 50976229 | 50976229 | OK |
| Japan | MAX | 10489745 | 10489745 | OK |
| Japan | MIN | 9858369 | 9858369 | OK |
| Japan | COUNT | 5 | 5 | OK |
| Japan | RANGE | 631376 | 631376 | OK |
| Japan | MEAN | 10195245 | 10195245 | OK |
| Japan | MEDIAN | 10212754 | 10212754 | OK |
| Japan | DIFF | -631376 | -631376 | OK |
| Japan | PERCENT | 94 | 94 | OK |
| Japan | MODE | 0 | 0 | OK |
| Japan | RANK | 0 | 0 | OK |
| Nigeria | SUM | 430630759 | 430630759 | OK |
| Nigeria | MAX | 86197462 | 86197462 | OK |
| Nigeria | MIN | 85970564 | 85970564 | OK |
| Nigeria | COUNT | 5 | 5 | OK |
| Nigeria | RANGE | 226898 | 226898 | OK |
| Nigeria | MEAN | 86126151 | 86126151 | OK |
| Nigeria | MEDIAN | 86166415 | 86166415 | OK |
| Nigeria | DIFF | 226898 | 226898 | OK |
| Nigeria | PERCENT | 100 | 100 | OK |
| Nigeria | MODE | 0 | 0 | OK |
| Nigeria | RANK | 6 | 6 | OK |
| United Kingdom | SUM | 57339847 | 57339847 | OK |
| United Kingdom | MAX | 11546671 | 11546671 | OK |
| United Kingdom | MIN | 11393867 | 11393867 | OK |
| United Kingdom | COUNT | 5 | 5 | OK |
| United Kingdom | RANGE | 152804 | 152804 | OK |
| United Kingdom | MEAN | 11467969 | 11467969 | OK |
| United Kingdom | MEDIAN | 11447124 | 11447124 | OK |
| United Kingdom | DIFF | -7025 | -7025 | OK |
| United Kingdom | PERCENT | 100 | 100 | OK |
| United Kingdom | MODE | 0 | 0 | OK |
| United Kingdom | RANK | 1 | 1 | OK |
| United States | SUM | 332134386 | 332134386 | OK |
| United States | MAX | 67110025 | 67110025 | OK |
| United States | MIN | 65614368 | 65614368 | OK |
| United States | COUNT | 5 | 5 | OK |
| United States | RANGE | 1495657 | 1495657 | OK |
| United States | MEAN | 66426877 | 66426877 | OK |
| United States | MEDIAN | 66395204 | 66395204 | OK |
| United States | DIFF | 1495657 | 1495657 | OK |
| United States | PERCENT | 102 | 102 | OK |
| United States | MODE | 0 | 0 | OK |
| United States | RANK | 5 | 5 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based populasi rural 2023 antar 10 negara).
- Tetap aritmetika deterministik; bukan benchmark penalaran atau bahasa umum.
