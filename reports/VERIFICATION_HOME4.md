# Verifikasi silang HOME-4 — red-bean-1

Log verifikasi silang oleh thread HOME-4 (verifikasi independen, satu arah: tidak ke `main`).

## 2026-12-29 22:15 UTC — main `a855772` (v0.40.0, PR #176)

- **PR merged baru: #176** `feat(rb2): vault compact --check + rilis v0.40.0 (T88)`, merge
  **a855772**, 21:53:53 UTC. Tidak ada PR merged lain sejak verifikasi terakhir (`624d8b9`);
  `gh pr list --state open` → **PR #177** `feat(rb2): vault compact --out + laporan T88/T89; rilis v0.41.0 (T89)`
  (belum merged — tidak ikut diverifikasi).
- Diff `624d8b9..a855772` (22 berkas, +572/−23): `src/main.cpp` (+39: cabang `--check` pada
  `compact_vault_facts`, validasi tetap dijalankan, tanpa penulisan berkas), `tests/accept/T88.sh`
  (baru, 52 baris), `reports/RB2_VAULT_COMPACT_V1.md` (diperluas), `reports/RB2_ARTIFACT_SIZE_V1.md`,
  `releases/v0.40.0/**`, dokumen + `CHANGELOG.md` 0.40.0, versi di CMake/OpenAPI/`scripts/report.sh`,
  ledger §165–§166, progress §43.
- Worktree disinkronkan ke **a855772** (detached HEAD, bersih), `build/` + `reports/local/` dihapus
  dan dibangun ulang dari nol.
- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T88** pada run pertama (73 baris `LULUS T…`,
  rc=0, **0 peringatan kompilasi**, host load ~2,2 / 4 inti — tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.40.0** (4 profil RB1_ROUTER_LAB_V1/RB1W1/RB1W2/RBN3CORE,
  15 expert); biner **477.544 B** (sama dengan v0.39.0, sesuai catatan rilis).
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.40.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=40`.
- `scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=667/667 sources=7
  artifact=759545/34603008 checksums=40 openapi=ok ctest=ok` (cocok `reports/RB2_ARTIFACT_SIZE_V1.md`).
- GitHub Release **v0.40.0** tetap **118 aset**; `releases/v0.40.0/SHA256SUMS` 7 berkas; model card
  `Version: 0.40.0`, `Binary Size: 477,544 bytes` cocok `stat -c%s build/rb1`.
- 0 proses `rb1 serve` bocor dari verifikasi ini; lock `/tmp/rb1-verify.lock` bebas.

### Probe manual T88 (di luar `T88.sh`)

Vault `base.rbn` + `LINK derived.rbn SUM <size>`, dataset 3 fakta (1 duplikat) + komentar:

- `vault compact … --check` → `CHECK file=facts.txt before=3 after=2 removed=1` (rc=0), **berkas tidak
  berubah** (md5 sama sebelum/sesudah, tidak ada `.tmp` tertinggal).
- `--check --json` → `{"file":"facts.txt","before":3,"after":2,"removed":1,"check":true}`.
- tanpa `--check` → `COMPACT file=facts.txt before=3 after=2 removed=1`; komentar dipertahankan.
- dataset tidak valid (`mul | 2 3 | 6`) dengan dan tanpa `--check` → `RB1 ERROR: Cannot compact
  unknown instruction: mul` rc=1, **berkas tidak berubah** (validasi tetap jalan di mode periksa).

### Temuan

- **Mutasi singkat, non-blocker (sudah dikomentari di PR #165, menunggu HOME-3):**
  `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid dari klien —
  `numbers:"bukan"` → `500 "Invalid integer: bukan"`, `numbers:"1.5 2"` → `500 "Decimal input
  requires --decimals N (1..6)"` — padahal kontrak OpenAPI menyebut 400; `numbers:""` → 400,
  batch valid → 200 `{"file":"f2.txt","count":1,…,"appended":true}`, `GET /v1/vault/facts?file=f2.txt`
  → 200 `status:"OK"`; tidak ada berkas dibuat pada kasus 500 (atomik aman).
- **Catatan kosmetik (berulang):** `releases/v0.40.0/RB1_MODEL_CARD.md` baris 101
  `Benchmark Version:` masih `` `verify.sh` T07–T77 `` padahal cakupan tes kini T07–T88.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- Tidak butuh keputusan owner. Tidak ada temuan kode baru.
