# Benchmark Tugas Data Nyata v26 — 110 tugas Populasi Usia 0-14 Tahun 2 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `SP.POP.0014.TO.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_population_0_14_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 102.43 | 102.43 | OK |
| Brazil | MAX | 21.06 | 21.06 | OK |
| Brazil | MIN | 19.94 | 19.94 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 1.12 | 1.12 | OK |
| Brazil | MEAN | 20.49 | 20.49 | OK |
| Brazil | MEDIAN | 20.47 | 20.47 | OK |
| Brazil | DIFF | -1.12 | -1.12 | OK |
| Brazil | PERCENT | 95.00 | 95.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 6.00 | 6.00 | OK |
| China | SUM | 87.44 | 87.44 | OK |
| China | MAX | 18.20 | 18.20 | OK |
| China | MIN | 16.59 | 16.59 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 1.61 | 1.61 | OK |
| China | MEAN | 17.49 | 17.49 | OK |
| China | MEDIAN | 17.58 | 17.58 | OK |
| China | DIFF | -1.61 | -1.61 | OK |
| China | PERCENT | 91.00 | 91.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 2.00 | 2.00 | OK |
| France | SUM | 86.11 | 86.11 | OK |
| France | MAX | 17.61 | 17.61 | OK |
| France | MIN | 16.78 | 16.78 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 0.83 | 0.83 | OK |
| France | MEAN | 17.22 | 17.22 | OK |
| France | MEDIAN | 17.25 | 17.25 | OK |
| France | DIFF | -0.83 | -0.83 | OK |
| France | PERCENT | 95.00 | 95.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 3.00 | 3.00 | OK |
| Germany | SUM | 69.11 | 69.11 | OK |
| Germany | MAX | 13.92 | 13.92 | OK |
| Germany | MIN | 13.66 | 13.66 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 0.26 | 0.26 | OK |
| Germany | MEAN | 13.82 | 13.82 | OK |
| Germany | MEDIAN | 13.86 | 13.86 | OK |
| Germany | DIFF | 0.26 | 0.26 | OK |
| Germany | PERCENT | 102.00 | 102.00 | OK |
| Germany | MODE | 0.00 | 0.00 | OK |
| Germany | RANK | 1.00 | 1.00 | OK |
| India | SUM | 129.64 | 129.64 | OK |
| India | MAX | 26.83 | 26.83 | OK |
| India | MIN | 25.06 | 25.06 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 1.77 | 1.77 | OK |
| India | MEAN | 25.93 | 25.93 | OK |
| India | MEDIAN | 25.91 | 25.91 | OK |
| India | DIFF | -1.77 | -1.77 | OK |
| India | PERCENT | 93.00 | 93.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 8.00 | 8.00 | OK |
| Indonesia | SUM | 127.70 | 127.70 | OK |
| Indonesia | MAX | 26.09 | 26.09 | OK |
| Indonesia | MIN | 24.93 | 24.93 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 1.16 | 1.16 | OK |
| Indonesia | MEAN | 25.54 | 25.54 | OK |
| Indonesia | MEDIAN | 25.58 | 25.58 | OK |
| Indonesia | DIFF | -1.16 | -1.16 | OK |
| Indonesia | PERCENT | 96.00 | 96.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 7.00 | 7.00 | OK |
| Japan | SUM | 60.15 | 60.15 | OK |
| Japan | MAX | 12.37 | 12.37 | OK |
| Japan | MIN | 11.65 | 11.65 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 0.72 | 0.72 | OK |
| Japan | MEAN | 12.03 | 12.03 | OK |
| Japan | MEDIAN | 12.05 | 12.05 | OK |
| Japan | DIFF | -0.72 | -0.72 | OK |
| Japan | PERCENT | 94.00 | 94.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 0.00 | 0.00 | OK |
| Nigeria | SUM | 211.89 | 211.89 | OK |
| Nigeria | MAX | 43.23 | 43.23 | OK |
| Nigeria | MIN | 41.49 | 41.49 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 1.74 | 1.74 | OK |
| Nigeria | MEAN | 42.38 | 42.38 | OK |
| Nigeria | MEDIAN | 42.39 | 42.39 | OK |
| Nigeria | DIFF | -1.74 | -1.74 | OK |
| Nigeria | PERCENT | 96.00 | 96.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 9.00 | 9.00 | OK |
| United Kingdom | SUM | 88.86 | 88.86 | OK |
| United Kingdom | MAX | 18.02 | 18.02 | OK |
| United Kingdom | MIN | 17.41 | 17.41 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 0.61 | 0.61 | OK |
| United Kingdom | MEAN | 17.77 | 17.77 | OK |
| United Kingdom | MEDIAN | 17.83 | 17.83 | OK |
| United Kingdom | DIFF | -0.61 | -0.61 | OK |
| United Kingdom | PERCENT | 97.00 | 97.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 4.00 | 4.00 | OK |
| United States | SUM | 90.62 | 90.62 | OK |
| United States | MAX | 18.61 | 18.61 | OK |
| United States | MIN | 17.59 | 17.59 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 1.02 | 1.02 | OK |
| United States | MEAN | 18.12 | 18.12 | OK |
| United States | MEDIAN | 18.15 | 18.15 | OK |
| United States | DIFF | -1.02 | -1.02 | OK |
| United States | PERCENT | 95.00 | 95.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 5.00 | 5.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based populasi usia 0-14 tahun 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
