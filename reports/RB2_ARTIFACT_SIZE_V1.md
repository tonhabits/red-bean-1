# Evaluasi Ukuran Artefak RB2 (B4)

- Waktu (UTC): 2027-01-02T02:48:39Z
- Commit: 7a60679
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_artifact_size.sh` (diukur dari berkas)
- Batas: 33 MB = 34603008 byte (33 × 1024 × 1024)

## Ringkasan

Total artefak: 823489 byte dari batas 34603008 byte (2.38%).
Sisa ruang: 33779519 byte.

## Rincian komponen

| Komponen | Byte | % batas |
|---|---:|---:|
| Biner Linux `rb1` | 466328 | 1.35% |
| Model 15 expert (.rbn + .rbn1) | 606 | 0.00% |
| Data (alias, sinonim, 26 dataset World Bank) | 41786 | 0.12% |
| Source (src/main.cpp + CMakeLists.txt) | 313131 | 0.90% |
| Vault contoh (BASE + turunan + LINK + fakta) | 1638 | 0.00% |

## Metode

- Setiap komponen diukur dengan `wc -c` atas berkas nyata; vault contoh dibangun oleh `rb1 train`,
  `rb1 vault derive`, dan satu berkas fakta.
- Batas 33 MB dipakai sebagai plafon tetap; skrip gagal (exit 1) bila total melewati plafon.
- Tidak ada angka manual di laporan; seluruh tabel dihitung ulang tiap eksekusi.
- **Ukuran biner** mengikuti build lokal (GCC 14.2.0); biner arsip rilis CI v0.86.0 588.256 B → total 945.417 B (2,73% plafon; headroom 54.583 B ≤1 MB; lihat `reports/TINY_MODEL_BUDGET_V1.md`). Catatan koreksi OPE-20.
