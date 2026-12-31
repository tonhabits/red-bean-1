# Benchmark Tugas Data Nyata v15 — 110 tugas Kesehatan 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-31. Sumber: World Bank API `SH.XPD.CHEX.GD.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_health_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 47.9 | 47.9 | OK |
| Brazil | MAX | 9.7 | 9.7 | OK |
| Brazil | MIN | 9.4 | 9.4 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 0.3 | 0.3 | OK |
| Brazil | MEAN | 9.6 | 9.6 | OK |
| Brazil | MEDIAN | 9.6 | 9.6 | OK |
| Brazil | DIFF | 0.1 | 0.1 | OK |
| Brazil | PERCENT | 101.0 | 101.0 | OK |
| Brazil | MODE | 9.6 | 9.6 | OK |
| Brazil | RANK | 4.0 | 4.0 | OK |
| China | SUM | 27.9 | 27.9 | OK |
| China | MAX | 5.9 | 5.9 | OK |
| China | MIN | 5.3 | 5.3 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 0.6 | 0.6 | OK |
| China | MEAN | 5.6 | 5.6 | OK |
| China | MEDIAN | 5.5 | 5.5 | OK |
| China | DIFF | 0.6 | 0.6 | OK |
| China | PERCENT | 111.0 | 111.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 3.0 | 3.0 | OK |
| Germany | SUM | 60.7 | 60.7 | OK |
| Germany | MAX | 12.7 | 12.7 | OK |
| Germany | MIN | 11.4 | 11.4 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 1.3 | 1.3 | OK |
| Germany | MEAN | 12.1 | 12.1 | OK |
| Germany | MEDIAN | 12.4 | 12.4 | OK |
| Germany | DIFF | 0.3 | 0.3 | OK |
| Germany | PERCENT | 103.0 | 103.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 8.0 | 8.0 | OK |
| France | SUM | 58.8 | 58.8 | OK |
| France | MAX | 12.2 | 12.2 | OK |
| France | MIN | 11.2 | 11.2 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 1.0 | 1.0 | OK |
| France | MEAN | 11.8 | 11.8 | OK |
| France | MEDIAN | 11.8 | 11.8 | OK |
| France | DIFF | 0.3 | 0.3 | OK |
| France | PERCENT | 103.0 | 103.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 7.0 | 7.0 | OK |
| United Kingdom | SUM | 56.3 | 56.3 | OK |
| United Kingdom | MAX | 12.1 | 12.1 | OK |
| United Kingdom | MIN | 10.0 | 10.0 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 2.1 | 2.1 | OK |
| United Kingdom | MEAN | 11.3 | 11.3 | OK |
| United Kingdom | MEDIAN | 11.1 | 11.1 | OK |
| United Kingdom | DIFF | 1.0 | 1.0 | OK |
| United Kingdom | PERCENT | 110.0 | 110.0 | OK |
| United Kingdom | MODE | 12.1 | 12.1 | OK |
| United Kingdom | RANK | 6.0 | 6.0 | OK |
| Indonesia | SUM | 15.4 | 15.4 | OK |
| Indonesia | MAX | 3.7 | 3.7 | OK |
| Indonesia | MIN | 2.7 | 2.7 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 1.0 | 1.0 | OK |
| Indonesia | MEAN | 3.1 | 3.1 | OK |
| Indonesia | MEDIAN | 2.9 | 2.9 | OK |
| Indonesia | DIFF | -0.2 | -0.2 | OK |
| Indonesia | PERCENT | 93.0 | 93.0 | OK |
| Indonesia | MODE | 2.7 | 2.7 | OK |
| Indonesia | RANK | 0.0 | 0.0 | OK |
| India | SUM | 16.3 | 16.3 | OK |
| India | MAX | 3.4 | 3.4 | OK |
| India | MIN | 3.0 | 3.0 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 0.4 | 0.4 | OK |
| India | MEAN | 3.3 | 3.3 | OK |
| India | MEDIAN | 3.3 | 3.3 | OK |
| India | DIFF | 0.3 | 0.3 | OK |
| India | PERCENT | 110.0 | 110.0 | OK |
| India | MODE | 3.3 | 3.3 | OK |
| India | RANK | 1.0 | 1.0 | OK |
| Japan | SUM | 57.5 | 57.5 | OK |
| Japan | MAX | 12.3 | 12.3 | OK |
| Japan | MIN | 10.7 | 10.7 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 1.6 | 1.6 | OK |
| Japan | MEAN | 11.5 | 11.5 | OK |
| Japan | MEDIAN | 11.4 | 11.4 | OK |
| Japan | DIFF | -0.3 | -0.3 | OK |
| Japan | PERCENT | 97.0 | 97.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 5.0 | 5.0 | OK |
| Nigeria | SUM | 18.9 | 18.9 | OK |
| Nigeria | MAX | 4.2 | 4.2 | OK |
| Nigeria | MIN | 3.0 | 3.0 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 1.2 | 1.2 | OK |
| Nigeria | MEAN | 3.8 | 3.8 | OK |
| Nigeria | MEDIAN | 4.1 | 4.1 | OK |
| Nigeria | DIFF | 1.2 | 1.2 | OK |
| Nigeria | PERCENT | 140.0 | 140.0 | OK |
| Nigeria | MODE | 4.2 | 4.2 | OK |
| Nigeria | RANK | 2.0 | 2.0 | OK |
| United States | SUM | 85.6 | 85.6 | OK |
| United States | MAX | 18.5 | 18.5 | OK |
| United States | MIN | 16.5 | 16.5 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 2.0 | 2.0 | OK |
| United States | MEAN | 17.1 | 17.1 | OK |
| United States | MEDIAN | 16.7 | 16.7 | OK |
| United States | DIFF | 0.2 | 0.2 | OK |
| United States | PERCENT | 101.0 | 101.0 | OK |
| United States | MODE | 16.5 | 16.5 | OK |
| United States | RANK | 9.0 | 9.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based belanja kesehatan 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
