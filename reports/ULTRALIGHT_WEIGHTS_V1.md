# Ultralight Weights v1 — Profil `RB1W1` Native di Engine C++20

- Waktu (UTC): 2026-12-25T16:20Z
- Sistem: Windows x64 (MINGW64_NT-10.0-22621), MSVC 19.51, Release
- Perubahan: `src/main.cpp` (deteksi profil `RB1W1` di `Router::load`, `save_packed`, `load_packed`,
  perintah `rb1 pack` / `rb1 unpack`, `inspect` menampilkan `PROFILE=RB1W1`), `scripts/verify.sh`
  (gerbang baru), `PLAN_RB1.md` (T10).

## Hasil

| Uji | Hasil |
|---|---|
| `rb1 pack base.rbn base.rbn1` | 248 B → **75 B**; `PROFILE=RB1W1` |
| `rb1 pack upgraded.rbn upgraded.rbn1` | 383 B → **113 B**; `PROFILE=RB1W1` |
| `rb1 inspect base.rbn1` | `PROFILE=RB1W1`, `FEATURES=7`, `NONZERO_WEIGHTS=14` |
| `rb1 ask base.rbn1 jumlahkan "2 3 9"` | `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` |
| `rb1 ask base.rbn1 "jangan jumlahkan" "2 3 9"` | `UNKNOWN` |
| `rb1 eval base.rbn1 data/validation.txt` | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| `rb1 eval upgraded.rbn1 data/upgrade_validation.txt` | TOTAL=11 CORRECT=11 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| `rb1 eval upgraded.rbn1 data/validation.txt` | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| `rb1 unpack base.rbn1 base.unpacked.rbn` + `cmp` | **identik byte-per-byte** dengan `base.rbn` |
| Probe `ask` (8 instruksi) text vs packed | **8/8 identik** |
| `rb1 pack upgraded.rbn1 upgraded2.rbn1` + `cmp` | **identik** (repack idempoten) |
| Kompatibilitas dengan prototipe Node `scripts/pack_weights.mjs` | `node pack` == `rb1 pack` byte-identik; hasil `node pack` dapat di-`rb1 unpack` identik |
| Input rusak: `trunc.rbn1` | `RB1 ERROR: Truncated RB1W1 token` |
| Input rusak: expert count 5 | `RB1 ERROR: Unsupported RB1W1 expert count` |

## Format `RB1W1` (native)

- Header 8 byte: magic `RB1W1` (5 B) + jumlah fitur (uint16 LE) + jumlah expert (uint8 = 6).
- Per fitur: panjang token (uint8) + token ASCII + 1 byte kode:
  bit 0–2 = indeks expert bobot +1 (0–5, 7 = tidak ada), bit 3–5 = indeks expert bobot −1.
- 6 bit per fitur untuk 6 expert = **1 bit per bobot** (di bawah ternary 1,585 bit/bobot).
- Validasi: expert count harus 6; jumlah fitur 1..16.384; token harus satu fitur valid;
  tidak boleh duplikat; indeks expert < 6 atau 7; +1 dan −1 tidak boleh pada expert yang sama;
  tidak boleh ada byte sisa setelah data.

## Reproduksi

```sh
rb1 train data/train.txt data/validation.txt models/base.rbn
rb1 pack models/base.rbn models/base.rbn1
rb1 inspect models/base.rbn1
rb1 ask models/base.rbn1 jumlahkan "2 3 9"
rb1 eval models/base.rbn1 data/validation.txt
rb1 unpack models/base.rbn1 models/base.unpacked.rbn
cmp models/base.rbn models/base.unpacked.rbn
```

## Catatan

- `RB1W1` belum memiliki checksum/tanda tangan; integritas masih mengandalkan validasi struktur.
- Skor router pada model packed saat ini direkonstruksi ke `weights_` (map) agar semua perintah
  yang ada bekerja; jalur skor popcount native dievaluasi di T12 (identik, tetapi tidak lebih
  cepat pada query jarang di Linux g++ 14.2.0; lihat `reports/POPCOUNT_LUT6_V1.md`).
- `verify.sh` kini menguji pack/unpack/eval/ask/inspect `RB1W1` di CI Linux.
