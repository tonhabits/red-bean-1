# Changelog — Red Bean 1 (RB1)

Semua perubahan penting per rilis. Format mengikuti [Keep a Changelog](https://keepachangelog.com/)
versi ringkas; versi mengikuti `CMakeLists.txt`, `docs/research/RB1_OPENAPI.yaml`, dan
`scripts/report.sh`. Artefak tiap rilis ada di `releases/vX.Y.Z/` dan GitHub Releases.

## [Unreleased] — P52: B2 gelombang 31 — tingkat kematian kasar `SP.DYN.CDRT.IN` 1 desimal

### Added
- B2 gelombang 31: dataset `data/worldbank_crude_death_rate_2019_2023.txt` — indikator `SP.DYN.CDRT.IN` (Death rate, crude, per 1,000 people) 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 6,5–13,0 (Brazil 2019 6,5; Japan 2023 13,0); `scripts/benchmark_worldbank_crude_death_rate_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_CRUDE_DEATH_RATE_V1.md`; `scripts/benchmark_rb2_crosssource_v31.sh` 35 sumber data nyata (repo + 34 indikator World Bank), 3747/3747 → `reports/RB2_CROSSSOURCE_BENCH_V31.md`; `tests/accept/T144.sh` T144 OK; audit validasi v31; T84 ekspektasi 3747/3747 sources=35; T82 label 34 dataset; `scripts/benchmark_artifact_size.sh` + `benchmark_tiny_model_budget.sh` menyertakan dataset ke-34 → artefak B4 836.166 B lokal (2,42%, headroom 163.834 B ≤1 MB) / 958.094 B dengan biner arsip v0.90.0 (2,77%, headroom 41.906 B, LULUS); `docs/INSIGHTS.md` siklus 37 (sumber nyata World Bank API metadata + data API + UN DESA World Population Prospects + UNSD Demographic and Social Statistics).

## [0.90.0] — 2027-01-02 — P51: B2 gelombang 28 (SP.DYN.LE00.FE.IN 2 desimal) + gelombang 29 (SP.DYN.LE00.MA.IN 2 desimal) + gelombang 30 (AG.LND.FRST.ZS 2 desimal)

### Added
- B2 gelombang 30: dataset `data/worldbank_forest_cover_2019_2023_2dp.txt` — indikator `AG.LND.FRST.ZS` (Forest area, % of land area) 10 negara × 5 tahun 2019–2023, 50 baris, 2 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 13,24–68,38 (Nigeria 13,24; Japan 68,38); `scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_FOREST_COVER_V1.md`; `scripts/benchmark_rb2_crosssource_v30.sh` 34 sumber data nyata (repo + 33 indikator World Bank), 3637/3637 → `reports/RB2_CROSSSOURCE_BENCH_V30.md`; `tests/accept/T143.sh` T143 OK; audit validasi v30; T84 ekspektasi 3637/3637 sources=34; T82 label 33 dataset; `scripts/benchmark_artifact_size.sh` + `benchmark_tiny_model_budget.sh` menyertakan dataset ke-33 → artefak B4 834.647 B lokal (2,41%, headroom 165.353 B) / 956.575 B dengan biner arsip v0.89.0 (2,76%, headroom 43.425 B, LULUS); `docs/INSIGHTS.md` siklus 36 (sumber nyata World Bank API metadata + data API + FAO Global Forest Resources Assessment + FAOSTAT).
- B2 gelombang 29: dataset `data/worldbank_life_expectancy_male_2019_2023_2dp.txt` — indikator `SP.DYN.LE00.MA.IN` (Life expectancy at birth, male, years) 10 negara × 5 tahun 2019–2023, 50 baris, 2 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 52,71–81,56 (Nigeria 52,71; Japan 81,56); `scripts/benchmark_worldbank_life_male_decimal_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_LIFE_MALE_V1.md`; `scripts/benchmark_rb2_crosssource_v29.sh` 33 sumber data nyata (repo + 32 indikator World Bank), 3527/3527 → `reports/RB2_CROSSSOURCE_BENCH_V29.md`; `tests/accept/T142.sh` T142 OK; audit validasi v29; T84 ekspektasi 3527/3527 sources=33; T82 label 32 dataset; `scripts/benchmark_artifact_size.sh` + `benchmark_tiny_model_budget.sh` menyertakan dataset ke-32 → artefak B4 833.050 B lokal (2,40%, headroom 166.950 B) / 954.978 B dengan biner arsip v0.89.0 (2,76%, headroom 45.022 B, LULUS); `docs/INSIGHTS.md` siklus 35 (sumber nyata World Bank API metadata + data API + World Bank Data Catalog + UN DESA World Population Prospects); OPE-21 komentar T139/T141 dirapikan.
- B2 gelombang 28: dataset `data/worldbank_life_expectancy_female_2019_2023_2dp.txt` — indikator `SP.DYN.LE00.FE.IN` (Life expectancy at birth, female, years) 10 negara × 5 tahun 2019–2023, 50 baris, 2 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 53,24–87,71 (Nigeria 53,24; Japan 87,71); `scripts/benchmark_worldbank_life_female_decimal_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_LIFE_FEMALE_V1.md`; `scripts/benchmark_rb2_crosssource_v28.sh` 32 sumber data nyata (repo + 31 indikator World Bank), 3417/3417 → `reports/RB2_CROSSSOURCE_BENCH_V28.md`; `tests/accept/T141.sh` T141 OK; audit validasi v28; T84 ekspektasi 3417/3417 sources=32; T82 label 31 dataset; `scripts/benchmark_artifact_size.sh` + `benchmark_tiny_model_budget.sh` menyertakan dataset ke-31 → artefak B4 831.433 B lokal (2,40%, headroom 168.567 B) / 953.361 B dengan biner arsip v0.89.0 (2,76%, headroom 46.639 B, LULUS); `docs/INSIGHTS.md` siklus 34 (sumber nyata World Bank API metadata + data API + World Bank Data Catalog + UN DESA World Population Prospects).

## [0.89.0] — 2027-01-02 — P46: B2 gelombang 26 (SP.POP.0014.TO.ZS 2 desimal) + gelombang 27 (SH.XPD.OOPC.CH.ZS 2 desimal) + T5 pemulihan perilaku & refresh

### Added
- T5 benchmark pemulihan perilaku & refresh (`scripts/benchmark_behavior_recovery.sh` → `reports/BEHAVIOR_RECOVERY_V1.md`): menjalankan tiga prototipe (T3 bank artefak, T2 kurasi textbook, T4 distilasi reasoning) pada biner yang sama; rata-rata rasio pemulihan (siswa/target) 1,00; total waktu refresh (latih/refresh + evaluasi, wall-clock) ≈8 dtk (maksimum <5 dtk; target <1 hari LULUS); biaya ASUMSI $0 (CPU lokal, tanpa API); catatan kejujuran hold-out T4 (base 1/15, siswa 1/15, bank 0/15); `tests/accept/T140.sh` T140 OK; QUALITY Q16; INSIGHTS-AI status T5.
- B2 gelombang 27: dataset `data/worldbank_oop_health_2019_2023_2dp.txt` — indikator `SH.XPD.OOPC.CH.ZS` (Out-of-pocket expenditure, % of current health expenditure) 10 negara × 5 tahun 2019–2023, 50 baris, 2 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 9,17–76,24 (Nigeria 76,24; Indonesia 31,08); `scripts/benchmark_worldbank_oop_health_decimal_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_OOP_HEALTH_V1.md`; `scripts/benchmark_rb2_crosssource_v27.sh` 31 sumber data nyata (repo + 30 indikator World Bank), 3307/3307 → `reports/RB2_CROSSSOURCE_BENCH_V27.md`; `tests/accept/T139.sh` T139 OK; audit validasi v27; T84 ekspektasi 3307/3307 sources=31; T82 label 30 dataset; `scripts/benchmark_artifact_size.sh` + `benchmark_tiny_model_budget.sh` menyertakan dataset ke-30 → artefak B4 829.816 B lokal (2,40%, headroom 170.184 B) / 951.744 B dengan biner arsip v0.88.0 (2,75%, headroom 48.256 B, LULUS); `docs/INSIGHTS.md` siklus 33 (sumber nyata World Bank API metadata + data API + WHO Global Health Expenditure Database + WHO Health Financing + World Bank Data Catalog).
- B2 gelombang 26: dataset `data/worldbank_population_0_14_2019_2023_2dp.txt` — indikator `SP.POP.0014.TO.ZS` (Population ages 0-14, % of total population) 10 negara × 5 tahun 2019–2023, 50 baris, 2 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 11,65–43,23 (Japan 11,65; Nigeria 43,23); `scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_POPULATION_0_14_V1.md`; `scripts/benchmark_rb2_crosssource_v26.sh` 30 sumber data nyata (repo + 29 indikator World Bank), 3197/3197 → `reports/RB2_CROSSSOURCE_BENCH_V26.md`; `tests/accept/T138.sh` T138 OK; audit validasi v26; T84 ekspektasi 3197/3197 sources=30; T82 label 29 dataset; `scripts/benchmark_artifact_size.sh` + `benchmark_tiny_model_budget.sh` menyertakan dataset ke-29 → artefak B4 828.174 B lokal (2,39%, headroom 171.826 B) / 950.102 B dengan biner arsip v0.88.0 (2,75%, headroom 49.898 B, LULUS); `docs/INSIGHTS.md` siklus 32 (sumber nyata World Bank API metadata + data API + World Bank Data Catalog + World Bank Terms & Conditions for datasets).

## [0.88.0] — 2027-01-02 — P42: B2 gelombang 25 (SP.DYN.CBRT.IN 1 desimal) + T4 distilasi output reasoning

### Added
- T4 prototipe Distilasi Output Reasoning (`scripts/benchmark_reasoning_distillation.sh` → `reports/REASONING_DISTILLATION_V1.md`; `tests/accept/T137.sh` T137 OK): guru SIMULASI (bank artefak T3, deterministik, bukan API frontier) menghasilkan output reasoning untuk 14 tugas tertutup token-disjoint; siswa RB1 dilatih ringan dari output guru (2 set angka per frasa, 28 baris latih + 14 validasi, 2 epoch CPU): base 4/14 (28,6%) → siswa 14/14 (100,0%) = bank T3 14/14 (recovery 1,00; model siswa 565 B vs bank 863 B vs model guru 471 B); hold-out 15 parafrase baru: base 1/15, siswa 1/15 (tugas berbeda: tambahin ya vs range ya), bank 0/15. Catatan batas: siswa dilatih dari nol sehingga token khusus guru (mis. "range") tidak terbawa; distilasi memulihkan tugas tertutup dengan model lebih kecil dari bank, bukan menambah generalisasi parafrase. QUALITY Q15; INSIGHTS-AI status T4; README.
- B2 gelombang 25: dataset `data/worldbank_crude_birth_rate_2019_2023.txt` — indikator `SP.DYN.CBRT.IN` (Birth rate, crude per 1.000 people) 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 6,0–34,7 (Japan 6,0; Nigeria 34,7); `scripts/benchmark_worldbank_crude_birth_rate_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_CRUDE_BIRTH_RATE_V1.md`; `scripts/benchmark_rb2_crosssource_v25.sh` 29 sumber data nyata (repo + 28 indikator World Bank), 3087/3087 → `reports/RB2_CROSSSOURCE_BENCH_V25.md`; `tests/accept/T136.sh` T136 OK; audit validasi v25; T84 ekspektasi 3087/3087 sources=29; T82 label 28 dataset; `scripts/benchmark_artifact_size.sh` + `benchmark_tiny_model_budget.sh` menyertakan dataset ke-28 → artefak B4 826.551 B lokal (2,39%, headroom 173.449 B) / 948.479 B dengan biner arsip v0.87.0 (2,74%, headroom 51.521 B, LULUS); `docs/INSIGHTS.md` siklus 31 (sumber nyata World Bank API metadata + data API + World Bank Data + UN DESA WPP 2024).

## [0.87.0] — 2027-01-02 — P39/P40: T2 kurasi data textbook + OPE-20 penyelarasan angka biner + B2 gelombang 24 (SP.DYN.IMRT.IN 1 desimal)

### Fixed
- OPE-20 (temuan dokumentasi low audit HOME-4 v0.86.0): angka T0/T1 dipisahkan antara build lokal GCC 14.2.0 (biner Linux 466.328 B → artefak 823.489 B / 2,38% plafon 33 MB; headroom 176.511 B) dan biner arsip rilis CI v0.86.0 (588.256 B → artefak 945.417 B / 2,73%; headroom 54.583 B; tetap ≤1 MB). `scripts/benchmark_tiny_model_budget.sh` kini menerima `ARCHIVE_RB1=<biner arsip>` untuk mengukur perbandingan keduanya secara nyata (`ARCHIVE_BINER_CHECK archive_binary=588256 archive_total=945417 archive_headroom=54583 archive_status=LULUS`); `reports/TINY_MODEL_BUDGET_V1.md` memuat tabel perbandingan; `reports/EFFICIENCY_BASELINE_V1.md` + `reports/RB2_ARTIFACT_SIZE_V1.md` + README + INSIGHTS-AI + QUALITY Q12 diselaraskan; `tests/accept/T132.sh` menguji mode arsip.

### Added
- B2 gelombang 24: dataset `data/worldbank_infant_mortality_2019_2023.txt` — indikator `SP.DYN.IMRT.IN` (Mortality rate, infant per 1.000 live births) 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 1,8–70,2 (Japan 1,8; Nigeria 70,2); `scripts/benchmark_worldbank_infant_mortality_tasks.sh` 110/110 → `reports/BENCHMARK_WORLDBANK_INFANT_MORTALITY_V1.md`; `scripts/benchmark_rb2_crosssource_v24.sh` 28 sumber data nyata (repo + 27 indikator World Bank), 2977/2977 → `reports/RB2_CROSSSOURCE_BENCH_V24.md`; `tests/accept/T135.sh` T135 OK; audit validasi v24; T84 ekspektasi 2977/2977 sources=28; T82 label 27 dataset; `scripts/benchmark_artifact_size.sh` + `scripts/benchmark_tiny_model_budget.sh` menyertakan dataset ke-27 → artefak B4 825.015 B lokal (2,38%, headroom 174.985 B) / 946.943 B dengan biner arsip (2,74%, headroom 53.057 B, LULUS); `docs/INSIGHTS.md` siklus 30 (sumber nyata World Bank API metadata + data API + World Bank Data + WHO child mortality + UNICEF DATA).
- T2 prototipe kurasi data textbook (`scripts/benchmark_textbook_curation.sh` → `reports/TEXTBOOK_CURATION_V1.md`; `tests/accept/T134.sh` T134 OK): guru RB1 kanonik melabeli 90 baris latih (15 expert × 3 varian instruksi × 2 set angka) + 19 baris validasi; hold-out 15 parafrase baru (tidak ada di data latih): base 1/15 benar (6,7%) → siswa terkurasi 15/15 benar (100,0%), gain +93,3 poin persen, latih 2 epoch CPU. Catatan iterasi: varian yang berbagi token generik ("paling", "hitung", "nilai") gagal pada konsistensi latih (`Training consistency failure`), versi final memakai token pembeda unik per expert. QUALITY Q14; INSIGHTS-AI status T2; README.

## [0.86.0] — 2027-01-02 — P38: B2 gelombang 23 (PM2.5 EN.ATM.PM25.MC.M3 1 desimal) + T0 baseline efisiensi + T1 artefak ≤1 MB + T3 Artifact Distillation

### Added
- T3 prototipe Artifact Distillation (`scripts/artifact_bank_v1.txt` 22 entri frasa → instruksi kanonik → expert, status SIMULASI guru; `scripts/benchmark_artifact_distillation.sh` → `reports/ARTIFACT_DISTILLATION_V1.md`; `tests/accept/T133.sh` T133 OK): RB1 tanpa bank 4/20 benar (20,0%) → dengan bank artefak 20/20 benar (100,0%), rasio pemulihan 1,00, gradient update 0; QUALITY Q13; INSIGHTS-AI status T3; README.
- T1 pemadatan artefak ≤1 MB (`CMakeLists.txt` link `-s` untuk GNU/Clang; biner Linux 521.952 B → 466.328 B, -10,7%; artefak B4 823.489 B / 2,37% dari plafon 33 MB, headroom 176.511 B terhadap anggaran 1 MB) + `scripts/benchmark_tiny_model_budget.sh` → `reports/TINY_MODEL_BUDGET_V1.md` + `tests/accept/T132.sh` T132 OK; `reports/EFFICIENCY_BASELINE_V1.md` diukur ulang (121,43 poin/MB artefak, latih 2 epoch CPU 0,0842 dtk, inferensi CLI 17,86 ms/kueri); `docs/INSIGHTS-AI.md` status T1; QUALITY Q12; README.
- T0 baseline efisiensi (`scripts/benchmark_efficiency_baseline.sh` → `reports/EFFICIENCY_BASELINE_V1.md`, `tests/accept/T131.sh`): ukur artefak B4 879.073 B (26 dataset, model 606 B, biner 521.952 B), latih model 15 expert 2 epoch CPU (detik), latensi inferensi CLI, kemampuan lintas sumber v23 2867/2867 (27 sumber); metrik kemampuan/byte (artefak & model), kemampuan/detik-latih, estimasi kasar FLOP latih, biaya $0 (asumsi CPU); `docs/QUALITY.md` Q12; `docs/INSIGHTS-AI.md` §6 status P35 diwujudkan.
- `docs/INSIGHTS-AI.md` (siklus 29, arahan owner 2 Jan 2027): riset fakta vs estimasi arsitektur/skala/biaya GPT-5/GPT-5.2/GPT-6.x, Claude Opus 4.5/5.6, DeepSeek-V3 (671B/37B aktif, 14,8T token, 2,788M H800-jam, $5,576 juta), Llama 3.1 405B (15,6T token, 3,8e25 FLOP); frontier efisiensi TinyStories, Phi-1, Cramming, BitNet b1.58 2B4T, BitDistill, R1-Distill-Qwen-1.5B, Artifact Distillation; definisi metrik kemampuan/byte, /FLOP, /dolar; rencana eksperimen "red-bean tiny model" (artefak ≤1 MB, latih <30 hari, benchmark pemulihan perilaku).
- Dataset `data/worldbank_pm25_air_pollution_2019_2023.txt`: indikator `EN.ATM.PM25.MC.M3`
  (PM2.5 air pollution, mean annual exposure, micrograms per cubic meter) 10 negara x 5 tahun
  2019-2023, 50 baris, **1 desimal** (ROUND_HALF_UP), lastupdated 2026-12-16, 50/50 nilai terisi,
  rentang 7,0-70,6 (United States 7,0; Nigeria 70,6).
- `scripts/benchmark_worldbank_pm25_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM, MAX, MIN,
  COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 1`; laporan
  `reports/BENCHMARK_WORLDBANK_PM25_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v23.sh`: benchmark lintas sumber v23 — 27 sumber data nyata
  (agregat repo + 26 indikator World Bank termasuk `EN.ATM.PM25.MC.M3` 1 desimal), 2867/2867 tugas;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V23.md`; `scripts/audit_validation.sh` memakai v23;
  `scripts/benchmark_artifact_size.sh` + T82 label 26 dataset; T84 ekspektasi 2867/2867 sources=27.
- `tests/accept/T130.sh` -> `T130 OK`; `docs/INSIGHTS.md` siklus 29 (World Bank API metadata +
  data + World Bank Data page CC BY-4.0 + WHO Ambient air pollution fact sheet 23 Dec 2026);
  README tabel gelombang 23.

## [0.85.0] — 2027-01-02 — P33: B2 gelombang 22 (populasi usia 65+ SP.POP.65UP.TO.ZS 1 desimal) + INSIGHTS siklus 28

### Added
- Dataset `data/worldbank_population_65plus_2019_2023.txt`: indikator `SP.POP.65UP.TO.ZS`
  (population ages 65 and above, % of total population) 10 negara x 5 tahun 2019-2023, 50 baris,
  **1 desimal** (ROUND_HALF_UP), lastupdated 2026-12-16, 50/50 nilai terisi, rentang 3,0-29,6
  (Nigeria 3,0; Japan 29,6).
- `scripts/benchmark_worldbank_pop65_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM, MAX, MIN,
  COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 1`; laporan
  `reports/BENCHMARK_WORLDBANK_POP65_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v22.sh`: benchmark lintas sumber v22 — 26 sumber data nyata
  (agregat repo + 25 indikator World Bank termasuk `SP.POP.65UP.TO.ZS` 1 desimal), 2757/2757 tugas;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V22.md`; `scripts/audit_validation.sh` memakai v22;
  `scripts/benchmark_artifact_size.sh` + T82 label 25 dataset; T84 ekspektasi 2757/2757 sources=26.
- `tests/accept/T129.sh` -> `T129 OK`; `docs/INSIGHTS.md` siklus 28 (World Bank API metadata +
  data + World Bank Data page + UN DESA WPP 2024); README tabel gelombang 22.

## [0.84.0] — 2027-01-02 — P32: `rb1 repl` interaktif (P33) + gelombang 21 (P31)

### Added
- `rb1 repl <model.rbn> [--decimals N] [--round …] [--fuzzy] [--synonyms] [--sentence] [--json]`:
  mode interaktif deterministik — membaca baris `instruksi | angka` dari stdin, satu jawaban per
  baris (format sama dengan `rb1 ask`, `--json` sama dengan `ask --json`), komentar `#` dan baris
  kosong diabaikan, `keluar`/`exit`/`quit` mengakhiri sesi, galat per baris `ERROR: …` tanpa
  menghentikan sesi, ringkasan `REPL_DONE lines=… answered=… unknown=… errors=…` di stderr.
  `tests/accept/T128.sh` → `T128 OK` (9 kelompok skenario); README bagian **Mode interaktif**;
  `docs/QUALITY.md` Q11.

## [0.83.0] — 2027-01-02 — P31: B2 gelombang 21 (kematian balita SH.DYN.MORT 1 desimal) + INSIGHTS siklus 27

### Added
- Dataset `data/worldbank_under5_mortality_2019_2023.txt`: indikator `SH.DYN.MORT` (tingkat kematian
  balita per 1.000 kelahiran hidup) 10 negara x 5 tahun 2019-2023, 50 baris, **1 desimal**
  (ROUND_HALF_UP), lastupdated 2026-12-16, 50/50 nilai terisi, rentang 2,4-117,6.
- `scripts/benchmark_worldbank_under5_mortality_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM,
  MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 1`; laporan
  `reports/BENCHMARK_WORLDBANK_UNDER5_MORTALITY_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v21.sh`: benchmark lintas sumber v21 — 25 sumber data nyata
  (agregat repo + 24 indikator World Bank termasuk `SH.DYN.MORT` 1 desimal), 2647/2647 tugas;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V21.md`; `scripts/audit_validation.sh` memakai v21;
  `scripts/benchmark_artifact_size.sh` + T82 label 24 dataset.
- `tests/accept/T127.sh`: dataset kematian balita 1 desimal + benchmark 110/110 + lintas sumber v21
  2647/2647 dari 25 sumber; T84 diperbarui ke audit v21.
- `docs/INSIGHTS.md`: siklus 27 (P31 — sumber nyata World Bank API `SH.DYN.MORT` + UNICEF DATA
  under-five mortality).

## [0.82.0] — 2027-01-01 — P30: B2 gelombang 20 (lahan pertanian AG.LND.AGRI.ZS 2 desimal) + INSIGHTS siklus 26 + version manager/launcher + docs visual/QUALITY

### Added
- Dataset `data/worldbank_agri_land_2019_2023_2dp.txt`: indikator `AG.LND.AGRI.ZS` (lahan pertanian
  % luas lahan) 10 negara x 5 tahun 2019-2023, 50 baris, **2 desimal** (ROUND_HALF_UP), lastupdated
  2026-12-16, 50/50 nilai terisi, rentang 12,64-77,08.
- `scripts/benchmark_worldbank_agri_land_decimal_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM,
  MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 2`; laporan
  `reports/BENCHMARK_WORLDBANK_AGRI_LAND_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v20.sh`: benchmark lintas sumber v20 — 24 sumber data nyata
  (agregat repo + 23 indikator World Bank termasuk `AG.LND.AGRI.ZS` 2 desimal), 2537/2537 tugas;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V20.md`.
- `tests/accept/T126.sh`: dataset lahan pertanian 2 desimal + benchmark 110/110 + lintas sumber v20
  2537/2537 dari 24 sumber; `scripts/audit_validation.sh` memakai v20.
- `docs/INSIGHTS.md`: siklus 26 (P30 — sumber nyata World Bank API `AG.LND.AGRI.ZS` + halaman
  indikator World Bank, FAO, CC BY-4.0).

- `docs/assets/`: `logo.png` (512x512) + `logo.ico` (16..256), `screenshot-cli.png`,
  `screenshot-http.png`, `flow-15-experts.gif` (animasi router + 15 expert, 2 kueri SUM lalu
  MAX), `demo.webm` (8 dtk VP9+Opus, audio nada prosedural ffmpeg = simulasi) — semuanya
  dirender dari keluaran nyata `build/rb1` oleh `scripts/make_visual_assets.sh`.
- README: bagian **Demo visual** (GIF animasi + 2 screenshot + tautan WebM) dan logo di kepala README.
- `docs/QUALITY.md`: checklist pengalaman inti produk utama (mesin instruksi deterministik
  15 expert) + standar pembanding.
- `.github/workflows/release-binaries.yml`: arsip rilis menyertakan `docs/assets/` (logo + aset visual).
- `scripts/rb1-manager.sh`: version manager & launcher `rb1-manager` — `install`, `use`/`switch`,
  `reinstall`, `remove`, `list`, `current`, `run`, `path`, `remote`, `doctor`; verifikasi SHA256
  arsip rilis + smoke `rb1 --version`; data pengguna di `$RB1_VM_HOME/data` aman (tidak disentuh
  switch/reinstall/remove). Didokumentasikan di `docs/VERSION_MANAGER.md` + bagian README
  **Version manager & launcher**.
- `packaging/rb1.desktop` + `share/icons/rb1.{png,ico}` di arsip rilis (entri menu aplikasi Linux).
- `tests/accept/T125.sh`: 10 kelompok skenario version manager (install/switch/reinstall/remove,
  data utuh, checksum rusak ditolak, doctor, `.desktop`, workflow rilis).

## [0.81.0] — 2027-01-01 — P29: B2 gelombang 19 (indikator World Bank ke-22 — broadband tetap 2 desimal) + INSIGHTS siklus 25

### Added
- Dataset `data/worldbank_broadband_2019_2023_2dp.txt`: indikator `IT.NET.BBND.P2` (langganan
  broadband tetap per 100 penduduk) 10 negara x 5 tahun 2019-2023, 50 baris, **2 desimal**
  (ROUND_HALF_UP), lastupdated 2026-12-16, nilai 0,03-48,67 (Nigeria 0,03-0,05 kini nonzero;
  pada 1 desimal akan dibulatkan 0,0 sehingga PERCENT membagi nol).
- `scripts/benchmark_worldbank_broadband_decimal_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM,
  MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 2`; laporan
  `reports/BENCHMARK_WORLDBANK_BROADBAND_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v19.sh`: benchmark lintas sumber v19 — 23 sumber data nyata
  (agregat repo + 22 indikator World Bank termasuk `IT.NET.BBND.P2` 2 desimal), 2427/2427 tugas;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V19.md`.
- `tests/accept/T124.sh`: tes penerimaan dataset broadband 2 desimal + benchmark 110/110 + lintas
  sumber v19 (23 sumber, 2427/2427) → `T124 OK`; T84 diperbarui ke audit v19; `scripts/audit_validation.sh`
  memakai v19 dan rentang T07–T124; `scripts/benchmark_artifact_size.sh` menyertakan
  `data/worldbank_broadband_2019_2023_2dp.txt` (22 dataset World Bank); T82 label 22 dataset.

- `docs/INSIGHTS.md` siklus 25: metadata World Bank API `IT.NET.BBND.P2` (definisi fixed
  broadband >= 256 kbit/s, termasuk kabel/DSL/fiber/satelit, mengecualikan seluler; sumber
  World Telecommunication/ICT Indicators Database, ITU; topik Infrastructure) + halaman World
  Bank Data indikator (ITU, CC BY-4.0, label 2006–2024) + ITU "Measuring digital development:
  Facts and Figures 2024" (Internet use terus tumbuh, universality masih sulit di region
  berpendapatan rendah; kesenjangan urban-rural) + ITU DataHub (ratusan indikator ICT untuk
  ~200 ekonomi; contoh Swiss fixed-broadband 46,7 per 100 penduduk 2025); P29 selesai;
  kandidat siklus 26 (P27 Sprint 2 CSTLR-CPM lanjutan — UTAMA, P30 B2 gelombang 20 — UTAMA,
  P28 ringkasan JSON verify.sh — SEKUNDER).
- Versi 0.81.0 di CMake/OpenAPI/report; rilis docs `releases/v0.81.0/` (README, model card,
  model `.rbn` 471 B + `.rbn1` 135 B byte-identik v0.2.0–v0.80.0, data alias/sinonim); artefak
  B4 857.716 B (2,47%, 22 dataset World Bank).

### Fixed
- OPE-13: `tests/accept/T116.sh` baris 57 (`printf 'sampah | bukan angka\n' | "$RB1" batch --from-file`)
  diganti here-string `<<<'sampah | bukan angka'`; mode `--from-file` tidak membaca stdin sehingga
  `rb1` bisa keluar sebelum `printf` selesai → SIGPIPE 141 di bawah `pipefail` (terukur 71/2000 =
  3,55% pada biner v0.80.0). Pola `printf | "$RB1"` lain yang mengharapkan exit non-zero
  (T29:59, T38:50) atau membaca stdin penuh tidak terdampak.

## [0.80.0] — 2027-01-01 — P26: B2 gelombang 18 (indikator World Bank ke-21 — tingkat fertilitas) + INSIGHTS siklus 24

### Added
- Dataset `data/worldbank_fertility_2019_2023.txt`: indikator `SP.DYN.TFRT.IN` (tingkat
  fertilitas total, kelahiran per perempuan) 10 negara x 5 tahun 2019-2023, 50 baris, 1 desimal
  (ROUND_HALF_UP), lastupdated 2026-12-16, nilai 1,0-4,9. Kandidat broadband tetap
  `IT.NET.BBND.P2` ditolak untuk 1 desimal: Nigeria 2019-2022 dibulatkan ke 0,0 sehingga
  PERCENT membagi nol (perlu varian 2 desimal).
- `scripts/benchmark_worldbank_fertility_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM, MAX,
  MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 1`; laporan
  `reports/BENCHMARK_WORLDBANK_FERTILITY_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v18.sh`: benchmark lintas sumber v18 — 22 sumber data nyata
  (agregat repo + 21 indikator World Bank termasuk `SP.DYN.TFRT.IN`), 2317/2317 tugas; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V18.md`.
- `tests/accept/T123.sh`: tes penerimaan dataset fertilitas + benchmark 110/110 + lintas sumber
  v18 (22 sumber, 2317/2317) → `T123 OK`; T84 diperbarui ke audit v18; `scripts/audit_validation.sh`
  memakai v18 dan rentang T07–T123; `scripts/benchmark_artifact_size.sh` menyertakan
  `data/worldbank_fertility_2019_2023.txt` (21 dataset World Bank).

- `docs/INSIGHTS.md` siklus 24: metadata World Bank API `SP.DYN.TFRT.IN` (definisi total
  fertility rate; sumber UN World Population Prospects, NSO, Eurostat; topik Health/Gender) +
  UN DESA "World Population Prospects 2024" (edisi ke-28, 237 negara/area, 1.910 sensus
  1950–2023, 3.189 survei, proyeksi sampai 2100) + halaman World Bank Data indikator (CC BY-4.0,
  label 1960–2024) + UNFPA "World Population Dashboard" (data fertilitas, diperbarui tahunan);
  P26 selesai; kandidat siklus 25 (P27 Sprint 2 CSTLR-CPM, P28 ringkasan JSON verify.sh,
  P29 B2 gelombang 19 broadband 2 desimal).
- Versi 0.80.0 di CMake/OpenAPI/report; rilis docs `releases/v0.80.0/` (README, model card,
  model `.rbn` 471 B + `.rbn1` 135 B byte-identik v0.2.0–v0.79.0, data alias/sinonim); artefak
  B4 856.140 B (2,47%, 21 dataset World Bank).

### Fixed
- OPE-12: sisa pola pipe `| grep -q` di bawah `set -o pipefail` diganti here-string —
  `tests/accept/T109.sh` (`printf '%s' "$out" | grep -q` baris audit tail, flake SIGPIPE 141
  terukur 0,2–0,4% pada keluaran 2.925 B) dan 9 baris `"$RB1" --help 2>&1 | grep -q` di T102,
  T103, T104, T105 (2), T114, T115, T116, T118; T82 diperbarui ke label 21 dataset World Bank.

## [0.79.0] — 2027-01-01 — P25: hardening verify.sh (TMPDIR otomatis) + INSIGHTS siklus 23

### Added
- `docs/INSIGHTS.md` siklus 23: GNU Coreutils "mktemp: Create temporary file or directory"
  (`mktemp` mengelola pembuatan berkas/direktori sementara; contoh resmi memakai
  `TMPDIR`), Linux kernel "Tmpfs" (seluruh berkas di memori virtual; hilang saat unmount;
  tampil sebagai Shmem), Python `tempfile` (antarmuka sementara portabel), POSIX.1-2024
  Environment Variables (`TMPDIR` variabel lingkungan standar); P25 selesai; kandidat siklus 24
  (P26 B2 gelombang 18, P27 Sprint 2 CSTLR-CPM CSP/CFG, P28 ringkasan JSON verify.sh).
- Versi 0.79.0 di CMake/OpenAPI/report; rilis docs `releases/v0.79.0/` (README, model card,
  model `.rbn` 471 B + `.rbn1` 135 B byte-identik v0.2.0–v0.78.0, data alias/sinonim); artefak
  B4 854.653 B (2,47%, 20 dataset World Bank).

### Changed
- `scripts/verify.sh`: bila `TMPDIR` kosong dan `/tmp` punya bebas < 1 GiB (tmpfs sempit), otomatis
  memakai `.rb1-verify-tmp` di direktori induk repo dan membersihkannya lewat trap EXIT; log
  mencetak `TMPDIR=... (bebas /tmp N KB < 1048576 KB)`. Blok TMPDIR dipilih setelah `flock`
  (OPE-11) sehingga dua run bersamaan tidak berebut direktori sementara.

## [0.78.0] — 2026-12-31 — P24: B2 gelombang 17 (indikator World Bank ke-20 — penggunaan energi) + INSIGHTS siklus 22

### Added
- Dataset `data/worldbank_energy_use_2019_2023.txt`: indikator `EG.USE.PCAP.KG.OE` (penggunaan
  energi per kapita, kg setara minyak) 10 negara x 5 tahun 2019-2023, 50 baris, 1 desimal
  (ROUND_HALF_UP), lastupdated 2026-12-16, nilai 320,9-6700,9.
- `scripts/benchmark_worldbank_energy_use_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM, MAX,
  MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 1`; laporan
  `reports/BENCHMARK_WORLDBANK_ENERGY_USE_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v17.sh`: benchmark lintas sumber v17 — 21 sumber data nyata
  (agregat repo + 20 indikator World Bank), 2207/2207 tugas; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V17.md`.
- `tests/accept/T122.sh`: tes penerimaan dataset energi + benchmark 110/110 + lintas sumber v17
  (21 sumber, 2207/2207) → `T122 OK`; T84 diperbarui ke audit v17; `scripts/audit_validation.sh`
  memakai v17 dan rentang T07–T122; `scripts/benchmark_artifact_size.sh` menyertakan
  `data/worldbank_energy_use_2019_2023.txt`.

- `docs/INSIGHTS.md` siklus 22: IEA "Energy Statistics Data Browser" (16 topik energi,
  170+ negara/region, last updated 28 Sep 2026, CC BY 4.0) + IEA "World Energy Outlook 2026"
  (19 Nov 2026, CC BY 4.0) + metadata World Bank API `EG.USE.PCAP.KG.OE` (IEA, definisi
  energi primer sebelum transformasi); P24 selesai; kandidat siklus 23 (P25 hardening TMPDIR
  verify.sh, P26 B2 gelombang 18, P27 Sprint 2 CSTLR-CPM CSP/CFG).
- Versi 0.78.0 di CMake/OpenAPI/report; rilis docs/data `releases/v0.78.0/` (README, model
  card, model `.rbn` 471 B + `.rbn1` 135 B byte-identik v0.2.0–v0.77.0, data alias/sinonim);
  artefak B4 854.653 B (2,47%, 20 dataset World Bank).

## [0.77.0] — 2026-12-31 — P22: B2 gelombang 16 (indikator World Bank ke-19 — langganan seluler) + INSIGHTS siklus 21

### Added
- Dataset `data/worldbank_mobile_2019_2023.txt`: indikator `IT.CEL.SETS.P2` (langganan seluler
  per 100 penduduk) 10 negara x 5 tahun 2019-2023, 50 baris, 1 desimal (ROUND_HALF_UP),
  lastupdated 2026-12-16.
- `scripts/benchmark_worldbank_mobile_tasks.sh`: 110 tugas (10 negara x 11 tugas: SUM, MAX, MIN,
  COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan `--decimals 1`; laporan
  `reports/BENCHMARK_WORLDBANK_MOBILE_V1.md` (110/110 lulus).
- `scripts/benchmark_rb2_crosssource_v16.sh`: benchmark lintas sumber v16 — 20 sumber data nyata
  (agregat repo + 19 indikator World Bank), 2097/2097 tugas; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V16.md`.
- `tests/accept/T121.sh`: tes penerimaan dataset seluler + benchmark 110/110 + lintas sumber v16
  (20 sumber, 2097/2097) → `T121 OK`.
- `scripts/audit_validation.sh` memakai v16 dan rentang T07–T121; `scripts/benchmark_artifact_size.sh`
  menyertakan `data/worldbank_mobile_2019_2023.txt`.

- `docs/INSIGHTS.md` siklus 21: ITU "Measuring digital development: Facts and Figures 2026"
  (6,3 miliar / 76% penduduk dunia online 2026; 2 miliar offline; kepemilikan ponsel lebih
  tinggi dari penggunaan internet) + metadata World Bank API `IT.CEL.SETS.P2` + halaman WDI
  (1.400 indikator, 217 ekonomi); P22 selesai; kandidat siklus 22 (P23 Sprint 1 CSTLR-CPM,
  P24 B2 gelombang 17, P25 hardening TMPDIR verify.sh).
- Versi 0.77.0 di CMake/OpenAPI/report; rilis docs/data `releases/v0.77.0/` (README, model
  card, model `.rbn` 471 B + `.rbn1` 135 B byte-identik v0.2.0–v0.76.0, data alias/sinonim);
  artefak B4 853.044 B (2,47%, 19 dataset World Bank).

## [0.76.0] — 2026-12-31 — P21: perbaikan OPE-10 (here-string tests/accept) + OPE-9 (aset v0.1.0) + validasi berkala + INSIGHTS siklus 20

### Changed
- 242 baris `echo "$var" | grep -q ...` di 47 berkas `tests/accept/*.sh` diganti menjadi
  `grep -q ... <<<"$var"` untuk menutup kelas flake SIGPIPE dengan `set -o pipefail`
  (T109 dkk, OPE-10; kelas sama dengan T104 yang diperbaiki v0.72.0). Total 325 here-string
  di 79 berkas; `bash -n` seluruh `tests/accept/*.sh` OK; subset tes T109/T118/T112/T104/T15/T33
  lulus dengan biner lokal.
- **OPE-9 (low, historis v0.1.0) selesai**: aset GitHub Release v0.1.0 diselaraskan dengan
  tag `v0.1.0` (README.md diunggah dari `releases/v0.1.0/README.md`; RB1_MODEL_CARD.md,
  RB1_REPORT.md, SHA256SUMS format `*nama` dari tag); unduhan segar `sha256sum -c SHA256SUMS`
  → 5/5 OK.
- `reports/RB1_PERIODIC_VALIDATION_2026_12_31.md`: laporan validasi berkala (bukti v0.75.0 +
  status OPE-9/OPE-10 + kesenjangan/keputusan owner).
- `docs/INSIGHTS.md` siklus 20: GitHub Docs "About releases" + GNU Coreutils manual "sha2
  utilities" (`sha256sum -c`); P21 selesai; kandidat siklus 21 (P22 B2 gelombang 16, P23
  Sprint 1 CSTLR-CPM Datalog).
