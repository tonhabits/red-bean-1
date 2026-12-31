# Evaluasi Ukuran Artefak RB2 (B4)

- Waktu (UTC): 2026-12-31T00:01:39Z
- Commit: d926741
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_artifact_size.sh` (diukur dari berkas)
- Batas: 33 MB = 34603008 byte (33 × 1024 × 1024)

## Ringkasan

Total artefak: 842843 byte dari batas 34603008 byte (2.44%).
Sisa ruang: 33760165 byte.

## Rincian komponen

| Komponen | Byte | % batas |
|---|---:|---:|
| Biner Linux `rb1` | 513392 | 1.48% |
| Model 15 expert (.rbn + .rbn1) | 606 | 0.00% |
| Data (alias, sinonim, 15 dataset World Bank) | 24889 | 0.07% |
| Source (src/main.cpp + CMakeLists.txt) | 302318 | 0.87% |
| Vault contoh (BASE + turunan + LINK + fakta) | 1638 | 0.00% |

## Metode

- Setiap komponen diukur dengan `wc -c` atas berkas nyata; vault contoh dibangun oleh `rb1 train`,
  `rb1 vault derive`, dan satu berkas fakta.
- Batas 33 MB dipakai sebagai plafon tetap; skrip gagal (exit 1) bila total melewati plafon.
- Tidak ada angka manual di laporan; seluruh tabel dihitung ulang tiap eksekusi.
