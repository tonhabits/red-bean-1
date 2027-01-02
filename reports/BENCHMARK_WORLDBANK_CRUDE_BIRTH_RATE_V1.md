# Benchmark Tugas Data Nyata v25 — 110 tugas Tingkat Kelahiran Kasar 1 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `SP.DYN.CBRT.IN` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal (ROUND_HALF_UP) ke `data/worldbank_crude_birth_rate_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 64.2 | 64.2 | OK |
| Brazil | MAX | 13.5 | 13.5 | OK |
| Brazil | MIN | 12.3 | 12.3 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 1.2 | 1.2 | OK |
| Brazil | MEAN | 12.8 | 12.8 | OK |
| Brazil | MEDIAN | 12.8 | 12.8 | OK |
| Brazil | DIFF | -1.2 | -1.2 | OK |
| Brazil | PERCENT | 91.0 | 91.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 6.0 | 6.0 | OK |
| China | SUM | 39.6 | 39.6 | OK |
| China | MAX | 10.4 | 10.4 | OK |
| China | MIN | 6.4 | 6.4 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 4.0 | 4.0 | OK |
| China | MEAN | 7.9 | 7.9 | OK |
| China | MEDIAN | 7.5 | 7.5 | OK |
| China | DIFF | -4.0 | -4.0 | OK |
| China | PERCENT | 62.0 | 62.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 1.0 | 1.0 | OK |
| France | SUM | 53.6 | 53.6 | OK |
| France | MAX | 11.2 | 11.2 | OK |
| France | MIN | 9.9 | 9.9 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 1.3 | 1.3 | OK |
| France | MEAN | 10.7 | 10.7 | OK |
| France | MEDIAN | 10.9 | 10.9 | OK |
| France | DIFF | -1.3 | -1.3 | OK |
| France | PERCENT | 88.0 | 88.0 | OK |
| France | MODE | 10.9 | 10.9 | OK |
| France | RANK | 3.0 | 3.0 | OK |
| Germany | SUM | 45.5 | 45.5 | OK |
| Germany | MAX | 9.6 | 9.6 | OK |
| Germany | MIN | 8.3 | 8.3 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 1.3 | 1.3 | OK |
| Germany | MEAN | 9.1 | 9.1 | OK |
| Germany | MEDIAN | 9.3 | 9.3 | OK |
| Germany | DIFF | -1.1 | -1.1 | OK |
| Germany | PERCENT | 88.0 | 88.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 2.0 | 2.0 | OK |
| India | SUM | 83.0 | 83.0 | OK |
| India | MAX | 17.4 | 17.4 | OK |
| India | MIN | 16.1 | 16.1 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 1.3 | 1.3 | OK |
| India | MEAN | 16.6 | 16.6 | OK |
| India | MEDIAN | 16.5 | 16.5 | OK |
| India | DIFF | -1.3 | -1.3 | OK |
| India | PERCENT | 93.0 | 93.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 8.0 | 8.0 | OK |
| Indonesia | SUM | 82.1 | 82.1 | OK |
| Indonesia | MAX | 16.9 | 16.9 | OK |
| Indonesia | MIN | 15.9 | 15.9 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 1.0 | 1.0 | OK |
| Indonesia | MEAN | 16.4 | 16.4 | OK |
| Indonesia | MEDIAN | 16.4 | 16.4 | OK |
| Indonesia | DIFF | -1.0 | -1.0 | OK |
| Indonesia | PERCENT | 94.0 | 94.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 7.0 | 7.0 | OK |
| Japan | SUM | 32.7 | 32.7 | OK |
| Japan | MAX | 7.0 | 7.0 | OK |
| Japan | MIN | 6.0 | 6.0 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 1.0 | 1.0 | OK |
| Japan | MEAN | 6.5 | 6.5 | OK |
| Japan | MEDIAN | 6.6 | 6.6 | OK |
| Japan | DIFF | -1.0 | -1.0 | OK |
| Japan | PERCENT | 86.0 | 86.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 0.0 | 0.0 | OK |
| Nigeria | SUM | 168.1 | 168.1 | OK |
| Nigeria | MAX | 34.7 | 34.7 | OK |
| Nigeria | MIN | 33.0 | 33.0 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 1.7 | 1.7 | OK |
| Nigeria | MEAN | 33.6 | 33.6 | OK |
| Nigeria | MEDIAN | 33.5 | 33.5 | OK |
| Nigeria | DIFF | -1.7 | -1.7 | OK |
| Nigeria | PERCENT | 95.0 | 95.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United Kingdom | SUM | 51.1 | 51.1 | OK |
| United Kingdom | MAX | 10.6 | 10.6 | OK |
| United Kingdom | MIN | 10.0 | 10.0 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.6 | 0.6 | OK |
| United Kingdom | MEAN | 10.2 | 10.2 | OK |
| United Kingdom | MEDIAN | 10.2 | 10.2 | OK |
| United Kingdom | DIFF | -0.6 | -0.6 | OK |
| United Kingdom | PERCENT | 94.0 | 94.0 | OK |
| United Kingdom | MODE | 10.2 | 10.2 | OK |
| United Kingdom | RANK | 4.0 | 4.0 | OK |
| United States | SUM | 55.0 | 55.0 | OK |
| United States | MAX | 11.4 | 11.4 | OK |
| United States | MIN | 10.7 | 10.7 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 0.7 | 0.7 | OK |
| United States | MEAN | 11.0 | 11.0 | OK |
| United States | MEDIAN | 11.0 | 11.0 | OK |
| United States | DIFF | -0.7 | -0.7 | OK |
| United States | PERCENT | 94.0 | 94.0 | OK |
| United States | MODE | 11.0 | 11.0 | OK |
| United States | RANK | 5.0 | 5.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based tingkat kelahiran kasar 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
