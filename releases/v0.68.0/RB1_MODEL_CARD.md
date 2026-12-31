# Red Bean Model Card — RB1 v0.68.0 "`rb1 vault ask --from-file <path>` (INSIGHTS P13) + INSIGHTS siklus 12"

## Model Identity

- **Model:** Red Bean 1 (RB1) — v0.68.0 "`rb1 vault ask --from-file <path>` (INSIGHTS P13) + INSIGHTS siklus 12"
- **Version:** 0.68.0
- **Architecture:** Multiclass perceptron router (integer weights, unigram token features + Indonesian affix/alias normalization) + 15 deterministic experts (SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT, MEAN, MEDIAN, GCD, LCM, MODE, DIFF, PERCENT, RANK)
- **Release Date:** 2026-12-31 (research artifact; published as GitHub Release v0.68.0)
- **Source Commit:** tag `v0.68.0` — `github.com/tonhabits/red-bean-1`
- **RBN Profiles:** `RB1_ROUTER_LAB_V1` (plain text, LF line endings), `RB1W2` (binary 4-bit/side, 15 expert; reader accepts 6–15), `RB1W1` legacy (6 expert, 3 bit/sisi)
- **License:** Apache-2.0 (see `LICENSE`)

## Training

- **Training Method:** Expert induction by enumeration over 15 candidates (must be unique) + multiclass perceptron updates until convergence (max 128 epochs)
- **Training Examples:** 30 examples (15 instruction groups) in `data/experts_v3_train.txt`; 19 validation examples in `data/experts_v3_validation.txt`
- **Data Sources:** hand-written instruction/answer pairs; external benchmark data from World Bank API — 15 datasets 2019–2023 (`SP.POP.TOTL`, `NY.GDP.PCAP.CD` integer + 2 desimal, `SP.URB.TOTL`, `SP.RUR.TOTL`, `SP.DYN.LE00.IN`, `SL.UEM.TOTL.ZS`, `SL.TLF.CACT.ZS`, `SL.TLF.CACT.FE.ZS`, `SL.UEM.1524.ZS`, `SL.TLF.CACT.MA.ZS`, `IT.NET.USER.ZS`, `EN.GHG.CO2.PC.CE.AR5`, `EG.ELC.ACCS.ZS`, `AG.LND.FRST.K2`)
- **Training Hardware:** CPU only — Linux x86_64 (g++ 14.2.0, CMake 3.31.6) and GitHub Actions
- **Random Seed:** none (fully deterministic, no randomness)
- **Model Weights:** identical byte-for-byte to v0.2.0–v0.67.0 (471 B text / 135 B `RB1W2`)

## Capabilities

- **Supported Inputs:** integer sequences (up to 65,536 values, each ±10^12); decimal fixed-point inputs with `--decimals N` (1–6, `|v| <= 10^12 / 10^N`); ASCII PBM P1 images (row black-pixel counts); text instructions (≤512 chars); optional decimal output formatting (`--decimals 0..6`); optional typo correction (`--fuzzy` / JSON `fuzzy`); optional curated synonyms (`--synonyms` / JSON `synonyms`)
- **Supported Outputs:** expert label + integer or decimal result + router margin, or `UNKNOWN`; optional template sentence (C03); HTTP JSON / SSE; diagnostic `explain` trace (CLI + HTTP); batch JSONL
- **Supported Operations:** SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT, MEAN, MEDIAN, GCD, LCM, MODE, DIFF, PERCENT, RANK
- **Interfaces:** CLI (`train`, `upgrade`, `ask` (with optional `--from-file <path>`/`--sentence`/`--decimals`/`--round half-up|half-even|trunc`/`--fuzzy`/`--synonyms`/`--json`/`--expect <nilai>`), `image` (with optional `--fuzzy`/`--synonyms`/`--json`), `eval` (with optional `--fuzzy`/`--synonyms`/`--json`), `explain` (with optional `--fuzzy`/`--synonyms`/`--json`), `ask`, `explain`, `stream` (with optional `--sentence`/`--json`), `batch` (with optional `--decimals`/`--round`/`--fuzzy`/`--synonyms`/`--expect`/`--expect-file <path>`/`--csv`/`--out <path>`), `image`, `pack`/`unpack`, `inspect`/`rbn`, `parse`, `bench`, `lut`, `fuzz`, `core`, `serve`, `vault`, `vault add`, `vault derive`, `vault ask` (with optional `<numbers>` or `--from-file <path>`/`--decimals`/`--round half-up|half-even|trunc`/`--fuzzy`/`--synonyms`/`--json`/`--expect <nilai>`/`--record <path>`), `vault record` (single dan `--batch`), `vault facts`, `vault compact` (dengan `--check` dan `--out`), `serve --record-facts`); HTTP OpenAI-compatible `/health`, `/v1/models`, `/v1/chat/completions`, `/v1/completions`, `/v1/explain`, `GET /v1/version`, `GET /v1/experts`, `GET /v1/vault`, `POST /v1/vault/ask`, `POST /v1/vault/record`, `GET /v1/vault/facts`, SSE, optional `--api-key`; OpenAPI 3.0 spec (16 path) in `docs/research/RB1_OPENAPI.yaml`
- **Supported Languages:** Indonesian canonical instructions + aliases/affixes; closed vocabulary by default (unknown words → `UNKNOWN`); opt-in fuzzy typo matching (`--fuzzy`, Levenshtein ≥ 0.75, unique); opt-in curated synonyms (`--synonyms`, `data/synonyms.txt`)

