# C05 — Hasil negatif: backoff kemiripan trigram karakter (2026-12-28)

Keputusan issue #30 (auto-approve opsi 1) diminta menguji generalisasi kata instruksi baru tanpa
menaikkan false acceptance. Eksperimen: token yang tidak ada di bobot router dipetakan ke token
terdekat memakai Jaccard trigram karakter (ambang 0.6, tie-break map order) pada saat inferensi
saja, sehingga format model dan artefak tidak berubah.

## Hasil

- `bash scripts/verify.sh` → **GAGAL T15**: `'banyaknye'` (kata uji negatif yang harus `UNKNOWN`)
  diterima sebagai `EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1`.
- Penyebab: ambang kemiripan 0.6 tetap meloloskan ejaan salah dari kata yang dikenal; set negatif
  T15 (`banyaknye`, `hitungan`, dst.) dirancang untuk ditolak.
- Perubahan kode dibatalkan; tidak ada PR kode untuk percobaan ini.

## Kesimpulan

Opsi 1 bertabrakan dengan jaminan yang sudah diuji (T15 menuntut kata tak dikenal ditolak). Naikkan
ambang → kata baru tetap ditolak (tidak ada generalisasi); turunkan/pertahankan 0.6 → false
acceptance. Karena itu opsi 1 ditolak berbasis bukti, dan RB1 tetap memakai kosakata tertutup
(opsi 3) dengan alias/imbuhan eksplisit (T15).

## Tindak lanjut

- Catat sebagai batasan RB1: generalisasi semantik kata instruksi baru butuh model/representasi
  berbeda (mis. embedding) di tahap berikutnya.
- Verifikasi ulang setelah revert: `verify.sh` kembali `VERIFIKASI LULUS` (dicatat di ledger).
