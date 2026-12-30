# Benchmark Tugas Data Nyata v12 — 110 tugas Akses Listrik 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `EG.ELC.ACCS.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_electricity_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 498.8 | 498.8 | OK |
| Brazil | MAX | 100.0 | 100.0 | OK |
| Brazil | MIN | 99.5 | 99.5 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 0.5 | 0.5 | OK |
| Brazil | MEAN | 99.8 | 99.8 | OK |
| Brazil | MEDIAN | 99.8 | 99.8 | OK |
| Brazil | DIFF | 0.0 | 0.0 | OK |
| Brazil | PERCENT | 100.0 | 100.0 | OK |
| Brazil | MODE | 99.8 | 99.8 | OK |
| Brazil | RANK | 3.0 | 3.0 | OK |
| China | SUM | 500.0 | 500.0 | OK |
| China | MAX | 100.0 | 100.0 | OK |
| China | MIN | 100.0 | 100.0 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 0.0 | 0.0 | OK |
| China | MEAN | 100.0 | 100.0 | OK |
| China | MEDIAN | 100.0 | 100.0 | OK |
| China | DIFF | 0.0 | 0.0 | OK |
| China | PERCENT | 100.0 | 100.0 | OK |
| China | MODE | 100.0 | 100.0 | OK |
| China | RANK | 4.0 | 4.0 | OK |
| Germany | SUM | 500.0 | 500.0 | OK |
| Germany | MAX | 100.0 | 100.0 | OK |
| Germany | MIN | 100.0 | 100.0 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 0.0 | 0.0 | OK |
| Germany | MEAN | 100.0 | 100.0 | OK |
| Germany | MEDIAN | 100.0 | 100.0 | OK |
| Germany | DIFF | 0.0 | 0.0 | OK |
| Germany | PERCENT | 100.0 | 100.0 | OK |
| Germany | MODE | 100.0 | 100.0 | OK |
| Germany | RANK | 4.0 | 4.0 | OK |
| France | SUM | 500.0 | 500.0 | OK |
| France | MAX | 100.0 | 100.0 | OK |
| France | MIN | 100.0 | 100.0 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 0.0 | 0.0 | OK |
| France | MEAN | 100.0 | 100.0 | OK |
| France | MEDIAN | 100.0 | 100.0 | OK |
| France | DIFF | 0.0 | 0.0 | OK |
| France | PERCENT | 100.0 | 100.0 | OK |
| France | MODE | 100.0 | 100.0 | OK |
| France | RANK | 4.0 | 4.0 | OK |
| United Kingdom | SUM | 500.0 | 500.0 | OK |
| United Kingdom | MAX | 100.0 | 100.0 | OK |
| United Kingdom | MIN | 100.0 | 100.0 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.0 | 0.0 | OK |
| United Kingdom | MEAN | 100.0 | 100.0 | OK |
| United Kingdom | MEDIAN | 100.0 | 100.0 | OK |
| United Kingdom | DIFF | 0.0 | 0.0 | OK |
| United Kingdom | PERCENT | 100.0 | 100.0 | OK |
| United Kingdom | MODE | 100.0 | 100.0 | OK |
| United Kingdom | RANK | 4.0 | 4.0 | OK |
| Indonesia | SUM | 494.4 | 494.4 | OK |
| Indonesia | MAX | 100.0 | 100.0 | OK |
| Indonesia | MIN | 97.0 | 97.0 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 3.0 | 3.0 | OK |
| Indonesia | MEAN | 98.9 | 98.9 | OK |
| Indonesia | MEDIAN | 99.2 | 99.2 | OK |
| Indonesia | DIFF | 0.6 | 0.6 | OK |
| Indonesia | PERCENT | 101.0 | 101.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 1.0 | 1.0 | OK |
| India | SUM | 490.7 | 490.7 | OK |
| India | MAX | 99.6 | 99.6 | OK |
| India | MIN | 95.9 | 95.9 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 3.7 | 3.7 | OK |
| India | MEAN | 98.1 | 98.1 | OK |
| India | MEDIAN | 99.2 | 99.2 | OK |
| India | DIFF | 3.6 | 3.6 | OK |
| India | PERCENT | 104.0 | 104.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 2.0 | 2.0 | OK |
| Japan | SUM | 500.0 | 500.0 | OK |
| Japan | MAX | 100.0 | 100.0 | OK |
| Japan | MIN | 100.0 | 100.0 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 0.0 | 0.0 | OK |
| Japan | MEAN | 100.0 | 100.0 | OK |
| Japan | MEDIAN | 100.0 | 100.0 | OK |
| Japan | DIFF | 0.0 | 0.0 | OK |
| Japan | PERCENT | 100.0 | 100.0 | OK |
| Japan | MODE | 100.0 | 100.0 | OK |
| Japan | RANK | 4.0 | 4.0 | OK |
| Nigeria | SUM | 292.0 | 292.0 | OK |
| Nigeria | MAX | 61.2 | 61.2 | OK |
| Nigeria | MIN | 55.4 | 55.4 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 5.8 | 5.8 | OK |
| Nigeria | MEAN | 58.4 | 58.4 | OK |
| Nigeria | MEDIAN | 59.5 | 59.5 | OK |
| Nigeria | DIFF | 5.8 | 5.8 | OK |
| Nigeria | PERCENT | 110.0 | 110.0 | OK |
| Nigeria | MODE | 55.4 | 55.4 | OK |
| Nigeria | RANK | 0.0 | 0.0 | OK |
| United States | SUM | 500.0 | 500.0 | OK |
| United States | MAX | 100.0 | 100.0 | OK |
| United States | MIN | 100.0 | 100.0 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 0.0 | 0.0 | OK |
| United States | MEAN | 100.0 | 100.0 | OK |
| United States | MEDIAN | 100.0 | 100.0 | OK |
| United States | DIFF | 0.0 | 0.0 | OK |
| United States | PERCENT | 100.0 | 100.0 | OK |
| United States | MODE | 100.0 | 100.0 | OK |
| United States | RANK | 4.0 | 4.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based akses listrik 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
