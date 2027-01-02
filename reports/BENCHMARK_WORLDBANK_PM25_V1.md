# Benchmark Tugas Data Nyata v23 — 110 tugas PM2.5 Polusi Udara 1 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `EN.ATM.PM25.MC.M3` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal (ROUND_HALF_UP) ke `data/worldbank_pm25_air_pollution_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 69.5 | 69.5 | OK |
| Brazil | MAX | 14.9 | 14.9 | OK |
| Brazil | MIN | 13.4 | 13.4 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 1.5 | 1.5 | OK |
| Brazil | MEAN | 13.9 | 13.9 | OK |
| Brazil | MEDIAN | 13.7 | 13.7 | OK |
| Brazil | DIFF | -0.4 | -0.4 | OK |
| Brazil | PERCENT | 97.0 | 97.0 | OK |
| Brazil | MODE | 13.7 | 13.7 | OK |
| Brazil | RANK | 5.0 | 5.0 | OK |
| China | SUM | 166.7 | 166.7 | OK |
| China | MAX | 37.2 | 37.2 | OK |
| China | MIN | 31.9 | 31.9 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 5.3 | 5.3 | OK |
| China | MEAN | 33.3 | 33.3 | OK |
| China | MEDIAN | 32.0 | 32.0 | OK |
| China | DIFF | -5.2 | -5.2 | OK |
| China | PERCENT | 86.0 | 86.0 | OK |
| China | MODE | 31.9 | 31.9 | OK |
| China | RANK | 7.0 | 7.0 | OK |
| France | SUM | 46.7 | 46.7 | OK |
| France | MAX | 10.4 | 10.4 | OK |
| France | MIN | 8.2 | 8.2 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 2.2 | 2.2 | OK |
| France | MEAN | 9.3 | 9.3 | OK |
| France | MEDIAN | 9.4 | 9.4 | OK |
| France | DIFF | -1.2 | -1.2 | OK |
| France | PERCENT | 87.0 | 87.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 1.0 | 1.0 | OK |
| Germany | SUM | 47.4 | 47.4 | OK |
| Germany | MAX | 10.0 | 10.0 | OK |
| Germany | MIN | 8.8 | 8.8 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 1.2 | 1.2 | OK |
| Germany | MEAN | 9.5 | 9.5 | OK |
| Germany | MEDIAN | 9.6 | 9.6 | OK |
| Germany | DIFF | -1.2 | -1.2 | OK |
| Germany | PERCENT | 88.0 | 88.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 2.0 | 2.0 | OK |
| India | SUM | 266.2 | 266.2 | OK |
| India | MAX | 55.6 | 55.6 | OK |
| India | MIN | 50.7 | 50.7 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 4.9 | 4.9 | OK |
| India | MEAN | 53.2 | 53.2 | OK |
| India | MEDIAN | 53.6 | 53.6 | OK |
| India | DIFF | 0.5 | 0.5 | OK |
| India | PERCENT | 101.0 | 101.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 8.0 | 8.0 | OK |
| Indonesia | SUM | 103.5 | 103.5 | OK |
| Indonesia | MAX | 24.0 | 24.0 | OK |
| Indonesia | MIN | 18.9 | 18.9 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 5.1 | 5.1 | OK |
| Indonesia | MEAN | 20.7 | 20.7 | OK |
| Indonesia | MEDIAN | 20.0 | 20.0 | OK |
| Indonesia | DIFF | -3.2 | -3.2 | OK |
| Indonesia | PERCENT | 87.0 | 87.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 6.0 | 6.0 | OK |
| Japan | SUM | 58.6 | 58.6 | OK |
| Japan | MAX | 12.4 | 12.4 | OK |
| Japan | MIN | 11.2 | 11.2 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 1.2 | 1.2 | OK |
| Japan | MEAN | 11.7 | 11.7 | OK |
| Japan | MEDIAN | 11.5 | 11.5 | OK |
| Japan | DIFF | -0.5 | -0.5 | OK |
| Japan | PERCENT | 96.0 | 96.0 | OK |
| Japan | MODE | 11.5 | 11.5 | OK |
| Japan | RANK | 4.0 | 4.0 | OK |
| Nigeria | SUM | 320.0 | 320.0 | OK |
| Nigeria | MAX | 70.6 | 70.6 | OK |
| Nigeria | MIN | 56.2 | 56.2 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 14.4 | 14.4 | OK |
| Nigeria | MEAN | 64.0 | 64.0 | OK |
| Nigeria | MEDIAN | 63.8 | 63.8 | OK |
| Nigeria | DIFF | 9.5 | 9.5 | OK |
| Nigeria | PERCENT | 117.0 | 117.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 9.0 | 9.0 | OK |
| United Kingdom | SUM | 49.3 | 49.3 | OK |
| United Kingdom | MAX | 10.3 | 10.3 | OK |
| United Kingdom | MIN | 9.5 | 9.5 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 0.8 | 0.8 | OK |
| United Kingdom | MEAN | 9.9 | 9.9 | OK |
| United Kingdom | MEDIAN | 10.0 | 10.0 | OK |
| United Kingdom | DIFF | -0.8 | -0.8 | OK |
| United Kingdom | PERCENT | 92.0 | 92.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 3.0 | 3.0 | OK |
| United States | SUM | 37.6 | 37.6 | OK |
| United States | MAX | 8.2 | 8.2 | OK |
| United States | MIN | 7.0 | 7.0 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 1.2 | 1.2 | OK |
| United States | MEAN | 7.5 | 7.5 | OK |
| United States | MEDIAN | 7.4 | 7.4 | OK |
| United States | DIFF | -0.3 | -0.3 | OK |
| United States | PERCENT | 96.0 | 96.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 0.0 | 0.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based paparan PM2.5 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
