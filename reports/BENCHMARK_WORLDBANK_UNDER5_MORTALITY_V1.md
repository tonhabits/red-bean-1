# Benchmark Tugas Data Nyata v21 — 110 tugas Tingkat Kematian Balita 1 desimal (World Bank 2019-2023)

Tanggal: 2027-01-01. Sumber: World Bank API `SH.DYN.MORT` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal (ROUND_HALF_UP) ke `data/worldbank_under5_mortality_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 73.6 | 73.6 | OK |
| Brazil | MAX | 15.0 | 15.0 | OK |
| Brazil | MIN | 14.4 | 14.4 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 0.6 | 0.6 | OK |
| Brazil | MEAN | 14.7 | 14.7 | OK |
| Brazil | MEDIAN | 14.7 | 14.7 | OK |
| Brazil | DIFF | -0.6 | -0.6 | OK |
| Brazil | PERCENT | 96.0 | 96.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 6.0 | 6.0 | OK |
| China | SUM | 35.2 | 35.2 | OK |
| China | MAX | 8.0 | 8.0 | OK |
| China | MIN | 6.1 | 6.1 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 1.9 | 1.9 | OK |
| China | MEAN | 7.0 | 7.0 | OK |
| China | MEDIAN | 7.0 | 7.0 | OK |
| China | DIFF | -1.9 | -1.9 | OK |
| China | PERCENT | 76.0 | 76.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 4.0 | 4.0 | OK |
| France | SUM | 21.3 | 21.3 | OK |
| France | MAX | 4.3 | 4.3 | OK |
| France | MIN | 4.2 | 4.2 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 0.1 | 0.1 | OK |
| France | MEAN | 4.3 | 4.3 | OK |
| France | MEDIAN | 4.3 | 4.3 | OK |
| France | DIFF | 0.1 | 0.1 | OK |
| France | PERCENT | 102.0 | 102.0 | OK |
| France | MODE | 4.3 | 4.3 | OK |
| France | RANK | 2.0 | 2.0 | OK |
| Germany | SUM | 18.5 | 18.5 | OK |
| Germany | MAX | 3.7 | 3.7 | OK |
| Germany | MIN | 3.7 | 3.7 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 0.0 | 0.0 | OK |
| Germany | MEAN | 3.7 | 3.7 | OK |
| Germany | MEDIAN | 3.7 | 3.7 | OK |
| Germany | DIFF | 0.0 | 0.0 | OK |
| Germany | PERCENT | 100.0 | 100.0 | OK |
| Germany | MODE | 3.7 | 3.7 | OK |
| Germany | RANK | 1.0 | 1.0 | OK |
| India | SUM | 156.6 | 156.6 | OK |
| India | MAX | 34.9 | 34.9 | OK |
| India | MIN | 28.0 | 28.0 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 6.9 | 6.9 | OK |
| India | MEAN | 31.3 | 31.3 | OK |
| India | MEDIAN | 31.2 | 31.2 | OK |
| India | DIFF | -6.9 | -6.9 | OK |
| India | PERCENT | 80.0 | 80.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 8.0 | 8.0 | OK |
| Indonesia | SUM | 100.0 | 100.0 | OK |
| Indonesia | MAX | 21.8 | 21.8 | OK |
| Indonesia | MIN | 18.4 | 18.4 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 3.4 | 3.4 | OK |
| Indonesia | MEAN | 20.0 | 20.0 | OK |
| Indonesia | MEDIAN | 19.9 | 19.9 | OK |
| Indonesia | DIFF | -3.4 | -3.4 | OK |
| Indonesia | PERCENT | 84.0 | 84.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 7.0 | 7.0 | OK |
| Japan | SUM | 12.1 | 12.1 | OK |
| Japan | MAX | 2.5 | 2.5 | OK |
| Japan | MIN | 2.4 | 2.4 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 0.1 | 0.1 | OK |
| Japan | MEAN | 2.4 | 2.4 | OK |
| Japan | MEDIAN | 2.4 | 2.4 | OK |
| Japan | DIFF | -0.1 | -0.1 | OK |
| Japan | PERCENT | 96.0 | 96.0 | OK |
| Japan | MODE | 2.4 | 2.4 | OK |
| Japan | RANK | 0.0 | 0.0 | OK |
| Nigeria | SUM | 586.7 | 586.7 | OK |
| Nigeria | MAX | 117.6 | 117.6 | OK |
| Nigeria | MIN | 116.8 | 116.8 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 0.8 | 0.8 | OK |
| Nigeria | MEAN | 117.3 | 117.3 | OK |
| Nigeria | MEDIAN | 117.4 | 117.4 | OK |
| Nigeria | DIFF | -0.6 | -0.6 | OK |
| Nigeria | PERCENT | 99.0 | 99.0 | OK |
| Nigeria | MODE | 117.4 | 117.4 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United Kingdom | SUM | 22.3 | 22.3 | OK |
| United Kingdom | MAX | 4.6 | 4.6 | OK |
| United Kingdom | MIN | 4.4 | 4.4 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.2 | 0.2 | OK |
| United Kingdom | MEAN | 4.5 | 4.5 | OK |
| United Kingdom | MEDIAN | 4.4 | 4.4 | OK |
| United Kingdom | DIFF | 0.2 | 0.2 | OK |
| United Kingdom | PERCENT | 105.0 | 105.0 | OK |
| United Kingdom | MODE | 4.4 | 4.4 | OK |
| United Kingdom | RANK | 3.0 | 3.0 | OK |
| United States | SUM | 32.5 | 32.5 | OK |
| United States | MAX | 6.5 | 6.5 | OK |
| United States | MIN | 6.5 | 6.5 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 0.0 | 0.0 | OK |
| United States | MEAN | 6.5 | 6.5 | OK |
| United States | MEDIAN | 6.5 | 6.5 | OK |
| United States | DIFF | 0.0 | 0.0 | OK |
| United States | PERCENT | 100.0 | 100.0 | OK |
| United States | MODE | 6.5 | 6.5 | OK |
| United States | RANK | 5.0 | 5.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based tingkat kematian balita 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
