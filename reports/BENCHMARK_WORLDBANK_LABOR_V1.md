# Benchmark Tugas Data Nyata v6 — 110 tugas Partisipasi Angkatan Kerja 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `SL.TLF.CACT.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_labor_force_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 314.3 | 314.3 | OK |
| Brazil | MAX | 64.9 | 64.9 | OK |
| Brazil | MIN | 60.5 | 60.5 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 4.4 | 4.4 | OK |
| Brazil | MEAN | 62.9 | 62.9 | OK |
| Brazil | MEDIAN | 62.9 | 62.9 | OK |
| Brazil | DIFF | -2.0 | -2.0 | OK |
| Brazil | PERCENT | 97.0 | 97.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 5.0 | 5.0 | OK |
| China | SUM | 331.8 | 331.8 | OK |
| China | MAX | 67.4 | 67.4 | OK |
| China | MIN | 65.7 | 65.7 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 1.7 | 1.7 | OK |
| China | MEAN | 66.4 | 66.4 | OK |
| China | MEDIAN | 65.8 | 65.8 | OK |
| China | DIFF | -1.6 | -1.6 | OK |
| China | PERCENT | 98.0 | 98.0 | OK |
| China | MODE | 65.8 | 65.8 | OK |
| China | RANK | 7.0 | 7.0 | OK |
| Germany | SUM | 304.1 | 304.1 | OK |
| Germany | MAX | 61.3 | 61.3 | OK |
| Germany | MIN | 60.4 | 60.4 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 0.9 | 0.9 | OK |
| Germany | MEAN | 60.8 | 60.8 | OK |
| Germany | MEDIAN | 60.8 | 60.8 | OK |
| Germany | DIFF | -0.2 | -0.2 | OK |
| Germany | PERCENT | 100.0 | 100.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 2.0 | 2.0 | OK |
| France | SUM | 276.5 | 276.5 | OK |
| France | MAX | 55.9 | 55.9 | OK |
| France | MIN | 54.3 | 54.3 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 1.6 | 1.6 | OK |
| France | MEAN | 55.3 | 55.3 | OK |
| France | MEDIAN | 55.6 | 55.6 | OK |
| France | DIFF | 1.0 | 1.0 | OK |
| France | PERCENT | 102.0 | 102.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 1.0 | 1.0 | OK |
| United Kingdom | SUM | 310.9 | 310.9 | OK |
| United Kingdom | MAX | 62.6 | 62.6 | OK |
| United Kingdom | MIN | 61.8 | 61.8 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.8 | 0.8 | OK |
| United Kingdom | MEAN | 62.2 | 62.2 | OK |
| United Kingdom | MEDIAN | 62.0 | 62.0 | OK |
| United Kingdom | DIFF | -0.8 | -0.8 | OK |
| United Kingdom | PERCENT | 99.0 | 99.0 | OK |
| United Kingdom | MODE | 62.6 | 62.6 | OK |
| United Kingdom | RANK | 3.0 | 3.0 | OK |
| Indonesia | SUM | 336.4 | 336.4 | OK |
| Indonesia | MAX | 68.2 | 68.2 | OK |
| Indonesia | MIN | 65.9 | 65.9 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 2.3 | 2.3 | OK |
| Indonesia | MEAN | 67.3 | 67.3 | OK |
| Indonesia | MEDIAN | 67.4 | 67.4 | OK |
| Indonesia | DIFF | -0.3 | -0.3 | OK |
| Indonesia | PERCENT | 100.0 | 100.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 8.0 | 8.0 | OK |
| India | SUM | 264.6 | 264.6 | OK |
| India | MAX | 54.7 | 54.7 | OK |
| India | MIN | 51.5 | 51.5 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 3.2 | 3.2 | OK |
| India | MEAN | 52.9 | 52.9 | OK |
| India | MEDIAN | 52.5 | 52.5 | OK |
| India | DIFF | 2.4 | 2.4 | OK |
| India | PERCENT | 105.0 | 105.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 0.0 | 0.0 | OK |
| Japan | SUM | 311.4 | 311.4 | OK |
| Japan | MAX | 62.9 | 62.9 | OK |
| Japan | MIN | 61.9 | 61.9 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 1.0 | 1.0 | OK |
| Japan | MEAN | 62.3 | 62.3 | OK |
| Japan | MEDIAN | 62.1 | 62.1 | OK |
| Japan | DIFF | 0.9 | 0.9 | OK |
| Japan | PERCENT | 101.0 | 101.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 5.0 | 5.0 | OK |
| Nigeria | SUM | 404.3 | 404.3 | OK |
| Nigeria | MAX | 82.6 | 82.6 | OK |
| Nigeria | MIN | 79.3 | 79.3 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 3.3 | 3.3 | OK |
| Nigeria | MEAN | 80.9 | 80.9 | OK |
| Nigeria | MEDIAN | 81.0 | 81.0 | OK |
| Nigeria | DIFF | 1.6 | 1.6 | OK |
| Nigeria | PERCENT | 102.0 | 102.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United States | SUM | 309.8 | 309.8 | OK |
| United States | MAX | 62.8 | 62.8 | OK |
| United States | MIN | 61.5 | 61.5 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 1.3 | 1.3 | OK |
| United States | MEAN | 62.0 | 62.0 | OK |
| United States | MEDIAN | 61.8 | 61.8 | OK |
| United States | DIFF | -0.7 | -0.7 | OK |
| United States | PERCENT | 99.0 | 99.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 4.0 | 4.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based harapan hidup 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
