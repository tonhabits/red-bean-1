# Format Keluaran Desimal RB1 v1 (2026-12-28)

Menutup sebagian kesenjangan "MEAN/MEDIAN truncation integer" tanpa mengubah perilaku default.
Keluaran integer tetap sama bila `--decimals` tidak diberikan.

## Antarmuka

- CLI: `rb1 ask <model> <instruksi> <nilai> [--sentence] [--decimals N]`
- CLI: `rb1 stream <model> [--decimals N]`
- CLI: `rb1 core <EXPERT> <nilai> [--decimals N]`
- HTTP: `rb1 serve <model> [--port N] [--api-key K] [--decimals N]`; body JSON boleh memuat
  `"decimals": N` untuk menimpa default server.
- Rentang `N`: 0–6. Nilai di luar rentang ditolak (`Invalid decimals (0..6)`, HTTP 400).

## Semantik

- `N = 0` (default): perilaku lama, `MEAN`/`MEDIAN` memotong ke nol.
- `N >= 1`: hasil diformat dengan tepat `N` digit desimal.
  - `MEAN`/`MEDIAN`: pembagian dihitung pada skala `10^N` dan dibulatkan ke terdekat
    (setengah menjauhi nol). Contoh: `mean 1 2 --decimals 2` → `1.50`;
    `median 1 2 --decimals 1` → `1.5`; `mean -1 -2 --decimals 2` → `-1.50`.
  - Expert lain: hasil integer diformat dengan `N` digit nol di belakang koma
    (mis. `jumlahkan 2 3 --decimals 2` → `5.00`).
  - Kalimat templat C03 memakai teks hasil yang sama
    (mis. `SENTENCE=rata-rata data 1, 2 adalah 1.50`).
- Overflow format (hasil × `10^N` di luar int64) ditolak dengan `Decimal formatting overflow`.

## Bukti

- Tes penerimaan: `tests/accept/T24.sh` — default tanpa regresi, `--decimals` pada `ask`
  (dua urutan opsi), `stream`, `core`, HTTP default/override, HTTP 400 untuk `decimals` tidak
  valid, SSE, batas 0–6, dan guard overflow.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T24 OK`; `selftest` lulus.

## Batasan

- Nilai masukan masih integer; parsing angka desimal (mis. `1.5 2.25`) belum didukung.
- Pembulatan hanya untuk keluaran; `eval` tetap membandingkan hasil integer.
