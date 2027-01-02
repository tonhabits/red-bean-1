# Red Bean 1 v0.90.0 — P51: B2 gelombang 28 (harapan hidup perempuan 2 desimal) + B2 gelombang 29 (harapan hidup laki-laki 2 desimal) + B2 gelombang 30 (tutupan hutan 2 desimal) + INSIGHTS siklus 34–36 (Research Artifact)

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
| `rb1-v0.90.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.90.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.90.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.89.0 (pelatihan deterministik).

## Yang baru di v0.90.0

- **Dataset harapan hidup perempuan World Bank 2 desimal (`SP.DYN.LE00.FE.IN`)**: `data/worldbank_life_expectancy_female_2019_2023_2dp.txt` —
  10 negara × 5 tahun 2019–2023, 50 baris, **2 desimal**, lastupdated 2026-12-16, 50/50 nilai terisi,
  rentang 53,24–87,71 (Life expectancy at birth, female, years; sumber UN Population Division/WPP).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_life_female_decimal_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_LIFE_FEMALE_V1.md`; **lintas sumber v28**:
  `scripts/benchmark_rb2_crosssource_v28.sh` — 32 sumber data nyata (repo + 31 indikator World Bank),
  **3417/3417 tugas**; laporan `reports/RB2_CROSSSOURCE_BENCH_V28.md`; `tests/accept/T141.sh` → `T141 OK`;
  T84 audit v28 (`RB2_AUDIT_OK cross=3417/3417 sources=32`); T82 label 31 dataset.
- **Dataset harapan hidup laki-laki World Bank 2 desimal (`SP.DYN.LE00.MA.IN`)**:
  `data/worldbank_life_expectancy_male_2019_2023_2dp.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **2 desimal**, lastupdated 2026-12-16, 50/50 nilai terisi, rentang 52,71–81,56 (Life expectancy at
  birth, male, years; sumber UN Population Division/WPP).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_life_male_decimal_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_LIFE_MALE_V1.md`; **lintas sumber v29**:
  `scripts/benchmark_rb2_crosssource_v29.sh` — 33 sumber data nyata (repo + 32 indikator World Bank),
  **3527/3527 tugas**; laporan `reports/RB2_CROSSSOURCE_BENCH_V29.md`; `tests/accept/T142.sh` → `T142 OK`;
  T84 audit v29 (`RB2_AUDIT_OK cross=3527/3527 sources=33`); T82 label 32 dataset.
- **Dataset tutupan hutan World Bank 2 desimal (`AG.LND.FRST.ZS`)**:
  `data/worldbank_forest_cover_2019_2023_2dp.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **2 desimal**, lastupdated 2026-12-16, 50/50 nilai terisi, rentang 13,24–68,38 (Forest area,
  % of land area; sumber FAOSTAT/FAO).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_FOREST_COVER_V1.md`; **lintas sumber v30**:
  `scripts/benchmark_rb2_crosssource_v30.sh` — 34 sumber data nyata (repo + 33 indikator World Bank),
  **3637/3637 tugas**; laporan `reports/RB2_CROSSSOURCE_BENCH_V30.md`; `tests/accept/T143.sh` → `T143 OK`;
  T84 audit v30 (`RB2_AUDIT_OK cross=3637/3637 sources=34`); T82 label 33 dataset.
- **`docs/INSIGHTS.md` siklus 34–36**: siklus 34 (4 sumber nyata: metadata World Bank API
  `SP.DYN.LE00.FE.IN`, data API 2019–2023, World Bank Data Catalog, UN DESA World Population
  Prospects); siklus 35 (4 sumber nyata: metadata World Bank API `SP.DYN.LE00.MA.IN`, data API
  2019–2023, World Bank Data Catalog, UN DESA World Population Prospects); siklus 36 (4 sumber
  nyata: metadata World Bank API `AG.LND.FRST.ZS`, data API 2019–2023, FAO Global Forest Resources
  Assessment, FAOSTAT).
