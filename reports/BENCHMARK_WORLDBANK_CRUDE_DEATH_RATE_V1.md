# Benchmark Tugas Data Nyata v31 — 110 tugas Tingkat Kematian Kasar 1 desimal (World Bank 2019-2023)

Tanggal: 2027-01-02. Sumber: World Bank API `SP.DYN.CDRT.IN` 2019-2023 (lastupdated 2026-12-16),
dibulatkan ke 1 angka desimal (ROUND_HALF_UP) ke `data/worldbank_crude_death_rate_2019_2023.txt`. 10 negara x 11 tugas = 110 tugas.

Ekspektasi dihitung terpisah dengan awk (skala 10); model RB1 v3 (15 expert) menjalankan
instruksi yang sama dengan `--decimals 1` (parsing masukan desimal fixed-point).

## Ringkasan

Lulus: 110/110

## Rincian

| Negara | Tugas | Ekspektasi | Hasil RB1 | Status |
|---|---|---|---|---|
| Brazil | SUM | 37.0 | 37.0 | OK |
| Brazil | MAX | 8.4 | 8.4 | OK |
| Brazil | MIN | 6.5 | 6.5 | OK |
| Brazil | COUNT | 5.0 | 5.0 | OK |
| Brazil | RANGE | 1.9 | 1.9 | OK |
| Brazil | MEAN | 7.4 | 7.4 | OK |
| Brazil | MEDIAN | 7.5 | 7.5 | OK |
| Brazil | DIFF | 0.6 | 0.6 | OK |
| Brazil | PERCENT | 109.0 | 109.0 | OK |
| Brazil | MODE | 7.5 | 7.5 | OK |
| Brazil | RANK | 1.0 | 1.0 | OK |
| China | SUM | 36.7 | 36.7 | OK |
| China | MAX | 7.9 | 7.9 | OK |
| China | MIN | 7.1 | 7.1 | OK |
| China | COUNT | 5.0 | 5.0 | OK |
| China | RANGE | 0.8 | 0.8 | OK |
| China | MEAN | 7.3 | 7.3 | OK |
| China | MEDIAN | 7.2 | 7.2 | OK |
| China | DIFF | 0.8 | 0.8 | OK |
| China | PERCENT | 111.0 | 111.0 | OK |
| China | MODE | 7.1 | 7.1 | OK |
| China | RANK | 3.0 | 3.0 | OK |
| France | SUM | 48.1 | 48.1 | OK |
| France | MAX | 9.9 | 9.9 | OK |
| France | MIN | 9.1 | 9.1 | OK |
| France | COUNT | 5.0 | 5.0 | OK |
| France | RANGE | 0.8 | 0.8 | OK |
| France | MEAN | 9.6 | 9.6 | OK |
| France | MEDIAN | 9.8 | 9.8 | OK |
| France | DIFF | 0.3 | 0.3 | OK |
| France | PERCENT | 103.0 | 103.0 | OK |
| France | MODE | 9.9 | 9.9 | OK |
| France | RANK | 5.0 | 5.0 | OK |
| Germany | SUM | 60.6 | 60.6 | OK |
| Germany | MAX | 12.8 | 12.8 | OK |
| Germany | MIN | 11.3 | 11.3 | OK |
| Germany | COUNT | 5.0 | 5.0 | OK |
| Germany | RANGE | 1.5 | 1.5 | OK |
| Germany | MEAN | 12.1 | 12.1 | OK |
| Germany | MEDIAN | 12.3 | 12.3 | OK |
| Germany | DIFF | 1.0 | 1.0 | OK |
| Germany | PERCENT | 109.0 | 109.0 | OK |
| Germany | MODE | 12.3 | 12.3 | OK |
| Germany | RANK | 8.0 | 8.0 | OK |
| India | SUM | 36.4 | 36.4 | OK |
| India | MAX | 9.3 | 9.3 | OK |
| India | MIN | 6.6 | 6.6 | OK |
| India | COUNT | 5.0 | 5.0 | OK |
| India | RANGE | 2.7 | 2.7 | OK |
| India | MEAN | 7.3 | 7.3 | OK |
| India | MEDIAN | 6.7 | 6.7 | OK |
| India | DIFF | -0.1 | -0.1 | OK |
| India | PERCENT | 99.0 | 99.0 | OK |
| India | MODE | 6.6 | 6.6 | OK |
| India | RANK | 0.0 | 0.0 | OK |
| Indonesia | SUM | 41.4 | 41.4 | OK |
| Indonesia | MAX | 10.0 | 10.0 | OK |
| Indonesia | MIN | 7.5 | 7.5 | OK |
| Indonesia | COUNT | 5.0 | 5.0 | OK |
| Indonesia | RANGE | 2.5 | 2.5 | OK |
| Indonesia | MEAN | 8.3 | 8.3 | OK |
| Indonesia | MEDIAN | 7.6 | 7.6 | OK |
| Indonesia | DIFF | -0.1 | -0.1 | OK |
| Indonesia | PERCENT | 99.0 | 99.0 | OK |
| Indonesia | MODE | 7.5 | 7.5 | OK |
| Indonesia | RANK | 2.0 | 2.0 | OK |
| Japan | SUM | 59.9 | 59.9 | OK |
| Japan | MAX | 13.0 | 13.0 | OK |
| Japan | MIN | 11.1 | 11.1 | OK |
| Japan | COUNT | 5.0 | 5.0 | OK |
| Japan | RANGE | 1.9 | 1.9 | OK |
| Japan | MEAN | 12.0 | 12.0 | OK |
| Japan | MEDIAN | 11.7 | 11.7 | OK |
| Japan | DIFF | 1.8 | 1.8 | OK |
| Japan | PERCENT | 116.0 | 116.0 | OK |
| Japan | MODE | 0.0 | 0.0 | OK |
| Japan | RANK | 9.0 | 9.0 | OK |
| Nigeria | SUM | 61.3 | 61.3 | OK |
| Nigeria | MAX | 12.7 | 12.7 | OK |
| Nigeria | MIN | 11.7 | 11.7 | OK |
| Nigeria | COUNT | 5.0 | 5.0 | OK |
| Nigeria | RANGE | 1.0 | 1.0 | OK |
| Nigeria | MEAN | 12.3 | 12.3 | OK |
| Nigeria | MEDIAN | 12.3 | 12.3 | OK |
| Nigeria | DIFF | -1.0 | -1.0 | OK |
| Nigeria | PERCENT | 92.0 | 92.0 | OK |
| Nigeria | MODE | 0.0 | 0.0 | OK |
| Nigeria | RANK | 7.0 | 7.0 | OK |
| United Kingdom | SUM | 48.1 | 48.1 | OK |
| United Kingdom | MAX | 10.3 | 10.3 | OK |
| United Kingdom | MIN | 9.0 | 9.0 | OK |
| United Kingdom | COUNT | 5.0 | 5.0 | OK |
| United Kingdom | RANGE | 1.3 | 1.3 | OK |
| United Kingdom | MEAN | 9.6 | 9.6 | OK |
| United Kingdom | MEDIAN | 9.5 | 9.5 | OK |
| United Kingdom | DIFF | 0.5 | 0.5 | OK |
| United Kingdom | PERCENT | 106.0 | 106.0 | OK |
| United Kingdom | MODE | 9.5 | 9.5 | OK |
| United Kingdom | RANK | 6.0 | 6.0 | OK |
| United States | SUM | 48.4 | 48.4 | OK |
| United States | MAX | 10.4 | 10.4 | OK |
| United States | MIN | 8.7 | 8.7 | OK |
| United States | COUNT | 5.0 | 5.0 | OK |
| United States | RANGE | 1.7 | 1.7 | OK |
| United States | MEAN | 9.7 | 9.7 | OK |
| United States | MEDIAN | 9.8 | 9.8 | OK |
| United States | DIFF | 0.5 | 0.5 | OK |
| United States | PERCENT | 106.0 | 106.0 | OK |
| United States | MODE | 0.0 | 0.0 | OK |
| United States | RANK | 4.0 | 4.0 | OK |

## Catatan

- Data eksternal nyata (10 negara, 5 tahun); 11 tugas mencakup 7 agregat lama + DIFF, PERCENT,
  MODE, dan RANK (peringkat 0-based tingkat kematian kasar 2023 antar 10 negara).
- Nilai 1 desimal diproses tanpa pembulatan ke integer; tetap aritmetika deterministik,
  bukan benchmark penalaran atau bahasa umum.
