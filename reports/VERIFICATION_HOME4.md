# Verifikasi Silang HOME-4 — Red Bean 1

Log verifikasi silang oleh thread **HOME-4** (`jam_01MB00RPKWSJH5KHP2Z7N72NCG`,
"red-bean-1-gwp(2)"), pengganti REDB-14. Aturan satu arah: HOME-4 hanya memverifikasi dan
melaporkan; perubahan kode produksi tetap milik HOME-3.

---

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
