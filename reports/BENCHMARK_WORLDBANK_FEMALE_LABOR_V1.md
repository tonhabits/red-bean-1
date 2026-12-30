# Benchmark Tugas Data Nyata v7 — 110 tugas Partisipasi Angkatan Kerja Perempuan 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `SL.TLF.CACT.FE.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_female_labor_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 265.2 | 265.2 | OK |
| Brazil | MAX | 55.3 | 55.3 | OK |
| Brazil | MIN | 50.3 | 50.3 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 5.0 | 5.0 | OK |
| Brazil | MEAN | 53.0 | 53.0 | OK |
| Brazil | MEDIAN | 53.2 | 53.2 | OK |
| Brazil | DIFF | -2.1 | -2.1 | OK |
| Brazil | PERCENT | 96.0 | 96.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 2.0 | 2.0 | OK |
| China | SUM | 302.5 | 302.5 | OK |
| China | MAX | 61.3 | 61.3 | OK |
| China | MIN | 59.7 | 59.7 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 1.6 | 1.6 | OK |
| China | MEAN | 60.5 | 60.5 | OK |
| China | MEDIAN | 60.2 | 60.2 | OK |
| China | DIFF | -1.1 | -1.1 | OK |
| China | PERCENT | 98.0 | 98.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 8.0 | 8.0 | OK |
| Germany | SUM | 277.1 | 277.1 | OK |
| Germany | MAX | 55.8 | 55.8 | OK |
| Germany | MIN | 55.0 | 55.0 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 0.8 | 0.8 | OK |
| Germany | MEAN | 55.4 | 55.4 | OK |
| Germany | MEDIAN | 55.5 | 55.5 | OK |
| Germany | DIFF | 0.1 | 0.1 | OK |
| Germany | PERCENT | 100.0 | 100.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 5.0 | 5.0 | OK |
| France | SUM | 256.3 | 256.3 | OK |
| France | MAX | 52.1 | 52.1 | OK |
| France | MIN | 50.1 | 50.1 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 2.0 | 2.0 | OK |
| France | MEAN | 51.3 | 51.3 | OK |
| France | MEDIAN | 51.6 | 51.6 | OK |
| France | DIFF | 1.5 | 1.5 | OK |
| France | PERCENT | 103.0 | 103.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 1.0 | 1.0 | OK |
| United Kingdom | SUM | 289.4 | 289.4 | OK |
| United Kingdom | MAX | 58.3 | 58.3 | OK |
| United Kingdom | MIN | 57.4 | 57.4 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.9 | 0.9 | OK |
| United Kingdom | MEAN | 57.9 | 57.9 | OK |
| United Kingdom | MEDIAN | 58.0 | 58.0 | OK |
| United Kingdom | DIFF | -0.6 | -0.6 | OK |
| United Kingdom | PERCENT | 99.0 | 99.0 | OK |
| United Kingdom | MODE | 58.0 | 58.0 | OK |
| United Kingdom | RANK | 7.0 | 7.0 | OK |
| Indonesia | SUM | 265.3 | 265.3 | OK |
| Indonesia | MAX | 53.9 | 53.9 | OK |
| Indonesia | MIN | 52.1 | 52.1 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 1.8 | 1.8 | OK |
| Indonesia | MEAN | 53.1 | 53.1 | OK |
| Indonesia | MEDIAN | 53.2 | 53.2 | OK |
| Indonesia | DIFF | -0.4 | -0.4 | OK |
| Indonesia | PERCENT | 99.0 | 99.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 3.0 | 3.0 | OK |
| India | SUM | 140.5 | 140.5 | OK |
| India | MAX | 31.0 | 31.0 | OK |
| India | MIN | 26.0 | 26.0 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 5.0 | 5.0 | OK |
| India | MEAN | 28.1 | 28.1 | OK |
| India | MEDIAN | 27.7 | 27.7 | OK |
| India | DIFF | 4.5 | 4.5 | OK |
| India | PERCENT | 117.0 | 117.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 0.0 | 0.0 | OK |
| Japan | SUM | 268.8 | 268.8 | OK |
| Japan | MAX | 54.8 | 54.8 | OK |
| Japan | MIN | 53.1 | 53.1 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 1.7 | 1.7 | OK |
| Japan | MEAN | 53.8 | 53.8 | OK |
| Japan | MEDIAN | 53.5 | 53.5 | OK |
| Japan | DIFF | 1.6 | 1.6 | OK |
| Japan | PERCENT | 103.0 | 103.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 4.0 | 4.0 | OK |
| Nigeria | SUM | 385.0 | 385.0 | OK |
| Nigeria | MAX | 80.7 | 80.7 | OK |
| Nigeria | MIN | 74.9 | 74.9 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 5.8 | 5.8 | OK |
| Nigeria | MEAN | 77.0 | 77.0 | OK |
| Nigeria | MEDIAN | 76.6 | 76.6 | OK |
| Nigeria | DIFF | 4.1 | 4.1 | OK |
| Nigeria | PERCENT | 105.0 | 105.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United States | SUM | 280.8 | 280.8 | OK |
| United States | MAX | 56.9 | 56.9 | OK |
| United States | MIN | 55.6 | 55.6 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 1.3 | 1.3 | OK |
| United States | MEAN | 56.2 | 56.2 | OK |
| United States | MEDIAN | 56.0 | 56.0 | OK |
| United States | DIFF | -0.3 | -0.3 | OK |
| United States | PERCENT | 99.0 | 99.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 6.0 | 6.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based harapan hidup 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
