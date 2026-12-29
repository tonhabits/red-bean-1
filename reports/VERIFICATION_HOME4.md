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
