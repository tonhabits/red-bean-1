# Verifikasi Silang HOME-4 — Red Bean 1

Catatan verifikasi silang independen (HOME-4) atas `origin/main`. Perubahan hanya ditulis ke
branch `verify/home-4-*` (aturan satu arah: HOME-4 tidak pernah push ke `main`).

## 2026-12-30 06:12 UTC — @ 86796a0 (v0.56.0, PR #193)

**PR merged baru sejak verifikasi HOME-4 terakhir (`0caffa0`, PR #192, 04:49:29 UTC):**

| PR | Merge | Waktu (UTC) | Isi |
|----|-------|-------------|-----|
| #193 | `86796a0` | 05:33:41 | T102 + v0.56.0 — audit hasil `rb1 ask --expect` (INSIGHTS P1) + smoke test rilis dari arsip |

Tidak ada PR open (`gh pr list --state open` → kosong). `git fetch origin --prune --tags` tidak
membawa commit/tag lain (tag terbaru tetap `v0.56.0`). Worktree disinkronkan ke `86796a0`
(branch `verify/home-4-20261230-0600`), `build/` dibangun ulang dari nol (verify.sh menghapus
`build/` + `reports/local/`). Diff `0caffa0..86796a0`: 22 berkas, +830/−29 — `src/main.cpp` +118
(`--expect`, `normalize_decimal_text`/`expect_matches`), `tests/accept/T102.sh` (baru, 123 baris),
`.github/workflows/release-binaries.yml` +60 (langkah **Smoke test arsip**), `releases/v0.56.0/**`,
dokumen + `CHANGELOG.md` 0.56.0, versi di CMake/OpenAPI/`scripts/report.sh`.

**Verifikasi:**

- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T102** (87 baris `LULUS T…`, rc=0, 8m59s,
  **0 peringatan kompilasi**, lulus pada run pertama — tanpa flake T75/T80 walau host load
  ~9,8 / 4 inti).
- `ctest --test-dir build -C Release` → 1/1 Passed (100%, 0 failed).
- `./build/rb1 version` → Red Bean 1 **v0.56.0**, 4 profil / 15 expert; biner **486.664 B**
  (cocok model card `Binary Size: 486,664 bytes`).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=16 version=0.56.0`.
- `bash scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=56`.
- `bash scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=789882/34603008 checksums=56 openapi=ok ctest=ok`.
- `releases/v0.56.0/` `sha256sum -c SHA256SUMS` → **7/7 OK**; GitHub Release **v0.56.0 = 140 aset**
  (terbit 05:37:37 UTC); run CI `52688185840` → **success** untuk job Linux + Windows
  (langkah Smoke test arsip ikut sukses).
- Model card: `Version: 0.56.0`, `Benchmark Version` = `` `verify.sh` T07–T102 `` (bersih).
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` dipegang verify lain (worktree
  `deterministic/`) — konkurensi normal, bukan kebocoran.

**Probe manual T102 di luar `T102.sh`** (model v3 dari
`rb1 train data/experts_v3_train.txt data/experts_v3_validation.txt`):

- `ask v3.rbn jumlahkan "7 8" --expect 15` → `EXPERT=SUM RESULT=15` + `AUDIT=COCOK`, exit **0**;
  `--expect 16` → `AUDIT=BEDA`, exit **1**.
- Normalisasi numerik: `--expect 15.0`, `+015`, `" 15 "`, dan `4.00` untuk `RESULT=4.0` → semuanya
  `AUDIT=COCOK`; negatif `jumlahkan "-5 2" --expect -3` → `AUDIT=COCOK`, `--expect 3` → `AUDIT=BEDA`.
- `--decimals 1` + `--expect 4.0` → `AUDIT=COCOK`; `--sentence --expect 15` → baris `SENTENCE=…` +
  `AUDIT=COCOK` exit 0.
- `UNKNOWN` (`"halo |"`) + `--expect 3` → `AUDIT=BEDA` exit **1**;
  `--expect` tanpa nilai → `RB1 ERROR: Missing expect value` exit **1**;
  `--expect abc` → `RB1 ERROR: Invalid expect value: abc` exit **1**.
- `--json --expect 15` → `{…,"expect":"15","match":true}` (field lama tidak berubah).
- `rb1 --help` mencantumkan `[--expect <nilai>]`.

**Smoke test arsip rilis (aset GitHub v0.56.0):** `gh release download` arsip
`rb1-v0.56.0-linux-x86_64.tar.gz` + `.sha256` → `sha256sum -c` **OK**; diekstrak → `rb1` **601.224 B**
(build CI, beda dari biner lokal 486.664 B sesuai catatan rilis), `rb1 version` = Red Bean 1 v0.56.0,
`train` + `ask … --expect 15` → `AUDIT=COCOK` exit **0**, `--expect 16` → `AUDIT=BEDA` exit **1**.

**Status temuan:**

- **Tidak ada temuan kode baru.** `verify.sh`, `ctest`, `audit_validation.sh`, smoke arsip, dan
  probe `--expect` cocok dengan klaim `CHANGELOG.md` 0.56.0.
- Temuan dokumentasi HOME-4 sebelumnya (tiga laporan benchmark yang hanya dirujuk CHANGELOG)
  sudah ditutup v0.54.0 (laporan ada di repo) dan tidak berulang di v0.56.0.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner.
- Catatan lingkungan: /tmp tmpfs 2 GB terisi 84%, host load ~9,8 / 4 inti — verify tetap lulus run
  pertama (8m59s, jauh lebih lambat dari ~30 dtk saat host lowong).

## 2026-12-30 03:10 UTC — @ e680dbf (v0.53.0, PR #188–#189)

**PR merged baru sejak verifikasi HOME-4 terakhir (`3d82c93`, PR #187, 02:07:34 UTC):**

| PR | Merge | Waktu (UTC) | Isi |
|----|-------|-------------|-----|
| #188 | `0e291ea` | 02:25:29 | T98 + v0.52.0 — benchmark lintas sumber v7 1107/1107 (pengangguran usia muda) |
| #189 | `e680dbf` | 02:48:19 | T99 + v0.53.0 — benchmark lintas sumber v8 1217/1217 (angkatan kerja laki-laki) |

Tidak ada PR open (`gh pr list --state open` → kosong). `git fetch origin --prune --tags` tidak
membawa commit/tag lain. Worktree disinkronkan ke `e680dbf` (branch `verify/home-4-20261230-0305`),
`build/` dibangun ulang dari nol. Diff `3d82c93..e680dbf`: 40 berkas, +1757/−28.

**Verifikasi:**

- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T99** (84 baris `LULUS T…`, rc=0,
  **0 peringatan kompilasi**, lulus pada run pertama — tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → 1/1 Passed (100%, 0 failed).
- `./build/rb1 version` → Red Bean 1 **v0.53.0**, 4 profil / 15 expert; biner **482.064 B**
  (cocok model card `Binary Size: 482,064 bytes`).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=16 version=0.53.0`.
- `bash scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=53`.
- `bash scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=1217/1217 sources=12 artifact=778697/34603008 checksums=53 openapi=ok ctest=ok`.
- `bash scripts/benchmark_rb2_crosssource_v8.sh` → `RB2_CROSSSOURCE_BENCH_V8_OK total=1217/1217 sources=12`;
  `…_v7.sh` → `RB2_CROSSSOURCE_BENCH_V7_OK total=1107/1107 sources=11` (dijalankan ulang manual, cocok).
- `releases/v0.53.0/` `sha256sum -c SHA256SUMS` → **7/7 OK**; GitHub Release **v0.53.0 = 130 aset**.
- Model card: `Version: 0.53.0`, `Benchmark Version` = `` `verify.sh` T07–T99 `` (bersih).
- 0 proses `rb1 serve` bocor setelah run; `CHANGELOG.md` memuat `[0.53.0]` dan `[0.52.0]`.

**Probe manual T99 di luar `T99.sh`** (model v3 hasil `rb1 train data/experts_v3_train.txt
data/experts_v3_validation.txt`):

- `rb1 ask v3.rbn jumlahkan "82.6 81.7 79.7 81.5 82.4" --decimals 1` → `EXPERT=SUM RESULT=407.9`
  (= jumlah 5 nilai Indonesia 2019–2023 dari dataset, dihitung terpisah → cocok).
- `rb1 ask v3.rbn peringkat "84.4 82.4 77.1 73.1 71.5 71.3 67.6 66.5 66.5 60.1" --decimals 1` →
  `EXPERT=RANK`; peringkat 0-based 2023 independen (awk) = Nigeria 0, Indonesia 1, India 2,
  Brazil 3, Japan 4, China 5, United States 6/7, Germany 8, France 9 — cocok dengan `RANK` di
  laporan benchmark (`| Brazil | RANK | 6.0 | 6.0 | OK |`, `| China | RANK | 4.0 | 4.0 | OK |`,
  `| Germany | RANK | 1.0 | 1.0 | OK |`). Semantik masukan: nilai negara sendiri diikuti daftar
  pembanding (sesuai `TASKS` di skrip benchmark).
- `rb1 ask v3.rbn "halo |" "1 2 3" --decimals 1` → `UNKNOWN` (instruksi asing tetap ditolak).
- Dataset diperiksa: 50 baris data, semua 1 desimal, `Indonesia | 2023 | 82.4` ada, indikator
  `SL.TLF.CACT.MA.ZS` tercatat di header.

**Temuan dokumentasi baru (non-blocker, 1 butir):**

- `CHANGELOG.md` menyebut tiga berkas laporan benchmark yang **tidak pernah ada di repo**
  (dicek `git log --all -- <path>` → kosong; tidak ada juga di aset GitHub Release v0.53.0):
  `reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md` (baris 64, `[0.50.0]` T96),
  `reports/BENCHMARK_WORLDBANK_YOUTH_V1.md` (baris 30, `[0.52.0]` T98),
  `reports/BENCHMARK_WORLDBANK_MALE_LABOR_V1.md` (baris 13, `[0.53.0]` T99).
  Pola yang sama untuk dataset sebelumnya (`BENCHMARK_WORLDBANK_LABOR_V1.md`,
  `…_UNEMPLOYMENT_V1.md`, `…_GDP_DECIMAL_V1.md`) **ada** di repo dan aset rilis, jadi ada
  tiga laporan terakhir yang tertinggal (ditulis lokal lalu tidak ikut commit). Skrip benchmark
  masing-masing memang menghasilkan berkas itu di `reports/` saat dijalankan, jadi isinya bisa
  dibuat ulang; `T96.sh`/`T98.sh`/`T99.sh` menulis laporan ke `$TMP`, bukan ke repo, sehingga
  `verify.sh` tetap LULUS tanpa berkas itu. Usul HOME-3: commit ketiga laporan (atau ubah baris
  CHANGELOG agar tidak menyebut berkas yang tidak ada) + tambahkan ke aset rilis.
- **Catatan kosmetik kecil:** `scripts/benchmark_worldbank_male_labor_tasks.sh:135` menulis
  `RANK (peringkat 0-based harapan hidup 2023 …)` di "Catatan" laporan padahal datasetnya
  angkatan kerja laki-laki; `scripts/benchmark_worldbank_youth_tasks.sh:135` menulis
  `RANK (peringkat 0-based PDB per kapita 2023 …)` padahal datasetnya pengangguran usia muda —
  teks sisa salin-tempel antar-generasi benchmark (tidak memengaruhi nilai 110/110).

**Status temuan:**

- **Tidak ada temuan kode baru.** `verify.sh`, `ctest`, `audit_validation.sh` dan kedua
  benchmark lintas sumber cocok dengan klaim CHANGELOG.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- Tidak butuh keputusan owner.
- Temuan dokumentasi di atas dilaporkan lewat komentar PR #189 dan baris di `COORDINATION.md`.