- **Rilis docs/data**: tidak ada perubahan bobot/model; model byte-identik v0.2.0–v0.89.0; biner Linux
  466.328 B (build lokal, strip `-s`); artefak B4 834.647 B (2,41%, 33 dataset World Bank) lokal /
  956.575 B dengan biner arsip CI v0.89.0 (2,76%, headroom 43.425 B ≤1 MB); audit validasi v30
  (`RB2_AUDIT_OK cross=3637/3637 sources=34 artifact=834647/34603008 checksums=90 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T143.

## Yang baru di v0.89.0

- **Dataset populasi usia 0-14 tahun World Bank 2 desimal (`SP.POP.0014.TO.ZS`)**: `data/worldbank_population_0_14_2019_2023_2dp.txt` —
  10 negara × 5 tahun 2019–2023, 50 baris, **2 desimal**, lastupdated 2026-12-16, 50/50 nilai terisi,
  rentang 11,65–43,23 (Population ages 0-14, % of total population; sumber UN Population Division/WPP).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_POPULATION_0_14_V1.md`; **lintas sumber v26**:
  `scripts/benchmark_rb2_crosssource_v26.sh` — 30 sumber data nyata (repo + 29 indikator World Bank),
  **3197/3197 tugas**; laporan `reports/RB2_CROSSSOURCE_BENCH_V26.md`; `tests/accept/T138.sh` → `T138 OK`;
  T84 audit v26 (`RB2_AUDIT_OK cross=3197/3197 sources=30`); T82 label 29 dataset.
- **Dataset pengeluaran kesehatan out-of-pocket World Bank 2 desimal (`SH.XPD.OOPC.CH.ZS`)**:
  `data/worldbank_oop_health_2019_2023_2dp.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **2 desimal**, lastupdated 2026-12-16, 50/50 nilai terisi, rentang 9,17–76,24 (Out-of-pocket
  expenditure, % of current health expenditure; sumber WHO Global Health Expenditure Database).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_oop_health_decimal_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_OOP_HEALTH_V1.md`; **lintas sumber v27**:
  `scripts/benchmark_rb2_crosssource_v27.sh` — 31 sumber data nyata (repo + 30 indikator World Bank),
  **3307/3307 tugas**; laporan `reports/RB2_CROSSSOURCE_BENCH_V27.md`; `tests/accept/T139.sh` → `T139 OK`;
  T84 audit v27 (`RB2_AUDIT_OK cross=3307/3307 sources=31`); T82 label 30 dataset.
- **T5 benchmark pemulihan perilaku & refresh**: `scripts/benchmark_behavior_recovery.sh` →
  `reports/BEHAVIOR_RECOVERY_V1.md` — T3/T2/T4 pada biner yang sama; rata-rata rasio pemulihan
  (siswa/target) **1,00** (T3 20/20, T2 15/15, T4 14/14); total waktu refresh ≈8 dtk (wall-clock;
  target <1 hari LULUS); biaya **ASUMSI $0** (CPU lokal, tanpa API); catatan hold-out T4 (base 1/15,
  siswa 1/15, bank 0/15); `tests/accept/T140.sh` → `T140 OK`; QUALITY Q16.
- **`docs/INSIGHTS.md` siklus 32–33**: siklus 32 (4 sumber nyata: metadata World Bank API
  `SP.POP.0014.TO.ZS`, data API 2019–2023, World Bank Data Catalog, World Bank Terms & Conditions for
  datasets); siklus 33 (5 sumber nyata: metadata World Bank API `SH.XPD.OOPC.CH.ZS`, data API
  2019–2023, WHO Global Health Expenditure Database, WHO Health Financing, World Bank Data Catalog).
- **Rilis docs/data**: tidak ada perubahan bobot/model; model byte-identik v0.2.0–v0.88.0; biner Linux
  466.328 B (build lokal, strip `-s`); artefak B4 829.816 B (2,40%, 30 dataset World Bank) lokal /
  951.744 B dengan biner arsip CI v0.88.0 (2,75%, headroom 48.256 B ≤1 MB); audit validasi v27
  (`RB2_AUDIT_OK cross=3307/3307 sources=31 artifact=829816/34603008 checksums=89 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T140.

## Yang baru di v0.88.0

- **Dataset tingkat kelahiran kasar World Bank 1 desimal (`SP.DYN.CBRT.IN`)**: `data/worldbank_crude_birth_rate_2019_2023.txt` —
  10 negara × 5 tahun 2019–2023, 50 baris, **1 desimal**, lastupdated 2026-12-16, 50/50 nilai terisi,
  rentang 6,0–34,7 (Birth rate, crude per 1.000 people; sumber UN Population Division/WPP 2024).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_crude_birth_rate_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_CRUDE_BIRTH_RATE_V1.md`; **lintas sumber v25**:
  `scripts/benchmark_rb2_crosssource_v25.sh` — 29 sumber data nyata (repo + 28 indikator World Bank),
  **3087/3087 tugas**; laporan `reports/RB2_CROSSSOURCE_BENCH_V25.md`; `tests/accept/T136.sh` → `T136 OK`;
  T84 audit v25 (`RB2_AUDIT_OK cross=3087/3087 sources=29`); T82 label 28 dataset.
- **T4 prototipe Distilasi Output Reasoning**: `scripts/benchmark_reasoning_distillation.sh` →
  `reports/REASONING_DISTILLATION_V1.md` — guru SIMULASI (bank artefak T3, deterministik) output
  reasoning untuk 14 tugas tertutup token-disjoint; siswa RB1 dilatih ringan dari output guru
  (28 baris latih + 14 validasi, 2 epoch CPU): base 4/14 (28,6%) → siswa 14/14 (100,0%) = bank T3
  14/14 (recovery 1,00; model siswa 565 B vs bank 863 B); hold-out 15 parafrase baru: base 1/15,
  siswa 1/15, bank 0/15; catatan batas siswa dilatih dari nol; `tests/accept/T137.sh` → `T137 OK`;
  QUALITY Q15.
- **`docs/INSIGHTS.md` siklus 31**: 4 sumber nyata — metadata World Bank API `SP.DYN.CBRT.IN`, data
  API 2019–2023 (lastupdated 2026-12-16, 50/50 terisi, 6,0–34,7), halaman World Bank Data (CC BY-4.0),
  UN DESA World Population Prospects 2024.
- **Rilis docs/data**: tidak ada perubahan bobot/model; model byte-identik v0.2.0–v0.87.0; biner Linux
  466.328 B (build lokal, strip `-s`); artefak B4 826.551 B (2,39%, 28 dataset World Bank) lokal /
  948.479 B dengan biner arsip CI (2,74%, headroom 51.521 B ≤1 MB); audit validasi v25
  (`RB2_AUDIT_OK cross=3087/3087 sources=29 artifact=826551/34603008 checksums=88 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T137.

## Yang baru di v0.87.0

- **Dataset kematian bayi World Bank 1 desimal (`SP.DYN.IMRT.IN`)**: `data/worldbank_infant_mortality_2019_2023.txt` —
  10 negara × 5 tahun 2019–2023, 50 baris, **1 desimal**, lastupdated 2026-12-16, 50/50 nilai terisi,
  rentang 1,8–70,2 (Mortality rate, infant per 1.000 live births; sumber UN IGME — UNICEF/WHO/World Bank/UN PD).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_infant_mortality_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_INFANT_MORTALITY_V1.md`; **lintas sumber v24**:
  `scripts/benchmark_rb2_crosssource_v24.sh` — 28 sumber data nyata (repo + 27 indikator World Bank),
  **2977/2977 tugas**; laporan `reports/RB2_CROSSSOURCE_BENCH_V24.md`; `tests/accept/T135.sh` → `T135 OK`;
  T84 audit v24 (`RB2_AUDIT_OK cross=2977/2977 sources=28`); T82 label 27 dataset.
- **T2 prototipe kurasi data textbook**: `scripts/benchmark_textbook_curation.sh` →
  `reports/TEXTBOOK_CURATION_V1.md` — guru RB1 kanonik melabeli 90 baris latih (15 expert × 3 varian ×
  2 set angka) + 19 validasi; hold-out 15 parafrase baru: base 1/15 (6,7%) → siswa 15/15 (100,0%),
  gain +93,3 poin persen, latih 2 epoch CPU; catatan negatif token generik terdokumentasi;
  `tests/accept/T134.sh` → `T134 OK`; QUALITY Q14.
- **OPE-20 penyelarasan angka biner lokal vs arsip**: `scripts/benchmark_tiny_model_budget.sh` mode
  `ARCHIVE_RB1=<biner arsip>`; build lokal GCC 14.2.0 466.328 B → artefak B4 **825.015 B** (2,38%,
  headroom 174.985 B); biner arsip CI 588.256 B → **946.943 B** (2,74%, headroom 53.057 B, LULUS ≤1 MB);
  `reports/TINY_MODEL_BUDGET_V1.md` tabel perbandingan; T132 diperluas (mode arsip + negatif).
- **`docs/INSIGHTS.md` siklus 30**: 5 sumber nyata — metadata World Bank API `SP.DYN.IMRT.IN`, data API
  2019–2023 (lastupdated 2026-12-16, 50/50 terisi, 1,8–70,2), halaman World Bank Data (CC BY-4.0),
  WHO child mortality fact sheet 1 May 2026, UNICEF DATA under-five mortality.
- **Rilis docs/data**: tidak ada perubahan bobot/model; model byte-identik v0.2.0–v0.86.0; biner Linux
  466.328 B (build lokal, strip `-s`); artefak B4 825.015 B (2,38%, 27 dataset World Bank); audit
  validasi v24 (`RB2_AUDIT_OK cross=2977/2977 sources=28 artifact=825015/34603008 checksums=87
  openapi=ok ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T135.

## Yang baru di v0.86.0

- **Dataset PM2.5 polusi udara World Bank 1 desimal (`EN.ATM.PM25.MC.M3`)**:
  `data/worldbank_pm25_air_pollution_2019_2023.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **1 desimal** (ROUND_HALF_UP), lastupdated 2026-12-16, 50/50 nilai terisi, rentang 7,0–70,6
  (PM2.5 air pollution, mean annual exposure, µg/m³; sumber GBD 2023 — IHME).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_pm25_tasks.sh`; laporan
  `reports/BENCHMARK_WORLDBANK_PM25_V1.md`; **lintas sumber v23**: `scripts/benchmark_rb2_crosssource_v23.sh`
  — 27 sumber data nyata (repo + 26 indikator World Bank), **2867/2867 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V23.md`; `tests/accept/T130.sh` → `T130 OK`; T84 audit v23;
  audit validasi memakai v23 (T07–T133); T82 label 26 dataset.
- **T0 baseline efisiensi "red-bean tiny model"**: `scripts/benchmark_efficiency_baseline.sh` →
  `reports/EFFICIENCY_BASELINE_V1.md` — artefak B4 823.489 B, model 606 B, latih 2 epoch CPU
  0,0842 dtk, inferensi CLI 17,86 ms/kueri, kemampuan 2867/2867 (27 sumber) → **121,43 poin/MB
  artefak**, 165.016,5 poin/MB model, estimasi kasar FLOP latih 27.000; `tests/accept/T131.sh` → T131 OK.
- **T1 pemadatan artefak ≤1 MB**: link `-s` GNU/Clang → biner Linux **466.328 B** (-10,7% dari
  521.952 B); artefak B4 **823.489 B** (2,38% plafon 33 MB; headroom 176.511 B terhadap anggaran
  1.000.000 B); `scripts/benchmark_tiny_model_budget.sh` → `reports/TINY_MODEL_BUDGET_V1.md`
  (`TINY_MODEL_BUDGET_OK total=823489 budget=1000000 headroom=176511`); `tests/accept/T132.sh` → T132 OK.
- **T3 prototipe Artifact Distillation**: `scripts/artifact_bank_v1.txt` (22 entri frasa → instruksi
  kanonik → expert; SIMULASI guru) + `scripts/benchmark_artifact_distillation.sh` →
  `reports/ARTIFACT_DISTILLATION_V1.md`: base RB1 4/20 → dengan bank **20/20** (recovery 1,00,
  gradient update 0); `tests/accept/T133.sh` → T133 OK.
- **`docs/INSIGHTS-AI.md` siklus 29**: fakta vs estimasi GPT-5/GPT-5.2/GPT-6.x, Claude Opus 4.5/5.6,
  DeepSeek-V3, Llama 3.1; frontier efisiensi TinyStories, Phi-1, Cramming, BitNet b1.58 2B4T,
  BitDistill, R1-Distill-Qwen-1.5B, Artifact Distillation; metrik kemampuan/byte, /FLOP, /dolar;
  rencana red-bean tiny model T0–T5.
- **Rilis docs/data**: tidak ada perubahan bobot/model; model byte-identik v0.2.0–v0.85.0; biner
  Linux 466.328 B (strip `-s`); artefak B4 823.489 B (2,38%, 26 dataset World Bank); audit validasi
  v23 (`RB2_AUDIT_OK cross=2867/2867 sources=27 artifact=823489/34603008 checksums=86 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T133.

## Yang baru di v0.85.0

- **Dataset populasi usia 65+ World Bank 1 desimal (`SP.POP.65UP.TO.ZS`)**:
  `data/worldbank_population_65plus_2019_2023.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **1 desimal** (ROUND_HALF_UP), lastupdated 2026-12-16, 50/50 nilai terisi, rentang 3,0–29,6
  (Population ages 65 and above, % of total population; sumber UN Population Division — World
  Population Prospects).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_pop65_tasks.sh`
  (10 negara × 11 tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK)
  dengan `--decimals 1`; laporan `reports/BENCHMARK_WORLDBANK_POP65_V1.md`.
- **Benchmark lintas sumber v22**: `scripts/benchmark_rb2_crosssource_v22.sh` — 26 sumber data
  nyata (repo + 25 indikator World Bank), **2757/2757 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V22.md`; `tests/accept/T129.sh` → `T129 OK`; T84 diperbarui
  ke audit v22; audit validasi memakai v22 (T07–T129); T82 label 25 dataset.
- **`docs/INSIGHTS.md` siklus 28**: 4 sumber nyata — metadata World Bank API `SP.POP.65UP.TO.ZS`,
  data API 2019–2023 (lastupdated 2026-12-16, 50/50 terisi, 3,0–29,6), halaman World Bank Data
  (CC BY-4.0, rentang 1960–2025), UN DESA World Population Prospects 2024 (demographic transition,
  237 countries/areas, proyeksi 2100); P32 selesai; kandidat siklus 29 (rilis v0.85.0 — UTAMA,
  P35 B2 gelombang 23 — UTAMA, P36 INSIGHTS siklus 29 + QUALITY — UTAMA, P28 ringkasan JSON
  verify.sh — SEKUNDER).
- **Rilis docs/data**: tidak ada perubahan kode C++; model byte-identik v0.2.0–v0.84.0; biner
  Linux 521.952 B; artefak B4 877.502 B (2,54%, 25 dataset World Bank); audit validasi v22
  (`RB2_AUDIT_OK cross=2757/2757 sources=26 artifact=877502/34603008 checksums=85 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T129.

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
- **Tes penerimaan T07–T133**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=3637/3637 sources=34 artifact=834647/34603008 checksums=90 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.89.0.
- Dataset baru `SP.DYN.LE00.FE.IN` 2 desimal, `SP.DYN.LE00.MA.IN` 2 desimal, dan `AG.LND.FRST.ZS`
  2 desimal aditif; 33 dataset World Bank + 34 sumber lintas sumber v30; dataset gelombang 26–27
  (populasi 0-14, OOP health), tingkat kelahiran kasar v25, kematian bayi v24, PM2.5 v23, populasi
  65+ v22, kematian balita v21, lahan pertanian v20, dan broadband v19 tetap diuji lewat
  T138/T139/T136/T135/T130/T129/T127/T126/T124.
- **Tes penerimaan T07–T143**; `verify.sh` → `VERIFIKASI LULUS`.
