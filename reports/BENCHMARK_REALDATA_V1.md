# Benchmark Data Nyata RB1 v1 — agregat jumlah baris berkas repo

Tanggal: 2026-12-28. Angka masukan adalah jumlah baris nyata berkas berikut di commit ini:

- `src/main.cpp`
- `data/train.txt`
- `data/validation.txt`
- `data/upgrade_train.txt`
- `data/upgrade_validation.txt`
- `data/aliases.txt`

Nilai: `5244 30 20 18 12 11 `

Ekspektasi dihitung terpisah dengan awk; model RB1 menjalankan instruksi yang sama.

## Hasil

| Agregat | Instruksi | Ekspektasi | Hasil RB1 | Status | Kalimat |
|---|---|---|---|---|---|
| SUM | jumlahkan | 5335 | 5335 | OK | jumlah 5244+30+20+18+12+11 adalah 5335 |
| MIN | terkecil | 11 | 11 | OK | nilai terkecil dari 5244, 30, 20, 18, 12, 11 adalah 11 |
| MAX | terbesar | 5244 | 5244 | OK | nilai terbesar dari 5244, 30, 20, 18, 12, 11 adalah 5244 |
| COUNT | banyaknya | 6 | 6 | OK | banyaknya data 5244, 30, 20, 18, 12, 11 adalah 6 |
| RANGE | rentang | 5233 | 5233 | OK | rentang data 5244, 30, 20, 18, 12, 11 adalah 5233 |
| MEAN | mean | 889 | 889 | OK | rata-rata data 5244, 30, 20, 18, 12, 11 adalah 889 |
| MEDIAN | median | 19 | 19 | OK | median data 5244, 30, 20, 18, 12, 11 adalah 19 |

Lulus: 7/7

## Catatan

- Data masukan nyata (dari repo), tetapi tugasnya tetap 7 agregat aritmetika sederhana;
  bukan benchmark bahasa atau penalaran umum.
- SUM/MIN/MAX/COUNT/RANGE memakai model 6 expert hasil `train`+`upgrade`; MEAN/MEDIAN
  memakai model 5 expert baru (`data/experts_v2_*`).
