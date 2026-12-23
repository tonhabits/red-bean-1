# Benchmark Sintetis RB1 v0.2

- Waktu (UTC): 2026-12-23T17:15:25Z
- Commit: e6fb68c
- Sistem: MINGW64_NT-10.0-22621 x86_64
- Model: `reports/local/bench/models/upgraded.rbn` (383 byte)
- Generator: `scripts/benchmark.sh` (LCG seed 20261223, deterministik)

## Tugas dikenal (12 instruksi × 1.000 contoh acak = 12.000)

| Metrik | Nilai |
|---|---:|
| Total | 12000 |
| Correct | 12000 |
| Incorrect | 0 |
| Unknown | 0 |
| Accuracy | 1.000000 |
| Coverage | 1.000000 |

## Penolakan dan parafrase

| Kategori | Total | Hasil | Metrik |
|---|---:|---|---|
| Instruksi tak dikenal | 1000 | 0 diterima | false acceptance = 0.000000 |
| Negasi | 1200 | 0 diterima | false acceptance = 0.000000 |
| Campuran konflik | 1000 | 0 diterima | false acceptance = 0.000000 |
| Parafrase valid (tolong/mohon/!/KAPITAL) | 1200 | 1200 benar | false rejection = 0.000000; accuracy = 1.000000 |

## Catatan

- Benchmark ini sintetis dan hanya menguji 12 instruksi yang dikenal router; ia mengukur konsistensi numerik dan perilaku penolakan, bukan pemahaman bahasa umum.
- Kosakata di luar data latih tetap `UNKNOWN`; tidak ada sinonim/imbuhan yang dikenali.
- Angka dihasilkan oleh `scripts/benchmark.sh`; tidak ada angka yang ditulis manual.
