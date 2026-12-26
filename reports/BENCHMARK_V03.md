# Benchmark Sintetis RB1 v0.3

- Waktu (UTC): 2026-12-26T07:04:03Z
- Commit: 5fd6060
- Sistem: Linux x86_64
- Model: upgraded.rbn (383 byte)
- Generator: LCG seed 20261226 (deterministik)

## Tugas dikenal

```text
KNOWN total=12000 correct=12000 incorrect=0 unknown=0
```

## Penolakan dan parafrase

| Kategori | Total | Hasil | Metrik |
|---|---:|---|---|
| Instruksi tak dikenal | 10000 | 0 diterima | false acceptance = 0.000000 |
| Negasi | 2400 | 0 diterima | false acceptance = 0.000000 |
| Campuran konflik | 2000 | 0 diterima | false acceptance = 0.000000 |
| Parafrase valid (tolong/mohon/!/KAPITAL) | 2400 | 2400 benar | false rejection = 0.000000; accuracy = 1.000000 |

## Kalibrasi margin (tugas dikenal)

```text
MARGIN TOTAL CORRECT ACCURACY
1 12000 12000 1.000000
2 500 500 1.000000
UNKNOWN 0
```

## Catatan

- Suite memakai 6 expert dan 12 instruksi yang dikenal router; belum ada keluarga expert baru.
- Instruksi tak dikenal mencakup imbuhan/sinonim umum (`jumlahkanlah`, `terbesarnya`, `sum`, ...).
- Kalibrasi memakai `ROUTER_MARGIN` dari `rb1 stream`; 12.000 tugas satu token + 500 tugas pasangan sinonim yang disepakati.
- Angka dihasilkan oleh `scripts/benchmark_v03.sh`; tidak ada angka yang ditulis manual.