- Versi 0.76.0 di CMake/OpenAPI/report; biner Linux 513.232 B; artefak B4 851.492 B (2,46%);
  model card `Benchmark Version` = `verify.sh` T07–T120; rilis docs/hygiene (model
  byte-identik v0.2.0–v0.75.0).

## [0.75.0] — 2026-12-31 — Benchmark lintas sumber v15 (INSIGHTS P20: pertumbuhan PDB World Bank) + INSIGHTS siklus 19

### Added
- `data/worldbank_gdp_growth_2019_2023.txt`: indikator World Bank `NY.GDP.MKTP.KD.ZG` (GDP
  growth annual %), 10 negara × 5 tahun = 50 baris, 1 desimal (termasuk 11 nilai negatif),
  lastupdated 2026-12-16.
- `scripts/benchmark_worldbank_gdp_growth_tasks.sh`: 110 tugas (7 agregat + DIFF/PERCENT/MODE/RANK,
  `--decimals 1`, ekspektasi awk terpisah dengan pembulatan negatif simetris) → 110/110;
  laporan `reports/BENCHMARK_WORLDBANK_GDP_GROWTH_V1.md`.
- `scripts/benchmark_rb2_crosssource_v15.sh`: 19 sumber data nyata (repo + 18 indikator World
  Bank) → **1987/1987 tugas**, `RB2_CROSSSOURCE_BENCH_V15_OK total=1987/1987 sources=19`,
  laporan `reports/RB2_CROSSSOURCE_BENCH_V15.md`.
