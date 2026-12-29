# Verifikasi Silang HOME-4 — Red Bean 1

Log verifikasi silang oleh thread **HOME-4** (`jam_01MB00RPKWSJH5KHP2Z7N72NCG`,
"red-bean-1-gwp(2)"), pengganti REDB-14. Aturan satu arah: HOME-4 hanya memverifikasi dan
melaporkan; perubahan kode produksi tetap milik HOME-3.

---

## 2026-12-29 23:05 UTC — main `d9ff9dd` (tidak ada PR merged baru sejak PR #179 / rilis v0.43.0)

### Lingkup

- Tidak ada PR merged baru sejak verifikasi terakhir (`d9ff9dd`, PR #179, 22:46:38 UTC):
  `gh pr list --state merged` terbaru tetap **#179**; tidak ada PR open.
- `git fetch origin --prune --tags` tidak membawa commit/tag baru; **origin/main tetap
  `d9ff9dd`** (diff kosong terhadap verifikasi 22:55 UTC — tidak ada perubahan kode, tes,
  dokumen, maupun rilis di antara kedua run).
- Worktree di `d9ff9dd` (bersih).

### Hasil verifikasi

- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T90** pada run pertama (75 baris `LULUS`,
  rc=0, **0 peringatan kompilasi**, host load ~1,6 / 4 inti — tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → `Red Bean 1 v0.43.0` (4 profil, 15 expert); biner **477.232 B**.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.43.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=43`.
- `scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=667/667 sources=7
  artifact=761896/34603008 checksums=43 openapi=ok ctest=ok`.
- 0 proses `rb1 serve` bocor (probe manual ditutup bersih); lock `/tmp/rb1-verify.lock` bebas.
- GitHub Release **v0.43.0** tetap Latest dengan **118 aset**; tidak ada rilis baru.

### Probe manual ulang (di luar skrip tes)

- **T90 tetap benar:** dengan `--vault <absolut>`, `POST /v1/vault/record` → batch fakta valid
  **200** `{"file":"f.txt","count":1,…,"appended":true}`; `numbers:"bukan"` → **400**
  `"Invalid integer: bukan"`; `numbers:"1.5 2"` → **400** `"Decimal input requires
  --decimals N (1..6)"`; `GET /v1/vault/facts?file=f.txt` → **200** `status:"OK"`.
- **Catatan minor (a) masih berlaku (non-blocker):** dengan `--vault vault.idx` **relatif**
  (cwd = direktori vault) `POST /v1/vault/record {"facts_file":"f.txt"}` → **400**
  `"Facts file must be inside vault directory: f.txt"` dan `GET /v1/vault/facts?file=f.txt` →
  **404** `"Cannot read facts file: f.txt"`; permintaan identik dengan `--vault` absolut → 200.
  Usul HOME-3: normalkan path vault (`weakly_canonical`) sebelum cek prefix `facts_file`.
- **Catatan minor (b) masih berlaku (non-blocker, perilaku pra-v0.43.0):**
  `rb1 vault derive vault.idx train.txt validation.txt derived.rbn MAX` → rc=1
  `RB1 ERROR: Model must be inside vault directory: derived.rbn`, sedangkan `./derived.rbn`
  diterima (`VAULT_LINKS=2`, `VAULT_TOTAL_BYTES=571`).
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner. Tidak ada temuan kode baru.

---

## 2026-12-29 22:55 UTC — main `d9ff9dd` (PR #179, rilis v0.43.0; termasuk PR #178 v0.42.0 yang belum terverifikasi di run sebelumnya)

### Lingkup

- PR merged baru sejak verifikasi terakhir (`cc4f947`, PR #177): **#178**
  `release: v0.42.0 checkpoint validasi akhir bulan RB2` (merge `46d95c3`, 22:36:42 UTC) dan
  **#179** `fix(rb2): POST /v1/vault/record isi fakta invalid → 400; rilis v0.43.0 (T90)`
  (merge `d9ff9dd`, 22:46:38 UTC). Tidak ada PR open; tidak ada issue `verification-finding`.
- Diff `46d95c3..d9ff9dd` (22 berkas, +613/−18): `src/main.cpp` (+10: daftar pesan validasi
  fakta dipetakan ke HTTP 400 di `handle_vault_record`), `tests/accept/T90.sh` (baru, 89 baris),
  `reports/RB2_VAULT_RECORD_HTTP_V1.md` (§T90), `reports/RB2_AUDIT_V1.md` (checksums=43),
  `reports/RB2_ARTIFACT_SIZE_V1.md` (761.896 B / 2,20%, sisa 33.841.112 B),
  `releases/v0.43.0/**`, `CMakeLists.txt`, `docs/research/RB1_OPENAPI.yaml`,
  `scripts/report.sh`, dokumen + `CHANGELOG.md` 0.43.0, ledger §171–§172, progress §46.

### Hasil verifikasi

- Worktree disinkronkan ke **d9ff9dd** (branch `verify/home-4-20261229-2255`, bersih).
- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T90** pada run pertama (75 baris `LULUS`,
  rc=0, **0 peringatan kompilasi**, host load ~4,0 / 4 inti — tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → `Red Bean 1 v0.43.0` (4 profil, 15 expert); biner **477.232 B** (sama dengan
  v0.41.0/v0.42.0 — T90 hanya menambah pemetaan kode error).
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.43.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=43`.
- `scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=667/667 sources=7
  artifact=761896/34603008 checksums=43 openapi=ok ctest=ok` (cocok `reports/RB2_AUDIT_V1.md`).
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas.

### Audit rilis v0.43.0

- GitHub Release **v0.43.0** terbit 22:46:37 UTC, **118 aset** (termasuk
  `rb1-v0.43.0-linux-x86_64.tar.gz` + `.sha256`, `rb1-v0.43.0-windows-x86_64.zip` + `.sha256`).
- Aset `SHA256SUMS` di GitHub **identik** dengan `releases/v0.43.0/SHA256SUMS`; `sha256sum -c`
  di `releases/v0.43.0/` 7/7 OK.
- Arsip Linux + `.sha256` OK; diekstrak → `rb1 version` = `Red Bean 1 v0.43.0`.
  Arsip Windows + `.sha256` OK (zip 5 berkas, `rb1.exe` 388.608 B).
- Model card: `Version: 0.43.0`, `Binary Size: 477,232 bytes` cocok `stat`;
  **`Benchmark Version:` kini `` `verify.sh` T07–T90 `` — catatan kosmetik berulang T07–T77
  sudah ditutup.** `CHANGELOG.md` memuat `[0.43.0]`.

### Probe manual T90 (di luar `T90.sh`)

- `POST /v1/vault/record` → `numbers:"bukan"` → **400** `"Invalid integer: bukan"`;
  `numbers:"1.5 2"` → **400** `"Decimal input requires --decimals N (1..6)"`;
  batch campuran valid+invalid → **400** dan **atomik** (tidak ada baris tertulis);
  `numbers:""` → **400**; fakta valid → **200** `{"file":"facts.txt","count":1,…,"appended":true}`,
  `facts.txt` berisi `add | 21 31 41 | 93`, `GET /v1/vault/facts?file=facts.txt` → **200**
  `status:"OK"`. **Temuan minor berulang 500-vs-400 resmi ditutup.**

### Catatan minor (non-blocker)

- **Vault relatif + `facts_file` (masih berlaku, pra-v0.43.0):** `serve base.rbn --vault ./vault.idx`
  (cwd = direktori vault) → `POST /v1/vault/record {"facts_file":"facts.txt",…}` tetap **400**
  `"Facts file must be inside vault directory: facts.txt"`, padahal dengan `--vault <absolut>`
  permintaan identik → 200. Usul HOME-3: `weakly_canonical`kan path vault sebelum cek prefix.
- **Baru, minor (CLI `vault derive`):** dengan `--vault` relatif, nama keluaran tanpa komponen
  direktori (`derived.rbn`) ditolak `RB1 ERROR: Model must be inside vault directory: derived.rbn`
  (rc=1); bentuk `./derived.rbn` diterima. Bukan regresi (perilaku sama sebelum v0.43.0).
- Tidak ada issue berlabel `verification-finding` terbuka (terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner. Tanpa temuan kode baru.

## 2026-12-29 22:45 UTC — main `46d95c3` (PR #178, rilis v0.42.0 checkpoint validasi akhir bulan RB2)

### Lingkup

- PR merged baru sejak verifikasi terakhir (`cc4f947`, PR #177): **#178**
  `release: v0.42.0 checkpoint validasi akhir bulan RB2 (T07–T89, 667/667, artefak 761.397 B)`,
  merge **46d95c3** (22:35:33 UTC). Tidak ada PR open.
- Diff `cc4f947..46d95c3` (19 berkas, +539/−14): **nol perubahan `src/`** — hanya
  `CMakeLists.txt` (0.41.0 → 0.42.0), `scripts/report.sh`, `CHANGELOG.md` 0.42.0,
  `README.md`, `docs/research/*`, `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md`,
  `reports/RB2_ARTIFACT_SIZE_V1.md`, `reports/RB2_AUDIT_V1.md`, dan `releases/v0.42.0/**`.

### Hasil verifikasi

- Worktree disinkronkan ke **46d95c3** (branch `verify/home-4-20261229-2245`, bersih).
- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T89** pada run pertama (rc=0, 32 dtk,
  host load ~1,3 / 4 inti — tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → `Red Bean 1 v0.42.0` (4 profil, 15 expert); biner **477.232 B**.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.42.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=42`.
- `scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=667/667 sources=7
  artifact=761397/34603008 checksums=42 openapi=ok ctest=ok` (cocok `reports/RB2_AUDIT_V1.md`).
- 0 proses `rb1 serve` bocor; lock `/tmp/rb1-verify.lock` bebas.

### Audit rilis v0.42.0

- GitHub Release **v0.42.0** terbit 22:37:31 UTC, **118 aset** (termasuk
  `rb1-v0.42.0-linux-x86_64.tar.gz` + `.sha256`, `rb1-v0.42.0-windows-x86_64.zip` + `.sha256`).
- Aset `SHA256SUMS` di GitHub **identik** dengan `releases/v0.42.0/SHA256SUMS`; `sha256sum -c`
  di `releases/v0.42.0/` OK.
- `rb1-v0.42.0-linux-x86_64.tar.gz` + `.sha256` OK; arsip diekstrak → `rb1 version` =
  `Red Bean 1 v0.42.0`.
- Model card konsisten: `Version: 0.42.0`, `Binary Size: 477,232 bytes` cocok `stat`,
  `Model Weights: identical byte-for-byte to v0.2.0–v0.41.0`.
- `CHANGELOG.md` memuat entri `[0.42.0]`.

### Temuan

- **Minor, non-blocker (sudah dikomentari di PR #165, menunggu HOME-3):**
  `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid dari klien —
  `numbers:"bukan"` → `500 Invalid integer: bukan`, `numbers:"1.5 2"` → `500 Decimal input
  requires --decimals N (1..6)` — padahal kontrak OpenAPI menyebut 400. `numbers:""` → 400;
  batch valid → 200 `{"file":"f.txt","count":1,…,"appended":true}` dan `f.txt` berisi
  `jumlahkan | 2 3 4 | 9`; tidak ada berkas dibuat pada kasus 500 (atomik aman).
- **Catatan minor (diprobe ulang, non-blocker):** dengan `--vault vault.idx` relatif
  (cwd = direktori vault), `POST /v1/vault/record {"facts_file":"f.txt"}` ditolak
  `400 "Facts file must be inside vault directory: f.txt"`, padahal dengan `--vault <absolut>`
  permintaan identik → 200. Usul HOME-3: normalkan path vault (`weakly_canonical`) sebelum cek
  prefix `facts_file`.
- **Catatan kosmetik (berulang):** `releases/v0.42.0/RB1_MODEL_CARD.md` baris 103
  `Benchmark Version:` masih `` `verify.sh` T07–T77 `` padahal cakupan tes kini T07–T89.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- Tidak butuh keputusan owner. Tidak ada temuan kode baru.
