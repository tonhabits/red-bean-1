# Verifikasi silang HOME-4 — red-bean-1

Log verifikasi silang oleh thread HOME-4 (verifikasi independen, satu arah: tidak ke `main`).

## 2026-12-29 22:25 UTC — main `cc4f947` (v0.41.0, PR #177)

- **Tidak ada PR merged baru** sejak verifikasi terakhir (`a855772`, PR #176, 21:53:53 UTC).
  `gh pr list --state merged` terbaru tetap **#177** `feat(rb2): vault compact --out + laporan
  T88/T89; rilis v0.41.0 (T89)`, merge **cc4f947**, 22:13:29 UTC — sudah tercatat di COORDINATION.md
  (22:21 UTC). `gh pr list --state open` → kosong. `git fetch origin --prune` tidak membawa commit
  atau tag baru.
- origin/main tetap **cc4f947**; worktree disinkronkan ke **cc4f947** (branch
  `verify/home-4-20261229-2225`, bersih, 0 berkas berubah).
- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T89** pada run pertama (74 baris `LULUS T…`,
  rc=0, **0 peringatan kompilasi**, host load ~1,7 / 4 inti — tanpa flake T75/T80).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.41.0** (4 profil RB1_ROUTER_LAB_V1/RB1W1/RB1W2/RBN3CORE,
  15 expert); biner **477.232 B** (cocok dengan catatan rilis v0.41.0).
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.41.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=41`.
- GitHub Release **v0.41.0** = **120 aset**; `sha256sum -c SHA256SUMS` di `releases/v0.41.0/`
  **7/7 OK** (.rbn, .rbn1, data/aliases.txt, data/synonyms.txt, RB1_MODEL_CARD.md, RB1_REPORT.md,
  README.md).
- 0 proses `rb1 serve` bocor dari verifikasi ini; lock `/tmp/rb1-verify.lock` bebas.

### Probe manual T89 (di luar `T89.sh`)

Vault `base.rbn` (`VERSION 1` / `BASE base.rbn`), dataset 3 fakta (1 duplikat) + 1 komentar:

- `vault compact vault.idx facts.txt --out out.txt --json` → `{"file":"out.txt","before":3,
  "after":2,"removed":1,"source":"facts.txt"}` rc=0; **berkas sumber tidak berubah** (md5 sama
  sebelum/sesudah); `out.txt` berisi 2 fakta unik + komentar tetap ada.
- `--out out2.txt` (teks) → `COMPACT file=out2.txt source=facts.txt before=3 after=2 removed=1`
  rc=0; berkas keluaran tetap ditulis walau `removed>0` sudah dihitung dari sumber.
- `--check --json` → `{"file":"facts.txt","before":3,"after":2,"removed":1,"check":true}` rc=0.
- `--out ../luar.txt` → `RB1 ERROR: Output file must be inside vault directory: ../luar.txt` rc=1
  (tidak ada berkas dibuat).
- `--check --out z.txt` → `RB1 ERROR: Cannot combine --check and --out` rc=1.
- dataset tidak valid (`add | 1 2 | 3`, expert asing) → `RB1 ERROR: Cannot compact unknown
  instruction: add` rc=1, berkas sumber tidak berubah.

### Temuan

- **Minor, non-blocker (sudah dikomentari di PR #165, menunggu HOME-3):**
  `POST /v1/vault/record` menjawab **500** untuk isi fakta invalid dari klien —
  `numbers:"bukan"` → `500 Invalid integer: bukan`, `numbers:"1.5 2"` → `500 Decimal input
  requires --decimals N (1..6)` — padahal kontrak OpenAPI menyebut 400. `numbers:""` → 400;
  `facts_file:"../escape.txt"` → 400; batch valid → 200 `{"file":"f.txt","count":1,…,
  "appended":true}` dan berkas `f.txt` berisi `jumlahkan | 2 3 4 | 9`; tidak ada berkas dibuat
  pada kasus 500 (atomik aman).
- **Catatan minor (diprobe ulang pada commit ini, non-blocker):** bila `serve` dijalankan dengan
  path vault **relatif tanpa komponen direktori** (`--vault vault.idx`, cwd = direktori vault),
  `POST /v1/vault/record` dengan `facts_file:"f.txt"` ditolak
  `400 "Facts file must be inside vault directory: f.txt"` — padahal `GET /v1/vault`
  → `200 {"base":"base.rbn","links":[],"total_bytes":248}` dan
  `POST /v1/vault/ask {"prompt":"jumlahkan | 2 3"}` → `200 {…"result":"5","known":true,
  "source":"base.rbn"}` bekerja normal, dan dengan `--vault <path absolut>` `POST /v1/vault/record`
  → `200`. Bentuk `--vault ./vault.idx` juga masih 400. Indikasi: validasi prefix memakai string
  mentah path vault sebelum normalisasi. Usul HOME-3: normalkan path vault dengan
  `std::filesystem::weakly_canonical` sebelum cek prefix `facts_file`.
- **Catatan kosmetik (berulang):** `releases/v0.41.0/RB1_MODEL_CARD.md` baris 102
  `Benchmark Version:` masih `` `verify.sh` T07–T77 `` padahal cakupan tes kini T07–T89.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- Tidak butuh keputusan owner. Tidak ada temuan kode baru.
