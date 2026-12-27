# Benchmark RB1 v0.5 — 11 expert, RB1W2, templat C03

Tanggal: 2026-12-28. Sintetis deterministik (tanpa dependensi eksternal).
Perintah: `bash scripts/benchmark_v05.sh`.

## Dataset

- Latih: 2088 baris (11 expert x 200; hasil unik per baris, seed 20261228).
- Validasi internal saat train: 616 baris.
- Hold-out: 1320 baris (seed 90210).

## Hasil

| Metrik | Nilai |
|---|---|
| Latih konvergen | 2 epoch |
| Hold-out benar/total | 1320/1320 |
| Hold-out UNKNOWN | 0 |
| Akurasi hold-out (teks) | 1 |
| Akurasi hold-out (RB1W2) | 1 (1320/1320) |
| Profil biner | RB1W2 |
| Ukuran teks / biner | 350 B / 100 B |
| Templat benar (1 contoh/expert) | 11/11 |
| Instruksi tak dikenal -> UNKNOWN | 5/5 |

## Catatan

- Dataset sintetis kecil dan dibatasi angka kecil untuk PRODUCT/LCM; bukan bukti bahasa umum.
- Angka di atas berasal dari keluaran nyata run ini; jalankan ulang skrip untuk reproduksi.
