# Benchmark Tugas Data Nyata v22 — 110 tugas Populasi Usia 65+ 1 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `SP.POP.65UP.TO.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal (ROUND_HALF_UP) ke `data/worldbank_population_65plus_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 49.7 | 49.7 | OK |
| Brazil | MAX | 10.6 | 10.6 | OK |
| Brazil | MIN | 9.3 | 9.3 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 1.3 | 1.3 | OK |
| Brazil | MEAN | 9.9 | 9.9 | OK |
| Brazil | MEDIAN | 9.9 | 9.9 | OK |
| Brazil | DIFF | 1.3 | 1.3 | OK |
| Brazil | PERCENT | 114.0 | 114.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 3.0 | 3.0 | OK |
| China | SUM | 66.0 | 66.0 | OK |
| China | MAX | 14.3 | 14.3 | OK |
| China | MIN | 12.1 | 12.1 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 2.2 | 2.2 | OK |
| China | MEAN | 13.2 | 13.2 | OK |
| China | MEDIAN | 13.2 | 13.2 | OK |
| China | DIFF | 2.2 | 2.2 | OK |
| China | PERCENT | 118.0 | 118.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 4.0 | 4.0 | OK |
| France | SUM | 105.3 | 105.3 | OK |
| France | MAX | 21.7 | 21.7 | OK |
| France | MIN | 20.4 | 20.4 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 1.3 | 1.3 | OK |
| France | MEAN | 21.1 | 21.1 | OK |
| France | MEDIAN | 21.1 | 21.1 | OK |
| France | DIFF | 1.3 | 1.3 | OK |
| France | PERCENT | 106.0 | 106.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 7.0 | 7.0 | OK |
| Germany | SUM | 110.8 | 110.8 | OK |
| Germany | MAX | 22.8 | 22.8 | OK |
| Germany | MIN | 21.6 | 21.6 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 1.2 | 1.2 | OK |
| Germany | MEAN | 22.2 | 22.2 | OK |
| Germany | MEDIAN | 22.1 | 22.1 | OK |
| Germany | DIFF | 1.2 | 1.2 | OK |
| Germany | PERCENT | 106.0 | 106.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 8.0 | 8.0 | OK |
| India | SUM | 32.7 | 32.7 | OK |
| India | MAX | 6.9 | 6.9 | OK |
| India | MIN | 6.2 | 6.2 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 0.7 | 0.7 | OK |
| India | MEAN | 6.5 | 6.5 | OK |
| India | MEDIAN | 6.5 | 6.5 | OK |
| India | DIFF | 0.7 | 0.7 | OK |
| India | PERCENT | 111.0 | 111.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 1.0 | 1.0 | OK |
| Indonesia | SUM | 33.6 | 33.6 | OK |
| Indonesia | MAX | 7.0 | 7.0 | OK |
| Indonesia | MIN | 6.5 | 6.5 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 0.5 | 0.5 | OK |
| Indonesia | MEAN | 6.7 | 6.7 | OK |
| Indonesia | MEDIAN | 6.7 | 6.7 | OK |
| Indonesia | DIFF | 0.5 | 0.5 | OK |
| Indonesia | PERCENT | 108.0 | 108.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 2.0 | 2.0 | OK |
| Japan | SUM | 145.7 | 145.7 | OK |
| Japan | MAX | 29.6 | 29.6 | OK |
| Japan | MIN | 28.6 | 28.6 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 1.0 | 1.0 | OK |
| Japan | MEAN | 29.1 | 29.1 | OK |
| Japan | MEDIAN | 29.2 | 29.2 | OK |
| Japan | DIFF | 1.0 | 1.0 | OK |
| Japan | PERCENT | 103.0 | 103.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 9.0 | 9.0 | OK |
| Nigeria | SUM | 15.0 | 15.0 | OK |
| Nigeria | MAX | 3.0 | 3.0 | OK |
| Nigeria | MIN | 3.0 | 3.0 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 0.0 | 0.0 | OK |
| Nigeria | MEAN | 3.0 | 3.0 | OK |
| Nigeria | MEDIAN | 3.0 | 3.0 | OK |
| Nigeria | DIFF | 0.0 | 0.0 | OK |
| Nigeria | PERCENT | 100.0 | 100.0 | OK |
| Nigeria | MODE | 3.0 | 3.0 | OK |
| Nigeria | RANK | 0.0 | 0.0 | OK |
| United Kingdom | SUM | 93.9 | 93.9 | OK |
| United Kingdom | MAX | 19.2 | 19.2 | OK |
| United Kingdom | MIN | 18.5 | 18.5 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.7 | 0.7 | OK |
| United Kingdom | MEAN | 18.8 | 18.8 | OK |
| United Kingdom | MEDIAN | 18.7 | 18.7 | OK |
| United Kingdom | DIFF | 0.7 | 0.7 | OK |
| United Kingdom | PERCENT | 104.0 | 104.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 6.0 | 6.0 | OK |
| United States | SUM | 82.6 | 82.6 | OK |
| United States | MAX | 17.4 | 17.4 | OK |
| United States | MIN | 15.7 | 15.7 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 1.7 | 1.7 | OK |
| United States | MEAN | 16.5 | 16.5 | OK |
| United States | MEDIAN | 16.5 | 16.5 | OK |
| United States | DIFF | 1.7 | 1.7 | OK |
| United States | PERCENT | 111.0 | 111.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 5.0 | 5.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based populasi usia 65+ 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
