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
- `source/`: naskah asal konsep (`masterprompt.md`, `comparement.md`) — jangan disunting
- `releases/`: artefak rilis open-weight (model `.rbn`, model card, laporan)
- `docs/research/`: program riset hidup — progres lintas generasi, analisis benchmark, referensi & daftar pustaka

## Rilis

- [v0.1.0](releases/v0.1.0/README.md) — The Seed (research artifact): `rb1-v0.1.0-base.rbn`, `rb1-v0.1.0-upgraded.rbn`, model card, laporan. Bukan aplikasi desktop.

## Riset

- [docs/research/README.md](docs/research/README.md) — indeks program riset
- [docs/research/RB_RESEARCH_PROGRESS.md](docs/research/RB_RESEARCH_PROGRESS.md) — tabel progres RB1 → RB6+
- [docs/research/BENCHMARK_ANALYSIS.md](docs/research/BENCHMARK_ANALYSIS.md) — analisis benchmark terkini
- [docs/research/REFERENCES.md](docs/research/REFERENCES.md) — referensi & daftar pustaka

## Lisensi

Belum ditentukan.