## Evaluation

- **Known Task Accuracy:** 19/19 (100%) on `data/experts_v3_validation.txt` (text and `RB1W2`); base hold-out 12/12; upgrade validation 11/11; retention 12/12
- **Synthetic Benchmarks:** v0.5/v0.6/v0.7 — 1,320/1,320 per category (11-expert suites)
- **Real Data:** repo aggregates 7/7; World Bank population 110/110 tasks; World Bank GDP per capita 110/110 (integer) and 110/110 (2-decimal); World Bank urban population 110/110; World Bank rural population 110/110; World Bank life expectancy 110/110 (1-decimal); World Bank unemployment 110/110 (2-decimal); World Bank labor force participation 110/110 (1-decimal); World Bank female labor participation 110/110 (1-decimal); World Bank youth unemployment 110/110 (2-decimal); World Bank male labor participation 110/110 (1-decimal); World Bank internet users 110/110 (1-decimal); World Bank CO2 emissions per capita 110/110 (1-decimal); World Bank access to electricity 110/110 (1-decimal); World Bank forest area 110/110 (1-decimal); cross-source aggregate 1657/1657 from 16 sources
- **Unknown Rejection:** negation, conflicting mixed instructions, unknown tokens → `UNKNOWN` (T07/T08/T15/T23); default mode remains closed vocabulary
- **Fuzzy Opt-in:** 15 typos mapped to correct experts, negation/conflict/foreign words rejected, synonyms remain `UNKNOWN` (T26); benchmark 15/15 typo corrected, 15/15 rejected by default, 10/10 negatives rejected, 15/15 canonical correct
- **Synonyms Opt-in:** 15 curated synonyms mapped to correct experts, affixes, negation/conflict/unknown rejected, combined with fuzzy (T27); benchmark 15/15 synonyms mapped, 15/15 rejected by default, 12/12 affixed, 7/7 negatives rejected, 15/15 canonical correct
- **Explain:** deterministic token/normalization/feature/score/decision trace (T28 CLI, T30 HTTP)
- **Batch JSONL:** line-oriented JSONL output with answer/sentence/expert/result/margin/known, decimals/fuzzy/synonyms support (T29)
- **Image Opt-in:** `--fuzzy`/`--synonyms` on `rb1 image` instructions (T31)
- **Eval Opt-in:** `rb1 eval <model> <dataset> [--fuzzy] [--synonyms]` (T32); default remains closed vocabulary; canonical dataset 19/19 with opt-in
- **Eval JSON:** `rb1 eval ... --json` emits one JSON object with `total`, `correct`, `incorrect`, `unknown`, `accuracy`, `coverage`, `fuzzy`, `synonyms` (T33)
- **Explain JSON:** `rb1 explain ... --json` emits the same JSON object as HTTP `POST /v1/explain` (`tokens`, `features`, `scores`, `expert`, `margin`, `known`) (T34)
- **Ask JSON:** `rb1 ask ... --json` emits the same JSON object as a `rb1 batch` line (`answer`, `sentence`, `expert`, `result`, `margin`, `known`) (T35)
- **Image JSON:** `rb1 image ... --json` emits the same JSON object as `rb1 ask --json` for the PBM row values (T36)
- **Generalization:** not demonstrated for open vocabulary; closed vocabulary by design (C05 negative result); fuzzy handles typos only and synonyms are explicit curated entries, not statistical semantic generalization

