# Benchmark Tugas Data Nyata v27 — 110 tugas Pengeluaran Kesehatan Out-of-Pocket 2 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `SH.XPD.OOPC.CH.ZS` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 2 angka desimal ke `data/worldbank_oop_health_2019_2023_2dp.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 100); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 2` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 129.72 | 129.72 | OK |
| Brazil | MAX | 27.25 | 27.25 | OK |
| Brazil | MIN | 24.88 | 24.88 | OK |
| Brazil | COUNT | 5.00 | 5.00 | OK |
| Brazil | RANGE | 2.37 | 2.37 | OK |
| Brazil | MEAN | 25.94 | 25.94 | OK |
| Brazil | MEDIAN | 26.09 | 26.09 | OK |
| Brazil | DIFF | 1.35 | 1.35 | OK |
| Brazil | PERCENT | 105.00 | 105.00 | OK |
| Brazil | MODE | 0.00 | 0.00 | OK |
| Brazil | RANK | 5.00 | 5.00 | OK |
| China | SUM | 168.21 | 168.21 | OK |
| China | MAX | 35.23 | 35.23 | OK |
| China | MIN | 31.63 | 31.63 | OK |
| China | COUNT | 5.00 | 5.00 | OK |
| China | RANGE | 3.60 | 3.60 | OK |
| China | MEAN | 33.64 | 33.64 | OK |
| China | MEDIAN | 34.39 | 34.39 | OK |
| China | DIFF | -3.06 | -3.06 | OK |
| China | PERCENT | 91.00 | 91.00 | OK |
| China | MODE | 0.00 | 0.00 | OK |
| China | RANK | 7.00 | 7.00 | OK |
| France | SUM | 47.42 | 47.42 | OK |
| France | MAX | 10.32 | 10.32 | OK |
| France | MIN | 9.17 | 9.17 | OK |
| France | COUNT | 5.00 | 5.00 | OK |
| France | RANGE | 1.15 | 1.15 | OK |
| France | MEAN | 9.48 | 9.48 | OK |
| France | MEDIAN | 9.26 | 9.26 | OK |
| France | DIFF | -1.06 | -1.06 | OK |
| France | PERCENT | 90.00 | 90.00 | OK |
| France | MODE | 0.00 | 0.00 | OK |
| France | RANK | 0.00 | 0.00 | OK |
| Germany | SUM | 56.56 | 56.56 | OK |
| Germany | MAX | 12.38 | 12.38 | OK |
| Germany | MIN | 10.43 | 10.43 | OK |
| Germany | COUNT | 5.00 | 5.00 | OK |
| Germany | RANGE | 1.95 | 1.95 | OK |
| Germany | MEAN | 11.31 | 11.31 | OK |
| Germany | MEDIAN | 11.34 | 11.34 | OK |
| Germany | DIFF | -1.33 | -1.33 | OK |
| Germany | PERCENT | 89.00 | 89.00 | OK |
| Germany | MODE | 0.00 | 0.00 | OK |
| Germany | RANK | 2.00 | 2.00 | OK |
| India | SUM | 235.05 | 235.05 | OK |
| India | MAX | 52.00 | 52.00 | OK |
| India | MIN | 43.89 | 43.89 | OK |
| India | COUNT | 5.00 | 5.00 | OK |
| India | RANGE | 8.11 | 8.11 | OK |
| India | MEAN | 47.01 | 47.01 | OK |
| India | MEDIAN | 45.11 | 45.11 | OK |
| India | DIFF | -8.11 | -8.11 | OK |
| India | PERCENT | 84.00 | 84.00 | OK |
| India | MODE | 0.00 | 0.00 | OK |
| India | RANK | 8.00 | 8.00 | OK |
| Indonesia | SUM | 156.96 | 156.96 | OK |
| Indonesia | MAX | 34.55 | 34.55 | OK |
| Indonesia | MIN | 27.17 | 27.17 | OK |
| Indonesia | COUNT | 5.00 | 5.00 | OK |
| Indonesia | RANGE | 7.38 | 7.38 | OK |
| Indonesia | MEAN | 31.39 | 31.39 | OK |
| Indonesia | MEDIAN | 31.20 | 31.20 | OK |
| Indonesia | DIFF | -3.47 | -3.47 | OK |
| Indonesia | PERCENT | 90.00 | 90.00 | OK |
| Indonesia | MODE | 0.00 | 0.00 | OK |
| Indonesia | RANK | 6.00 | 6.00 | OK |
| Japan | SUM | 58.67 | 58.67 | OK |
| Japan | MAX | 12.90 | 12.90 | OK |
| Japan | MIN | 10.82 | 10.82 | OK |
| Japan | COUNT | 5.00 | 5.00 | OK |
| Japan | RANGE | 2.08 | 2.08 | OK |
| Japan | MEAN | 11.73 | 11.73 | OK |
| Japan | MEDIAN | 11.56 | 11.56 | OK |
| Japan | DIFF | -0.66 | -0.66 | OK |
| Japan | PERCENT | 95.00 | 95.00 | OK |
| Japan | MODE | 0.00 | 0.00 | OK |
| Japan | RANK | 3.00 | 3.00 | OK |
| Nigeria | SUM | 370.06 | 370.06 | OK |
| Nigeria | MAX | 76.24 | 76.24 | OK |
| Nigeria | MIN | 71.50 | 71.50 | OK |
| Nigeria | COUNT | 5.00 | 5.00 | OK |
| Nigeria | RANGE | 4.74 | 4.74 | OK |
| Nigeria | MEAN | 74.01 | 74.01 | OK |
| Nigeria | MEDIAN | 74.68 | 74.68 | OK |
| Nigeria | DIFF | 0.40 | 0.40 | OK |
| Nigeria | PERCENT | 101.00 | 101.00 | OK |
| Nigeria | MODE | 0.00 | 0.00 | OK |
| Nigeria | RANK | 9.00 | 9.00 | OK |
| United Kingdom | SUM | 70.48 | 70.48 | OK |
| United Kingdom | MAX | 16.04 | 16.04 | OK |
| United Kingdom | MIN | 12.41 | 12.41 | OK |
| United Kingdom | COUNT | 5.00 | 5.00 | OK |
| United Kingdom | RANGE | 3.63 | 3.63 | OK |
| United Kingdom | MEAN | 14.10 | 14.10 | OK |
| United Kingdom | MEDIAN | 14.38 | 14.38 | OK |
| United Kingdom | DIFF | -1.41 | -1.41 | OK |
| United Kingdom | PERCENT | 91.00 | 91.00 | OK |
| United Kingdom | MODE | 0.00 | 0.00 | OK |
| United Kingdom | RANK | 4.00 | 4.00 | OK |
| United States | SUM | 54.01 | 54.01 | OK |
| United States | MAX | 11.31 | 11.31 | OK |
| United States | MIN | 10.07 | 10.07 | OK |
| United States | COUNT | 5.00 | 5.00 | OK |
| United States | RANGE | 1.24 | 1.24 | OK |
| United States | MEAN | 10.80 | 10.80 | OK |
| United States | MEDIAN | 10.93 | 10.93 | OK |
| United States | DIFF | -0.38 | -0.38 | OK |
| United States | PERCENT | 97.00 | 97.00 | OK |
| United States | MODE | 0.00 | 0.00 | OK |
| United States | RANK | 1.00 | 1.00 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based pengeluaran kesehatan out-of-pocket 2023 antar 10 negara).
- Nilai 2 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
