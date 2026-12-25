# Substrate Scaling v0 — Engine Dibekukan, Substrat RBN Diperbesar

- Waktu (UTC): 2026-12-25T15:48:47Z
- Commit: 7bec5f2
- Sistem: MINGW64_NT-10.0-22621 x86_64
- Engine: `build-win/Release/rb1.exe` (111104 byte, tidak berubah untuk semua baris)
- Substrat dasar: `base.rbn` (248 byte, 7 fitur)
- Generator: `scripts/substrate_scaling.sh` (LCG seed 20261225, deterministik)

## Kurva scaling

| Alias | Contoh latih | Contoh validasi | Ukuran RBN (B) | Fitur | Akurasi validasi | Coverage | Capability/KB | Engine:Substrat |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | 20 | 20 | 533 | 17 | 1 | 1 | 1.8762 | 208.5:1 |
| 100 | 200 | 200 | 3310 | 107 | 1 | 1 | 0.3021 | 33.6:1 |
| 500 | 1000 | 400 | 16445 | 507 | 1 | 1 | 0.0608 | 6.8:1 |
| 1000 | 2000 | 400 | 32862 | 1007 | 1 | 1 | 0.0304 | 3.4:1 |
| 2000 | 4000 | 400 | 67697 | 2007 | 1 | 1 | 0.0148 | 1.6:1 |

## Catatan

- Eksperimen ini menguji *routing substrate*: menambah alias instruksi di `.rbn` sementara biner engine tetap.
- Validasi memakai token alias yang sama dengan latih tetapi deret angka berbeda (hold-out input, bukan hold-out kosakata).
- Capability/KB = akurasi × 1000 / ukuran RBN (byte). Engine:Substrat = byte engine : byte RBN.
- Ini belum menguji *knowledge substrate* RB3 (fakta/aturan Horn di vault); itu langkah berikutnya.
