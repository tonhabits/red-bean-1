# Red Bean 1: The Seed (v0.1.0)

Prototipe riset C++20: router perceptron kecil yang belajar memetakan instruksi ke
enam expert deterministik. Ini bukan LLM dan bukan AI umum.

## Build dan uji

    bash scripts/verify.sh

Butuh CMake 3.20+, compiler C++20, dan bash (Linux; di Windows pakai WSL).

## Otomasi

`.github/workflows/autonomous-rb1.yml` memverifikasi tiap push dan tiap 3 jam, lalu mengerjakan
`PLAN_RB1.md`. Agen LLM membutuhkan secret `LLM_API_KEY`. Kode `src/` dikirim ke penyedia LLM
pihak ketiga (GrexLabs). Tinjau commit dari bot sebelum mempercayainya.

## Berkas

- `src/main.cpp`: implementasi referensi baseline
- `data/`: data latih dan validasi
- `tests/accept/`: tes penerimaan
- `scripts/`: gerbang verifikasi, laporan, agen
- `MASTER_PROMPT.md`: spesifikasi asal RB1

## Lisensi

Belum ditentukan.
