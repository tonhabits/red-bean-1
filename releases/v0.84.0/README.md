# Red Bean 1 v0.84.0 — P32: `rb1 repl` mode interaktif + B2 gelombang 21 (indikator World Bank ke-24 — kematian balita 1 desimal) + INSIGHTS siklus 27 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

**Status proprietary (pilot):** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean
(red-bean-1, red-bean-3, red-bean-2..5) menjadi proprietary (pilot mulai sekarang, proprietary
penuh awal Februari 2027); repo tetap publik selama pembangunan. Standar Local Trusted Core
(LTC) wajib; freepi dilarang permanen. Lihat `docs/LTC_REDBEAN.md` di repo.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.84.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.84.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.84.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.83.0 (pelatihan deterministik).

## Yang baru di v0.84.0

- **P33 `rb1 repl` — mode interaktif deterministik (UTAMA):**
  `rb1 repl <model.rbn> [--decimals N] [--round …] [--fuzzy] [--synonyms] [--sentence] [--json]` —
  membaca baris `instruksi | angka` dari stdin dan menjawab satu per baris dengan format yang sama
  dengan `rb1 ask` (`--json` sama dengan `ask --json`); komentar `#` dan baris kosong diabaikan;
  `keluar`/`exit`/`quit` mengakhiri sesi; galat per baris `ERROR: …` tanpa menghentikan sesi;
  ringkasan `REPL_DONE lines=… answered=… unknown=… errors=…` di stderr; opsi tak dikenal ditolak.
- **`tests/accept/T128.sh` → `T128 OK`** (9 kelompok skenario: instruksi dasar, opsi `--decimals`/
  `--round`/`--fuzzy`/`--synonyms`/`--sentence`, `--json`, baris kosong/komentar, `ERROR:` per baris,
  `keluar`/`exit`/`quit`, opsi tak dikenal); README bagian **Mode interaktif (`rb1 repl`)**;
  `docs/QUALITY.md` Q11; `docs/research/TEST_LEDGER.md`.
- **Rilis docs/data**: tidak ada perubahan bobot/model; model byte-identik v0.2.0–v0.83.0; biner
  Linux 521.952 B; artefak B4 875.953 B (2,53%, 24 dataset World Bank); audit validasi v21
  (`RB2_AUDIT_OK cross=2647/2647 sources=25 artifact=875953/34603008 checksums=84 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T128.

## Yang baru di v0.83.0

- **Dataset kematian balita World Bank 1 desimal (`SH.DYN.MORT`)**:
  `data/worldbank_under5_mortality_2019_2023.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **1 desimal** (ROUND_HALF_UP), lastupdated 2026-12-16, 50/50 nilai terisi, rentang 2,4–117,6
  (Mortality rate, under-5 per 1,000 live births; sumber UN IGME — UNICEF/WHO/World Bank/UN PD).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_under5_mortality_tasks.sh`
  (10 negara × 11 tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK)
  dengan `--decimals 1`; laporan `reports/BENCHMARK_WORLDBANK_UNDER5_MORTALITY_V1.md`.
- **Benchmark lintas sumber v21**: `scripts/benchmark_rb2_crosssource_v21.sh` — 25 sumber data
  nyata (repo + 24 indikator World Bank), **2647/2647 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V21.md`; `tests/accept/T127.sh` → `T127 OK`; T84 diperbarui
  ke audit v21; audit validasi memakai v21 (T07–T127); T82 label 24 dataset.
- **`docs/INSIGHTS.md` siklus 27**: 3 sumber nyata — metadata World Bank API `SH.DYN.MORT`,
  data API 2019–2023 (lastupdated 2026-12-16, 50/50 terisi), UNICEF DATA under-five mortality
  (definisi per 1.000 kelahiran hidup; tren global 93,5 (1990) → 37,4 (2024); disparitas 57×;
  Nigeria); P31 selesai; kandidat siklus 28 (rilis v0.83.0 — UTAMA, P32 B2 gelombang 22 — UTAMA,
  P33 `rb1 repl` interaktif — UTAMA, P28 ringkasan JSON verify.sh — SEKUNDER).
- **Rilis docs/data**: tidak ada perubahan kode C++; model byte-identik v0.2.0–v0.82.0; biner
  Linux 513.232 B; artefak B4 860.842 B (2,48%, 24 dataset World Bank); audit validasi v21
  (`RB2_AUDIT_OK cross=2647/2647 sources=25 artifact=860842/34603008 checksums=83 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T127 (kini T128 di v0.84.0).
- Fitur sebelumnya tetap: rilis v0.82.0 (gelombang 20 lahan pertanian `AG.LND.AGRI.ZS` 2 desimal
  + lintas sumber v20 2537/2537 + `rb1-manager` + ikon/logo + docs visual/QUALITY); dataset
  broadband tetap `IT.NET.BBND.P2` + lintas sumber v19 2427/2427 (v0.81.0); dataset fertilitas
  `SP.DYN.TFRT.IN` + lintas sumber v18 2317/2317 (v0.80.0).
- **Tes penerimaan T07–T128**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=2647/2647 sources=25 artifact=860842/34603008 checksums=83 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.82.0.
- Dataset baru `SH.DYN.MORT` 1 desimal aditif; 24 dataset World Bank + 25 sumber lintas
  sumber v21; dataset lahan pertanian v20 dan broadband v19 tetap diuji lewat T126/T124.
