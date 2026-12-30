# Verifikasi Silang HOME-4 — Red Bean 1

Catatan verifikasi silang independen (HOME-4) atas `origin/main`. Perubahan hanya ditulis ke
branch `verify/home-4-*` (aturan satu arah: HOME-4 tidak pernah push ke `main`).

## 2026-12-30 02:18 UTC — @ 3d82c93 (v0.51.0, PR #183–#187)

**PR merged baru sejak verifikasi HOME-4 terakhir (`355dd57`, PR #182, 23:37:04 UTC):**

| PR | Merge | Waktu (UTC) | Isi |
|----|-------|-------------|-----|
| #183 | `6b8d16f` | 00:44:51 | T94 + v0.47.0 — benchmark lintas sumber v4 777/777 (pengangguran World Bank) |
| #184 | `583a6d9` | 01:07:10 | Laporan kesiapan RB1/RB2 v2 + v0.48.0 (tanpa perubahan C++) |
| #185 | `5d453ad` | 01:20:42 | T95 + v0.49.0 — benchmark v5 887/887 (angkatan kerja) |
| #186 | `f891640` | 01:41:35 | T96 + v0.50.0 — benchmark v6 997/997 (angkatan kerja perempuan) |
| #187 | `3d82c93` | 02:07:34 | T97 + v0.51.0 — path relatif `record_vault_facts` + hardening flake OPE-8 |

Tidak ada PR open (`gh pr list --state open` → kosong). Worktree disinkronkan ke `3d82c93`
(branch `verify/home-4-20261230-0216`), `build/` dibangun ulang dari nol.

**Verifikasi:**

- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T97** (82 baris `LULUS T…`, rc=0,
  **0 peringatan kompilasi**, lulus pada run pertama — tanpa flake T75/T80 setelah hardening OPE-8).
- `ctest --test-dir build -C Release` → 1/1 Passed (100%, 0 failed).
- `./build/rb1 version` → Red Bean 1 **v0.51.0**, 4 profil / 15 expert; biner **482.064 B**
  (cocok model card `Binary Size: 482,064 bytes`).
- `python3 scripts/check_openapi.py` → `OPENAPI_OK paths=16 version=0.51.0`.
- `bash scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=51`.
- `bash scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=997/997 sources=10 artifact=775546/34603008 checksums=51 openapi=ok ctest=ok`.
- `releases/v0.51.0/` `sha256sum -c SHA256SUMS` → **7/7 OK**; GitHub Release **v0.51.0 = 128 aset**.
- Model card: `Version: 0.51.0`, `Benchmark Version` = `` `verify.sh` T07–T97 `` (bersih, tanpa
  catatan kosmetik T07–T77).
- 0 proses `rb1 serve` bocor setelah run; `CHANGELOG.md` memuat `[0.51.0]`.

**Probe manual T97 di luar `T97.sh`** (cwd = direktori vault, vault turunan SUM):

- `rb1 vault ask vault.idx add "21 31 41" --record rekam.txt` → `EXPERT=SUM RESULT=93
  ROUTER_MARGIN=1 SOURCE=derived.rbn`, rc=0, `rekam.txt` = `add | 21 31 41 | 93`.
- Diulang → tetap 1 baris (idempoten).
- `rb1 vault record vault.idx rekam.txt jumlahkan "7 8"` → `RECORD_APPENDED=1`; baris
  `jumlahkan | 7 8 | 15` tertulis.
- `--record ../luar.txt` → `RB1 ERROR: Facts file must be inside vault directory`, rc=1, berkas
  luar **tidak** dibuat.
- `--record <absolut>` → `RESULT=11`, berkas terekam.

**Status temuan:**

- **DITUTUP:** temuan minor HOME-4 berulang (`record_vault_facts` menolak path relatif saat cwd =
  direktori vault) — paritas dengan `vault_facts`/`compact_vault_facts` kini tercapai (T97).
- **Tidak ada temuan kode baru.** Tidak ada issue berlabel `verification-finding` terbuka.
- Tidak butuh keputusan owner.