- `tests/accept/T120.sh`: dataset 50 baris 1 desimal (negatif diizinkan), benchmark pertumbuhan
  PDB 110/110, lintas sumber v15 1987/1987 dari 19 sumber.
- `docs/INSIGHTS.md` siklus 19: World Bank API `NY.GDP.MKTP.KD.ZG` + WDI Economy; P20 selesai;
  kandidat siklus 20 (P21 OPE-9 + validasi berkala, P22 B2 gelombang 16).

### Changed
- `scripts/audit_validation.sh` memakai v15; `scripts/benchmark_artifact_size.sh` menghitung
  18 dataset World Bank (label `Data (alias, sinonim, 18 dataset World Bank)`); `tests/accept/T84.sh`
  dan `T82.sh` diperbarui.
- Versi 0.75.0 di CMake/OpenAPI/report; biner Linux 513.232 B; artefak B4 851.492 B (2,46%);
  model card `Benchmark Version` = `verify.sh` T07–T120.

## [0.74.0] — 2026-12-31 — Dossier kesiapan RB1/RB2 v3 (INSIGHTS P19) + INSIGHTS siklus 18

### Added
- `reports/RB1_READINESS_V3.md`: dossier kesiapan RB1/RB2 berbasis bukti terverifikasi v0.73.0
  (T07–T119, lintas sumber v14 1877/1877 dari 18 sumber, artefak 850.026 B / 2,46%, 73 rilis
  terchecksum, OpenAPI 16 path v0.73.0, biner Linux/Windows + smoke arsip, LTC gate/CI,
  verifikasi silang HOME-4, ringkasan perubahan sejak v2, klaim vs bukti, kesenjangan, rekomendasi).
