# Pencocokan Fuzzy Opt-in RB1 v1 (2026-12-28)

Menambahkan mode opt-in `--fuzzy` untuk mengoreksi **typo** kata instruksi tanpa mengubah
jaminan kosakata tertutup pada mode default (T15 tetap lulus).

## Antarmuka

- CLI: `rb1 ask <model> <instruksi> <nilai> [--fuzzy]`
- CLI: `rb1 stream <model> [--fuzzy]`
- CLI: `rb1 serve <model> [--fuzzy]`; body JSON boleh memuat `"fuzzy": true|false` untuk
  menimpa default server.
- Default (tanpa `--fuzzy`): perilaku lama, kata di luar kosakata/alias/imbuhan ditolak `UNKNOWN`.

## Semantik

- Token yang tidak dikenal dinormalisasi dulu (alias + imbuhan); bila tetap tidak ada di bobot
  router, token dibandingkan dengan semua token bobot dan alias memakai kemiripan
  `1 - jarak_Levenshtein / panjang_maks` (skala integer 0–10000).
- Token dipetakan hanya bila skor terbaik `>= 7500` (≈ 0,75) dan **tunggal** (tidak seri).
- Negasi (`jangan`, `bukan`, `tidak`, `not`), konflik antar-token, dan kata asing yang tidak
  mirip tetap ditolak `UNKNOWN`.
- Hanya menangani typo (jarak edit kecil), bukan sinonim semantik; `tambah`/`total` tetap
  `UNKNOWN` pada mode fuzzy.

## Contoh

| Perintah (`--fuzzy`) | Keluaran |
|---|---|
| `jumlahan 2 3 9` | `EXPERT=SUM RESULT=14` |
| `terbesarr 2 3 9` | `EXPERT=MAX RESULT=9` |
| `banyaknye 2 3 9` | `EXPERT=COUNT RESULT=3` |
| `energii 2 3 9` | `EXPERT=SQUARE_SUM RESULT=94` |
| `moduss 2 2 3` | `EXPERT=MODE RESULT=2` |
| `selisihh 9 4` | `EXPERT=DIFF RESULT=5` |
| `persenn 1 4` | `EXPERT=PERCENT RESULT=25` |
| `peringkatt 30 10 20 40` | `EXPERT=RANK RESULT=2` |
| `jangan jumlahan 2 3 9` | `UNKNOWN` |
| `jumlahan terbesarr 2 3 9` | `UNKNOWN` |
| `tambah 2 3 9` | `UNKNOWN` (sinonim, bukan typo) |

## Bukti

- Tes penerimaan: `tests/accept/T26.sh` — default tetap UNKNOWN, 15 typo dipetakan ke expert
  yang benar, kalimat/desimal/stream, negasi/konflik/kata asing, HTTP default/override.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T26 OK` dan T15 tetap lulus.
- Benchmark: `bash scripts/benchmark_fuzzy.sh` → `reports/BENCHMARK_FUZZY_V1.md` (15/15 typo
  dikoreksi, 15/15 ditolak default, 10/10 negatif ditolak, 15/15 kanonik tetap benar).

## Batasan

- Opt-in: false acceptance terhadap typo yang mirip kata dikenal memang disengaja (mis.
  `banyaknye` → COUNT), karena itu tidak aktif secara default.
- Tidak menangani sinonim baru atau generalisasi semantik; itu tetap membutuhkan representasi
  berbeda (embedding) di tahap berikutnya.
- Biaya pencocokan O(jumlah_token × panjang²) per token tak dikenal; model kecil saat ini aman.
