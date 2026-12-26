# RB1 Affix & Alias v1 — Normalisasi Imbuhan dan Tabel Alias (T15)

- Waktu (UTC): 2026-12-26
- Sistem: Instabox `tesoci`, Linux x86_64, g++ 14.2.0, CMake 3.31.6
- Commit kode: `d18048c`
- Berkas: `src/main.cpp`, `data/aliases.txt`, `tests/accept/T15.sh`, `scripts/benchmark_v03.sh`

## 1. Perubahan

- `Router::token_features` menormalisasi token instruksi sebelum routing (tidak menambah expert
  atau mengubah bobot/format `RB1W1`):
  - tabel alias `data/aliases.txt` (`alias = kanonik`): `menjumlahkan`, `dijumlahkan` → `jumlahkan`;
    `tertinggi` → `terbesar`; `terendah` → `terkecil`; `banyak` → `banyaknya`; `range` → `rentang`;
    `pixel` → `piksel`; `energy` → `energi`;
  - normalisasi imbuhan struktural: prefiks `me/ men/ meng/ mem/ di/ ber/ pe` dan sufiks
    `kanlah/ kan/ lah/ nya/ i/ an` ke fitur kanonik, hanya bila kandidat tunggal dan fitur
    tersebut ada di bobot model (ambigu → tetap `UNKNOWN`).
  - negasi (`jangan`/`bukan`/`tidak`/`not`) diperiksa pada token mentah sebelum normalisasi,
    sehingga `jangan jumlahkanlah` tetap `UNKNOWN`.
- Konsekuensi: 7 stem yang sebelumnya `UNKNOWN` kini diterima: `jumlahkanlah`, `terbesarnya`,
  `terkecilnya`, `rentangan`, `energinya`, `pikselnya`, `minimumnya` (1.400 contoh di benchmark).
  Benchmark v0.2 tidak berubah (0 false acceptance). Benchmark v0.3 memindahkan 7 stem tersebut
  dari kategori unknown (50 → 43 stem, 8.600) ke kategori baru **Alias/imbuhan sah** (1.400).

## 2. Hasil verifikasi (Instabox `tesoci`)

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`–`LULUS T15`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **225.360 byte** (T14: 211.088 byte; +14.272 byte) |
| `bash scripts/benchmark.sh` (v0.2) | 12.000/12.000 benar; 0 false acceptance (unknown/negasi/campuran); 1.200/1.200 parafrase benar |
| `bash scripts/benchmark_v03.sh` (v0.3) | dikenal 12.000/12.000; unknown 8.600 → 0 accepted; negasi 2.400 → 0; campuran 2.000 → 0; parafrase 2.400 → 2.400 benar; alias 1.400 → 1.400 benar; kalibrasi margin 1 & 2 accuracy 1,0 |

### Probe `ask` (input `2 3 9`, model upgraded)

| Instruksi | Keluaran |
|---|---|
| `jumlahkanlah`, `menjumlahkan`, `dijumlahkan`, `pikselnya`, `pixel` | `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` |
| `terbesarnya`, `tertinggi` | `EXPERT=MAX RESULT=9 ROUTER_MARGIN=1` |
| `terkecilnya`, `terendah`, `minimumnya` | `EXPERT=MIN RESULT=2 ROUTER_MARGIN=1` |
| `banyak` | `EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1` |
| `rentangan`, `range` | `EXPERT=RANGE RESULT=7 ROUTER_MARGIN=1` |
| `energinya`, `energy` | `EXPERT=SQUARE_SUM RESULT=94 ROUTER_MARGIN=1` |
| `jangan jumlahkanlah`, `tidak terbesarnya`, `bukan terkecilnya`, `not tertinggi` | `UNKNOWN` |
| `jumlahkanlah terbesar`, `terbesarnya terkecilnya`, `energinya rentangan` | `UNKNOWN` |
| `jumlah`, `sum`, `tambah`, `penjumlahan`, `banyaknye`, `hitungan`, `totalnya` | `UNKNOWN` |

## 3. Catatan konflik benchmark

Benchmark v0.3 (sebelum T15) mengklasifikasikan `jumlahkanlah`, `terbesarnya`, `terkecilnya`,
`rentangan`, `energinya`, `pikselnya`, `minimumnya` sebagai "instruksi tak dikenal". Karena T15
sengaja mendukung imbuhan tersebut, 7 stem itu dipindah ke kategori Alias/imbuhan sah di
`scripts/benchmark_v03.sh`; total task tetap 28.800 (12.000 + 8.600 + 2.400 + 2.000 + 2.400 + 1.400).
Tidak ada false acceptance baru pada 8.600 unknown tersisa atau 2.400 negasi / 2.000 campuran.

## 4. Batasan

- Alias hanya berlaku bila `data/aliases.txt` ada pada direktori kerja (path relatif); tanpa file
  itu normalisasi imbuhan struktural tetap bekerja.
- Normalisasi hanya untuk bentuk turunan dari fitur kanonik yang ada; kata dasar baru
  (`jumlah`, `sum`, `tambah`, ...) tetap `UNKNOWN`.
- Bukan stemmer bahasa Indonesia umum (tanpa pengurangan/peningkatan/prefiks `pen-`, `per-`,
  sufiks `-an` pada kata dasar asing, dsb.).
- Belum diuji di Windows.

## 5. Reproduksi

```sh
bash scripts/verify.sh
OUT=/tmp/BENCH_V02.md WORK=/tmp/bench_v02 bash scripts/benchmark.sh
bash scripts/benchmark_v03.sh
build/rb1 ask reports/local/models/upgraded.rbn jumlahkanlah "2 3 9"
```