- `docs/INSIGHTS.md` siklus 18: 2 sumber nyata (SLSA v1.0 specification; NIST SP 800-218 SSDF
  v1.1), kebutuhan pengguna (bahan keputusan clear RB1/RB2 dengan bukti terkini), status P19
  selesai, kandidat siklus 19 (P20 B2 gelombang 15 indikator World Bank ke-18, P21 tindak lanjut
  OPE-9 + laporan validasi berkala).

### Changed
- Versi 0.74.0 di CMake/OpenAPI/report; biner Linux 513.232 B; artefak B4 850.026 B (2,46%);
  model card `Benchmark Version` = `verify.sh` T07–T119; rilis docs-only (model byte-identik
  v0.2.0–v0.73.0).

## [0.73.0] — 2026-12-31 — Benchmark lintas sumber v14 (P18: belanja kesehatan World Bank) + INSIGHTS siklus 17

### Added
- Dataset World Bank baru `data/worldbank_health_2019_2023.txt`: indikator `SH.XPD.CHEX.GD.ZS`
  (current health expenditure % of GDP), 10 negara × 5 tahun = 50 baris, 1 angka desimal
  (2.7–18.5), lastupdated 2026-12-16 (T119).
- `scripts/benchmark_worldbank_health_tasks.sh`: 110 tugas (7 agregat + DIFF/PERCENT/MODE/RANK,
  `--decimals 1`) dengan ekspektasi awk terpisah → 110/110; laporan
  `reports/BENCHMARK_WORLDBANK_HEALTH_V1.md` (T119).
- `scripts/benchmark_rb2_crosssource_v14.sh`: benchmark lintas sumber v14 — 18 sumber data
  nyata (agregat repo + 17 indikator World Bank) → **1877/1877 tugas**,
  `RB2_CROSSSOURCE_BENCH_V14_OK total=1877/1877 sources=18`, laporan
  `reports/RB2_CROSSSOURCE_BENCH_V14.md` (T119).
- `tests/accept/T119.sh`: dataset belanja kesehatan 50 baris 1 desimal + indikator di header,
  benchmark kesehatan 110/110, benchmark lintas sumber v14 1877/1877 dari 18 sumber.
- `docs/INSIGHTS.md` siklus 17: 2 sumber nyata (World Bank API `SH.XPD.CHEX.GD.ZS`; WHO Global
  Health Expenditure Database), kebutuhan pengguna, status P18 selesai, kandidat siklus 18
  (P19 validasi akhir bulan + dossier kesiapan RB1/RB2, P20 B2 gelombang 15).

### Changed
- `scripts/audit_validation.sh` memakai benchmark lintas sumber v14 → `RB2_AUDIT_OK
  cross=1877/1877 sources=18`; `tests/accept/T84.sh` diperbarui.
- `scripts/benchmark_artifact_size.sh` menghitung 17 dataset World Bank (label
  `Data (alias, sinonim, 17 dataset World Bank)`); `tests/accept/T82.sh` diperbarui.
- Versi 0.73.0 di CMake/OpenAPI/report; biner Linux 513.232 B; artefak B4 850.026 B (2,46%);
  model card `Benchmark Version` = `verify.sh` T07–T119.

## [0.72.0] — 2026-12-31 — `rb1 vault record --from-file <path>` (INSIGHTS P17) + INSIGHTS siklus 16

### Added
- `rb1 vault record <vault.idx> <facts.txt> --from-file <path> [--json]` membaca fakta batch
  `instruksi | angka` dari berkas (komentar `#` dan baris kosong dilewati, CRLF didukung,
  validasi atomik tetap: satu baris invalid/instruksi asing → seluruh batch ditolak tanpa
  menulis berkas); keluaran teks `RECORDED … EXPERT=… SOURCE=… APPENDED=0|1` dan JSONL sama
  dengan `--batch`; berkas kosong → tanpa output exit 0 (T118).
- Galat baru: `Missing from-file path` (termasuk path kosong), `Cannot open from-file: <path>`,
  `Cannot combine --batch with --from-file` (dua arah) (T118).
- `tests/accept/T118.sh`: 13 kelompok skenario — from-file teks/json, paritas dengan stdin
  `--batch`, CRLF/komentar, baris invalid + instruksi asing atomik, berkas kosong, path
  hilang/kosong, kombinasi `--batch` ditolak, opsi asing, idempoten, mode posisional lama,
  usage.
- `docs/INSIGHTS.md` siklus 16: 2 sumber nyata (PostgreSQL psql `-f/--file`; SQLite CLI
  `.read FILE`), kebutuhan pengguna, status P17 selesai, kandidat siklus 17 (P18 B2 gelombang
  14 indikator World Bank ke-17, P19 laporan validasi akhir bulan + dossier kesiapan
  RB1/RB2).

### Changed
- Usage `rb1 --help` baris `vault record` dan `docs/research/RB1_API_V1.md` mencatat
  `--from-file <path>`.
- `tests/accept/T104.sh`: cek keluaran multi-baris `--sentence` memakai here-string (bukan
  pipe `echo | grep -q`) sehingga tidak flaky SIGPIPE dengan `pipefail` saat beban tinggi.
- Versi 0.72.0 di CMake/OpenAPI/report; biner Linux 513.232 B; artefak B4 848.526 B (2,45%);
  model card `Benchmark Version` = `verify.sh` T07–T118.

## [0.71.0] — 2026-12-31 — Benchmark lintas sumber v13 (P16: inflasi World Bank) + INSIGHTS siklus 15

### Added
- Dataset World Bank baru `data/worldbank_inflation_2019_2023.txt`: indikator `FP.CPI.TOTL.ZG`
  (inflasi harga konsumen, % tahunan), 10 negara × 5 tahun (2019–2023) = 50 baris, 1 angka
  desimal (termasuk nilai negatif/deflasi Jepang 2021 = -0,2 dan nol), lastupdated API
  2026-12-16 (T117).
- `scripts/benchmark_worldbank_inflation_tasks.sh`: 110 tugas inflasi 1 desimal
  (`--decimals 1`, 7 agregat + DIFF/PERCENT/MODE/RANK, ekspektasi awk terpisah) → 110/110,
  laporan `reports/BENCHMARK_WORLDBANK_INFLATION_V1.md` (T117).
- `scripts/benchmark_rb2_crosssource_v13.sh`: benchmark lintas sumber v13 — 17 sumber data
  nyata (agregat repo + 16 indikator World Bank) → **1767/1767 tugas**,
  `RB2_CROSSSOURCE_BENCH_V13_OK total=1767/1767 sources=17`, laporan
  `reports/RB2_CROSSSOURCE_BENCH_V13.md` (T117).
- `tests/accept/T117.sh`: dataset inflasi 50 baris 1 desimal (termasuk negatif), header
  indikator, benchmark inflasi 110/110, benchmark lintas sumber v13 1767/1767 dari 17 sumber.
- `docs/INSIGHTS.md` siklus 15: 2 sumber nyata (World Bank `FP.CPI.TOTL.ZG` — sumber IMF
  International Financial Statistics, CC BY-4.0; World Bank Indicators API documentation),
  kebutuhan pengguna, status P16 selesai, kandidat siklus 16 (P17 `rb1 vault record
  --from-file <path>`, P18 B2 gelombang 14 indikator ke-17).

### Changed
- `scripts/audit_validation.sh` memakai benchmark lintas sumber v13 → `RB2_AUDIT_OK
  cross=1767/1767 sources=17`; `tests/accept/T84.sh` diperbarui.
- `scripts/benchmark_artifact_size.sh` menghitung 16 dataset World Bank (label
  `Data (alias, sinonim, 16 dataset World Bank)`); `tests/accept/T82.sh` diperbarui.
- Versi 0.71.0 di CMake/OpenAPI/report; biner Linux 513.232 B; artefak B4 846.240 B (2,44%);
  model card `Benchmark Version` = `verify.sh` T07–T117.

## [0.70.0] — 2026-12-31 — `rb1 batch --from-file <path>` (INSIGHTS P15) + INSIGHTS siklus 14

### Added
- `rb1 batch <model> [--from-file <path>] ...` membaca baris input batch (`instruksi | angka`
  atau `instruksi | angka | harapan` dengan `--expect`) dari berkas, bukan stdin; stdin tidak
  dibaca saat `--from-file`; kompatibel `--expect`, `--allow-beda N`, `--csv`, `--csv --out`,
  `--decimals`, `--round`, `--fuzzy`, `--synonyms`; flag terakhir menang; berkas kosong →
  tanpa output exit 0 (audit `total=0 cocok=0 beda=0`) (T116).
- Galat baru: `Missing from-file path`, `Cannot open from-file: <path>`,
  `Cannot combine --from-file with --expect-file` (T116).
- `tests/accept/T116.sh`: 12 kelompok skenario — JSONL/CSV/`--out`, audit `--expect` +
  `--allow-beda`, stdin diabaikan, gabungan `--expect-file` ditolak, path hilang/kosong,
  berkas kosong, desimal + round, flag terakhir menang, perilaku lama, usage.
- `docs/INSIGHTS.md` siklus 14: 2 sumber nyata (Python `fileinput`; xargs `-a/--arg-file`),
  kebutuhan pengguna, status P15 selesai, kandidat siklus 15 (P16 B2 gelombang 13 indikator
  World Bank ke-16, P17 `rb1 vault record --from-file <path>`).

### Changed
- Usage `rb1 --help` baris `batch` dan `docs/research/RB1_API_V1.md` mencatat
  `[--from-file <path>]`.
- Versi 0.70.0 di CMake/OpenAPI/report; biner Linux 513.232 B; artefak B4 844.779 B (2,44%);
  model card `Benchmark Version` = `verify.sh` T07–T116.

## [0.69.0] — 2026-12-31 — `rb1 batch --allow-beda N` (INSIGHTS P14) + INSIGHTS siklus 13

### Added
- `rb1 batch <model> ... --allow-beda N` (dengan `--expect`/`--expect-file`): toleransi
  jumlah baris beda untuk CI — exit 0 bila `beda <= N`, exit 1 bila `beda > N`; default N=0
  mempertahankan perilaku lama; baris `BATCH_AUDIT` dan `BATCH_AUDIT_JSON` tidak berubah;
  berlaku untuk JSONL, `--csv`, `--csv --out`, dan stdin; flag terakhir menang (T115).
- Galat baru: `--allow-beda requires --expect or --expect-file` (termasuk nilai 0 tanpa
  audit), `Missing allow-beda value`, `Invalid allow-beda (0..1000000)` (T115).
- `tests/accept/T115.sh`: 12 kelompok skenario — default/0/1/2, ambang di bawah/sama dengan
  jumlah beda, semua cocok, UNKNOWN, `--csv`, `--csv --out`, stdin, tanpa audit, nilai invalid,
  flag terakhir menang, opsi asing + usage.
- `docs/INSIGHTS.md` siklus 13: 2 sumber nyata (ESLint CLI `--max-warnings`; GitLab CI/CD
  `allow_failure:exit_codes`), kebutuhan pengguna, status P14 selesai, kandidat siklus 14
  (P15 `rb1 batch --from-file <path>`, P16 B2 gelombang 13 indikator World Bank ke-16).

### Changed
- Usage `rb1 --help` baris `batch` dan `docs/research/RB1_API_V1.md` mencatat `--allow-beda N`.
- Versi 0.69.0 di CMake/OpenAPI/report; biner Linux 513.392 B; artefak B4 843.785 B (2,44%);
  model card `Benchmark Version` = `verify.sh` T07–T115.

## [0.68.0] — 2026-12-31 — `rb1 vault ask --from-file <path>` (INSIGHTS P13) + INSIGHTS siklus 12

### Added
- `rb1 vault ask <vault.idx> <instruction> [<numbers> | --from-file <path>]` membaca deretan
  angka dari berkas teks/CSV (pemisah spasi/tab/koma/titik koma, komentar `#` diabaikan,
  berkas kosong ditolak) dengan makna identik argumen posisi `<numbers>`; kompatibel dengan
  `--json`, `--decimals`, `--round`, `--fuzzy`, `--synonyms`, `--expect`, dan `--record`
  (fakta direkam dari angka berkas); `--record` + `--decimals` tetap ditolak (T114).
- Galat baru: `Missing from-file path`, `Cannot combine numbers argument with --from-file`,
  `Cannot open numbers file: <path>`, `Empty numbers file: <path>`,
  `Missing numbers (or --from-file)` (T114).
- `tests/accept/T114.sh`: 15 kelompok skenario — from-file teks/CSV/campuran/desimal,
  `--round` + `--expect`, `--json` + `--expect`, `--record` + `vault facts`, kombinasi
  ditolak, berkas hilang/kosong/token invalid, perilaku lama, opsi asing, usage.
- `docs/INSIGHTS.md` siklus 12: 2 sumber nyata (Python argparse "Arguments read from a file";
  curl `-K, --config <file>`), kebutuhan pengguna, status P13 selesai, kandidat siklus 13
  (P14 `rb1 batch --allow-beda N`, P15 `rb1 batch --from-file <path>`).

### Changed
- Usage `rb1 --help` baris `vault ask` dan `docs/research/RB1_API_V1.md` mencatat
  `--from-file <path>`.
- Versi 0.68.0 di CMake/OpenAPI/report; biner Linux 513.392 B; artefak B4 842.843 B (2,44%);
  model card `Benchmark Version` = `verify.sh` T07–T114.

## [0.67.0] — 2026-12-31 — Benchmark lintas sumber v12 (P9: luas hutan World Bank) + INSIGHTS siklus 11

### Added
- Dataset World Bank baru `data/worldbank_forest_2019_2023.txt`: indikator `AG.LND.FRST.K2`
  (luas hutan, km persegi), 10 negara × 5 tahun (2019–2023) = 50 baris, 1 angka desimal,
  lastupdated API 2026-12-16 (T113).
