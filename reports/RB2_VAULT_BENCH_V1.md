# Benchmark Vault Relatif RB2 v1 (slice B3)

- Waktu (UTC): 2026-12-29T06:09:09Z
- Commit: 82b8272
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_rb2_vault.sh` (tanpa angka manual)

## Skenario

- Model dasar dilatih dari `data/train.txt` + `data/validation.txt`.
- Vault berisi `BASE base.rbn`; fakta turunan `data/upgrade_train.txt` + `data/upgrade_validation.txt`
  dikuatkan lewat `rb1 vault derive` menjadi `LINK derived.rbn SUM <bytes>`.

## Hasil

| Metrik | Base | Derived |
|---|---:|---:|
| Akurasi pada validasi dasar (data/validation.txt) | 12/12 | 12/12 |
| Akurasi pada validasi fakta turunan (data/upgrade_validation.txt) | 6/11 (UNKNOWN=5) | 11/11 |

## Ukuran artefak

| Artefak | Ukuran |
|---|---:|
| `base.rbn` | 248 B |
| `derived.rbn` | 383 B |
| `vault.idx` (sebelum derive) | 24 B |
| `vault.idx` (sesudah derive) | 49 B |
| Total byte vault (`total_bytes`) | 631 B |
| Jumlah LINK | 1 |

## Determinisme

- Derivasi kedua dengan input sama byte-identik: 1 (1 = ya).

## Catatan

- Penguatan data menaikkan akurasi pada fakta turunan dari 6/11 menjadi 11/11 tanpa menurunkan retensi pada validasi dasar (12/12).
- Biaya ukuran: vault menyimpan base + derived (631 B) ditambah indeks 49 B; bukan klaim batas 33 MB.
- Dataset kecil (30/20/18/12 baris); angka ini bukti mekanisme, bukan generalisasi skala besar.
