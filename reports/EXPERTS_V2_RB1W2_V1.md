# C01 + C02 — Format RB1W2 dan 5 Expert Baru (T19)

Tanggal: 2026-12-28. Keputusan owner (auto-approve di issue #13/#14): `RB1W2` (indeks 4 bit per
sisi, `RbnReader` tetap membaca `RB1W1`) dan tambah PRODUCT, MEAN, MEDIAN, GCD, LCM (total 11
expert).

## Perubahan

- `EXPERT_COUNT` 6 → 11; `EXPERT_NAMES` + `PRODUCT`, `MEAN`, `MEDIAN`, `GCD`, `LCM`.
- `execute()`: PRODUCT (dengan cek overflow), MEAN (pembagian integer), MEDIAN (nilai tengah,
  rata-rata dua tengah untuk genap), GCD (mutlak), LCM (mutlak; 0 bila ada 0) dengan cek overflow.
- Format biner baru `RB1W2`: header sama (`magic 5B`, `count u16 LE`, `experts u8`), kode per fitur
  1 byte = 4 bit positif | 4 bit negatif, sentinel 15.
- `RbnReader` menerima `RB1W1` (3 bit/sisi, 6 expert, `VERSION=1`) dan `RB1W2`
  (`VERSION=2`), dengan pesan galat menyebut format sesuai magic.
- `pack` menulis `PROFILE=RB1W2`; `unpack` tetap `RB1_ROUTER_LAB_V1`.

## Verifikasi (Instabox `tesoci`, g++ 14.2.0, CMake 3.31.6)

`bash scripts/verify.sh` → `LULUS T07 T08 T11 T12 T13 T14 T15 T17`, `T19 OK`, `VERIFIKASI LULUS`;
`ctest` 1/1.

- `data/experts_v2_train.txt` (10 contoh) + `data/experts_v2_validation.txt` (5 contoh):
  `DISCOVERED product -> PRODUCT`, `mean -> MEAN`, `median -> MEDIAN`, `gcd -> GCD`, `lcm -> LCM`;
  `TRAINING_CONVERGED 2 epochs`; eval hold-out `TOTAL=5 CORRECT=5 UNKNOWN=0 ACCURACY=1`.
- `ask` pada model terlatih: `product 3 4 5` → `PRODUCT RESULT=60`, `mean 6 10` → `8`,
  `median 9 1 4` → `4`, `gcd 8 12 20` → `4`, `lcm 6 8` → `24`.
- Pack/unpack 11 expert: byte-identik dengan teks, `pack` ulang byte-identik (deterministik),
  `rbn` → `PROFILE=RB1W2 VERSION=2 VALID=1`.
- Kompatibilitas mudur: berkas `RB1W1` buatan tangan (6 expert, 3 bit) tetap `PROFILE=RB1W1
  VERSION=1 VALID=1` dan `ask` menghasilkan `EXPERT=SUM RESULT=9`.
- Indeks expert 11 (di luar `EXPERT_COUNT`, bukan sentinel) ditolak: `Invalid RB1W2 positive expert`.
- Ukuran model lama (6 expert) di CI: teks `248 B` → `RB1W2 75 B`; hasil upgrade `383 B` → `113 B`
  (setara `RB1W1` lama karena kode tetap 1 byte/fitur; ruang 4 bit yang dipakai untuk expert >6).

## Batasan

- Hanya 5 contoh validasi per expert baru; dataset sintetis kecil, belum benchmark AA/Epoch-style.
- MEAN/MEDIAN memakai pembagian integer (pemotongan ke nol).
- Family expert bersifat deterministik dan hanya untuk label yang dilatih; bukan bahasa umum.
- `scripts/pack_weights.mjs` (prototipe Node) masih menulis `RB1W1`; tidak dipakai CI.

## Berikutnya

C03 generator templat terstruktur, lalu benchmark v0.5 dengan 11 expert.