- `scripts/benchmark_worldbank_forest_tasks.sh`: 110 tugas luas hutan 1 desimal
  (`--decimals 1`, 7 agregat + DIFF/PERCENT/MODE/RANK, ekspektasi awk terpisah) → 110/110,
  laporan `reports/BENCHMARK_WORLDBANK_FOREST_V1.md` (T113).
- `scripts/benchmark_rb2_crosssource_v12.sh`: benchmark lintas sumber v12 — 16 sumber data
  nyata (agregat repo + 15 indikator World Bank) → **1657/1657 tugas**,
  `RB2_CROSSSOURCE_BENCH_V12_OK total=1657/1657 sources=16`, laporan
  `reports/RB2_CROSSSOURCE_BENCH_V12.md` (T113).
- `tests/accept/T113.sh`: dataset luas hutan 50 baris 1 desimal + header indikator, benchmark
  luas hutan 110/110, benchmark lintas sumber v12 1657/1657 dari 16 sumber.
- `docs/INSIGHTS.md` siklus 11: 2 sumber nyata (World Bank `AG.LND.FRST.K2` — data FAOSTAT
  CC BY-4.0 1990–2025; FAO Global Forest Resources Assessment 2025 — data nasional resmi 194
  negara, SDG 15.1.1/15.2.1), kebutuhan pengguna, status P9 selesai, kandidat siklus 12
  (P13 `rb1 vault ask --from-file`, P14 `rb1 batch --allow-beda N`).

### Changed
- `scripts/audit_validation.sh` memakai benchmark lintas sumber v12 → `RB2_AUDIT_OK
  cross=1657/1657 sources=16`; `tests/accept/T84.sh` diperbarui.
- `scripts/benchmark_artifact_size.sh` menghitung 15 dataset World Bank (label
  `Data (alias, sinonim, 15 dataset World Bank)`); `tests/accept/T82.sh` diperbarui.
- Versi 0.67.0 di CMake/OpenAPI/report; biner Linux 509.208 B; artefak B4 837.445 B (2,42%);
  model card `Benchmark Version` = `verify.sh` T07–T113.

## [0.66.0] — 2026-12-31 — Ringkasan audit JSON `BATCH_AUDIT_JSON` (P8) + `rb1 batch --csv --out` (P11) + INSIGHTS siklus 10

### Added
- `BATCH_AUDIT_JSON {"total":N,"cocok":X,"beda":Y}` di stderr setiap audit `rb1 batch`
  (`--expect`/`--expect-file`, JSONL maupun `--csv`), bersama baris lama
  `BATCH_AUDIT total=N cocok=X beda=Y`; tanpa audit stderr tetap kosong (T112).
- `rb1 batch <model> --csv --out <path>` menulis CSV RFC 4180 ke berkas (stdout kosong, berkas
  lama ditimpa); `--out` tanpa `--csv` ditolak (`--out requires --csv`), path hilang →
  `Missing out path`, gagal buka → `Cannot open out file: <path>`; exit code dan ringkasan
  audit tetap sama (T112).
- `docs/INSIGHTS.md` siklus 10: 2 sumber nyata (The Twelve-Factor App XI Logs; JSON Lines),
  kebutuhan pengguna, status P8 + P11 selesai, kandidat siklus 11 (P9 benchmark v12,
  P13 `vault ask --from-file`, P14 `--allow-beda N`).
- `tests/accept/T112.sh`: 9 kelompok skenario (JSON audit campuran/cocok/error, CSV + JSON,
  tanpa audit, `--out` isi sama dengan stdout, `--out` + audit, overwrite, galat opsi/path).

### Changed
- Usage `rb1 --help` baris `batch` menambah `[--out <path>]`; `docs/research/RB1_API_V1.md`
  baris `batch` mencatat `BATCH_AUDIT_JSON` dan `--out`.
- Versi 0.66.0 di CMake/OpenAPI/report; biner Linux 509.208 B; artefak B4 835.741 B (2,42%);
  model card `Benchmark Version` = `verify.sh` T07–T112.

## [0.65.0] — 2026-12-31 — `rb1 vault ask --round/--expect` (INSIGHTS P12: paritas penuh CLI ↔ HTTP vault) + INSIGHTS siklus 9

### Added
- `rb1 vault ask <vault.idx> <instruction> <numbers>` menerima `--round half-up|half-even|trunc`
  (default `half-up`) dan `--expect <nilai>`: teks `AUDIT=COCOK`/`AUDIT=BEDA` + exit 0/1
  (seperti `rb1 ask --expect`), `--json` menambah `expect`/`match` dan tetap memuat `source`;
  `UNKNOWN` + `--expect` → `UNKNOWN` + `AUDIT=BEDA` exit 1 (JSON `known:false`, `match:false`);
  normalisasi numerik (`15.0` = `15`, `-1.20` = `-1.2`); `--record` + `--expect` tetap merekam
  fakta integer; galat `Invalid round mode: …`, `Missing round mode`, `Invalid expect value: …`,
  `Missing expect value` (T111).
- `docs/INSIGHTS.md` siklus 9: 2 sumber nyata (The Twelve-Factor App X Dev/prod parity;
  POSIX.1-2024 Utility Conventions Exit Status), kebutuhan pengguna, status P12 selesai,
  kandidat siklus 10 (P8 ringkasan audit JSON, P9 benchmark v12, P11 `--csv --out`,
  P13 `rb1 vault ask --from-file`).
- `tests/accept/T111.sh`: 10 kelompok skenario CLI vault (default, `--round`, `--expect`
  cocok/beda, `--json`, normalisasi, UNKNOWN, galat opsi, `--record` + `--expect`).

### Changed
- Usage `rb1 --help` baris `vault ask` menambah `[--round …]` dan `[--expect <nilai>]`;
  `docs/research/RB1_API_V1.md` baris `vault ask` diperbarui.
- Versi 0.65.0 di CMake/OpenAPI/report; biner Linux 508.952 B; artefak B4 834.077 B (2,41%);
  model card `Benchmark Version` = `verify.sh` T07–T111.

## [0.64.0] — 2026-12-31 — Audit HTTP `POST /v1/vault/ask` (`round` + `expect`) + INSIGHTS siklus 8

### Added
- `POST /v1/vault/ask` menerima field opsional `round` (`half-up|half-even|trunc`, default
  `half-up`) dan `expect` (angka): respons JSON menambah `expect` (string) dan `match`
  (boolean); `UNKNOWN` + `expect` → `known:false`, `match:false`, `source` kosong; angka
  harapan dibandingkan numerik ter-normalisasi (`15.0` = `15`, `-1.20` = `-1.2`); nilai
  `round`/`expect` invalid → 400; tanpa `expect` respons tidak berubah; `source` berkas vault
  pemenang tetap dikembalikan (T110).
- `docs/INSIGHTS.md` siklus 8: 2 sumber nyata (RFC 9110 HTTP Semantics; W3C PROV-O), kebutuhan
  pengguna, status P10 selesai, kandidat siklus 9 (P8 ringkasan audit JSON, P9 benchmark v12,
  P11 `--csv --out`, P12 `rb1 vault ask --round/--expect` CLI).
- `tests/accept/T110.sh`: tes server vault (start/stop bersih) — default tanpa `expect`/`match`,
  `round` half-up/half-even/trunc, `expect` cocok/beda (tetap HTTP 200), normalisasi angka,
  `UNKNOWN` + `expect`, `round`/`expect` invalid → 400.

### Changed
- `scripts/ltc_gate.py`: memindai baris baru pada diff staged + seluruh isi berkas baru
  (atau `--files` penuh) sehingga kode lama di berkas yang diubah tidak memicu false positive
  `api_key_assignment`; `.gitignore` menambah `__pycache__/`, `*.pyc`, `reports/local/` dan
  berkas `__pycache__` yang sempat ikut ter-commit di v0.63.0 dihapus dari repo (temuan minor
  HOME-4).
- `docs/LTC_REDBEAN.md`: bagian gate diperbarui sesuai perilaku baru.
- `docs/research/RB1_OPENAPI.yaml`: `/v1/vault/ask` request properties `round` (enum + default)
  dan `expect` (number), response properties `expect` + `match`; versi 0.64.0; path tetap 16.
- `docs/research/RB1_API_V1.md`: baris `/v1/vault/ask` mencatat `round`/`expect` (T110).
- Versi 0.64.0 di CMake/OpenAPI/report; biner Linux 508.952 B; model card `Benchmark Version` =
  `verify.sh` T07–T110.

## [0.63.0] — 2026-12-30 — Gate & CI LTC untuk klaster red-bean (profil `red-bean`) + status proprietary

### Added
- Salinan LTC v0.2.1 di `ltc/` (`ltc_core.py`, `ltc_client.py`, `ltc_server.py`, `ltc_cli.py`,
  `VERSION`, `tests/ci_acceptance.sh`, `tests/test_unit.py`, `tests/test_acceptance.py`,
  `tests/load_test.py`, `tests/test_redbean_flow.py`, `examples/thread_flow_demo.py`,
  `examples/redbean_flow_demo.py`, `scripts/healthcheck.sh`) untuk CI standalone dan gate.
- `.github/workflows/ltc-acceptance.yml`: menjalankan `bash ltc/tests/ci_acceptance.sh` di
  setiap push/PR (tanpa sudo/systemd; server standalone + `LTC_HOME` terisolasi 0700/0600).
- `scripts/ltc_gate.py`: gate pre-commit — memindai berkas staged (atau `--files`) lewat
  `process(zone="B", profile="red-bean")`; K3 dengan redaksi > 0 ditolak; policy freepi untuk
  K1/K2/K3 harus `false` (`REDBEAN_FREEPI_FORBIDDEN`); folder `ltc/` dilewati.
- `docs/LTC_REDBEAN.md`: aturan keras LTC untuk klaster red-bean (raw K3 hanya Zona A, turunan
  teredaksi/hash ke Zona B, freepi dilarang permanen, audit log), cara menjalankan CI/gate/CLI,
  dan batas jujur; catatan status proprietary (pilot 30 Des 2026, penuh awal Februari 2027).
- `tests/accept/T109.sh`: menjalankan `ci_acceptance.sh` (9 langkah PASS), memeriksa berkas
  integrasi + workflow, menguji gate pada berkas bersih (OK) dan berkas K3 sintetis (tolak),
  policy K3 mentah → B (exit 3 `K3_ONLY_ZONE_A`), turunan K3 → B (exit 0 `K3_DERIVATIVE_ONLY`),
  freepi K1/K2/K3 ditolak (`REDBEAN_FREEPI_FORBIDDEN`), K3 → Zona A boleh, audit hash chain
  valid dan audit tail tanpa data mentah.

### Changed
- `README.md`: baris rilis v0.63.0 + baris fitur gate & CI LTC; dua frasa publik dihaluskan menjadi "peta arah" dan "berjalan di browser"
  (menghindari false positive pola `address_street` LTC pada dokumen publik).
- `docs/INSIGHTS.md` siklus 7: catatan implementasi v0.63.0 (adopsi LTC, bukan siklus riset baru).
- Versi 0.63.0 di CMake/OpenAPI/report; biner Linux tetap 504.704 B; model card `Benchmark Version`
  = `verify.sh` T07–T109.

## [0.62.0] — 2026-12-30 — `rb1 batch --csv` (INSIGHTS P7: keluaran CSV audit) + INSIGHTS siklus 7

### Added
- `rb1 batch <model> --csv`: keluaran CSV RFC 4180 berheader
  `instruksi,angka,harapan,hasil,status` — status `OK`/`UNKNOWN` tanpa audit, `COCOK`/`BEDA`
  dengan `--expect`/`--expect-file`, `ERROR: <pesan>` untuk baris invalid (tetap dihitung beda);
  field dengan koma/kutip/baris baru dikutip dan kutip digandakan; `BATCH_AUDIT` di stderr dan
  exit code 0/1 tetap sama; kompatibel `--decimals`, `--round`, `--fuzzy`, `--synonyms` (T108).
- `docs/INSIGHTS.md` siklus 7: 2 sumber nyata (RFC 4180; OWASP CSV Injection), kebutuhan
  pengguna, status P7 selesai, kandidat siklus 8 (P8 ringkasan audit JSON, P9 benchmark v12,
  P10 `round`/`expect` di `/v1/vault/ask`, P11 `--csv --out`).
- `tests/accept/T108.sh`: 9 kelompok skenario (CSV biasa, audit campuran, `--expect-file`,
  normalisasi harapan, `--decimals`/`--round`, UNKNOWN, baris error, quoting RFC 4180, opsi asing).

### Changed
- Usage `rb1 --help` baris `batch` menambah `[--csv]`; versi 0.62.0 di CMake/OpenAPI/report;
  biner Linux 504.704 B; model card `Benchmark Version` = `verify.sh` T07–T108.

## [0.61.0] — 2026-12-30 — Audit HTTP `POST /v1/ask` (`round` + `expect`) + INSIGHTS siklus 6

### Added
- `POST /v1/ask` menerima field opsional `round` (`half-up|half-even|trunc`, default `half-up`)
  dan `expect` (angka): respons JSON menambah `expect` (string) dan `match` (boolean);
  `UNKNOWN` + `expect` → `known:false`, `match:false`; angka harapan dibandingkan numerik
  ter-normalisasi (`15.0` = `15`, `-1.20` = `-1.2`); nilai `round`/`expect` invalid → 400 (T107).
- `docs/INSIGHTS.md` siklus 6: 3 sumber nyata (IEEE Std 754-2019; OpenAPI Specification v3.1.0;
  RFC 9457 Problem Details for HTTP APIs), kebutuhan pengguna, status P6 selesai, kandidat
  siklus 7 (P7 batch `--csv`, P8 ringkasan audit JSON, P9 benchmark v12, P10 `round`/`expect`
  di `/v1/vault/ask`).
- `tests/accept/T107.sh`: tes server (start/stop bersih) — default tanpa `expect`/`match`,
  `round` half-up/half-even/trunc, `expect` cocok/beda (tetap HTTP 200), normalisasi angka,
  `UNKNOWN` + `expect`, `round`/`expect` invalid → 400.

### Changed
- `docs/research/RB1_OPENAPI.yaml`: `/v1/ask` request properties `round` (enum + default) dan
  `expect` (number), response properties `expect` + `match`; versi 0.61.0; path tetap 16.
- Versi 0.61.0 di CMake/OpenAPI/report; biner Linux 495.976 B; model card `Benchmark Version` =
  `verify.sh` T07–T107.

