# Benchmark Tugas Data Nyata v11 — 110 tugas Emisi CO2 per Kapita 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `EN.GHG.CO2.PC.CE.AR5` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_co2_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 11.4 | 11.4 | OK |
| Brazil | MAX | 2.4 | 2.4 | OK |
| Brazil | MIN | 2.1 | 2.1 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 0.3 | 0.3 | OK |
| Brazil | MEAN | 2.3 | 2.3 | OK |
| Brazil | MEDIAN | 2.3 | 2.3 | OK |
| Brazil | DIFF | 0.0 | 0.0 | OK |
| Brazil | PERCENT | 100.0 | 100.0 | OK |
| Brazil | MODE | 2.3 | 2.3 | OK |
| Brazil | RANK | 2.0 | 2.0 | OK |
| China | SUM | 43.9 | 43.9 | OK |
| China | MAX | 9.2 | 9.2 | OK |
| China | MIN | 8.4 | 8.4 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 0.8 | 0.8 | OK |
| China | MEAN | 8.8 | 8.8 | OK |
| China | MEDIAN | 8.9 | 8.9 | OK |
| China | DIFF | 0.8 | 0.8 | OK |
| China | PERCENT | 110.0 | 110.0 | OK |
| China | MODE | 8.9 | 8.9 | OK |
| China | RANK | 8.0 | 8.0 | OK |
| Germany | SUM | 39.2 | 39.2 | OK |
| Germany | MAX | 8.4 | 8.4 | OK |
| Germany | MIN | 7.1 | 7.1 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 1.3 | 1.3 | OK |
| Germany | MEAN | 7.8 | 7.8 | OK |
| Germany | MEDIAN | 7.9 | 7.9 | OK |
| Germany | DIFF | -1.3 | -1.3 | OK |
| Germany | PERCENT | 85.0 | 85.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 6.0 | 6.0 | OK |
| France | SUM | 22.3 | 22.3 | OK |
| France | MAX | 4.8 | 4.8 | OK |
| France | MIN | 4.1 | 4.1 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 0.7 | 0.7 | OK |
| France | MEAN | 4.5 | 4.5 | OK |
| France | MEDIAN | 4.5 | 4.5 | OK |
| France | DIFF | -0.7 | -0.7 | OK |
| France | PERCENT | 85.0 | 85.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 4.0 | 4.0 | OK |
| United Kingdom | SUM | 24.4 | 24.4 | OK |
| United Kingdom | MAX | 5.4 | 5.4 | OK |
| United Kingdom | MIN | 4.4 | 4.4 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 1.0 | 1.0 | OK |
| United Kingdom | MEAN | 4.9 | 4.9 | OK |
| United Kingdom | MEDIAN | 4.8 | 4.8 | OK |
| United Kingdom | DIFF | -1.0 | -1.0 | OK |
| United Kingdom | PERCENT | 81.0 | 81.0 | OK |
| United Kingdom | MODE | 4.8 | 4.8 | OK |
| United Kingdom | RANK | 5.0 | 5.0 | OK |
| Indonesia | SUM | 12.0 | 12.0 | OK |
| Indonesia | MAX | 2.7 | 2.7 | OK |
| Indonesia | MIN | 2.2 | 2.2 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 0.5 | 0.5 | OK |
| Indonesia | MEAN | 2.4 | 2.4 | OK |
| Indonesia | MEDIAN | 2.3 | 2.3 | OK |
| Indonesia | DIFF | 0.4 | 0.4 | OK |
| Indonesia | PERCENT | 117.0 | 117.0 | OK |
| Indonesia | MODE | 2.2 | 2.2 | OK |
| Indonesia | RANK | 3.0 | 3.0 | OK |
| India | SUM | 9.4 | 9.4 | OK |
| India | MAX | 2.1 | 2.1 | OK |
| India | MIN | 1.7 | 1.7 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 0.4 | 0.4 | OK |
| India | MEAN | 1.9 | 1.9 | OK |
| India | MEDIAN | 1.8 | 1.8 | OK |
| India | DIFF | 0.3 | 0.3 | OK |
| India | PERCENT | 117.0 | 117.0 | OK |
| India | MODE | 1.8 | 1.8 | OK |
| India | RANK | 1.0 | 1.0 | OK |
| Japan | SUM | 42.4 | 42.4 | OK |
| Japan | MAX | 8.9 | 8.9 | OK |
| Japan | MIN | 8.1 | 8.1 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 0.8 | 0.8 | OK |
| Japan | MEAN | 8.5 | 8.5 | OK |
| Japan | MEDIAN | 8.4 | 8.4 | OK |
| Japan | DIFF | -0.8 | -0.8 | OK |
| Japan | PERCENT | 91.0 | 91.0 | OK |
| Japan | MODE | 8.4 | 8.4 | OK |
| Japan | RANK | 7.0 | 7.0 | OK |
| Nigeria | SUM | 3.0 | 3.0 | OK |
| Nigeria | MAX | 0.6 | 0.6 | OK |
| Nigeria | MIN | 0.6 | 0.6 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 0.0 | 0.0 | OK |
| Nigeria | MEAN | 0.6 | 0.6 | OK |
| Nigeria | MEDIAN | 0.6 | 0.6 | OK |
| Nigeria | DIFF | 0.0 | 0.0 | OK |
| Nigeria | PERCENT | 100.0 | 100.0 | OK |
| Nigeria | MODE | 0.6 | 0.6 | OK |
| Nigeria | RANK | 0.0 | 0.0 | OK |
| United States | SUM | 70.9 | 70.9 | OK |
| United States | MAX | 15.0 | 15.0 | OK |
| United States | MIN | 13.5 | 13.5 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 1.5 | 1.5 | OK |
| United States | MEAN | 14.2 | 14.2 | OK |
| United States | MEDIAN | 14.3 | 14.3 | OK |
| United States | DIFF | -1.3 | -1.3 | OK |
| United States | PERCENT | 91.0 | 91.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 9.0 | 9.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based emisi CO2 per kapita 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
