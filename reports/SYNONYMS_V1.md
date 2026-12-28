# Sinonim Terkurasi Opt-in RB1 v1 (2026-12-28)

Menambahkan mode opt-in `--synonyms` / field JSON `synonyms` untuk memetakan sinonim
terkurasi ke instruksi kanonik tanpa mengubah jaminan kosakata tertutup pada mode default
(T15 tetap lulus).

## Antarmuka

- CLI: `rb1 ask <model> <instruksi> <nilai> [--synonyms]`
- CLI: `rb1 stream <model> [--synonyms]`
- CLI: `rb1 serve <model> [--synonyms]`; body JSON boleh memuat `"synonyms": true|false`
  untuk menimpa default server.
- Bisa digabung dengan `--fuzzy`: sinonim dipetakan lebih dulu, lalu typo yang tersisa
  dicocokkan fuzzy.
- Default (tanpa `--synonyms`): perilaku lama, kata di luar kosakata/alias/imbuhan ditolak `UNKNOWN`.

## Tabel sinonim

Sumber: `data/synonyms.txt` (format `sinonim = kanonik`, hanya dipakai saat mode opt-in aktif).
Contoh pemetaan:

| Sinonim | Kanonik | Expert |
|---|---|---|
| `tambah`, `total`, `penjumlahan`, `jumlahan` | `jumlahkan` | SUM |
| `min`, `minimum`, `kecil` | `terkecil` | MIN |
| `max`, `maksimum`, `besar` | `terbesar` | MAX |
| `hitung`, `hitungan` | `banyaknya` | COUNT |
| `jarak`, `span` | `rentang` | RANGE |
| `kuadrat`, `jumlah_kuadrat` | `energi` | SQUARE_SUM |
| `kali`, `perkalian`, `hasil_kali` | `product` | PRODUCT |
| `rata`, `rerata`, `rata_rata` | `mean` | MEAN |
| `tengah`, `nilai_tengah` | `median` | MEDIAN |
| `fpb` | `gcd` | GCD |
| `kpk` | `lcm` | LCM |
| `frekuensi` | `modus` | MODE |
| `kurang`, `pengurangan` | `selisih` | DIFF |
| `rasio` | `persen` | PERCENT |
| `rank`, `ranking`, `urut` | `peringkat` | RANK |

## Semantik

- Token dinormalisasi dulu (alias + imbuhan); bila sudah ada di bobot router, dipakai langsung.
- Bila belum, dan `--synonyms` aktif, token dicocokkan ke `data/synonyms.txt` (langsung atau
  setelah pelepasan imbuhan); target hanya dipakai bila ada di bobot router.
- Bila `--fuzzy` juga aktif, token yang belum cocok dicocokkan fuzzy (Levenshtein ≥ 0,75, tunggal).
- Negasi (`jangan`, `bukan`, `tidak`, `not`) dan konflik antar-token tetap ditolak `UNKNOWN`.
- Ini **bukan** generalisasi semantik statistik: hanya tabel sinonim eksplisit yang ditinjau.

## Contoh

| Perintah | Keluaran |
|---|---|
| `tambah 2 3 9` (default) | `UNKNOWN` |
| `tambah 2 3 9 --synonyms` | `EXPERT=SUM RESULT=14` |
| `tambahnya 2 3 9 --synonyms` | `EXPERT=SUM RESULT=14` |
| `max 2 3 9 --synonyms` | `EXPERT=MAX RESULT=9` |
| `kurang 9 4 --synonyms` | `EXPERT=DIFF RESULT=5` |
| `frekuensi 2 2 3 --synonyms` | `EXPERT=MODE RESULT=2` |
| `jangan tambah 2 3 9 --synonyms` | `UNKNOWN` |
| `tambah max 2 3 9 --synonyms` | `UNKNOWN` |
| `pembagian 2 3 9 --synonyms` | `UNKNOWN` (tidak dipetakan) |
| `tambah 2 3 9 --fuzzy` | `UNKNOWN` (fuzzy saja tidak memetakan sinonim) |

## Bukti

- Tes penerimaan: `tests/accept/T27.sh` — default tetap UNKNOWN, 15 sinonim dipetakan ke expert
  benar, imbuhan, negasi/konflik/kata asing, kombinasi fuzzy, kalimat/desimal/stream, HTTP
  default/override.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T27 OK`, `T26 OK`, dan T15 tetap lulus.
- Benchmark: `bash scripts/benchmark_synonyms.sh` → `reports/BENCHMARK_SYNONYMS_V1.md`
  (15/15 sinonim dipetakan, 15/15 ditolak default, 12/12 imbuhan, 7/7 negatif ditolak,
  15/15 kanonik tetap benar).

## Batasan

- Sinonim harus ditambahkan eksplisit ke `data/synonyms.txt`; tidak ada pembelajaran atau
  generalisasi semantik otomatis.
- Opt-in: false acceptance terhadap sinonim yang tidak diinginkan hanya terjadi bila pengguna
  mengaktifkan `--synonyms`; default tetap kosakata tertutup.
- Tabel dibaca dari `data/synonyms.txt` relatif terhadap direktori kerja (seperti
  `data/aliases.txt`).
