# Evaluasi Ukuran Artefak RB2 (B4)

- Waktu (UTC): 2026-12-31T05:58:58Z
- Commit: 798e35c
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_artifact_size.sh` (diukur dari berkas)
- Batas: 33 MB = 34603008 byte (33 × 1024 × 1024)

## Ringkasan

Total artefak: 850026 byte dari batas 34603008 byte (2.46%).
Sisa ruang: 33752982 byte.

## Rincian komponen

| Komponen | Byte | % batas |
|---|---:|---:|
| Biner Linux `rb1` | 513232 | 1.48% |
| Model 15 expert (.rbn + .rbn1) | 606 | 0.00% |
| Data (alias, sinonim, 17 dataset World Bank) | 27850 | 0.08% |
| Source (src/main.cpp + CMakeLists.txt) | 306700 | 0.89% |
| Vault contoh (BASE + turunan + LINK + fakta) | 1638 | 0.00% |

## Metode

- Setiap komponen diukur dengan `wc -c` atas berkas nyata; vault contoh dibangun oleh `rb1 train`,
  `rb1 vault derive`, dan satu berkas fakta.
- Batas 33 MB dipakai sebagai plafon tetap; skrip gagal (exit 1) bila total melewati plafon.
- Tidak ada angka manual di laporan; seluruh tabel dihitung ulang tiap eksekusi.
