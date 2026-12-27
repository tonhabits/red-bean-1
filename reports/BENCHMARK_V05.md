# Benchmark RB1 v0.6 — generalisasi bahasa (parafrase) untuk 11 expert

Tanggal: 2026-12-28. Sintetis deterministik; model dilatih hanya pada instruksi kanonik
(= benchmark v0.5). Kategori uji TIDAK ada di data latih.

Perintah: `bash scripts/benchmark_v06.sh`.

## Hasil per kategori

| Kategori | Benar/Total | UNKNOWN | Akurasi |
|---|---|---|---|
| holdout | 1320/1320 | 0 | 1.000000 |
| p_tolong | 1320/1320 | 0 | 1.000000 |
| p_mohon | 1320/1320 | 0 | 1.000000 |
| p_tanya | 1320/1320 | 0 | 1.000000 |
| p_upper | 1320/1320 | 0 | 1.000000 |
| p_seru | 1320/1320 | 0 | 1.000000 |
| p_imbuh | 1320/1320 | 0 | 1.000000 |
| unknown | 0/11 | 11 | 0.000000 |

| Templat benar (1 contoh/expert) | 11/11 | | |

## Catatan

- Kategori parafrase (tolong/mohon/berapakah/UPPERCASE/seru/imbuhan -lah) dan kata
  tak dikenal menguji generalisasi di luar instruksi kanonik.
- Angka di atas adalah keluaran nyata run ini; kategori dengan akurasi rendah adalah
  kesenjangan yang belum ditutup RB1.
