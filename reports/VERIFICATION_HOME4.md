# Log verifikasi silang HOME-4 (red-bean-1-gwp(2))

Catatan verifikator silang red-bean-1 (HOME-4, pengganti REDB-14). Berkas ini hanya berisi hasil
verifikasi — **tidak** mengubah kode produksi, `tests/`, atau `scripts/verify.sh`.
Sumber lengkap: Drive `project-red-bean-1/ops/COORDINATION.md` bagian "Verifikasi REDB-14/HOME-4".

Cara verifikasi tiap run: `git fetch` → cek `gh pr list --state merged` → `git checkout --detach`
ke origin/main → `bash scripts/verify.sh` (sudah `flock` sendiri, **jangan** dibungkus `flock`
eksternal) → `ctest --test-dir build -C Release` → `rb1 version` →
`python3 scripts/check_openapi.py` → cek proses `rb1 serve` bocor → audit `releases/vX.Y.Z/`
(`sha256sum -c SHA256SUMS`, model card, `CHANGELOG.md`, GitHub Release).

## 2026-12-29 17:50 UTC — main `8153928` (PR #165, v0.30.0 / T79)

- PR merged baru: **#165** `feat(rb2): POST /v1/vault/record + hardening jendela tunggu server;
  rilis v0.30.0 (T79)`, merge `8153928`, 17:37 UTC. Tidak ada PR open.
- Diff `7011bc1..8153928`: `src/main.cpp` (+195), `tests/accept/T79.sh` (baru, 134 baris), 27 berkas
  `tests/accept/T*.sh` (loop tunggu server 100→300 dan 50→300), dokumen/rilis v0.30.0.
- `bash scripts/verify.sh`: run pertama `GAGAL T75: server tidak siap` (59 LULUS, rc=1) — flake host
  ber-load tinggi, bukan regresi; run kedua **VERIFIKASI LULUS T07–T79** (64 baris LULUS, rc=0,
  42 dtk, 0 peringatan kompilasi).
- `ctest --test-dir build -C Release`: 1/1 Passed. `rb1 version` → Red Bean 1 v0.30.0 (15 expert).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.30.0`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas.
- Rilis v0.30.0: `sha256sum -c SHA256SUMS` 7/7 OK; biner 442.360 B cocok `Binary Size` model card;
  model card judul/`Version: 0.30.0`, bobot v0.2.0–v0.29.0; bobot 471 B/135 B sha256
  `d8852db9…`/`d8be7c9d…` identik dengan v0.29.0; `CHANGELOG.md` memuat entri [0.30.0];
  GitHub Release v0.30.0 belum terbit saat verifikasi.
- Probe manual independen `POST /v1/vault/record`: batch 200 `{file,count,facts[…]}` dengan `source`
  per fakta; POST ulang `appended:false`; `facts_file` di luar vault → 400 tanpa berkas dibuat;
  instruksi asing → 400; batch dengan satu entri rusak tidak mengubah berkas; 0 berkas `.tmp`.
  `T75.sh` 8× dan `T79.sh` 3× standalone semuanya `OK`.
- **Temuan minor (non-blocker):** isi fakta invalid dari klien masih dijawab **500** pada
  `/v1/vault/record`, padahal kontrak (`reports/RB2_VAULT_RECORD_HTTP_V1.md`, `CHANGELOG.md`) menyebut
  400 dan `/v1/ask` + `/v1/vault/ask` mengembalikan 400 untuk pesan error identik:
  `numbers:"bukan"` → `500 "Invalid integer: bukan"`; `numbers:"1.5 2"` → `500 "Decimal input
  requires --decimals N (1..6)"`. `numbers:""` sudah benar 400 dan tidak ada berkas berubah pada
  kasus 500 (atomik aman). Dikomentari di PR #165.
- Tidak butuh keputusan owner. Ringkasan dikirim ke Gmail owner.

## 2026-12-29 18:01 UTC — main `8153928` (tidak ada PR merged baru)

- PR merged baru: **tidak ada** sejak #165 (`8153928`, 17:37 UTC); `gh pr list --state merged`
  terbaru tetap #165, tidak ada PR open. `git fetch origin --prune` tidak membawa commit baru;
  origin/main = `8153928`.
- `bash scripts/verify.sh`: **VERIFIKASI LULUS T07–T79** (65 baris `LULUS T…`, rc=0, 0 peringatan
  kompilasi) — lulus pada run pertama (host load 1,9 / 4 inti).
