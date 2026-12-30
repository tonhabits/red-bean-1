# Verifikasi Silang HOME-4 — Red Bean 1

Catatan verifikasi silang independen (HOME-4) atas `origin/main`. Perubahan hanya ditulis ke
branch `verify/home-4-*` (aturan satu arah: HOME-4 tidak pernah push ke `main`).

## 2026-12-30 04:05 UTC — @ 395a9ec (v0.54.0, PR #191)

**PR merged baru sejak verifikasi HOME-4 terakhir (`f7e84ee`, PR #190, 03:21:58 UTC):**

| PR | Merge | Waktu (UTC) | Isi |
|----|-------|-------------|-----|
| #191 | `395a9ec` | 04:05:03 | T100 + v0.54.0 — benchmark lintas sumber v9 1327/1327 (pengguna internet `IT.NET.USER.ZS`), 13 sumber |

Tidak ada PR open (`gh pr list --state open` → kosong). `git fetch origin --prune --tags` tidak
membawa commit/tag lain. Worktree disinkronkan ke `395a9ec` (branch
`verify/home-4-20261230-0405`, bersih), `build/` dibangun ulang dari nol. Diff `f7e84ee..395a9ec`:
32 berkas, +1576/−28.

**Verifikasi:**

- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T100** pada run pertama (85 baris `LULUS T…`,
  rc=0, **0 peringatan kompilasi**, tanpa flake T75/T80; T100 masuk).
- `ctest --test-dir build -C Release` → 1/1 Passed (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.54.0** (4 profil, 15 expert); biner **482.064 B**
  (cocok `stat` dan model card `Binary Size: 482,064 bytes`).
- `scripts/check_openapi.py` → `OPENAPI_OK paths=16 version=0.54.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=54`.
- `scripts/audit_validation.sh` →
  `RB2_AUDIT_OK cross=1327/1327 sources=13 artifact=780198/34603008 checksums=54 openapi=ok ctest=ok`.
- `scripts/benchmark_rb2_crosssource_v9.sh` dijalankan ulang →
  `RB2_CROSSSOURCE_BENCH_V9_OK total=1327/1327 sources=13`.
- `releases/v0.54.0/` `sha256sum -c SHA256SUMS` → **7/7 OK**.
- GitHub Release **v0.54.0 = 137 aset**.
- Model card: judul/`Version: 0.54.0`/`Release Date: 2026-12-30`/bobot v0.2.0–v0.53.0,
  `Benchmark Version` = `` `verify.sh` T07–T100 `` — bersih; `CHANGELOG.md` memuat `[0.54.0]`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` dipakai bergantian dengan verify thread lain
  (konkurensi normal: satu verify lain sempat `rm -rf build` di worktree yang sama pada 04:14 UTC,
  run HOME-4 sendiri sudah selesai rc=0 sebelum itu).

**Probe manual T100 (di luar `T100.sh`, model v3 dari `rb1 train data/experts_v3_train.txt
 data/experts_v3_validation.txt`):** `ask v3.rbn jumlahkan "47.7 53.7 62.1 66.5 69.2" --decimals 1`
→ `EXPERT=SUM RESULT=299.2` (cocok jumlah independen awk atas baris Indonesia 2019–2023 =
299,2); `ask v3.rbn peringkat "69.2 69.2 77.5 84.2 85.0 86.8 92.5 93.5 95.4 60.3 40.1" --decimals 1`
→ `EXPERT=RANK RESULT=2.0` (peringkat 0-based Indonesia di antara 10 negara = 2: hanya India 60,3
& Nigeria 40,1 yang lebih rendah — cocok); `ask v3.rbn terbesar "95.4 … 40.1" --decimals 1` →
`EXPERT=MAX RESULT=95.4` (United Kingdom); `ask v3.rbn "halo |" "1 2 3" --decimals 1` →
`UNKNOWN`. Dataset: 50 baris data, semua 1 desimal, indikator `IT.NET.USER.ZS` di header,
`# Respons API: lastupdated 2026-12-16`.

**Temuan dokumentasi run sebelumnya DITUTUP:** kelima laporan benchmark World Bank kini ada di repo —
`reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md`, `…_YOUTH_V1.md`, `…_MALE_LABOR_V1.md`,
`…_URBAN_V1.md`, `…_INTERNET_V1.md` (yang tiga pertama dulu hanya dirujuk CHANGELOG, lihat entri
03:10 UTC di bawah). CHANGELOG `[0.54.0]` bahkan mencatatnya sebagai perbaikan atas temuan HOME-4.

**Status temuan:**

- **Tidak ada temuan kode baru** — `verify.sh`, `ctest`, `audit_validation.sh`, dan benchmark v9
  cocok dengan klaim CHANGELOG.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- Tidak butuh keputusan owner.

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
