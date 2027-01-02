# Benchmark Tugas Data Nyata v24 — 110 tugas Kematian Bayi 1 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `EN.ATM.PM25.MC.M3` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal (ROUND_HALF_UP) ke `data/worldbank_infant_mortality_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 63.4 | 63.4 | OK |
| Brazil | MAX | 12.9 | 12.9 | OK |
| Brazil | MIN | 12.4 | 12.4 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 0.5 | 0.5 | OK |
| Brazil | MEAN | 12.7 | 12.7 | OK |
| Brazil | MEDIAN | 12.7 | 12.7 | OK |
| Brazil | DIFF | -0.5 | -0.5 | OK |
| Brazil | PERCENT | 96.0 | 96.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 6.0 | 6.0 | OK |
| China | SUM | 25.8 | 25.8 | OK |
| China | MAX | 6.0 | 6.0 | OK |
| China | MIN | 4.4 | 4.4 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 1.6 | 1.6 | OK |
| China | MEAN | 5.2 | 5.2 | OK |
| China | MEDIAN | 5.1 | 5.1 | OK |
| China | DIFF | -1.6 | -1.6 | OK |
| China | PERCENT | 73.0 | 73.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 4.0 | 4.0 | OK |
| France | SUM | 16.8 | 16.8 | OK |
| France | MAX | 3.4 | 3.4 | OK |
| France | MIN | 3.3 | 3.3 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 0.1 | 0.1 | OK |
| France | MEAN | 3.4 | 3.4 | OK |
| France | MEDIAN | 3.4 | 3.4 | OK |
| France | DIFF | 0.1 | 0.1 | OK |
| France | PERCENT | 103.0 | 103.0 | OK |
| France | MODE | 3.4 | 3.4 | OK |
| France | RANK | 2.0 | 2.0 | OK |
| Germany | SUM | 15.5 | 15.5 | OK |
| Germany | MAX | 3.1 | 3.1 | OK |
| Germany | MIN | 3.1 | 3.1 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 0.0 | 0.0 | OK |
| Germany | MEAN | 3.1 | 3.1 | OK |
| Germany | MEDIAN | 3.1 | 3.1 | OK |
| Germany | DIFF | 0.0 | 0.0 | OK |
| Germany | PERCENT | 100.0 | 100.0 | OK |
| Germany | MODE | 3.1 | 3.1 | OK |
| Germany | RANK | 1.0 | 1.0 | OK |
| India | SUM | 135.3 | 135.3 | OK |
| India | MAX | 29.8 | 29.8 | OK |
| India | MIN | 24.5 | 24.5 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 5.3 | 5.3 | OK |
| India | MEAN | 27.1 | 27.1 | OK |
| India | MEDIAN | 27.0 | 27.0 | OK |
| India | DIFF | -5.3 | -5.3 | OK |
| India | PERCENT | 82.0 | 82.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 8.0 | 8.0 | OK |
| Indonesia | SUM | 85.2 | 85.2 | OK |
| Indonesia | MAX | 18.5 | 18.5 | OK |
| Indonesia | MIN | 15.7 | 15.7 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 2.8 | 2.8 | OK |
| Indonesia | MEAN | 17.0 | 17.0 | OK |
| Indonesia | MEDIAN | 17.0 | 17.0 | OK |
| Indonesia | DIFF | -2.8 | -2.8 | OK |
| Indonesia | PERCENT | 85.0 | 85.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 7.0 | 7.0 | OK |
| Japan | SUM | 9.0 | 9.0 | OK |
| Japan | MAX | 1.8 | 1.8 | OK |
| Japan | MIN | 1.8 | 1.8 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 0.0 | 0.0 | OK |
| Japan | MEAN | 1.8 | 1.8 | OK |
| Japan | MEDIAN | 1.8 | 1.8 | OK |
| Japan | DIFF | 0.0 | 0.0 | OK |
| Japan | PERCENT | 100.0 | 100.0 | OK |
| Japan | MODE | 1.8 | 1.8 | OK |
| Japan | RANK | 0.0 | 0.0 | OK |
| Nigeria | SUM | 348.8 | 348.8 | OK |
| Nigeria | MAX | 70.2 | 70.2 | OK |
| Nigeria | MIN | 69.1 | 69.1 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 1.1 | 1.1 | OK |
| Nigeria | MEAN | 69.8 | 69.8 | OK |
| Nigeria | MEDIAN | 69.9 | 69.9 | OK |
| Nigeria | DIFF | 1.0 | 1.0 | OK |
| Nigeria | PERCENT | 101.0 | 101.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United Kingdom | SUM | 19.7 | 19.7 | OK |
| United Kingdom | MAX | 4.1 | 4.1 | OK |
| United Kingdom | MIN | 3.8 | 3.8 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.3 | 0.3 | OK |
| United Kingdom | MEAN | 3.9 | 3.9 | OK |
| United Kingdom | MEDIAN | 3.9 | 3.9 | OK |
| United Kingdom | DIFF | 0.3 | 0.3 | OK |
| United Kingdom | PERCENT | 108.0 | 108.0 | OK |
| United Kingdom | MODE | 3.9 | 3.9 | OK |
| United Kingdom | RANK | 3.0 | 3.0 | OK |
| United States | SUM | 27.5 | 27.5 | OK |
| United States | MAX | 5.5 | 5.5 | OK |
| United States | MIN | 5.5 | 5.5 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 0.0 | 0.0 | OK |
| United States | MEAN | 5.5 | 5.5 | OK |
| United States | MEDIAN | 5.5 | 5.5 | OK |
| United States | DIFF | 0.0 | 0.0 | OK |
| United States | PERCENT | 100.0 | 100.0 | OK |
| United States | MODE | 5.5 | 5.5 | OK |
| United States | RANK | 5.0 | 5.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based kematian bayi 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
