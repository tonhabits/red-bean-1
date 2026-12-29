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