## [0.60.0] — 2026-12-30 — Cross-Source Benchmark v11 (RB2 B2) + INSIGHTS siklus 5

### Added
- Dataset World Bank baru `data/worldbank_electricity_2019_2023.txt` (indikator `EG.ELC.ACCS.ZS`,
  akses listrik % populasi, 10 negara × 5 tahun, 1 desimal; rentang 55,4–100,0) +
  `scripts/benchmark_worldbank_electricity_tasks.sh` (110 tugas, `--decimals 1`) +
  `reports/BENCHMARK_WORLDBANK_ELECTRICITY_V1.md` (T106).
- `scripts/benchmark_rb2_crosssource_v11.sh` + `reports/RB2_CROSSSOURCE_BENCH_V11.md`:
  **1547/1547 tugas dari 15 sumber data nyata**; `tests/accept/T106.sh`.
- `docs/INSIGHTS.md` siklus 5: 2 sumber nyata (Tracking SDG7 Energy Progress Report 2026;
  World Bank Data/metadata `EG.ELC.ACCS.ZS`), kebutuhan pengguna, status P1–P4 selesai, dan
  kandidat siklus 6 (P6 `--round`/`expect` di HTTP `/v1/ask`, P7 batch `--csv`, P8 ringkasan
  audit JSON, P9 benchmark v12).

### Changed
- `scripts/audit_validation.sh` memakai benchmark v11 (`RB2_AUDIT_OK cross=1547/1547 sources=15`);
  `scripts/benchmark_artifact_size.sh` menghitung 14 dataset World Bank (808.632 B / 2,34%).
- `tests/accept/T82.sh` (label 14 dataset) dan `tests/accept/T84.sh` (audit v11) diperbarui.
- Versi 0.60.0 di CMake/OpenAPI/report; biner Linux 495.736 B; model card `Benchmark Version` =
  `verify.sh` T07–T106.

## [0.59.0] — 2026-12-30 — `rb1 batch --expect` / `--expect-file` (INSIGHTS P4: audit batch) + `--round` di batch

### Added
- `rb1 batch <model> --expect` (P4 dari `docs/INSIGHTS.md`): setiap baris stdin berbentuk
  `instruksi | angka | harapan` diaudit — JSONL per baris sama seperti batch biasa ditambah field
  `expect` dan `match` (boolean); ringkasan di stderr `BATCH_AUDIT total=N cocok=X beda=Y`; exit
  code 0 bila semua cocok, 1 bila ada yang beda/error. `--expect-file <path>` membaca baris audit
  dari berkas (implisit `--expect`). Mendukung `--decimals N`, `--round half-up|half-even|trunc`,
  `--fuzzy`, `--synonyms`. Harapan dibandingkan numerik ter-normalisasi (`15` = `15.0` = `+015`);
  `UNKNOWN` → `known:false`, `match:false`, dihitung beda.
- Galat baris audit: `Missing expect value` (baris tanpa kolom ke-3), `Invalid expect value: <x>`,
  `Cannot open expect file: <path>`, `Missing expect-file path`; baris error tetap JSON
  `{"error":…}` dan dihitung beda.
- `--round half-up|half-even|trunc` kini juga berlaku di `rb1 batch` (mode biasa maupun audit).
- `tests/accept/T105.sh` (T105) menguji 11 kelompok skenario audit batch.

### Changed
- `rb1 --help` mencantumkan `[--round …] [--expect] [--expect-file <path>]` untuk `batch`; README
  menambah baris kapabilitas.
- `docs/INSIGHTS.md`: status implementasi P4 (diwujudkan di v0.59.0); kandidat siklus 5:
  indikator World Bank baru (benchmark v11), `--round` di HTTP `/v1/ask`, atau audit HTTP.
- Versi 0.59.0 di CMake/OpenAPI/report; biner Linux 495.736 B (+4.312 B); artefak B4 807.103 B
  (2,33%); model card `Benchmark Version` = `verify.sh` T07–T105.

## [0.58.0] — 2026-12-30 — `rb1 ask --round half-up|half-even|trunc` (INSIGHTS P3: mode pembulatan desimal)

