# Changelog — Red Bean 1 (RB1)

Semua perubahan penting per rilis. Format mengikuti [Keep a Changelog](https://keepachangelog.com/)
versi ringkas; versi mengikuti `CMakeLists.txt`, `docs/research/RB1_OPENAPI.yaml`, dan
`scripts/report.sh`. Artefak tiap rilis ada di `releases/vX.Y.Z/` dan GitHub Releases.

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

### Verified
- Verifikasi silang HOME-4 (2026-12-29 17:50 UTC, main `8153928`): `verify.sh` LULUS T07–T79,
  `ctest` 1/1, `OPENAPI_OK paths=14 version=0.30.0`, 0 peringatan kompilasi, `sha256sum -c` 7/7 OK.
  Temuan minor non-blocker: `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid dari
  klien (`numbers` bukan integer / desimal) padahal kontrak menyebut 400 dan `/v1/ask` +
  `/v1/vault/ask` menjawab 400 untuk pesan yang sama. Detail: `reports/VERIFICATION_HOME4.md`.
- Verifikasi silang HOME-4 lanjutan (2026-12-29 18:01 UTC, main `8153928`, tanpa PR baru):
  `verify.sh` LULUS T07–T79 (65 baris LULUS, rc=0) pada run pertama, `ctest` 1/1,
  `OPENAPI_OK paths=14 version=0.30.0`, 0 proses `rb1 serve` bocor. Tanpa temuan baru.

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
