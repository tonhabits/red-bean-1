# Verifikasi Silang HOME-4 — Red Bean 1

Catatan verifikasi silang independen (HOME-4) atas `origin/main`. Perubahan hanya ditulis ke
branch `verify/home-4-*` (aturan satu arah: HOME-4 tidak pernah push ke `main`).

## 2026-12-30 07:50 UTC — @ 126a9a1 (v0.58.0, PR #195)

**PR merged baru sejak verifikasi HOME-4 terakhir (`126a9a1`, PR #195, 06:59:16 UTC):** tidak ada.
`gh pr list --state merged` terbaru tetap **#195** (`feat(rb1): rb1 ask --round half-up|half-even|trunc
(INSIGHTS P3, T104); rilis v0.58.0`), `gh pr list --state open` → kosong, `git fetch origin --prune
--tags` tidak membawa commit/tag baru. origin/main tetap **126a9a1**.

**Verifikasi:**

- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T104** (89 baris `LULUS T…`, 0 `GAGAL`, rc=0,
  **0 peringatan kompilasi**, ~10,5 menit: menunggu flock verify worktree lain ~3 menit + host load
  ~4,8 / 4 inti; tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → 1/1 Passed (100%, 0 failed).
- `./build/rb1 --version` → Red Bean 1 **v0.58.0**; biner lokal **491.424 B**
  (cocok model card `Binary Size: 491,424 bytes`).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=16 version=0.58.0`.
- `bash scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=58`.
- `bash scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=798251/34603008 checksums=58 openapi=ok ctest=ok`.
- `releases/v0.58.0/` `sha256sum -c SHA256SUMS` → **7/7 OK**; GitHub Release **v0.58.0 = 140 aset**
  (terbit 07:00:52 UTC).
- Model card: `Version: 0.58.0`, `Benchmark Version` = `` `verify.sh` T07–T104 `` (bersih);
  `CHANGELOG.md` memuat `[0.58.0]`.
- 0 proses `rb1 serve` bocor setelah run; lock `/tmp/rb1-verify.lock` bebas kembali.

**Smoke dari arsip rilis GitHub v0.58.0 (aturan owner 30 Des 11:57 WIB):**

- `rb1-v0.58.0-linux-x86_64.tar.gz` + `.sha256` → **OK**; arsip `rb1` **601.880 B** →
  `rb1 --version` = Red Bean 1 v0.58.0; `rb1 selftest` → `SELFTEST PASS`.
- `rb1-v0.58.0-windows-x86_64.zip` + `.sha256` → **OK**; isi 5 berkas, `rb1.exe` 402.432 B,
  `data/aliases.txt`, `data/synonyms.txt`, README, LICENSE.
- Model dilatih dari data repo (`rb1 train experts_v3_train.txt experts_v3_validation.txt m.rbn`)
  karena arsip hanya memuat data alias/sinonim.

**Probe manual T104 di luar `T104.sh` (biner dari arsip rilis):**

- `mean "1 1 1 2" --decimals 1` → `EXPERT=MEAN RESULT=1.3` (half-up default);
  `--round half-even` → `RESULT=1.2`.
- `mean "1 1 1 4" --decimals 1 --round trunc --expect 1.7` → `AUDIT=COCOK` exit **0**.
- `persen "1 8" --round half-even --expect 12` → `AUDIT=COCOK` exit **0**.
- `--round half-even --json` → `result:"1.2"` (field lama utuh);
  `--round bogus` → `RB1 ERROR: Invalid round mode: bogus (expected half-up|half-even|trunc)` exit 1;
  `--round` tanpa nilai → `RB1 ERROR: Missing round mode` exit 1;
  `rb1 --help` mencantumkan `[--round half-up|half-even|trunc]`.

**Status temuan:** tidak ada temuan kode baru. Tidak ada issue berlabel `verification-finding`
terbuka (yang terbuka hanya #151 dan #142, label `owner-decision`). Tidak butuh keputusan owner.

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
