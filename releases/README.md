# Rilis Red Bean 1

Rilis disusun mengikuti pola *open-weight*: source code + bobot model `.rbn` + model card + laporan.
Bukan aplikasi desktop.

| Versi | Tanggal | Status | Isi | Catatan |
|---|---|---|---|---|
| [v0.1.0](v0.1.0/README.md) | 2026-12-23 | Research artifact | `rb1-v0.1.0-base.rbn` (248 B), `rb1-v0.1.0-upgraded.rbn` (383 B), model card, laporan | RB1 "The Seed" — router + 6 expert aritmetika; bukan LLM |

Setiap rilis juga diterbitkan sebagai GitHub Release dengan tag yang sama (`v0.1.0`).

Bobot model pada v0.1.0 belum berubah sejak rilis tersebut. Pembaruan engine setelahnya (parser RBN T11, skor popcount/LUT6 T12, benchmark v0.3) ada di `main` dan bukan rilis model baru; rilis v0.2.0 menunggu peningkatan model/antarmuka yang terverifikasi.
