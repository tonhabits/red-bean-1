# Benchmark Tugas Data Nyata v13 — 110 tugas Luas Hutan 1 desimal (World Bank 2019-2023)

Tanggal: 2026-12-30. Sumber: World Bank API `AG.LND.FRST.K2` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal ke `data/worldbank_forest_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 24949265.2 | 24949265.2 | OK |
| Brazil | MAX | 5049952.9 | 5049952.9 | OK |
| Brazil | MIN | 4925987.4 | 4925987.4 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 123965.5 | 123965.5 | OK |
| Brazil | MEAN | 4989853.0 | 4989853.0 | OK |
| Brazil | MEDIAN | 4991108.3 | 4991108.3 | OK |
| Brazil | DIFF | -123965.5 | -123965.5 | OK |
| Brazil | PERCENT | 98.0 | 98.0 | OK |
| Brazil | MODE | 0.0 | 0.0 | OK |
| Brazil | RANK | 9.0 | 9.0 | OK |
| China | SUM | 11033952.5 | 11033952.5 | OK |
| China | MAX | 2239310.0 | 2239310.0 | OK |
| China | MIN | 2173372.5 | 2173372.5 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 65937.5 | 65937.5 | OK |
| China | MEAN | 2206790.5 | 2206790.5 | OK |
| China | MEDIAN | 2207090.0 | 2207090.0 | OK |
| China | DIFF | 65937.5 | 65937.5 | OK |
| China | PERCENT | 103.0 | 103.0 | OK |
| China | MODE | 0.0 | 0.0 | OK |
| China | RANK | 7.0 | 7.0 | OK |
| Germany | SUM | 573110.0 | 573110.0 | OK |
| Germany | MAX | 114718.0 | 114718.0 | OK |
| Germany | MIN | 114526.0 | 114526.0 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 192.0 | 192.0 | OK |
| Germany | MEAN | 114622.0 | 114622.0 | OK |
| Germany | MEDIAN | 114622.0 | 114622.0 | OK |
| Germany | DIFF | 192.0 | 192.0 | OK |
| Germany | PERCENT | 100.0 | 100.0 | OK |
| Germany | MODE | 0.0 | 0.0 | OK |
| Germany | RANK | 1.0 | 1.0 | OK |
| France | SUM | 871740.0 | 871740.0 | OK |
| France | MAX | 176162.0 | 176162.0 | OK |
| France | MIN | 172456.0 | 172456.0 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 3706.0 | 3706.0 | OK |
| France | MEAN | 174348.0 | 174348.0 | OK |
| France | MEDIAN | 174374.0 | 174374.0 | OK |
| France | DIFF | 3706.0 | 3706.0 | OK |
| France | PERCENT | 102.0 | 102.0 | OK |
| France | MODE | 0.0 | 0.0 | OK |
| France | RANK | 3.0 | 3.0 | OK |
| United Kingdom | SUM | 161386.0 | 161386.0 | OK |
| United Kingdom | MAX | 32528.0 | 32528.0 | OK |
| United Kingdom | MIN | 32030.0 | 32030.0 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 498.0 | 498.0 | OK |
| United Kingdom | MEAN | 32277.2 | 32277.2 | OK |
| United Kingdom | MEDIAN | 32276.0 | 32276.0 | OK |
| United Kingdom | DIFF | 498.0 | 498.0 | OK |
| United Kingdom | PERCENT | 102.0 | 102.0 | OK |
| United Kingdom | MODE | 0.0 | 0.0 | OK |
| United Kingdom | RANK | 0.0 | 0.0 | OK |
| Indonesia | SUM | 4781915.8 | 4781915.8 | OK |
| Indonesia | MAX | 958063.4 | 958063.4 | OK |
| Indonesia | MIN | 954551.0 | 954551.0 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 3512.4 | 3512.4 | OK |
| Indonesia | MEAN | 956383.2 | 956383.2 | OK |
| Indonesia | MEDIAN | 956433.8 | 956433.8 | OK |
| Indonesia | DIFF | 3512.4 | 3512.4 | OK |
| Indonesia | PERCENT | 100.0 | 100.0 | OK |
| Indonesia | MODE | 0.0 | 0.0 | OK |
| Indonesia | RANK | 6.0 | 6.0 | OK |
| India | SUM | 3617648.0 | 3617648.0 | OK |
| India | MAX | 725670.0 | 725670.0 | OK |
| India | MIN | 720128.0 | 720128.0 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 5542.0 | 5542.0 | OK |
| India | MEAN | 723529.6 | 723529.6 | OK |
| India | MEDIAN | 723950.0 | 723950.0 | OK |
| India | DIFF | 5542.0 | 5542.0 | OK |
| India | PERCENT | 101.0 | 101.0 | OK |
| India | MODE | 0.0 | 0.0 | OK |
| India | RANK | 5.0 | 5.0 | OK |
| Japan | SUM | 1245868.0 | 1245868.0 | OK |
| Japan | MAX | 249240.0 | 249240.0 | OK |
| Japan | MIN | 249124.0 | 249124.0 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 116.0 | 116.0 | OK |
| Japan | MEAN | 249173.6 | 249173.6 | OK |
| Japan | MEDIAN | 249168.0 | 249168.0 | OK |
| Japan | DIFF | -116.0 | -116.0 | OK |
| Japan | PERCENT | 100.0 | 100.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 4.0 | 4.0 | OK |
| Nigeria | SUM | 881874.4 | 881874.4 | OK |
| Nigeria | MAX | 178912.5 | 178912.5 | OK |
| Nigeria | MIN | 173837.2 | 173837.2 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 5075.3 | 5075.3 | OK |
| Nigeria | MEAN | 176374.9 | 176374.9 | OK |
| Nigeria | MEDIAN | 176374.9 | 176374.9 | OK |
| Nigeria | DIFF | -5075.3 | -5075.3 | OK |
| Nigeria | PERCENT | 97.0 | 97.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 2.0 | 2.0 | OK |
| United States | SUM | 15460110.0 | 15460110.0 | OK |
| United States | MAX | 3094230.0 | 3094230.0 | OK |
| United States | MIN | 3090390.0 | 3090390.0 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 3840.0 | 3840.0 | OK |
| United States | MEAN | 3092022.0 | 3092022.0 | OK |
| United States | MEDIAN | 3091830.0 | 3091830.0 | OK |
| United States | DIFF | -3840.0 | -3840.0 | OK |
| United States | PERCENT | 100.0 | 100.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 8.0 | 8.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based luas hutan 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
