# Benchmark Tugas Data Nyata v17 — 110 tugas Penggunaan Energi 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-31. Sumber: World Bank API `EG.USE.PCAP.KG.OE` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_energy_use_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 7161.1 | 7161.1 | OK |
| Brazil | MAX | 1495.2 | 1495.2 | OK |
| Brazil | MIN | 1379.2 | 1379.2 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 116.0 | 116.0 | OK |
| Brazil | MEAN | 1432.2 | 1432.2 | OK |
| Brazil | MEDIAN | 1430.4 | 1430.4 | OK |
| Brazil | DIFF | 79.4 | 79.4 | OK |
| Brazil | PERCENT | 106.0 | 106.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 3.0 | 3.0 | OK |
| China | SUM | 13035.8 | 13035.8 | OK |
| China | MAX | 2858.7 | 2858.7 | OK |
| China | MIN | 2399.5 | 2399.5 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 459.2 | 459.2 | OK |
| China | MEAN | 2607.2 | 2607.2 | OK |
| China | MEDIAN | 2631.0 | 2631.0 | OK |
| China | DIFF | 459.2 | 459.2 | OK |
| China | PERCENT | 119.0 | 119.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 5.0 | 5.0 | OK |
| Germany | SUM | 16575.9 | 16575.9 | OK |
| Germany | MAX | 3570.9 | 3570.9 | OK |
| Germany | MIN | 2927.8 | 2927.8 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 643.1 | 643.1 | OK |
| Germany | MEAN | 3315.2 | 3315.2 | OK |
| Germany | MEDIAN | 3349.2 | 3349.2 | OK |
| Germany | DIFF | -643.1 | -643.1 | OK |
| Germany | PERCENT | 82.0 | 82.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 6.0 | 6.0 | OK |
| France | SUM | 16536.2 | 16536.2 | OK |
| France | MAX | 3604.8 | 3604.8 | OK |
| France | MIN | 3098.0 | 3098.0 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 506.8 | 506.8 | OK |
| France | MEAN | 3307.2 | 3307.2 | OK |
| France | MEDIAN | 3229.8 | 3229.8 | OK |
| France | DIFF | -472.4 | -472.4 | OK |
| France | PERCENT | 87.0 | 87.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 8.0 | 8.0 | OK |
| United Kingdom | SUM | 11589.9 | 11589.9 | OK |
| United Kingdom | MAX | 2516.1 | 2516.1 | OK |
| United Kingdom | MIN | 2129.2 | 2129.2 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 386.9 | 386.9 | OK |
| United Kingdom | MEAN | 2318.0 | 2318.0 | OK |
| United Kingdom | MEDIAN | 2317.5 | 2317.5 | OK |
| United Kingdom | DIFF | -386.9 | -386.9 | OK |
| United Kingdom | PERCENT | 85.0 | 85.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 4.0 | 4.0 | OK |
| Indonesia | SUM | 4572.0 | 4572.0 | OK |
| Indonesia | MAX | 991.8 | 991.8 | OK |
| Indonesia | MIN | 850.0 | 850.0 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 141.8 | 141.8 | OK |
| Indonesia | MEAN | 914.4 | 914.4 | OK |
| Indonesia | MEDIAN | 904.4 | 904.4 | OK |
| Indonesia | DIFF | 141.8 | 141.8 | OK |
| Indonesia | PERCENT | 117.0 | 117.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 2.0 | 2.0 | OK |
| India | SUM | 3459.5 | 3459.5 | OK |
| India | MAX | 764.8 | 764.8 | OK |
| India | MIN | 627.9 | 627.9 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 136.9 | 136.9 | OK |
| India | MEAN | 691.9 | 691.9 | OK |
| India | MEDIAN | 677.2 | 677.2 | OK |
| India | DIFF | 101.1 | 101.1 | OK |
| India | PERCENT | 115.0 | 115.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 1.0 | 1.0 | OK |
| Japan | SUM | 15675.5 | 15675.5 | OK |
| Japan | MAX | 3261.6 | 3261.6 | OK |
| Japan | MIN | 3039.4 | 3039.4 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 222.2 | 222.2 | OK |
| Japan | MEAN | 3135.1 | 3135.1 | OK |
| Japan | MEDIAN | 3131.3 | 3131.3 | OK |
| Japan | DIFF | -222.2 | -222.2 | OK |
| Japan | PERCENT | 93.0 | 93.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 7.0 | 7.0 | OK |
| Nigeria | SUM | 1644.7 | 1644.7 | OK |
| Nigeria | MAX | 334.3 | 334.3 | OK |
| Nigeria | MIN | 320.9 | 320.9 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 13.4 | 13.4 | OK |
| Nigeria | MEAN | 328.9 | 328.9 | OK |
| Nigeria | MEDIAN | 331.1 | 331.1 | OK |
| Nigeria | DIFF | -10.2 | -10.2 | OK |
| Nigeria | PERCENT | 97.0 | 97.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 0.0 | 0.0 | OK |
| United States | SUM | 32165.5 | 32165.5 | OK |
| United States | MAX | 6700.9 | 6700.9 | OK |
| United States | MIN | 6141.6 | 6141.6 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 559.3 | 559.3 | OK |
| United States | MEAN | 6433.1 | 6433.1 | OK |
| United States | MEDIAN | 6445.9 | 6445.9 | OK |
| United States | DIFF | -336.0 | -336.0 | OK |
| United States | PERCENT | 95.0 | 95.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 9.0 | 9.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based penggunaan energi 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