## Efficiency

- **Model Size:** 471 bytes text (15 features / 30 nonzero weights); 135 bytes `RB1W2` (15 experts)
- **Binary Size:** 513,392 bytes (Linux x86_64, Release, g++ 14.2.0, 2026-12-31)
- **Peak VRAM:** 0 (CPU only)
- **Serve Benchmark v2:** health 149.66 req/s (p50 0.26 ms), models 136.28 req/s, chat 159.15 req/s (p50 0.31 ms); 300 req/endpoint, curl new connection, single-threaded server
- **Serve Log Format:** `--log-format text|json`, `--quiet`, `--log-file PATH`; log cost < 1% (T48–T50)
- **Relative Vault (RB2 B1):** `rb1 vault <vault.idx> [--json]` (T69) dan `serve --vault` + `GET /v1/vault` (T70)
- **Vault Add (RB2 B3):** `rb1 vault add <vault.idx> <model> <EXPERT> [--json]` menambah `LINK` (path relatif di dalam vault, validasi `Router::load`, ukuran nyata, tulis atomik; BASE/duplikat ditolak) (T71)
- **Vault Derive & Ask (RB2 B3):** `rb1 vault derive` menyimpan fakta turunan sebagai model turunan (T72); `rb1 vault ask` menjawab lintas `BASE` + `LINK` (T74); `POST /v1/vault/ask` (T75); benchmark penguatan data/retensi/ukuran (T73)
- **Vault Record (RB2 B3):** `rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]` merekam fakta turunan hasil jawaban vault ke dataset di dalam vault (idempoten, tolak konflik, tulis atomik) (T76)
- **Vault Record Batch (RB2 B3):** `rb1 vault record <vault.idx> <facts.txt> --batch [--json]` membaca `instruksi | angka` dari stdin; validasi atomik (satu gagal → seluruh batch ditolak), duplikat `appended=false`, tulis sekali secara atomik (T78)
- **Vault Record HTTP (RB2 B3):** `POST /v1/vault/record` merekam fakta batch lewat HTTP dengan validasi atomik yang sama; `facts_file` relatif terhadap direktori vault; 404 tanpa `--vault`, 400 invalid/konflik/di luar vault, 500 vault rusak (T79)
- **Vault Serve Record (RB2 B3):** `rb1 serve --vault <vault.idx> --record-facts <facts.txt>` merekam otomatis jawaban `POST /v1/vault/ask` yang `known=true` (validasi + tulis atomik sama); `UNKNOWN`/non-integer tidak terekam; `--record-facts` tanpa `--vault` ditolak (T80)
- **Cross-Source Benchmark (RB2 B2):** `scripts/benchmark_rb2_crosssource.sh` — 447/447 tugas dari 5 sumber data nyata (repo + World Bank `SP.POP.TOTL`, `NY.GDP.PCAP.CD` integer/2 desimal, `SP.URB.TOTL`) (T77)
- **Cross-Source Benchmark v2 (RB2 B2):** `scripts/benchmark_rb2_crosssource_v2.sh` — 557/557 tugas dari 6 sumber data nyata (tambah World Bank `SP.RUR.TOTL`, dataset `data/worldbank_rural_population_2019_2023.txt`) (T81)
- **Artifact Size (RB2 B4):** `scripts/benchmark_artifact_size.sh` mengukur total paket (biner + model + data + source + vault contoh) terhadap plafon 33 MB → 842.843 B (2,44%) dengan 15 dataset World Bank, gagal bila melewati plafon (T82)
- **Release Checksums:** `scripts/check_release_checksums.sh` memeriksa `SHA256SUMS` semua `releases/v*/` (68 direktori) dan dipanggil T82; rilis v0.34.0 + v0.1.0 diperbaiki (OPE-7)
- **Life Expectancy & Cross-Source Benchmark v3 (RB2 B2):** dataset World Bank `SP.DYN.LE00.IN` 1 desimal (`data/worldbank_life_expectancy_2019_2023.txt`) + `scripts/benchmark_worldbank_life_decimal_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v3.sh` — 667/667 tugas dari 7 sumber data nyata (T83)
- **Validation Audit (RB2):** `scripts/audit_validation.sh` menjalankan ctest + benchmark lintas sumber v12 + ukuran artefak B4 + checksum rilis + drift OpenAPI → laporan `reports/RB2_AUDIT_V1.md` (T84); T79/T80 membersihkan proses server di trap
- **Vault Facts (RB2 B3):** `rb1 vault facts <vault.idx> <facts.txt> [--json]` memvalidasi dataset fakta terhadap jawaban vault (status `OK`/`CONFLICT`/`UNKNOWN`/`INVALID`, exit 1 bila ada yang tidak valid) (T85)
- **Vault Facts HTTP (RB2 B3):** `GET /v1/vault/facts?file=<facts.txt>` mengembalikan JSON yang sama dengan `rb1 vault facts --json`; 404 tanpa `--vault`/berkas hilang, 400 tanpa `file`/di luar vault, 500 vault rusak; OpenAPI 15 path (T86)
- **Vault Compact (RB2 B3):** `rb1 vault compact <vault.idx> <facts.txt> [--json]` memvalidasi lalu menghapus duplikat fakta (komentar dipertahankan, tulis atomik bila ada yang dihapus); dataset tidak valid ditolak tanpa mengubah berkas (T87)
- **Vault Compact Check (RB2 B3):** `rb1 vault compact … --check [--json]` melaporkan jumlah duplikat tanpa menulis berkas (`CHECK …` / JSON `"check":true`); dataset tidak valid tetap ditolak (T88)
- **Vault Compact Out (RB2 B3):** `rb1 vault compact … --out <keluaran.txt> [--json]` menulis hasil deduplikasi ke berkas lain di dalam vault tanpa mengubah sumber (selalu ditulis bila valid, termasuk `removed=0`); `--check`+`--out` ditolak (T89)
- **Monthly Checkpoint (30 Des 2026):** laporan `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md` merangkum bukti validasi akhir bulan (T07–T89, 667/667, 761.397 B / 2,20%, checksum 42 rilis, 0 warning)
- **Vault Ask From-File (INSIGHTS P13, v0.68.0):** `rb1 vault ask <vault.idx> <instruction> [<numbers> | --from-file <path>]` membaca angka dari berkas teks/CSV (pemisah spasi/tab/koma/titik koma, komentar `#` diabaikan, berkas kosong ditolak) dengan makna sama argumen posisi; kompatibel `--decimals`, `--round`, `--expect`, `--json`, `--fuzzy`, `--synonyms`, `--record` (fakta dari angka berkas); galat `Missing from-file path`, `Cannot combine numbers argument with --from-file`, `Cannot open numbers file: <path>`, `Empty numbers file: <path>`, `Missing numbers (or --from-file)` (T114)
- **INSIGHTS siklus 12 (2026-12-31):** `docs/INSIGHTS.md` — Python argparse "Arguments read from a file" + curl `-K, --config <file>`; P13 selesai; kandidat siklus 13 (P14 `rb1 batch --allow-beda N`, P15 `rb1 batch --from-file <path>`)
- **World Bank Forest Area & Cross-Source Benchmark v12 (RB2 B2, v0.67.0):** dataset World Bank `AG.LND.FRST.K2` (luas hutan, km persegi, 1 desimal) `data/worldbank_forest_2019_2023.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_forest_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v12.sh` — **1657/1657 tugas dari 16 sumber data nyata** (repo + 15 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_FOREST_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V12.md` (T113)
- **INSIGHTS siklus 11 (2026-12-31):** `docs/INSIGHTS.md` — World Bank `AG.LND.FRST.K2` (FAOSTAT, CC BY-4.0) + FAO Global Forest Resources Assessment 2025; P9 selesai; kandidat siklus 12 (P13 `rb1 vault ask --from-file`, P14 `rb1 batch --allow-beda N`)
- **Ringkasan Audit JSON (INSIGHTS P8, v0.66.0):** setiap audit `rb1 batch` (`--expect`/`--expect-file`, JSONL maupun `--csv`) mencetak `BATCH_AUDIT_JSON {"total":N,"cocok":X,"beda":Y}` di stderr bersama `BATCH_AUDIT total=N cocok=X beda=Y`; tanpa audit stderr tetap kosong (T112)
- **CSV ke Berkas (INSIGHTS P11, v0.66.0):** `rb1 batch <model> --csv --out <path>` menulis CSV RFC 4180 ke berkas (stdout kosong, berkas lama ditimpa); `--out` tanpa `--csv` ditolak (`--out requires --csv`); path hilang → `Missing out path`; gagal buka → `Cannot open out file: <path>`; exit code dan ringkasan audit tetap sama (T112)
- **INSIGHTS siklus 10 (2026-12-31):** `docs/INSIGHTS.md` — The Twelve-Factor App XI (Logs) + JSON Lines; P8 + P11 selesai; kandidat siklus 11 (P9 benchmark v12, P13 `rb1 vault ask --from-file`, P14 `rb1 batch --allow-beda N`)
- **Audit Vault CLI (INSIGHTS P12, v0.65.0):** `rb1 vault ask … --round half-up|half-even|trunc --expect <nilai>` — teks `AUDIT=COCOK`/`AUDIT=BEDA` + exit 0/1 (seperti `rb1 ask --expect`), `--json` menambah `expect`/`match` dan tetap memuat `source`; `UNKNOWN` + `--expect` → `UNKNOWN` + `AUDIT=BEDA` exit 1 (JSON `known:false`, `match:false`); normalisasi numerik (`15.0` = `15`, `-1.20` = `-1.2`); `--record` + `--expect` tetap merekam fakta integer; galat `Invalid round mode: …` / `Missing round mode` / `Invalid expect value: …` / `Missing expect value` (T111)
- **INSIGHTS siklus 9 (2026-12-31):** `docs/INSIGHTS.md` — The Twelve-Factor App X (Dev/prod parity) + POSIX.1-2024 Utility Conventions Exit Status; P12 selesai; kandidat siklus 10 (P8 ringkasan audit JSON, P9 benchmark v12, P11 `--csv --out`, P13 `rb1 vault ask --from-file`)
- **Audit Vault HTTP (INSIGHTS P10, v0.64.0):** `POST /v1/vault/ask` menerima field opsional `round` (`half-up|half-even|trunc`, default `half-up`) dan `expect` (angka); respons JSON menambah `expect` (string) dan `match` (boolean); `UNKNOWN` + `expect` → `known:false`, `match:false`, `source` kosong; angka harapan dibandingkan numerik ter-normalisasi (`15.0` = `15`, `-1.20` = `-1.2`); nilai `round`/`expect` invalid → 400; `source` berkas vault pemenang tetap dikembalikan; OpenAPI `/v1/vault/ask` diperbarui (path tetap 16) (T110)
- **INSIGHTS siklus 8 (2026-12-31):** `docs/INSIGHTS.md` — RFC 9110 HTTP Semantics + W3C PROV-O; P10 selesai; kandidat siklus 9 (P8 ringkasan audit JSON, P9 benchmark v12, P11 `--csv --out`, P12 `rb1 vault ask --round/--expect` CLI)
- **Gate & CI LTC (v0.63.0, klaster red-bean proprietary):** salinan LTC v0.2.1 di `ltc/` (core, client, server, CLI, acceptance standalone, demo/tes alur red-bean, healthcheck) + `.github/workflows/ltc-acceptance.yml` + gate pre-commit `scripts/ltc_gate.py` (`process(zone="B", profile="red-bean")`; K3 berpola ditolak; freepi selalu ditolak `REDBEAN_FREEPI_FORBIDDEN`; folder `ltc/` dilewati) + panduan `docs/LTC_REDBEAN.md` (T109)
- **Status proprietary (pilot, 30 Des 2026):** arahan owner — klaster red-bean (red-bean-1, red-bean-3, red-bean-2..5) proprietary, pilot LTC mulai sekarang, proprietary penuh awal Februari 2027; freepi dilarang permanen untuk klaster red-bean; thread/model/ritme tidak berubah
- **Audit Batch CSV (INSIGHTS P7, v0.62.0):** `rb1 batch <model> --csv` — CSV RFC 4180 berheader `instruksi,angka,harapan,hasil,status`; tanpa audit `OK`/`UNKNOWN`, dengan `--expect`/`--expect-file` `COCOK`/`BEDA` (UNKNOWN dihitung beda, hasil kosong), baris invalid `ERROR: <pesan>` (dihitung beda); field dengan koma/kutip/baris baru dikutip (`""` untuk kutip); `BATCH_AUDIT` di stderr dan exit 0/1 tetap; kompatibel `--decimals`, `--round`, `--fuzzy`, `--synonyms` (T108)
- **INSIGHTS siklus 7 (2026-12-30):** `docs/INSIGHTS.md` — RFC 4180 (CSV) + OWASP CSV Injection; P7 selesai; kandidat siklus 8 (P8 ringkasan audit JSON, P9 benchmark v12, P10 `round`/`expect` di `/v1/vault/ask`, P11 `--csv --out`)
- **Audit HTTP (INSIGHTS P6, v0.61.0):** `POST /v1/ask` menerima field opsional `round` (`half-up|half-even|trunc`, default `half-up`) dan `expect` (angka); respons JSON menambah `expect` (string) dan `match` (boolean); `UNKNOWN` + `expect` → `known:false`, `match:false`; angka harapan dibandingkan numerik ter-normalisasi (`15.0` = `15`, `-1.20` = `-1.2`); nilai `round`/`expect` invalid → 400; OpenAPI `/v1/ask` diperbarui (path tetap 16) (T107)
- **INSIGHTS siklus 6 (2026-12-30):** `docs/INSIGHTS.md` — IEEE Std 754-2019, OpenAPI Specification v3.1.0, RFC 9457; P6 selesai; kandidat siklus 7 (P7 batch CSV, P8 ringkasan audit JSON, P9 benchmark v12, P10 `round`/`expect` di `/v1/vault/ask`)
- **Cross-Source Benchmark v11 (RB2 B2):** dataset World Bank baru `EG.ELC.ACCS.ZS` (akses listrik % populasi 1 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_electricity_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v11.sh` — **1547/1547 tugas dari 15 sumber data nyata**; audit validasi memakai v11 (T106)
- **INSIGHTS siklus 5 (2026-12-30):** `docs/INSIGHTS.md` — Tracking SDG7 2026 + World Bank Data `EG.ELC.ACCS.ZS`; P1–P4 selesai; kandidat siklus 6 (P6 HTTP round/expect, P7 batch CSV, P8 ringkasan JSON, P9 v12)
- **Audit Batch (INSIGHTS P4, v0.59.0):** `rb1 batch <model> --expect` (baris `instruksi | angka | harapan`) atau `--expect-file <path>` — JSONL per baris + field `expect`/`match`; ringkasan stderr `BATCH_AUDIT total=N cocok=X beda=Y`; exit 0/1; mendukung `--decimals`, `--round`, `--fuzzy`, `--synonyms`; `UNKNOWN`/baris error dihitung beda (T105)
- **Mode Pembulatan (INSIGHTS P3, v0.58.0):** `rb1 ask … --round half-up|half-even|trunc` — `half-up` default (perilaku lama: setengah menjauh dari nol), `half-even` (banker's: seri ke genap), `trunc` (potong ke nol); berlaku di MEAN/MEDIAN (integer & masukan desimal), PRODUCT/SQUARE_SUM (masukan desimal), PERCENT; konsisten di `--expect`, `--json`, `--sentence`, `--from-file`; galat `Invalid round mode: …` / `Missing round mode` (T104)
- **Angka dari Berkas (INSIGHTS P2, v0.57.0):** `rb1 ask <model> <instruksi> --from-file <path>` membaca deretan angka dari berkas teks/CSV (pemisah spasi, koma, titik koma, baris baru; komentar `#`; baris kosong diabaikan; pemisah berulang diabaikan); kompatibel `--decimals`, `--expect`, `--json`, `--sentence`, `--fuzzy`, `--synonyms`; galat jelas untuk berkas hilang/kosong, token invalid, gabungan angka posisi + `--from-file` (T103)
- **Audit Hasil (INSIGHTS P1, v0.56.0):** `rb1 ask <model> <instruksi> <angka> --expect <nilai>` — baris biasa tetap dicetak lalu `AUDIT=COCOK`/`AUDIT=BEDA` dengan exit code 0/1; JSON menambah field `expect` + `match`; perbandingan numerik ter-normalisasi (`15` = `15.0` = `+015`), desimal `--decimals` & negatif; `UNKNOWN` → `AUDIT=BEDA` exit 1; `--expect` invalid ditolak (T102)
- **Smoke test rilis dari arsip:** workflow `release-binaries.yml` mengekstrak arsip Linux/Windows dan menjalankan `version`, `--help`, `train`, `ask … --expect 15` (COCOK) + `--expect 16` (BEDA, exit 1) dari biner di dalam arsip
- **Cross-Source Benchmark v10 (RB2 B2):** dataset World Bank baru `EN.GHG.CO2.PC.CE.AR5` (emisi CO2 per kapita 1 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_co2_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v10.sh` — **1437/1437 tugas dari 14 sumber data nyata**; audit validasi memakai v10 (T101)
- **INSIGHTS siklus 1 (2026-12-30):** `docs/INSIGHTS.md` — 7 sumber nyata + kebutuhan pengguna + 5 usulan fitur (P1 `--expect` direncanakan v0.56.0)
- **Cross-Source Benchmark v9 (RB2 B2):** dataset World Bank baru `IT.NET.USER.ZS` (pengguna internet % populasi 1 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_internet_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v9.sh` — **1327/1327 tugas dari 13 sumber data nyata**; audit validasi memakai v9 (T100)
- **Cross-Source Benchmark v8 (RB2 B2):** dataset World Bank baru `SL.TLF.CACT.MA.ZS` (partisipasi angkatan kerja laki-laki 1 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_male_labor_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v8.sh` — **1217/1217 tugas dari 12 sumber data nyata**; audit validasi memakai v8 (T99)
- **Cross-Source Benchmark v7 (RB2 B2):** dataset World Bank baru `SL.UEM.1524.ZS` (pengangguran usia muda 2 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_youth_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v7.sh` — **1107/1107 tugas dari 11 sumber data nyata**; audit validasi memakai v7 (T98)
- **Vault Record Relative Path (RB2 B3):** `record_vault_facts` menormalkan path relatif terhadap direktori vault (`base_dir / requested`), sehingga `rb1 vault ask vault.idx … --record rekam.txt` dan `rb1 vault record vault.idx rekam.txt …` bekerja dengan cwd = direktori vault (T97)
- **Hardening flake tes server:** semua `start_server()` (T53/T61/T62/T64/T75/T79/T80/T86/T90/T92/T93) mengosongkan `server.out`/`server.err` sebelum start dan memeriksa `kill -0 $SERVER_PID` di loop tunggu — menutup OPE-8 (race baca `server.out` basi)
- **Cross-Source Benchmark v6 (RB2 B2):** dataset World Bank baru `SL.TLF.CACT.FE.ZS` (partisipasi angkatan kerja perempuan 1 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_female_labor_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v6.sh` — **997/997 tugas dari 10 sumber data nyata**; audit validasi memakai v6 (T96)
- **Cross-Source Benchmark v5 (RB2 B2):** dataset World Bank baru `SL.TLF.CACT.ZS` (partisipasi angkatan kerja 1 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_labor_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v5.sh` — **887/887 tugas dari 9 sumber data nyata**; audit validasi memakai v5 (T95)
- **RB1/RB2 Readiness v2 (2026-12-30):** laporan `reports/RB1_READINESS_V2.md` merangkum bukti terkini (T07–T94, 777/777 dari 8 sumber, artefak 772.326 B / 2,23%, 48 rilis terchecksum, OpenAPI 16 path, biner Linux+Windows terverifikasi) sebagai bahan keputusan owner menutup RB1/RB2 dan membuka Red Bean 2; tanpa fitur baru
- **Cross-Source Benchmark v4 (RB2 B2):** dataset World Bank baru `SL.UEM.TOTL.ZS` (tingkat pengangguran 2 desimal, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_unemployment_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v4.sh` — **777/777 tugas dari 8 sumber data nyata**; audit validasi memakai v4 (T94)
- **Vault Compact HTTP (RB2 B3):** `POST /v1/vault/compact` dengan body `{"file":"facts.txt","check":false,"out":"…"}` menjalankan deduplikasi yang sama dengan `rb1 vault compact` (komentar dipertahankan, tulis atomik hanya bila ada duplikat atau `out` diisi, `check`+`out` ditolak); respons JSON `{file,before,after,removed[,source][,check]}`; berkas tidak ada 404, dataset invalid/path di luar vault 400 (T93)
- **Vault Ask Record HTTP (RB2 B3):** `POST /v1/vault/ask` menerima field opsional `"record_facts":"facts.txt"` per permintaan untuk merekam jawaban `known` ke berkas fakta di dalam direktori vault (menimpa `--record-facts` global; kegagalan rekam tidak mengubah jawaban, paritas T80); `UNKNOWN` tidak merekam (T92)
- **Vault Ask Record (RB2 B3):** `rb1 vault ask <vault.idx> <instruction> <numbers> --record <facts.txt> [--json]` merekam otomatis jawaban `known` ke berkas fakta di dalam vault dengan validasi + tulis atomik yang sama seperti `vault record`; `UNKNOWN` tidak merekam dan tidak membuat berkas; `--record`+`--decimals` ditolak; keluaran ask tidak berubah (T91)
- **Vault Record HTTP Client Errors (RB2 B3):** `POST /v1/vault/record` menjawab **400** untuk isi fakta invalid dari klien (angka bukan bilangan, angka desimal tanpa `--decimals`, di luar rentang, batch campuran) dan atomik tanpa menulis berkas; vault rusak tetap 500 (T90)
- **Pack Force:** `rb1 pack`/`unpack --force` untuk menimpa berkas keluaran (T67)
- **OpenAPI Drift Check:** `scripts/check_openapi.py` + T68 memastikan path OpenAPI == rute kode dan versi sinkron
- **CLI Aliases:** `rb1 --version`/`-v` dan `rb1 --help`/`-h` (hanya tanpa argumen tambahan) (T66)
- **Ask Endpoint:** `POST /v1/ask` mengembalikan objek yang sama dengan `rb1 ask --json` (T64); throughput 60,994.87 req/s (T65)
- **Serve LUT & Stats Reset:** `GET /v1/lut` (T61), `POST /v1/stats/reset` (T62)
- **Train JSON:** `rb1 train --json` / `rb1 upgrade --json` (T63)
- **JSON CLI Outputs:** `lut --json` (T55), `bench --json` (56), `fuzz --json` (T57), `parse --json` (T58), `core --json` (T59), `pack`/`unpack --json` (T60)
- **Serve Log Rotation:** `--log-max-bytes N` + `--log-keep N` (chained `PATH.1..PATH.N`) (T52)
- **Serve Stats Endpoint:** `GET /v1/stats` — uptime, request totals, per-status counts, bytes sent, reused keep-alive connections (T53); benchmarked at 1.02x `/v1/version` (T54)
- **Serve Keep-Alive Benchmark v1 (T43):** `GET /v1/version` 2,000 requests best of 3 — keep-alive 104,926.92 req/s (0.0095 ms/req) vs new connection 40,362.36 req/s (0.0248 ms/req), 2.60x; loopback single machine

## Privacy

- **Network Requirement:** none for core (offline)
- **Persistent Data:** only the `.rbn` / `.rbn1` model file
- **Training Retention:** none (no telemetry)
- **User Controls:** local files; optional API key for `serve`

## Limitations

- **Known Failure Cases:** unknown vocabulary → `UNKNOWN` (default); fuzzy mode may accept typos that resemble known words by design; synonyms only cover explicit entries in `data/synonyms.txt`; `MODE` returns 0 when there is no unique mode; `PERCENT` uses the first two values and integer rounding; `RANK` is 0-based; decimal input requires `--decimals 1..6` and is bounded by `10^12 / 10^N`; PRODUCT/SQUARE_SUM on large decimal inputs may overflow at scale `10^(2N)`; `eval` datasets remain integer; default `MEAN`/`MEDIAN` truncate toward zero; no checksum/signature in `.rbn`; batch input remains line format, not JSON; `image` has no `--decimals`
- **Unsupported Tasks:** natural-language understanding, free generation, composition of operations, general reasoning, multimodal beyond PBM row counts, automatic semantic generalization beyond curated synonyms
- **Resource Limits:** MAX_VALUES 65,536; MAX_INSTRUCTION 512; MAX_FEATURES 16,384; MAX_EXAMPLES 10,000; MAX_DATA_BYTES 32 MiB; values ±10^12 (scaled values in decimal mode also ≤10^12); weights ±1,000,000; decimals 0..6; PBM ≤ 4096×4096 and ≤ 4,000,000 pixels

## Reproducibility

- **Build Commands:** `cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release --parallel 2`
- **Test Commands:** `ctest --test-dir build -C Release --output-on-failure`; `bash scripts/verify.sh`
- **Dataset Version:** `data/` @ commit `7fb8325`
- **Benchmark Version:** `verify.sh` T07–T114; benchmark v0.5–v0.7; World Bank tasks v2/v3/v4; World Bank forest v1; serve bench v2; fuzzy benchmark v1; synonyms benchmark v1
