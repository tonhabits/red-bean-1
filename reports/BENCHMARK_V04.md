# Benchmark Sintetis RB1 v0.4

- Waktu (UTC): 2026-12-26T09:35:36Z
- Commit: 75dc2c4
- Sistem: Linux x86_64
- Model: upgraded.rbn (383 byte)
- Generator: LCG seed 20261226 (deterministik)

## Tugas dikenal

```text
KNOWN total=12000 correct=12000 incorrect=0 unknown=0
```

## Alias, parafrase, penolakan

| Kategori | Total | Hasil | Metrik |
|---|---:|---|---|
| Instruksi tak dikenal | 8600 | 0 diterima | false acceptance = 0.000000 |
| Negasi | 2400 | 0 diterima | false acceptance = 0.000000 |
| Negasi berimbuhan | 880 | 0 diterima | false acceptance = 0.000000 |
| Campuran konflik | 2000 | 0 diterima | false acceptance = 0.000000 |
| Alias/imbuhan sah | 4400 | 4400 benar | false rejection = 0.000000; accuracy = 1.000000 |
| Parafrase valid | 2400 | 2400 benar | false rejection = 0.000000; accuracy = 1.000000 |
| Parafrase + alias | 440 | 440 benar | false rejection = 0.000000; accuracy = 1.000000 |

## Kalibrasi margin (tugas dikenal)

```text
MARGIN TOTAL CORRECT ACCURACY
1 12000 12000 1.000000
2 500 500 1.000000
```

## Catatan

- Suite memakai 6 expert dan 12 instruksi kanonik; tidak menambah expert atau mengubah format RB1W1.
- 22 alias/imbuhan sah (4.400) dari normalisasi T15 + parafrase berimbuhan (440).
- Unknown 43 stem (8.600) tetap harus ditolak; negasi dan campuran tidak boleh lolos.
- Angka dihasilkan oleh `scripts/benchmark_v04.sh`; tidak ada angka yang ditulis manual.