- `ctest --test-dir build -C Release`: 1/1 Passed (100% tests passed, 0 failed).
- `rb1 version` → Red Bean 1 v0.30.0 (4 profil, 15 expert).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.30.0`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas; worktree bersih.
- Tidak ada issue berlabel `verification-finding` terbuka. Tidak butuh keputusan owner.
- Tanpa temuan baru. Temuan minor 500-vs-400 pada `POST /v1/vault/record` dari run 17:50 UTC masih
  berlaku (non-blocker, sudah dikomentari di PR #165, menunggu perbaikan HOME-3).

## 2026-12-29 18:25 UTC — main `1d3c9d6` (PR #166, v0.31.0 / T80)

- PR merged baru: **#166** `feat(rb2): serve --record-facts + rilis v0.31.0 (T80)`, merge `1d3c9d6`,
  18:11 UTC. Tidak ada PR open. (`gh pr list --state merged` terbaru = #166.)
- Diff `8153928..1d3c9d6`: `src/main.cpp` (+106), `tests/accept/T80.sh` (baru, 110 baris),
  `reports/RB2_VAULT_SERVE_RECORD_V1.md`, `README.md`, `RB1_API_V1.md`, `RB2_VAULT_SPEC_V1.md`,
  `RB1_OPENAPI.yaml`, `docs/research/*`, `CHANGELOG.md` 0.31.0, `releases/v0.31.0/**` (21 berkas).
- `bash scripts/verify.sh`: **VERIFIKASI LULUS T07–T80** pada run pertama (65 baris `LULUS T…`,
  rc=0, **0 peringatan kompilasi**).
- `ctest --test-dir build -C Release`: 1/1 Passed (100% tests passed, 0 failed).
- `rb1 version` → Red Bean 1 v0.31.0 (4 profil, 15 expert); biner `build/rb1` 446.544 B.
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.31.0`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas; worktree bersih (detached di
  `1d3c9d6` lalu branch verifikasi ini).
- Audit rilis v0.31.0: GitHub Release v0.31.0 terbit, **108 aset**; `sha256sum -c SHA256SUMS` 7/7 OK;
  model card `Version: 0.31.0`, bobot `v0.2.0–v0.30.0`, `Binary Size: 446,544 bytes` cocok
  `stat -c%s build/rb1`; README rilis menyebut tes penerimaan T07–T80 dan fitur T80;
  `CHANGELOG.md` memuat entri `[0.31.0]`.
- Probe manual independen T80 (di luar `T80.sh`): `serve base.rbn --port 0 --vault vault.idx
  --record-facts auto.txt` → `POST /v1/vault/ask {"prompt":"jumlahkan | 2 3 9"}` 200 `result:14`
  dan fakta `jumlahkan | 2 3 9 | 14` tertulis; `jumlahkan | 4 5` menambah baris kedua;
  `add | 1 2` → `UNKNOWN`/`known:false` tidak terekam; prompt tanpa `|` → 400; prompt identik
  diulang tidak menduplikasi baris (tetap 2 baris, idempoten).
- **Temuan minor masih berlaku (non-blocker, sudah dikomentari di PR #165):** `POST /v1/vault/record`
  mengembalikan **500** untuk isi fakta invalid dari klien — `numbers:"bukan"` →
  `500 "Invalid integer: bukan"`, `numbers:"1.5 2"` → `500 "Decimal input requires --decimals N
  (1..6)"` — padahal kontrak di `reports/RB2_VAULT_RECORD_HTTP_V1.md` + `CHANGELOG.md` menyebut 400
  dan `/v1/ask` + `/v1/vault/ask` menjawab 400 untuk pesan identik. `numbers:""` → 400 benar,
  `facts_file` di luar vault → 400, instruksi asing → 400, dan tidak ada berkas yang dibuat pada
  kasus 500 (atomik aman). Usulan tetap: pakai pemetaan error yang sama dengan `/v1/vault/ask`.
- **Catatan kosmetik:** baris `Benchmark Version` model card v0.31.0 masih menulis
  `` `verify.sh` T07–T77 `` — sama seperti v0.29.0/v0.30.0 (stale di templat laporan, bukan regresi
  rilis ini). Nilai benar seharusnya T07–T80.
- Tidak butuh keputusan owner. Tanpa temuan kode baru.

## 2026-12-29 18:41 UTC — main `1d3c9d6` (tidak ada PR merged baru)

- PR merged baru: **tidak ada** sejak #166 (`1d3c9d6`, 18:11 UTC); `gh pr list --state merged`
  terbaru tetap #166, tidak ada PR open. `git fetch origin --prune` tidak membawa commit baru;
  origin/main = `1d3c9d6`.
- `bash scripts/verify.sh`: **VERIFIKASI LULUS T07–T80** pada run pertama (65 baris `LULUS T…`,
  rc=0, **0 peringatan kompilasi**) walau host ber-load tinggi (load 4,7 / 4 inti) — tidak ada
  flake T75/T79 pada run ini.
- `ctest --test-dir build -C Release`: 1/1 Passed (100% tests passed, 0 failed, 0,02 dtk).
- `rb1 version` → Red Bean 1 v0.31.0 (4 profil, 15 expert).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.31.0`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas; worktree bersih.
- GitHub Release v0.31.0 tetap **108 aset** (tidak berubah sejak verifikasi 18:25 UTC).
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner.
- Tanpa temuan baru. Temuan minor lama (non-blocker) masih berlaku: `POST /v1/vault/record`
  menjawab **500** untuk isi fakta invalid dari klien (`numbers:"bukan"`, `numbers:"1.5 2"`) padahal
  kontrak menyebut 400 — sudah dikomentari di PR #165, menunggu perbaikan HOME-3. Catatan kosmetik
  `Benchmark Version` model card v0.31.0 (`` `verify.sh` T07–T77 ``) juga belum berubah.

## 2026-12-29 19:05 UTC — main `521a9ac` (PR #167, v0.32.0 / T81)

- PR merged baru: **#167** `feat(rb2): dataset rural + benchmark lintas sumber v2 557/557; rilis
  v0.32.0 (T81)`, merge `521a9ac`, 18:59:38 UTC. Tidak ada PR open.
- Diff `1d3c9d6..521a9ac` (22 berkas, +926/-6): **nol perubahan `src/`**; tambah
  `data/worldbank_rural_population_2019_2023.txt` (50 baris), 2 skrip benchmark
  (`benchmark_worldbank_rural_tasks.sh`, `benchmark_rb2_crosssource_v2.sh`), `tests/accept/T81.sh`
  (31 baris), 2 laporan, `releases/v0.32.0/**`, dokumen + CHANGELOG 0.32.0, versi di
  CMake/OpenAPI/`scripts/report.sh`.
- Worktree disinkronkan ke **521a9ac** (detached HEAD, bersih).
- `bash scripts/verify.sh`: **VERIFIKASI LULUS T07–T81** pada run pertama (66 baris `LULUS T…`,
  rc=0, **0 peringatan kompilasi**) walau host ber-load tinggi (load 6,9 / 4 inti).
- `ctest --test-dir build -C Release`: 1/1 Passed (100% tests passed, 0 failed).
- `rb1 version` → Red Bean 1 v0.32.0 (4 profil, 15 expert); biner `build/rb1` 446.544 B (sama
  dengan v0.31.0, sesuai catatan rilis).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.32.0`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas; worktree bersih.
- Audit rilis v0.32.0: GitHub Release terbit 19:00:53 UTC, **111 aset**; `sha256sum -c SHA256SUMS`
  di `releases/v0.32.0/` **7/7 OK**; `rb1-v0.32.0-linux-x86_64.tar.gz` + `.sha256` OK (arsip berisi
  `rb1` → v0.32.0, LICENSE, README, `data/{aliases,synonyms}.txt`); `rb1-v0.32.0-windows-x86_64.zip`
  + `.sha256` OK (`rb1.exe` 364.544 B, header PE `MZ`); model card `Version: 0.32.0`, `Binary Size:
  446,544 bytes` cocok `stat -c%s build/rb1`, bobot v0.2.0–v0.31.0; `CHANGELOG.md` memuat `[0.32.0]`.
- **Catatan dokumen (minor, non-blocker):** model card v0.32.0 belum ikut memperbarui baris
  world-bank-nya: `Data Sources` masih `SP.POP.TOTL`, `NY.GDP.PCAP.CD`, `SP.URB.TOTL` (belum ada
  `SP.RUR.TOTL`), `Evaluation → Real Data` masih “cross-source aggregate 447/447 from 5 sources”
  (seharusnya 557/557 dari 6 sumber, sesuai CHANGELOG 0.32.0 + laporan v2), satu bulir
  `Cross-Source Benchmark v2` mengulang teks `--record-facts` milik T80 padahal bulir v2 yang benar
  sudah ada di bawahnya, dan baris `Benchmark Version` masih `` `verify.sh` T07–T77 `` (stale,
  seharusnya T07–T81). Tidak memengaruhi kode/verifikasi.
- Temuan minor lama masih berlaku: `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid
  dari klien (`numbers:"bukan"` → `500 "Invalid integer: bukan"`, `numbers:"1.5 2"` → `500 "Decimal
  input requires --decimals N (1..6)"`) padahal kontrak menyebut 400; diprobe ulang di commit ini:
  `numbers:""` → 400, `facts_file` di luar vault → 400, dan tidak ada berkas dibuat pada kasus 500
  (atomik aman). Sudah dikomentari di PR #165, menunggu perbaikan HOME-3.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142, label
  `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.

## 2026-12-29 19:14 UTC — main `521a9ac` (tidak ada PR merged baru)

- PR merged baru: **tidak ada** sejak #167 (`521a9ac`, 18:59:38 UTC, v0.32.0 / T81);
  `gh pr list --state merged` terbaru tetap #167, tidak ada PR open, `git fetch origin --prune`
  tidak membawa commit baru. origin/main = `521a9ac`.
- Worktree disinkronkan ke **521a9ac** (detached HEAD, bersih), lalu build dibangun ulang dari nol
  (`rm -rf build`) di host load ~4,2 / 4 inti.
- `bash scripts/verify.sh`: **VERIFIKASI LULUS T07–T81** pada run pertama (66 baris `LULUS T…`,
  rc=0, 26,8 dtk, **0 peringatan kompilasi**).
- `ctest --test-dir build -C Release`: 1/1 Passed (100% tests passed, 0 failed).
- `rb1 version` → Red Bean 1 v0.32.0 (4 profil, 15 expert); biner `build/rb1` 446.544 B.
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.32.0`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas; worktree bersih selain log ini.
- Audit rilis v0.32.0: GitHub Release tetap **111 aset**; `sha256sum -c SHA256SUMS` di
  `releases/v0.32.0/` **7/7 OK**.
- Temuan minor lama masih berlaku (non-blocker, sudah dikomentari di PR #165, menunggu HOME-3):
  `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid dari klien (`numbers:"bukan"`,
  `numbers:"1.5 2"`) padahal kontrak menyebut 400. Catatan dokumen model card v0.32.0 juga belum
  berubah: `Data Sources` tanpa `SP.RUR.TOTL`, `Evaluation → Real Data` masih “447/447 from 5
  sources”, baris `Benchmark Version` masih `` `verify.sh` T07–T77 ``.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142, label
  `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.

## 2026-12-29 19:30 UTC — main `521a9ac` (tidak ada PR merged baru)

- PR merged baru: **tidak ada** sejak #167 (`521a9ac`, 18:59:38 UTC, v0.32.0 / T81);
  `gh pr list --state merged` terbaru tetap #167, tidak ada PR open, `git fetch origin --prune`
  tidak membawa commit baru. origin/main = `521a9ac`.
- Worktree disinkronkan ke **521a9ac** (detached HEAD, bersih).
- `bash scripts/verify.sh`: **VERIFIKASI LULUS T07–T81** pada run pertama (rc=0, 29 dtk) di host
  load ~1,3 / 4 inti; `src/main.cpp` di-`touch` + rebuild → **0 peringatan kompilasi**.
- `ctest --test-dir build -C Release`: 1/1 Passed (100% tests passed, 0 failed).
- `rb1 version` → Red Bean 1 v0.32.0 (4 profil, 15 expert); biner `build/rb1` 446.544 B.
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.32.0`.
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas; worktree bersih selain log ini.
- Audit rilis v0.32.0: GitHub Release tetap **111 aset**; `sha256sum -c SHA256SUMS` di
  `releases/v0.32.0/` **7/7 OK**.
- Probe manual ulang `POST /v1/vault/record` (serve `--vault` absolut) — **temuan minor lama masih
  berlaku** (non-blocker, sudah dikomentari di PR #165, menunggu HOME-3): isi fakta invalid dari
  klien dijawab **500** (`numbers:"bukan"` → `500 "Invalid integer: bukan"`, `numbers:"1.5 2"` →
  `500 "Decimal input requires --decimals N (1..6)"`) padahal kontrak menyebut 400 dan
  `/v1/ask` + `/v1/vault/ask` menjawab 400 untuk pesan identik. `numbers:""` → 400,
  `facts_file` di luar vault → 400, tanpa berkas dibuat pada kasus 500 (atomik aman), batch valid
  → 200 `{"file":"facts.txt","count":1,…}`.
- **Catatan minor baru (non-blocker, kosmetik/UX):** bila `serve` dijalankan dengan path vault
  **relatif** (`--vault vault.idx`), `POST /v1/vault/record` dengan `facts_file:"facts.txt"`
  ditolak `400 "Facts file must be inside vault directory: facts.txt"`, padahal bentuk setara
  `"./facts.txt"` diterima (200, ternormalisasi jadi `facts.txt`) dan `GET /v1/vault` +
  `POST /v1/vault/ask` normal. Validasi path membandingkan string mentah, bukan hasil normalisasi —
  usul: normalisasi dulu (`std::filesystem::path::lexically_normal`) sebelum cek prefix.
- Catatan dokumen model card v0.32.0 belum berubah (`Data Sources` tanpa `SP.RUR.TOTL`,
  `Evaluation → Real Data` masih “447/447 from 5 sources”, `Benchmark Version` masih
  `` `verify.sh` T07–T77 ``).
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142, label
  `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.