### Added
- `rb1 ask … --round half-up|half-even|trunc` (P3 dari `docs/INSIGHTS.md`): memilih mode
  pembulatan untuk keluaran desimal — `half-up` (default, perilaku lama: setengah menjauh dari
  nol), `half-even` (banker's rounding: seri ke genap), `trunc` (pemotongan ke nol). Berlaku di
  MEAN/MEDIAN (integer & masukan desimal), PRODUCT/SQUARE_SUM (masukan desimal), PERCENT
  (pembulatan integer), serta konsisten di `--expect` (AUDIT=COCOK/BEDA), `--json` (field
  `result`), `--sentence`, `--from-file`.
- Galat jelas: `Invalid round mode: <x> (expected half-up|half-even|trunc)`, `Missing round mode`.
- `tests/accept/T104.sh` (T104) menguji 12 kelompok skenario `--round`.

### Changed
- `rb1 --help` mencantumkan `[--round half-up|half-even|trunc]`; README menambah baris kapabilitas.
- `docs/INSIGHTS.md`: status implementasi P3 (diwujudkan di v0.58.0); kandidat siklus 4: P4
  (audit batch `--expect-file`), indikator World Bank baru, atau `--round` di HTTP/batch.
- Versi 0.58.0 di CMake/OpenAPI/report; biner Linux 491.424 B (+440 B); artefak B4 798.251 B
  (2,31%); model card `Benchmark Version` = `verify.sh` T07–T104.

## [0.57.0] — 2026-12-30 — `rb1 ask --from-file` (INSIGHTS P2: angka dari berkas teks/CSV)

### Added
- `rb1 ask <model> <instruksi> --from-file <path>` (P2 dari `docs/INSIGHTS.md`): membaca deretan
  angka dari berkas teks/CSV — pemisah spasi, koma, titik koma, atau baris baru; baris kosong
  diabaikan; baris berawalan `#` adalah komentar; pemisah berulang diabaikan. Kompatibel dengan
  `--decimals N`, `--expect` (AUDIT=COCOK/BEDA), `--json` (`expect`/`match`), `--sentence`,
  `--fuzzy`, `--synonyms`.
- Galat jelas: `Cannot open numbers file: <path>`, `Empty numbers file: <path>`,
  `Cannot combine numbers argument with --from-file`, `Missing from-file path`,
  `Missing numbers (or --from-file)`; token bukan angka dan desimal tanpa `--decimals` memakai
  pesan parser yang sudah ada (`Invalid integer: …` / `Decimal input requires --decimals N`).
- `tests/accept/T103.sh` (T103) menguji 16 skenario `--from-file`.

### Changed
- `rb1 --help` mencantumkan `[<numbers> | --from-file <path>]`; README menambah baris kapabilitas.
- `docs/INSIGHTS.md`: status implementasi P2 (diwujudkan di v0.57.0); kandidat siklus 3: P3
  (`--round`), P4 (audit batch), atau indikator World Bank baru.
- Versi 0.57.0 di CMake/OpenAPI/report; biner Linux 490.984 B (+4.320 B); artefak B4 796.609 B
  (2,30%); model card `Benchmark Version` = `verify.sh` T07–T103.

## [0.56.0] — 2026-12-30 — Audit hasil `rb1 ask --expect` (INSIGHTS P1) + smoke test rilis dari arsip

### Added
- `rb1 ask <model> <instruksi> <angka> --expect <nilai>` (P1 dari `docs/INSIGHTS.md`): mode audit
  hasil klaim — baris biasa tetap dicetak lalu `AUDIT=COCOK` / `AUDIT=BEDA`, exit code 0/1;
  perbandingan numerik ter-normalisasi (`15`, `15.0`, `+015`, ` 15 ` setara; negatif dan desimal
  `--decimals` didukung); instruksi `UNKNOWN` → `AUDIT=BEDA` exit 1; `--expect` tanpa nilai atau
  bukan angka ditolak (`Missing expect value` / `Invalid expect value: …`); `--sentence` tetap
  kompatibel.
- Mode `--json` dengan `--expect` menambah field `expect` dan `match` (boolean) tanpa mengubah
  field lama; exit code 0 bila cocok, 1 bila beda. Tanpa `--expect`, keluaran tidak berubah.
- `tests/accept/T102.sh` (T102) menguji 11 skenario `--expect`.
- Workflow `release-binaries.yml`: langkah **Smoke test arsip** — mengekstrak arsip rilis
  (Linux `.tar.gz` / Windows `.zip`), menjalankan `version`, `--help`, `train`, lalu
  `ask … --expect 15` (COCOK, exit 0) dan `--expect 16` (BEDA, exit 1) dari biner di dalam arsip
  (arahan owner 30 Des 11:57 WIB: rilis diuji dari arsip, bukan hanya build lokal).

### Changed
- `docs/INSIGHTS.md`: status implementasi P1 (diwujudkan di v0.56.0) dan jadwal siklus 2.
- `rb1 --help` mencantumkan `[--expect <nilai>]`; README menambah baris kapabilitas audit hasil.
- Versi 0.56.0 di CMake/OpenAPI/report; biner Linux 486.664 B (+4.600 B untuk `--expect`);
  artefak B4 789.882 B (2,28%); model card `Benchmark Version` = `verify.sh` T07–T102.

## [0.55.0] — 2026-12-30 — Cross-Source Benchmark v10 (RB2 B2) + INSIGHTS siklus 1

### Added
- Dataset World Bank baru `data/worldbank_co2_2019_2023.txt` (indikator `EN.GHG.CO2.PC.CE.AR5`,
  emisi CO2 per kapita ton metrik AR5, 10 negara × 5 tahun, 1 desimal) +
  `scripts/benchmark_worldbank_co2_tasks.sh` (110 tugas, `--decimals 1`) +
  `reports/BENCHMARK_WORLDBANK_CO2_V1.md` (T101).
- `scripts/benchmark_rb2_crosssource_v10.sh` + `reports/RB2_CROSSSOURCE_BENCH_V10.md`:
  **1437/1437 tugas dari 14 sumber data nyata**; `tests/accept/T101.sh`.
- `docs/INSIGHTS.md` — siklus riset trend & kebutuhan nyata 1 (arahan owner 30 Des 2026):
  7 sumber nyata (World Bank WDR 2026 reproducibility, Indicators API, Sketchpad arXiv, Lilavati,
  deterministic clinical math solver, riset error spreadsheet Panko/Poon, Triolet-1.7B),
  kebutuhan pengguna, dan 5 usulan fitur; P1 (`--expect` untuk audit hasil) direncanakan
  untuk gelombang berikutnya (v0.56.0).

### Changed
- `scripts/audit_validation.sh` memakai benchmark v10 (`RB2_AUDIT_OK cross=1437/1437 sources=14`);
  `scripts/benchmark_artifact_size.sh` menghitung 13 dataset World Bank (781.685 B / 2,25%).
- `tests/accept/T82.sh` (label 13 dataset) dan `tests/accept/T84.sh` (audit v10) diperbarui.

### Fixed
- Komentar pemakaian `scripts/benchmark_worldbank_internet_tasks.sh` menunjuk skrip yang benar.

## [0.54.0] — 2026-12-30 — Cross-Source Benchmark v9 (RB2 B2)

### Added
- Dataset World Bank baru `data/worldbank_internet_2019_2023.txt` (indikator `IT.NET.USER.ZS`,
  pengguna internet % populasi, 10 negara × 5 tahun, 1 desimal) +
  `scripts/benchmark_worldbank_internet_tasks.sh` (110 tugas, `--decimals 1`) +
  `reports/BENCHMARK_WORLDBANK_INTERNET_V1.md` (T100).
- `scripts/benchmark_rb2_crosssource_v9.sh` + `reports/RB2_CROSSSOURCE_BENCH_V9.md`:
  **1327/1327 tugas dari 13 sumber data nyata**; `tests/accept/T100.sh`.
- Laporan benchmark yang sebelumnya dirujuk CHANGELOG tetapi belum ada di repo:
  `reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md`, `reports/BENCHMARK_WORLDBANK_YOUTH_V1.md`,
  `reports/BENCHMARK_WORLDBANK_MALE_LABOR_V1.md`, `reports/BENCHMARK_WORLDBANK_URBAN_V1.md`
  (temuan verifikasi silang HOME-4 pada PR #190).

### Changed
- `scripts/audit_validation.sh` memakai benchmark v9 (`RB2_AUDIT_OK cross=1327/1327 sources=13`);
  `scripts/benchmark_artifact_size.sh` menghitung 12 dataset World Bank (780.198 B / 2,25%).
- `tests/accept/T82.sh` (label 12 dataset) dan `tests/accept/T84.sh` (audit v9) diperbarui.

## [0.53.0] — 2026-12-30 — Cross-Source Benchmark v8 (RB2 B2)

### Added
- Dataset World Bank baru `data/worldbank_male_labor_2019_2023.txt` (indikator `SL.TLF.CACT.MA.ZS`,
  partisipasi angkatan kerja laki-laki, 10 negara × 5 tahun, 1 desimal) +
  `scripts/benchmark_worldbank_male_labor_tasks.sh` (110 tugas, `--decimals 1`) +
  `reports/BENCHMARK_WORLDBANK_MALE_LABOR_V1.md` (T99).
- `scripts/benchmark_rb2_crosssource_v8.sh` + `reports/RB2_CROSSSOURCE_BENCH_V8.md`:
  **1217/1217 tugas dari 12 sumber data nyata**; `tests/accept/T99.sh`.

### Changed
- `scripts/audit_validation.sh` memakai benchmark v8 (`RB2_AUDIT_OK cross=1217/1217 sources=12`);
  `scripts/benchmark_artifact_size.sh` menghitung 11 dataset World Bank (778.697 B / 2,25%).
- `tests/accept/T82.sh` (label 11 dataset) dan `tests/accept/T84.sh` (audit v8) diperbarui.
- Versi 0.53.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T99;
  model byte-identik v0.2.0–v0.52.0; biner 482.064 B.

### Verified
- 2026-12-30 03:10 UTC (HOME-4, verifikasi silang @ e680dbf, v0.53.0): `verify.sh`
  **LULUS T07–T99** (84 baris LULUS, rc=0, 0 peringatan kompilasi, run pertama tanpa flake),
  `ctest` 1/1, `OPENAPI_OK paths=16 version=0.53.0`, `RELEASE_CHECKSUMS_OK dirs=53`,
  `RB2_AUDIT_OK cross=1217/1217 sources=12 artifact=778697/34603008`, benchmark v7 1107/1107 dan
  v8 1217/1217 cocok, GitHub Release v0.53.0 130 aset, `sha256sum -c` 7/7 OK. Temuan dokumentasi
  (non-blocker): CHANGELOG menyebut `reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md`,
  `…_YOUTH_V1.md`, `…_MALE_LABOR_V1.md` yang tidak ada di repo/aset. Log: `reports/VERIFICATION_HOME4.md`.

## [0.52.0] — 2026-12-30 — Cross-Source Benchmark v7 (RB2 B2)

### Added
- Dataset World Bank baru `data/worldbank_youth_unemployment_2019_2023.txt` (indikator
  `SL.UEM.1524.ZS`, pengangguran usia muda, 10 negara × 5 tahun, 2 desimal) +
  `scripts/benchmark_worldbank_youth_tasks.sh` (110 tugas, `--decimals 2`) +
  `reports/BENCHMARK_WORLDBANK_YOUTH_V1.md` (T98).
- `scripts/benchmark_rb2_crosssource_v7.sh` + `reports/RB2_CROSSSOURCE_BENCH_V7.md`:
  **1107/1107 tugas dari 11 sumber data nyata**; `tests/accept/T98.sh`.

### Changed
- `scripts/audit_validation.sh` memakai benchmark v7 (`RB2_AUDIT_OK cross=1107/1107 sources=11`);
  `scripts/benchmark_artifact_size.sh` menghitung 10 dataset World Bank (777.133 B / 2,25%).
- `tests/accept/T82.sh` (label 10 dataset) dan `tests/accept/T84.sh` (audit v7) diperbarui.
- Versi 0.52.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T98;
  model byte-identik v0.2.0–v0.51.0; biner 482.064 B.

## [0.51.0] — 2026-12-30 — Vault Record Relative Path + Test Race Fix (RB2 B3)

### Fixed
- `record_vault_facts` menormalkan path relatif terhadap direktori vault (`base_dir / requested`),
  sehingga `rb1 vault ask … --record rekam.txt` dan `rb1 vault record … rekam.txt …` bekerja dengan
  cwd = direktori vault; path di luar vault tetap ditolak (T97, menutup temuan minor HOME-4).
- Flake tes server OPE-8: semua `start_server()` (T53/T61/T62/T64/T75/T79/T80/T86/T90/T92/T93)
  mengosongkan `server.out`/`server.err` sebelum start dan memeriksa `kill -0 $SERVER_PID` di loop
  tunggu port/health.

### Added
- `tests/accept/T97.sh` + laporan `reports/RB2_VAULT_RECORD_RELATIVE_V1.md`.

### Changed
- Versi 0.51.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T97;
  model byte-identik v0.2.0–v0.50.0; biner 482.064 B; artefak B4 775.546 B (2,24%).

## [0.50.0] — 2026-12-30 — Cross-Source Benchmark v6 (RB2 B2)

### Added
- Dataset World Bank baru `data/worldbank_female_labor_2019_2023.txt` (indikator
  `SL.TLF.CACT.FE.ZS`, partisipasi angkatan kerja perempuan, 10 negara × 5 tahun, 1 desimal) +
  `scripts/benchmark_worldbank_female_labor_tasks.sh` (110 tugas, `--decimals 1`) +
  `reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md` (T96).
- `scripts/benchmark_rb2_crosssource_v6.sh` + `reports/RB2_CROSSSOURCE_BENCH_V6.md`:
  **997/997 tugas dari 10 sumber data nyata**; `tests/accept/T96.sh`.

### Changed
- `scripts/audit_validation.sh` memakai benchmark v6 (`RB2_AUDIT_OK cross=997/997 sources=10`);
  `scripts/benchmark_artifact_size.sh` menghitung 9 dataset World Bank (775.428 B / 2,24%).
- `tests/accept/T82.sh` (label 9 dataset) dan `tests/accept/T84.sh` (audit v6) diperbarui.
- Versi 0.50.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T96;
  model byte-identik v0.2.0–v0.49.0; biner 482.064 B.

## [0.49.0] — 2026-12-30 — Cross-Source Benchmark v5 (RB2 B2)

### Added
- Dataset World Bank baru `data/worldbank_labor_force_2019_2023.txt` (indikator `SL.TLF.CACT.ZS`,
  partisipasi angkatan kerja, 10 negara × 5 tahun, 1 desimal) +
  `scripts/benchmark_worldbank_labor_tasks.sh` (110 tugas, `--decimals 1`) +
  `reports/BENCHMARK_WORLDBANK_LABOR_V1.md` (T95).
- `scripts/benchmark_rb2_crosssource_v5.sh` + `reports/RB2_CROSSSOURCE_BENCH_V5.md`:
  **887/887 tugas dari 9 sumber data nyata**; `tests/accept/T95.sh`.

### Changed
- `scripts/audit_validation.sh` memakai benchmark v5 (`RB2_AUDIT_OK cross=887/887 sources=9`);
  `scripts/benchmark_artifact_size.sh` menghitung 8 dataset World Bank (773.864 B / 2,24%).
- `tests/accept/T82.sh` (label 8 dataset) dan `tests/accept/T84.sh` (audit v5) diperbarui.
- Versi 0.49.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T95;
  model byte-identik v0.2.0–v0.48.0; biner 482.064 B.

## [0.48.0] — 2026-12-30 — RB1/RB2 Readiness v2

### Added
- Laporan `reports/RB1_READINESS_V2.md`: pemeriksaan kesiapan RB1/RB2 (v2) — bukti terkini
  (T07–T94 LULUS, ctest 1/1, 777/777 dari 8 sumber, artefak 772.326 B / 2,23%, 48 rilis
  terchecksum, OpenAPI 16 path, biner Linux+Windows terverifikasi, verifikasi silang HOME-4),
  klaim vs bukti, kesenjangan, dan rekomendasi menutup RB1/RB2 lalu membuka Red Bean 2.

### Changed
- Versi 0.48.0 di CMake/OpenAPI/report; tanpa perubahan kode C++ (biner tetap 482.064 B); model
  byte-identik v0.2.0–v0.47.0; artefak B4 772.326 B (2,23%).

## [0.47.0] — 2026-12-30 — Cross-Source Benchmark v4 (RB2 B2)

### Added
- Dataset World Bank baru `data/worldbank_unemployment_2019_2023.txt` (indikator `SL.UEM.TOTL.ZS`,
  10 negara × 5 tahun, 2 desimal) + `scripts/benchmark_worldbank_unemployment_tasks.sh`
  (110 tugas, `--decimals 2`) + `reports/BENCHMARK_WORLDBANK_UNEMPLOYMENT_V1.md` (T94).
- `scripts/benchmark_rb2_crosssource_v4.sh` + `reports/RB2_CROSSSOURCE_BENCH_V4.md`:
  **777/777 tugas dari 8 sumber data nyata**; `tests/accept/T94.sh`.

### Changed
- `scripts/audit_validation.sh` memakai benchmark v4 (`RB2_AUDIT_OK cross=777/777 sources=8`);
  `scripts/benchmark_artifact_size.sh` menghitung 7 dataset World Bank (772.326 B / 2,23%).
- `tests/accept/T82.sh` (label 7 dataset) dan `tests/accept/T84.sh` (audit v4) diperbarui.
- Versi 0.47.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T94;
  model byte-identik v0.2.0–v0.46.0; biner 482.064 B.

## [0.46.0] — 2026-12-30 — Vault Compact HTTP (RB2 B3)

### Added
- `POST /v1/vault/compact` (T93): paritas HTTP penuh `rb1 vault compact` — body
  `{"file":"facts.txt","check":false,"out":"…"}`; `check:true` melapor tanpa menulis; `out`
  menulis ke berkas lain di dalam direktori vault tanpa mengubah sumber; `check`+`out` ditolak;
  respons 200 JSON `{file,before,after,removed[,source][,check]}`; berkas tidak ada 404, dataset
  invalid/path di luar vault 400, kegagalan tulis 500.
- OpenAPI path `/v1/vault/compact` (paths=16) + `tests/accept/T93.sh` + laporan
  `reports/RB2_VAULT_COMPACT_HTTP_V1.md`.

### Changed
- Versi 0.46.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T93,
  Binary Size 482.064 B; model byte-identik v0.2.0–v0.45.0; artefak B4 770.796 B (2,23%).

## [0.45.0] — 2026-12-30 — Vault Ask Record HTTP (RB2 B3)

### Added
- `POST /v1/vault/ask` menerima field opsional `"record_facts":"facts.txt"` per permintaan (T92):
  merekam jawaban `known` ke berkas fakta di dalam direktori vault lewat jalur yang sama dengan
  `serve --record-facts` (idempoten, tolak konflik/instruksi asing/path di luar vault, tulis
  atomik); menimpa `--record-facts` global untuk permintaan itu; `UNKNOWN` tidak merekam;
  kegagalan rekam tidak mengubah jawaban.
- `tests/accept/T92.sh` + laporan `reports/RB2_VAULT_ASK_RECORD_HTTP_V1.md`.

### Changed
- Versi 0.45.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T92;
  model byte-identik v0.2.0–v0.44.0; biner 482.160 B; artefak B4 768.302 B (2,22%).

## [0.44.0] — 2026-12-30 — Vault Ask Record (RB2 B3)

### Added
- `rb1 vault ask <vault.idx> <instruction> <numbers> --record <facts.txt>` (T91): jawaban `known`
  direkam otomatis ke berkas fakta di dalam direktori vault lewat `record_vault_facts` (idempoten,
  tolak konflik/instruksi asing/path di luar vault, tulis atomik); keluaran ask tidak berubah;
  `UNKNOWN` tidak merekam dan tidak membuat berkas; `--record`+`--decimals` ditolak; `--record`
  tanpa nilai ditolak.
- `tests/accept/T91.sh` + laporan `reports/RB2_VAULT_ASK_RECORD_V1.md`.

### Changed
- Versi 0.44.0 di CMake/OpenAPI/report; model card `Benchmark Version` = `verify.sh` T07–T91,
  Binary Size 482.160 B; model byte-identik v0.2.0–v0.43.0; artefak B4 767.829 B (2,22%).

## [0.43.0] — 2026-12-30 — Vault Record HTTP Client Errors (RB2 B3)

### Fixed
- `POST /v1/vault/record`: isi fakta invalid dari klien (angka bukan bilangan, angka desimal tanpa
  `--decimals`, angka di luar rentang, deret kosong/terlalu besar, `Invalid decimals`) kini dijawab
  **400 Bad Request** dengan pesan yang sama seperti CLI, bukan 500; validasi tetap atomik dan
  vault rusak tetap 500 (T90, menutup temuan minor berulang HOME-4/REDB-14).

### Added
- `tests/accept/T90.sh`: 400 untuk angka invalid/desimal/batch campuran tanpa menulis berkas,
  body invalid lama tetap 400, fakta valid tetap 200 `appended:true`.

### Changed
- Versi 0.43.0 di CMake/OpenAPI/report; model card `Benchmark Version` diperbarui ke `verify.sh`
  T07–T90; model byte-identik v0.2.0–v0.42.0; biner 477.232 B.

## [0.42.0] — 2026-12-30 — Monthly Validation Checkpoint (RB2)

### Added
- Laporan `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md`: checkpoint validasi akhir bulan — bukti
  diukur ulang (T07–T89 LULUS, ctest 1/1, benchmark lintas sumber v3 667/667, artefak B4
  761.397 B / 2,20%, checksum 42 direktori rilis, OpenAPI 15 path, biner 477.232 B, 0 warning,
  0 proses `rb1 serve` tertinggal, verifikasi silang HOME-4 tanpa temuan) + cakupan fitur RB2.

### Changed
- Versi 0.42.0 di CMake/OpenAPI/report; tanpa perubahan kode C++ (biner tetap 477.232 B); model
  byte-identik v0.2.0–v0.41.0.

## [0.41.0] — 2026-12-30 — Vault Compact Out (RB2 B3)

### Added
- `rb1 vault compact <vault.idx> <facts.txt> --out <keluaran.txt> [--json]` (T89): menulis hasil
  deduplikasi ke berkas lain di dalam direktori vault tanpa mengubah berkas sumber; berkas keluaran
  selalu ditulis bila dataset valid (termasuk `removed=0`); tulis atomik; `--out` di luar vault
  ditolak; `--check` dan `--out` tidak bisa digabung; keluaran
  `COMPACT file=… source=… before=… after=… removed=…` atau JSON
  `{"file","before","after","removed","source"}`.
- `tests/accept/T89.sh`, laporan `reports/RB2_VAULT_COMPACT_OUT_V1.md` dan
  `reports/RB2_VAULT_COMPACT_CHECK_V1.md` (T88, catatan HOME-4).

### Changed
- Ukuran artefak B4: total **761.397 B (2,20%)** dari 33 MB, sisa 33.841.611 B; biner Linux
  477.232 B (0 peringatan kompilasi).
- Versi 0.41.0 di CMake/OpenAPI/report; model byte-identik v0.2.0–v0.40.0.

## [0.40.0] — 2026-12-30 — Vault Compact Check (RB2 B3)

### Added
- `rb1 vault compact <vault.idx> <facts.txt> --check [--json]` (T88): mode periksa — melaporkan
  jumlah duplikat tanpa menulis berkas (`CHECK file=… before=… after=… removed=…` atau JSON dengan
  field `"check":true`); validasi dataset tetap dijalankan (dataset tidak valid ditolak); urutan opsi
  `--check --json` bebas.
- `tests/accept/T88.sh`.

### Changed
- Ukuran artefak B4: total **759.545 B (2,20%)** dari 33 MB, sisa 33.843.463 B; biner Linux
  477.544 B (0 peringatan kompilasi).
- Versi 0.40.0 di CMake/OpenAPI/report; model byte-identik v0.2.0–v0.39.0.

## [0.39.0] — 2026-12-30 — Vault Compact (RB2 B3)

### Added
- `rb1 vault compact <vault.idx> <facts.txt> [--json]` (T87): memvalidasi seluruh baris dataset
  (aturan sama dengan `vault facts`), menghapus duplikat `instruksi | angka | hasil` (kemunculan
  pertama dipertahankan), mempertahankan komentar, membuang baris kosong, menulis atomik hanya bila
  ada duplikat terhapus; dataset tidak valid ditolak tanpa mengubah berkas; keluaran
  `COMPACT file=… before=… after=… removed=…` atau JSON `{"file","before","after","removed"}`.
- `tests/accept/T87.sh`, laporan `reports/RB2_VAULT_COMPACT_V1.md`.

### Changed
- Ukuran artefak B4: total **758.919 B (2,19%)** dari 33 MB, sisa 33.844.089 B; biner Linux
  477.544 B (0 peringatan kompilasi).
- Versi 0.39.0 di CMake/OpenAPI/report; model byte-identik v0.2.0–v0.38.0.

## [0.38.0] — 2026-12-30 — Vault Facts HTTP (RB2 B3)

### Added
- `GET /v1/vault/facts?file=<facts.txt>` (T86): mengembalikan JSON yang sama dengan
  `rb1 vault facts --json`; tanpa `--vault` 404, tanpa `file` 400, berkas tidak ada 404, berkas di
  luar direktori vault 400, vault rusak 500; konflik/UNKNOWN/INVALID tetap 200 dengan status per
  baris. OpenAPI 15 path.
- Laporan `reports/RB2_VAULT_FACTS_V1.md` (T85 + T86).
- `tests/accept/T86.sh`.

### Changed
- Refaktor: `vault_facts_json` + `vault_facts_file_name` dipakai bersama CLI `vault facts` dan HTTP.
- T84: asersi drift OpenAPI memakai regex `paths=[0-9]+` (tidak hardcode jumlah path).
- Ukuran artefak B4: total **739.439 B (2,14%)** dari 33 MB, sisa 33.863.569 B; biner Linux
  464.664 B (0 peringatan kompilasi).
- Versi 0.38.0 di CMake/OpenAPI/report; model byte-identik v0.2.0–v0.37.0.

## [0.37.0] — 2026-12-30 — Vault Facts (RB2 B3)

### Added
- `rb1 vault facts <vault.idx> <facts.txt> [--json]` (T85): memvalidasi dataset
  `instruksi | angka | hasil` terhadap jawaban vault — setiap baris diberi status
  `OK`/`CONFLICT`/`UNKNOWN`/`INVALID`; teks `FACT … RESULT=… EXPERT=… STATUS=…` +
  `FACTS total=… valid=… invalid=…`; JSON `{"file","total","valid","invalid","facts":[…]}`;
  exit 1 bila ada baris tidak valid; path relatif diresolusi terhadap direktori vault dan wajib
  di dalamnya.
- `tests/accept/T85.sh`.

### Changed
- Ukuran artefak B4 (T82) naik karena kode baru: total **732.745 B (2,12%)** dari 33 MB, sisa
  33.870.263 B; biner Linux 459.808 B (0 peringatan kompilasi).
- Versi 0.37.0 di CMake/OpenAPI/report; model byte-identik v0.2.0–v0.36.0.

## [0.36.0] — 2026-12-30 — Validation Audit (RB2)

### Added
- `scripts/audit_validation.sh` (T84): audit validasi menyeluruh — `ctest`, benchmark lintas sumber
  v3 (667/667 dari 7 sumber), ukuran artefak B4 (711.932 / 34.603.008 B), checksum semua direktori
  rilis, dan drift OpenAPI; laporan `reports/RB2_AUDIT_V1.md`; mencetak
  `RB2_AUDIT_OK cross=… artifact=… checksums=… openapi=ok ctest=ok`; exit 1 bila ada yang gagal
  atau biner tidak ada.
- `tests/accept/T84.sh`.

### Fixed
- `tests/accept/T79.sh` dan `tests/accept/T80.sh`: trap `EXIT` kini memanggil `stop_server` sehingga
  tidak meninggalkan proses `rb1 serve` bila tes berhenti lebih awal (ditemukan dari audit proses
  oleh verifikator HOME-4).

### Changed
- Versi 0.36.0 di CMake/OpenAPI/report; biner Linux 446.544 B (tanpa perubahan kode C++); model
  byte-identik v0.2.0–v0.35.0.

## [0.35.0] — 2026-12-30 — Life Expectancy & Cross-Source Benchmark v3 (RB2 B2)

### Added
- Dataset World Bank `SP.DYN.LE00.IN` 2019–2023 (1 desimal):
  `data/worldbank_life_expectancy_2019_2023.txt` — 10 negara × 5 tahun = 50 nilai, dibulatkan
  ke 1 angka desimal (half-up) dari API (lastupdated 2026-12-16).
- `scripts/benchmark_worldbank_life_decimal_tasks.sh` (T83): 110 tugas harapan hidup dengan
  `--decimals 1` (10 negara × 11 tugas termasuk MODE/DIFF/PERCENT/RANK) → **110/110**;
  laporan `reports/BENCHMARK_WORLDBANK_LIFE_DECIMAL_V1.md`.
- `scripts/benchmark_rb2_crosssource_v3.sh` (T83): agregasi 7 sumber data nyata (repo 7 +
  populasi 110 + PDB integer 110 + PDB 2 desimal 110 + urban 110 + rural 110 + harapan hidup 110)
  → **667/667**; laporan `reports/RB2_CROSSSOURCE_BENCH_V3.md`.
- `tests/accept/T83.sh`.

### Changed
- `scripts/benchmark_artifact_size.sh` + T82: data sekarang mencakup 6 dataset World Bank →
  total **711.932 B (2,06%)** dari 33 MB, sisa 33.891.076 B (`reports/RB2_ARTIFACT_SIZE_V1.md`
  diperbarui).
- Versi 0.35.0 di CMake/OpenAPI/report; biner Linux 446.544 B (tanpa perubahan kode C++); model
  byte-identik v0.2.0–v0.34.0.

## [0.34.0] — 2026-12-30 — Release Checksum Fix (OPE-7)

### Added
- `scripts/check_release_checksums.sh`: memeriksa `sha256sum -c SHA256SUMS` di semua direktori
  `releases/v*/` (34 rilis); mencetak `RELEASE_CHECKSUMS_OK dirs=<n>` dan exit 1 bila ada yang gagal.
- `tests/accept/T82.sh` diperluas: menjalankan pemeriksa checksum semua rilis dan memastikan
  `releases/v0.33.0` (termasuk `README.md`) konsisten — mencegah checksum basi saat berkas rilis
  diedit setelah `SHA256SUMS` dibuat.

### Fixed
- `releases/v0.33.0/SHA256SUMS`: diperbarui setelah koreksi `README.md` (temuan verifikator
  HOME-4/REDB-14, OPE-7); aset GitHub Release v0.33.0 disinkronkan ulang.
- `releases/v0.1.0/SHA256SUMS`: checksum `RB1_MODEL_CARD.md` yang basi diperbaiki; aset GitHub
  Release v0.1.0 diperbarui.

### Changed
- Versi 0.34.0 di CMake/OpenAPI/report; biner Linux 446.544 B (tanpa perubahan kode C++); model
  byte-identik v0.2.0–v0.33.0.

## [0.33.0] — 2026-12-30 — Artifact Size Evaluation (RB2 B4)

### Added
- `scripts/benchmark_artifact_size.sh` (T82): mengukur total paket RB1 dari berkas nyata — biner
  Linux, model 15 expert (`.rbn` + `.rbn1` dari rilis terbaru), data (alias, sinonim, 5 dataset
  World Bank), source (`src/main.cpp` + `CMakeLists.txt`), dan vault contoh (BASE + turunan + LINK
  + fakta) — terhadap plafon 33 MB (34.603.008 byte). Keluaran
  `RB2_ARTIFACT_SIZE_OK total=<byte> budget=<byte> pct=<x>`; exit 1 bila melewati plafon
  (`BUDGET_BYTES` dapat ditimpa untuk uji).
- Laporan `reports/RB2_ARTIFACT_SIZE_V1.md`: total **710.423 B (2,05%)** dari 33 MB, sisa
  33.892.585 B; rincian per komponen.
- `tests/accept/T82.sh`.

### Changed
- Versi 0.33.0 di CMake/OpenAPI/report; biner Linux 446.544 B (tanpa perubahan kode C++); model
  byte-identik v0.2.0–v0.32.0.

## [0.32.0] — 2026-12-30 — Cross-Source Benchmark v2 (RB2 B2)

### Added
- Dataset World Bank `SP.RUR.TOTL` 2019–2023: `data/worldbank_rural_population_2019_2023.txt`
  (10 negara × 5 tahun = 50 nilai integer, diambil apa adanya dari API, lastupdated 2026-12-16).
- `scripts/benchmark_worldbank_rural_tasks.sh` (T81): 110 tugas rural (10 negara × 11 tugas
  termasuk MODE/DIFF/PERCENT/RANK), ekspektasi dihitung terpisah dengan awk → 110/110.
- `scripts/benchmark_rb2_crosssource_v2.sh` (T81): agregasi 6 sumber data nyata (repo 7 + populasi
  110 + PDB integer 110 + PDB 2 desimal 110 + urban 110 + rural 110) → **557/557**;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V2.md`, `reports/BENCHMARK_WORLDBANK_RURAL_V1.md`.
- `tests/accept/T81.sh`.

### Changed
- Versi 0.32.0 di CMake/OpenAPI/report; biner Linux 446.544 B (tidak berubah, tanpa perubahan kode
  C++); model byte-identik v0.2.0–v0.31.0.

## [0.31.0] — 2026-12-30 — Vault Serve Record (RB2 B3)

### Added
- `rb1 serve <model.rbn> --vault <vault.idx> --record-facts <facts.txt>` (T80): merekam otomatis
  setiap jawaban `POST /v1/vault/ask` yang `known=true` ke berkas fakta (relatif terhadap direktori
  vault) dengan validasi + tulis atomik yang sama; prompt tanpa `|` direkam dengan numbers
  ternormalisasi; `UNKNOWN`/fakta non-integer tidak terekam; kegagalan rekam tidak mengubah jawaban;
  `--record-facts` tanpa `--vault` ditolak saat start.
- `tests/accept/T80.sh`, `reports/RB2_VAULT_SERVE_RECORD_V1.md`.

### Changed
- Usage `serve` menampilkan `[--record-facts PATH]`.
- Versi 0.31.0 di CMake/OpenAPI/report; biner Linux 446.544 B; model byte-identik v0.2.0–v0.30.0.

## [0.30.0] — 2026-12-30 — Vault Record HTTP (RB2 B3)

### Added
- `POST /v1/vault/record` (T79): merekam fakta batch lewat HTTP dengan validasi atomik yang sama
  dengan `rb1 vault record --batch`; `facts_file` relatif terhadap direktori vault; respons 200
  `{"file","count","facts":[…]}`; 404 tanpa `--vault`, 400 invalid/konflik/di luar vault, 500 vault
  rusak. OpenAPI 14 path.
- `tests/accept/T79.sh`, `reports/RB2_VAULT_RECORD_HTTP_V1.md`.

### Changed
- Hardening tes: semua loop tunggu kesiapan server di `tests/accept/*.sh` dinaikkan ke 300×0,1 dtk
  (30 dtk) untuk menghilangkan flake T75 "server tidak siap" di host ber-load tinggi.
- Versi 0.30.0 di CMake/OpenAPI/report; biner Linux 442.360 B; model byte-identik v0.2.0–v0.29.0.

## [0.29.0] — 2026-12-29 — Vault Record Batch (RB2 B3)

### Added
- `rb1 vault record <vault.idx> <facts.txt> --batch [--json]` (T78): membaca baris `instruksi | angka`
  dari stdin (komentar `#`/baris kosong diabaikan), memvalidasi semua baris lebih dulu, menolak
  seluruh batch bila satu baris gagal/konflik, menandai duplikat `appended=false`, menulis sekali
  secara atomik; keluaran JSONL atau `RECORDED … APPENDED=0/1`.
- `tests/accept/T78.sh`, `reports/RB2_VAULT_RECORD_BATCH_V1.md`, `CHANGELOG.md`.

### Changed
- `record_vault_fact` (single, T76) kini pembungkus `record_vault_facts` (batch).
- Versi 0.29.0 di CMake/OpenAPI/report; biner Linux 425.408 B; model byte-identik v0.2.0–v0.28.0.

## [0.28.0] — 2026-12-29 — Cross-Source Benchmark (RB2 B2)

### Added
- Benchmark lintas sumber (T77): `scripts/benchmark_rb2_crosssource.sh` — 447/447 tugas dari 5 sumber
  data nyata, termasuk indikator World Bank `SP.URB.TOTL` (`data/worldbank_urban_population_2019_2023.txt`).

## [0.27.0] — 2026-12-29 — Vault Record (RB2 B3)

### Added
- `rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]` (T76): merekam fakta
  turunan `instruksi | angka | hasil` ke dataset di dalam vault; idempoten, menolak instruksi
  asing/konflik, tulis atomik.

## [0.26.0] — 2026-12-29 — Vault Derive & Ask (RB2 B3)

### Added
- `rb1 vault derive` (T72), benchmark vault (T73), `rb1 vault ask` (T74), `POST /v1/vault/ask` (T75).

## [0.25.0] — 2026-12-29 — Vault Add (RB2 B3)

### Added
- `rb1 vault add` (T71): menulis `LINK` ke vault relatif secara atomik.

## [0.24.0] — 2026-12-29 — Relative Vault (RB2 B1)

### Added
- `rb1 vault`, `serve --vault`, `GET /v1/vault` (T69–T70); slice B1 RB2.

## [0.23.0] — 2026-12-29 — Pack Force + OpenAPI Check

### Added
- `--force` pada `pack`/`unpack`, pemeriksa drift OpenAPI (`scripts/check_openapi.py`), dossier clear RB1 (T67–T68).

## [0.22.0] — 2026-12-29 — CLI Aliases

### Added
- Alias CLI `--version`/`--help`, dokumen arsitektur RB1 v1 (T66).

## [0.21.0] — 2026-12-29 — HTTP Ask + Benchmark

### Added
- `POST /v1/ask`, benchmark 60.994,87 req/s, OpenAPI 11 path (T64–T65).

## [0.20.0] — 2026-12-29 — LUT + Stats Reset + JSON

### Added
- `GET /v1/lut`, `POST /v1/stats/reset`, `train`/`upgrade --json` (T61–T63).

## Rilis lebih awal (v0.1.0–v0.19.0)

- v0.1.0–v0.19.0: router perceptron + 15 expert, format `.rbn`/`.rbn1`, CLI `ask`/`eval`/`train`/
  `upgrade`/`pack`/`unpack`/`serve`, HTTP/SSE, JSON output, opt-in `--fuzzy`/`--synonyms`, benchmark
  World Bank. Lihat `releases/v0.1.0` … `releases/v0.19.0` dan `docs/research/TEST_LEDGER.md`.
