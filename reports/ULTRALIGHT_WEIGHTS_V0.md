# Ultralight Weights v0 — Packing 1-Bit per Bobot (RB1W1)

- Waktu (UTC): 2026-12-25T15:47Z
- Commit dasar: `7bec5f2`
- Sistem: MINGW64_NT-10.0-22621 x86_64 (Windows x64)
- Skrip: `scripts/pack_weights.mjs`
- Model: `base.rbn` (248 B, 7 fitur, 42 bobot) dan `upgraded.rbn` (383 B, 12 fitur, 72 bobot)

## Invarian yang diverifikasi

- Seluruh bobot nonzero pada kedua model bernilai **±1** (38 bobot: 19 × +1, 19 × −1).
- Tiap fitur memiliki paling banyak satu bobot +1 dan satu bobot −1.
- Karena itu representasi 1-bit (indeks expert +1 dan −1 per fitur) bersifat **lossless**.

## Format `RB1W1`

- Header 8 byte: magic `RB1W1` (5 B) + jumlah fitur (uint16 LE) + jumlah expert (uint8 = 6).
- Per fitur: panjang token (uint8) + token ASCII + 1 byte kode:
  bit 0–2 = indeks expert bobot +1 (0–5, 7 = tidak ada), bit 3–5 = indeks expert bobot −1.
- 6 bit per fitur untuk 6 expert = **1 bit per bobot** (di bawah ternary 1,585 bit/bobot).

## Hasil

| Model | Teks `.rbn` | `RB1W1` penuh | Matriks bobot saja | Rasio teks→packed | Round-trip | Probe `ask` |
|---|---:|---:|---:|---:|---|---|
| `base.rbn` | 248 B | 75 B | 7 B | 3,31× | byte-identik (`cmp`) | — |
| `upgraded.rbn` | 383 B | 113 B | 12 B | 3,39× | byte-identik (`cmp`) | 8/8 identik |

Probe yang diuji pada model asli vs hasil unpack: `jumlahkan`, `terbesar`, `jangan jumlahkan`,
`jumlahkan terbesar`, `add`, `maximum`, `tolong terbesar`, `jumlah` (input `2 3 9`) — semua keluaran
identik.

## Reproduksi

```sh
node scripts/pack_weights.mjs info   reports/local/win/models/base.rbn
node scripts/pack_weights.mjs pack   reports/local/win/models/base.rbn reports/local/win/pack/base.rbn1
node scripts/pack_weights.mjs unpack reports/local/win/pack/base.rbn1 reports/local/win/pack/base.roundtrip.rbn
cmp reports/local/win/models/base.rbn reports/local/win/pack/base.roundtrip.rbn
```

## Catatan

- Ukuran penuh `RB1W1` didominasi string token (53 B untuk base, 81 B untuk upgraded); matriks bobot
  sendiri hanya 7 B / 12 B.
- Prototipe ini belum terintegrasi ke biner `rb1` (masih Node.js); implementasi native C++20 dengan
  skor popcount diusulkan sebagai T10 di `docs/research/ULTRALIGHT_WEIGHTS_AND_RBN_PARSER.md`.
