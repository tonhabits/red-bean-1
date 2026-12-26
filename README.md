# Red Bean 1: The Seed (v0.1.0)

Prototipe riset C++20: router perceptron kecil yang belajar memetakan instruksi ke
enam expert deterministik. Ini bukan LLM dan bukan AI umum.

## Riset & Benchmark (lihat langsung)

- 📊 **[Analisis Benchmark Terkini](docs/research/BENCHMARK_ANALYSIS.md)** — hasil RB1 v0.1.0, baseline dictionary, efisiensi, status RB3, celah target
- 🧭 **[Tabel Progres Riset RB1 → RB6+](docs/research/RB_RESEARCH_PROGRESS.md)** — status tiap generasi, temuan `RB-FIND-*`, kontrak handover
- 📚 **[Referensi & Daftar Pustaka](docs/research/REFERENCES.md)** — prior art, paper, standar
- 🧠 **[Catatan Pasti LLM MoE Terkini (Des 2026)](docs/research/MOE_LLM_LANDSCAPE_2026.md)** — arsitektur, pelatihan, lisensi, Artificial Analysis Intelligence Index v5.1
- 🎯 **[Kebutuhan Riset & Rencana Sprint 5 Jam](docs/research/RB_RESEARCH_NEEDS.md)** — peta jalan kapabilitas, perkiraan tahap multitasking/multimodal
- 🧩 **[Engine–Substrate Decoupling](docs/research/ENGINE_SUBSTRATE_DECOUPLING.md)** — hipotesis mesin logika tipis vs substrat RBN tebal, terminologi & referensi
- 🦾 **[GPT-Ada Covering & Peta Jalan RB1–RB5](docs/research/GPT_ADA_COVERING_AND_RB_ROADMAP.md)** — Hullian/Ataris/Ofcomosin, benchmark baku, 3 fase transisi, JEPA
- ⚡ **[Bobot Sub-Ternary & Parser RBN](docs/research/ULTRALIGHT_WEIGHTS_AND_RBN_PARSER.md)** — packing 1-bit (`RB1W1`), logic gate, bare-metal ASM
- 📚 **[Referensi Induksi Bobot Sub-Ternary](docs/research/SUB_TERNARY_WEIGHT_INDUCTION.md)** — BITCOS, BTC-LLM, NanoQuant, Boolean threshold, DLGN, LUT6, Tsetlin
- 📈 **[Substrate Scaling v0](reports/SUBSTRATE_SCALING_V0.md)** · **[Ultralight Weights v0](reports/ULTRALIGHT_WEIGHTS_V0.md)** · **[Ultralight Weights v1](reports/ULTRALIGHT_WEIGHTS_V1.md)** · **[Popcount Bench v0](reports/POPCOUNT_BENCH_V0.md)** — hasil eksperimen 2026-12-25
- 🧾 **[Ledger Lengkap Task & Uji](docs/research/TEST_LEDGER.md)** · **[Status Klaim](docs/research/CLAIM_STATUS.md)** · **[Protokol Persistensi](docs/research/PERSISTENCE_RECOVERY_PROTOCOL.md)**
- 🧪 **[Laporan Empiris RB1](reports/RB1_REPORT.md)** — keluaran nyata CI (`scripts/report.sh`)
- 🧮 **[Benchmark Sintetis v0.2](reports/BENCHMARK_V02.md)** — 16.400 tugas sintetis (`scripts/benchmark.sh`)
- 📦 **[Rilis v0.1.0](releases/v0.1.0/README.md)** — bobot `.rbn`, model card, laporan

| Benchmark RB1 (smoke) | Hasil |
|---|---|
| Hold-out dasar (`validation.txt`) | 12/12 — akurasi 1,0; coverage 1,0 |
| Validasi upgrade (`upgrade_validation.txt`) | 11/11 — akurasi 1,0; coverage 1,0 |
| Retensi setelah upgrade (`validation.txt`) | 12/12 — akurasi 1,0; coverage 1,0 |
| Negasi & instruksi campuran (T07/T08) | ditolak → `UNKNOWN` |
| Benchmark sintetis v0.2 | 12.000/12.000 benar; 4.400 tantangan (unknown/negasi/campuran/parafrase) → 0 false acceptance, 0 false rejection |
| Baseline dictionary (12 entri) | setara 100% pada semua set di atas |
| Ukuran biner / model | 182 KB (Linux, setelah T12) / 111 KB (Windows, v0.1.0); 248 B base, 383 B upgraded |
| Determinisme lintas platform | Windows = Linux byte-identik |

## Build dan uji

    bash scripts/verify.sh

Profil model: `RB1_ROUTER_LAB_V1` (teks), `RB1W1` (biner 1-bit per bobot; `rb1 pack <in.rbn> <out.rbn1>`,
`rb1 unpack <in.rbn1> <out.rbn>`; semua perintah `ask`/`eval`/`stream`/`inspect` menerima `.rbn1`),
dan `RBN3CORE` (vault RB3; `rb1 rbn <file>` memvalidasi dan mencetak manifest). Parser blok
tantangan/prompt: `rb1 parse <dataset.txt>`; fuzz deterministik: `rb1 fuzz <file.rbn>`;
skor popcount native & sintesis LUT6: `rb1 bench <model.rbn>` dan `rb1 lut <model.rbn>`.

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

Apache-2.0 — lihat [`LICENSE`](LICENSE).
