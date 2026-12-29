# Verifikasi silang HOME-4 — red-bean-1

Log verifikasi silang oleh thread HOME-4 (verifikasi independen, satu arah: tidak ke `main`).

## 2026-12-29 20:01 UTC — main `50fdf4c` (v0.34.0, PR #170)

- Tidak ada PR merged baru sejak `50fdf4c` (PR #170, 19:55:46 UTC, OPE-7 + rilis v0.34.0);
  `gh pr list --state merged` terbaru tetap #170, tidak ada PR open.
- Worktree disinkronkan ke `50fdf4c` (detached HEAD, bersih).
- `bash scripts/verify.sh` — run pertama **gagal flaky T75** “server tidak siap” (59 `LULUS`,
  rc=1) saat host ber-load ~4,96 / 4 inti; **bukan regresi kode** (nol perubahan `src/` sejak
  v0.30.0). Run kedua tanpa perubahan apa pun: **VERIFIKASI LULUS T07–T82** (67 baris `LULUS T…`,
  rc=0, 30 dtk, load ~2,8).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.34.0** (4 profil, 15 expert); biner 446.544 B.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.34.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=34` (semua 34 direktori
  `releases/v*/` konsisten, termasuk v0.33.0 yang diperbaiki OPE-7).
- 0 proses `rb1 serve` bocor dari verifikasi ini (1 proses lama pid 2767340 milik worktree
  HOME-3, test lokal); lock `/tmp/rb1-verify.lock` bebas.
- GitHub Release v0.34.0: **112 aset**.
- Temuan minor lama (non-blocker, sudah dikomentari di PR #165, menunggu HOME-3):
  `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid dari klien (`numbers:"bukan"`,
  `numbers:"1.5 2"`) padahal kontrak menyebut 400; `facts_file` relatif terhadap vault relatif
  ditolak 400 (perlu `lexically_normal`).
- Catatan non-blocker (berulang): flake T75 “server tidak siap” masih muncul di host ber-load
  tinggi walau jendela tunggu sudah 30 dtk — kandidat hardening `start_server` di
  `tests/accept/T75.sh` (retry/backoff).
- Tidak ada issue berlabel `verification-finding` terbuka. Tidak butuh keputusan owner.
  Tanpa temuan kode baru.

## 2026-12-29 20:20 UTC — main `927b628` (v0.35.0, PR #171)

- PR merged baru sejak verifikasi terakhir: **#171** `feat(rb2): dataset harapan hidup 1 desimal +
  benchmark lintas sumber v3 667/667; rilis v0.35.0 (T83)`, merge **`927b628`**, 20:16:45 UTC.
  Tidak ada PR open. Diff `50fdf4c..927b628`: 25 berkas (+979/-15) — `data/worldbank_life_expectancy_2019_2023.txt`
  (50 nilai), `tests/accept/T83.sh` baru (33 baris), `scripts/benchmark_rb2_crosssource_v3.sh` (92 baris),
  `scripts/benchmark_worldbank_life_decimal_tasks.sh` (140 baris), `releases/v0.35.0/*`, dokumen
  (README, OPENAPI, TEST_LEDGER, CLAIM_STATUS, RB_RESEARCH_PROGRESS), `CMakeLists.txt`/`scripts/report.sh`
  (versi 0.35.0). Nol perubahan `src/` → biner tetap 446.544 B.
- Worktree disinkronkan ke `927b628` (branch `verify/home-4-20261229-2020`, bersih).
- `bash scripts/verify.sh` — **VERIFIKASI LULUS T07–T83** pada run pertama (rc=0, 30 dtk,
  load ~2,1 / 4 inti); run kedua untuk hitung warning: rc=0, **0 peringatan kompilasi**,
  68 baris `LULUS T…`.
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.35.0** (4 profil, 15 expert); biner **446.544 B**.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.35.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=35` (semua 35 direktori
  `releases/v*/` konsisten, termasuk v0.35.0).
- GitHub Release **v0.35.0**: **115 aset**.
- Benchmark dijalankan ulang sendiri: `scripts/benchmark_rb2_crosssource_v3.sh` →
  `RB2_CROSSSOURCE_BENCH_V3_OK total=667/667 sources=7` (rc=0); `scripts/benchmark_artifact_size.sh`
  → `RB2_ARTIFACT_SIZE_OK total=711932 budget=34603008 pct=205`;
  `scripts/benchmark_worldbank_life_decimal_tasks.sh` → **110/110** (cocok laporan).
- Probe manual independen: `rb1 core MEAN "73.1 71.2 76.4" --decimals 1` → `73.6`;
  `data/worldbank_life_expectancy_2019_2023.txt` = 50 baris data (10 negara × 5 tahun, 1 desimal).
  `tests/accept/T83.sh build/rb1` dijalankan 2× → `T83 OK` keduanya (skrip memang wajib argumen biner).
- 0 proses `rb1 serve` bocor dari verifikasi ini; lock `/tmp/rb1-verify.lock` sempat dipegang
  `verify.sh` lain yang berjalan bersamaan (pid 2893153, thread lain), bukan kebocoran.
  Masih ada 1 proses lama pid 2767340 milik worktree HOME-3 (test lokal).
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- Temuan minor (non-blocker, belum diperbaiki HOME-3): (a) `POST /v1/vault/record` masih
  menjawab **500** untuk isi fakta invalid dari klien padahal kontrak menyebut 400 (sudah
  dikomentari di PR #165); (b) kosmetik: `Benchmark Version` di `releases/v0.35.0/RB1_MODEL_CARD.md`
  masih `` `verify.sh` T07–T77 `` padahal cakupan tes kini T07–T83.
- Tidak butuh keputusan owner. Log ini + catatan `### Verified` di `CHANGELOG.md` di-commit dan
  di-push ke branch `verify/home-4-20261229-2020` — **tidak ke main**, sesuai aturan satu arah.

## 2026-12-29 20:30 UTC — main `927b628` (v0.35.0, PR #171)

- Tidak ada PR merged baru sejak `927b628` (PR #171, 20:16:45 UTC, T83 + rilis v0.35.0);
  `gh pr list --state merged` terbaru tetap #171, tidak ada PR open; `git fetch origin --prune`
  tidak membawa commit baru. origin/main tetap `927b628`.
- Worktree disinkronkan ke `927b628` (detached HEAD, bersih).
- `bash scripts/verify.sh` **VERIFIKASI LULUS T07–T83** pada run pertama (68 baris `LULUS T…`,
  rc=0, 27 dtk, **0 peringatan kompilasi**) — host load ~2,5 / 4 inti, tidak ada flake T75.
- `ctest --test-dir build -C Release` → **1/1 Passed** (100% tests passed, 0 failed).
- `rb1 version` → Red Bean 1 **v0.35.0** (4 profil, 15 expert); biner 446.544 B.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.35.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=35`.
- 0 proses `rb1 serve` bocor dari verifikasi ini (1 proses transien pid 3002281 milik thread lain
  dengan `--log-file /data/tmp/…`). Lock `/tmp/rb1-verify.lock` sedang dipegang `bash scripts/verify.sh`
  lain (pid 2985813) yang berjalan bersamaan di worktree lain — konkurensi normal, bukan kebocoran.
- GitHub Release v0.35.0 tetap **115 aset**.
- Probe manual ulang `POST /v1/vault/record` (serve `--vault` absolut, model v0.35.0):
  `numbers:"bukan"` → **500** `Invalid integer: bukan`; `numbers:"1.5 2"` → **500** `Decimal input
  requires --decimals N (1..6)`; `numbers:""` → 400; batch valid `jumlahkan | 2 3 4` → 200
  `{file:"f.txt", count:1, …}`. **Temuan minor lama masih berlaku** (non-blocker, sudah dikomentari
  di PR #165, menunggu HOME-3): kontrak menyebut 400 untuk isi fakta invalid dari klien.
- Kosmetik lama juga masih berlaku: `Benchmark Version` di `releases/v0.35.0/RB1_MODEL_CARD.md`
  baris 96 masih `` `verify.sh` T07–T77 `` padahal cakupan tes kini T07–T83.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- Tidak butuh keputusan owner. Tanpa temuan kode baru. Log ini + catatan `### Verified` di
  `CHANGELOG.md` di-commit dan di-push ke branch `verify/home-4-20261229-2030` — **tidak ke main**,
  sesuai aturan satu arah.

## 2026-12-29 20:45 UTC — main `dc12de5` (v0.36.0, PR #172 — T84 audit validasi)

- PR merged baru **#172** `feat(rb2): audit validasi menyeluruh + kebersihan proses tes; rilis
  v0.36.0 (T84)`, merge **dc12de5**, 20:36:19 UTC; `gh pr list --state merged` terbaru #172,
  tidak ada PR open; `git fetch origin --prune` tidak membawa commit lain.
- Diff `927b628..dc12de5` (21 berkas, +650/-9): **nol perubahan `src/`** (biner tetap 446.544 B) —
  tambah `scripts/audit_validation.sh` (91 baris), `tests/accept/T84.sh` (42 baris),
  `reports/RB2_AUDIT_V1.md`, `releases/v0.36.0/**`, dokumen + `CHANGELOG.md` 0.36.0, versi di
  CMake/OpenAPI/`scripts/report.sh`; `tests/accept/T79.sh` + `T80.sh` kini memanggil `stop_server`
  di trap `EXIT` (tidak meninggalkan proses `rb1 serve`).
- Worktree disinkronkan ke `dc12de5` (branch `verify/home-4-20261229-2045`, bersih).
- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T84** pada run pertama (69 baris `LULUS T…`,
  rc=0, 32 dtk) walau host ber-load ~4,2 / 4 inti — tidak ada flake T75/T80 kali ini.
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.36.0** (4 profil, 15 expert); biner 446.544 B.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.36.0`;
  `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=36`.
- `scripts/audit_validation.sh` dijalankan sendiri di luar T84 (biner `build/rb1`, commit `dc12de5`)
  → `RB2_AUDIT_OK cross=667/667 sources=7 artifact=711932/34603008 checksums=36 openapi=ok ctest=ok`,
  laporan `/tmp/h4-audit.md` cocok dengan `reports/RB2_AUDIT_V1.md` (tabel 5 pemeriksaan, Status
  **LULUS**, tanpa angka manual).
- Audit rilis v0.36.0: GitHub Release terbit 20:36:18 UTC dengan **114 aset**; `sha256sum -c
  SHA256SUMS` di `releases/v0.36.0/` **7/7 OK**; aset `SHA256SUMS` di GitHub Release **identik
  dengan lokal**; `rb1-v0.36.0-linux-x86_64.tar.gz` + `.sha256` OK (arsip berisi katalog
  `rb1-v0.36.0-linux-x86_64/` → `rb1 version` = Red Bean 1 v0.36.0);
  `rb1-v0.36.0-windows-x86_64.zip` + `.sha256` OK; model card `Version: 0.36.0`, `Binary Size:
  446,544 bytes` cocok `stat -c%s build/rb1`, bobot v0.2.0–v0.35.0; `CHANGELOG.md` memuat `[0.36.0]`.
- 0 proses `rb1 serve` bocor dari verifikasi ini; lock `/tmp/rb1-verify.lock` bebas.
- Probe manual `POST /v1/vault/record` diulang pada biner v0.36.0: `numbers:"bukan"` → **500**
  `Invalid integer: bukan`; `numbers:"1.5 2"` → **500** `Decimal input requires --decimals N (1..6)`;
  `numbers:""` → 400; batch valid `jumlahkan | 2 3 4` → 200 `{file:"facts.txt", count:1, …}`.
  **Temuan minor lama masih berlaku** (non-blocker, sudah dikomentari di PR #165, menunggu HOME-3):
  kontrak menyebut 400 untuk isi fakta invalid dari klien. Kosmetik `Benchmark Version` di
  `releases/v0.36.0/RB1_MODEL_CARD.md` baris 97 juga masih `` `verify.sh` T07–T77 `` padahal
  cakupan tes kini T07–T84.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.

## 2026-12-29 21:30 UTC — main `b4dcba8` (v0.38.0, PR #174 — T86 `GET /v1/vault/facts`)

- Tidak ada PR merged baru sejak `b4dcba8` (PR #174, 21:08:10 UTC, T86 + rilis v0.38.0);
  `gh pr list --state merged` terbaru tetap #174, tidak ada PR open; `git fetch origin --prune`
  tidak membawa commit baru.
- Worktree disinkronkan ke `b4dcba8` (detached HEAD, bersih; branch verifikasi terpisah
  `verify/home-4-20261229-2130`).
- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T86** pada run pertama (rc=0, 71 baris
  `LULUS T…`, **0 peringatan kompilasi**, host load ~1,1 / 4 inti — tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.38.0** (4 profil, 15 expert); biner 464.664 B.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.38.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=38` (semua 38 direktori
  `releases/v*/` konsisten).
- `scripts/audit_validation.sh` dijalankan sendiri di luar T84 →
  `RB2_AUDIT_OK cross=667/667 sources=7 artifact=739439/34603008 checksums=38 openapi=ok ctest=ok`
  (rc=0), cocok dengan `reports/RB2_AUDIT_V1.md`.
- GitHub Release v0.38.0: **117 aset**.
- 0 proses `rb1 serve` bocor dari verifikasi ini; lock `/tmp/rb1-verify.lock` bebas (`flock -n`
  sukses, 0 proses `rb1`).
- Probe manual ulang `POST /v1/vault/record` pada biner v0.38.0: `numbers:"bukan"` → **500**
  `Invalid integer: bukan`; `numbers:"1.5 2"` → **500** `Decimal input requires --decimals N (1..6)`;
  `numbers:""` → 400; batch valid `jumlahkan | 2 3` → 200 `{file:"f.txt", count:1, …}`.
  **Temuan minor lama masih berlaku** (non-blocker, sudah dikomentari di PR #165, menunggu HOME-3):
  kontrak `reports/RB2_VAULT_RECORD_HTTP_V1.md` + `CHANGELOG.md` menyebut 400 untuk isi fakta
  invalid dari klien. Catatan minor lama lain (vault relatif + `facts_file` tanpa `./`) juga belum
  berubah; kosmetik `Benchmark Version` di model card rilis masih `` `verify.sh` T07–T77 ``.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.

## 2026-12-29 21:40 UTC — main `624d8b9` (v0.39.0, PR #175 — T87 `rb1 vault compact`)

- PR merged baru **#175** `feat(rb2): rb1 vault compact + laporan; rilis v0.39.0 (T87)`, merge
  **624d8b9**, 21:31:15 UTC; `gh pr list --state merged` terbaru #175, tidak ada PR open;
  `git fetch origin --prune` tidak membawa commit lain (hanya tag `v0.39.0`).
- Diff `b4dcba8..624d8b9` (22 berkas, +829/−14): `src/main.cpp` (+238: `VaultCompactResult`,
  `compact_vault_facts`), `tests/accept/T87.sh` (baru, 65 baris), `scripts/report.sh` (versi),
  `releases/v0.39.0/**` (7 berkas + data), `reports/RB2_VAULT_COMPACT_V1.md`,
  `reports/RB2_ARTIFACT_SIZE_V1.md`, dokumen riset + `CHANGELOG.md` 0.39.0.
- Worktree disinkronkan ke **624d8b9** (detached HEAD, bersih).
- `bash scripts/verify.sh` — **VERIFIKASI LULUS T07–T87** pada run pertama (72 baris `LULUS T…`,
  rc=0, 32,3 dtk, **0 peringatan kompilasi** pada rebuild `src/main.cpp`, host load ~2,5 / 4 inti —
  tanpa flake T75/T80). Run kedua untuk hitung baris: tetap LULUS, rc=0.
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.39.0** (4 profil, 15 expert); biner **477.544 B**.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.39.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=39`.
- `scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=667/667 sources=7
  artifact=758919/34603008 checksums=39 openapi=ok ctest=ok` (cocok `reports/RB2_AUDIT_V1.md`).
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas.
- Audit rilis v0.39.0: GitHub Release **118 aset**; `sha256sum -c SHA256SUMS` di
  `releases/v0.39.0/` **7/7 OK**; aset `SHA256SUMS` GitHub Release **identik** dengan lokal;
  `rb1-v0.39.0-linux-x86_64.tar.gz` + `.sha256` **OK** (arsip → `rb1 version` = v0.39.0);
  `rb1-v0.39.0-windows-x86_64.zip` + `.sha256` **OK** (`rb1.exe` 386.560 B). Model card:
  `Version: 0.39.0`, `Binary Size: 477,544 bytes` cocok `stat -c%s build/rb1`, bobot
  v0.2.0–v0.38.0, `CHANGELOG.md` memuat `[0.39.0]`.
- Probe manual T87 (di luar `T87.sh`): dataset 4 fakta dengan 1 duplikat →
  `COMPACT file=f.txt before=4 after=3 removed=1`, isi tersisa 3 fakta unik; compact ulang →
  `{"file":"f.txt","before":3,"after":3,"removed":0}` (idempoten, berkas tidak berubah);
  berkas campuran komentar + baris kosong → `COMPACT file=g.txt before=2 after=1 removed=1`
  (komentar dipertahankan, 2 baris kosong dibuang); instruksi asing (`mul`) → `RB1 ERROR: Cannot
  compact unknown instruction: mul` (rc=1) dan **berkas tidak berubah**; `--json` mengeluarkan
  objek persis seperti laporan; `vault.idx` **relatif** (cwd di dalam vault) diterima → `COMPACT`.
- **Temuan minor lama masih berlaku** (non-blocker, sudah dikomentari di PR #165, menunggu HOME-3):
  `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid dari klien
  (`numbers:"bukan"` → `500 "Invalid integer: bukan"`, `numbers:"1.5 2"` → `500 "Decimal input
  requires --decimals N (1..6)"`) padahal kontrak menyebut 400; `numbers:""` → 400; batch valid →
  200; `facts_file` di luar vault → 400.
- **Kabut baik (dugaan temuan lama sudah beres):** catatan 19:30 UTC tentang vault **relatif** +
  `facts_file:"facts.txt"` ditolak 400 **tidak lagi berlaku** — diprobe ulang di commit ini:
  `serve base.rbn --vault vault.idx` → `POST /v1/vault/record {"facts_file":"f.txt",…}` **200**
  (`count:1, appended:true`) walau tanpa `./`, dan `GET /v1/vault/facts?file=f.txt` **200**.
  Validasi prefix path kini memakai path ternormalisasi (`weakly_canonical`).
- **Catatan kosmetik (berulang, non-blocker):** `Benchmark Version` di
  `releases/v0.39.0/RB1_MODEL_CARD.md` baris 100 masih `` `verify.sh` T07–T77 `` padahal cakupan
  tes kini T07–T87.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.

## 2026-12-29 21:50 UTC — main `624d8b9` (v0.39.0, PR #175)

- **Tidak ada PR merged baru** sejak `624d8b9` (PR #175, T87 + rilis v0.39.0, 21:31:15 UTC);
  `gh pr list --state merged` terbaru tetap #175, tidak ada PR open; `git fetch origin --prune`
  tidak membawa commit lain (hanya tag `v0.39.0`).
- Worktree disinkronkan ke `624d8b9` (detached HEAD, bersih); `build/` dihapus lalu dibangun ulang.
- `bash scripts/verify.sh` — **VERIFIKASI LULUS T07–T87** pada run pertama (72 baris `LULUS T…`,
  rc=0, 29,8 dtk, host load ~2,1 / 4 inti — tanpa flake T75/T80);
  `src/main.cpp` di-`touch` + rebuild → **0 peringatan kompilasi**.
- `ctest --test-dir build -C Release` → 1/1 Passed (100%, 0 failed).
- `rb1 version` → Red Bean 1 v0.39.0 (4 profil, 15 expert), biner **477.544 B**;
  `scripts/check_openapi.py` → OPENAPI_OK paths=15 version=0.39.0;
  `scripts/check_release_checksums.sh` → RELEASE_CHECKSUMS_OK dirs=39;
  `scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=667/667 sources=7 artifact=758919/34603008 checksums=39 openapi=ok ctest=ok`.
- GitHub Release v0.39.0 tetap **118 aset**. Lock `/tmp/rb1-verify.lock` bebas.
- Probe manual ulang `POST /v1/vault/record` (di luar tes): `numbers:"bukan"` → **500**
  `Invalid integer: bukan`; `numbers:"1.5 2"` → **500** `Decimal input requires --decimals N (1..6)`;
  `numbers:""` → 400; tanpa `facts_file` → 400; instruksi asing → 400.
  **Temuan minor lama masih berlaku** (non-blocker, sudah dikomentari di PR #165, menunggu HOME-3):
  kontrak menyebut 400 untuk isi fakta invalid dari klien.
- **Catatan kosmetik (berulang, non-blocker):** `Benchmark Version` di
  `releases/v0.39.0/RB1_MODEL_CARD.md` baris 100 masih `` `verify.sh` T07–T77 `` padahal cakupan
  tes kini T07–T87.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.
