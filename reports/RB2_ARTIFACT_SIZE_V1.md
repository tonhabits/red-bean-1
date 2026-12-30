# Evaluasi Ukuran Artefak RB2 (B4)

- Waktu (UTC): 2026-12-30T07:17:55Z
- Commit: 4bf92a5
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_artifact_size.sh` (diukur dari berkas)
- Batas: 33 MB = 34603008 byte (33 × 1024 × 1024)

## Ringkasan

Total artefak: 807103 byte dari batas 34603008 byte (2.33%).
Sisa ruang: 33795905 byte.

## Rincian komponen

| Komponen | Byte | % batas |
|---|---:|---:|
| Biner Linux `rb1` | 495736 | 1.43% |
| Model 15 expert (.rbn + .rbn1) | 606 | 0.00% |
| Data (alias, sinonim, 13 dataset World Bank) | 21656 | 0.06% |
| Source (src/main.cpp + CMakeLists.txt) | 287467 | 0.83% |
| Vault contoh (BASE + turunan + LINK + fakta) | 1638 | 0.00% |

## Metode

- Setiap komponen diukur dengan `wc -c` atas berkas nyata; vault contoh dibangun oleh `rb1 train`,
  `rb1 vault derive`, dan satu berkas fakta.
- Batas 33 MB dipakai sebagai plafon tetap; skrip gagal (exit 1) bila total melewati plafon.
- Tidak ada angka manual di laporan; seluruh tabel dihitung ulang tiap eksekusi.
