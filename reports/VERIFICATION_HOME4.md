# Verifikasi Silang HOME-4 — Red Bean 1

Log verifikasi silang oleh thread **HOME-4** (`jam_01MB00RPKWSJH5KHP2Z7N72NCG`,
"red-bean-1-gwp(2)"), pengganti REDB-14. Aturan satu arah: HOME-4 hanya memverifikasi dan
melaporkan; perubahan kode produksi tetap milik HOME-3.

---

## 2026-12-29 23:25 UTC — main `52eedf8` (PR #181 / rilis v0.45.0)

### Lingkup

Satu PR merged baru sejak verifikasi terakhir (`fbe7ded`, PR #180, 23:09:47 UTC):

| PR | merge | waktu (UTC) | isi |
|---|---|---|---|
| #181 | `52eedf8` | 23:21:58 | T92 `record_facts` per permintaan di `POST /v1/vault/ask` + rilis **v0.45.0** |

- `gh pr list --state merged` terbaru **#181**; **tidak ada PR open**; `git fetch origin --prune`
  tidak membawa commit lain.
- Diff `fbe7ded..52eedf8`: **21 berkas, +645/−14** (`src/main.cpp` +23: `record_facts` per
  permintaan pada `handle_vault_ask`, menimpa `--record-facts` global; `tests/accept/T92.sh` baru
  109 baris; `reports/RB2_VAULT_ASK_RECORD_HTTP_V1.md`; `reports/RB2_AUDIT_V1.md` checksums=45;
  `releases/v0.45.0/**`; `docs/research/{CLAIM_STATUS,RB1_API_V1,RB1_OPENAPI,RB_RESEARCH_PROGRESS,TEST_LEDGER}`;
  `README.md`, `scripts/report.sh`).

### Verifikasi

- Worktree disinkronkan ke **52eedf8** (branch `verify/home-4-20261229-2325`, bersih),
  `build/` dihapus & dibangun ulang dari nol.
- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T92** run pertama: 77 baris `LULUS T…`,
  rc=0, **0 peringatan kompilasi**, host load ~1,7 / 4 inti — tanpa flake T75/T80.
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.45.0** (4 profil, 15 expert), biner **482.160 B**
  (cocok `stat` dan model card `Binary Size: 482,160 bytes`).
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.45.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=45`;
  `releases/v0.45.0/` `sha256sum -c SHA256SUMS` 7/7 OK.
- `scripts/audit_validation.sh` → `RB2_AUDIT_OK cross=667/667 sources=7
  artifact=768302/34603008 checksums=45 openapi=ok ctest=ok`.
- GitHub Release **v0.45.0 = 120 aset**; model card `Benchmark Version` =
  `` `verify.sh` T07–T92 ``.
- 0 proses `rb1 serve` bocor dari verifikasi ini; lock `/tmp/rb1-verify.lock` bebas.

### Probe manual T92 (di luar `T92.sh`)

`serve base.rbn --vault vault.idx` + vault turunan `SUM` (cwd = direktori vault):

| kasus | hasil |
|---|---|
| `{"prompt":"add | 21 31 41","record_facts":"f1.txt"}` | **200** `known:true`, `result:"93"`, `expert:"SUM"`; `f1.txt` = `add | 21 31 41 | 93` |
| ulang permintaan sama | **200**, `f1.txt` tetap 1 baris (idempoten) |
| `GET /v1/vault/facts?file=f1.txt` | **200** `{"total":1,"valid":1,"invalid":0,…,"status":"OK"}` |
| `record_facts:"../luar.txt"` | **200** jawaban normal `result:"3"`, berkas di luar vault **tidak dibuat** (paritas T80) |
| `prompt:"halo | 1 2"` (UNKNOWN) + `record_facts:"f2.txt"` | **200** `known:false`, berkas **tidak dibuat** |
| `record_facts` path relatif | diterima (divalidasi relatif terhadap direktori vault) |

### Temuan

- **Tidak ada temuan kode baru.** T92 berperilaku sesuai laporan
  `reports/RB2_VAULT_ASK_RECORD_HTTP_V1.md`.
- **Catatan minor berulang (non-blocker, 1 butir, usul HOME-3)** — masih berlaku: `record_vault_facts`
  (`src/main.cpp`, dipakai `vault ask --record`, `vault record`, `POST /v1/vault/record`)
  meng-`weakly_canonical` `facts_path` langsung dari cwd tanpa
  `if (requested.is_relative()) requested = base_dir / requested;` seperti di `vault_facts`
  dan `compact_vault_facts`. Dengan cwd = direktori vault:
  `rb1 vault ask vault.idx jumlahkan "1 2" --record rekam.txt` → **GAGAL**
  `RB1 ERROR: Facts file must be inside vault directory: rekam.txt`, sedangkan path absolut OK
  dan `vault facts` / `vault compact` dengan path relatif OK. Jalur HTTP `record_facts` relatif
  tetap **200** karena server menormalkan relatif terhadap direktori vault.
- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`).
- **Tidak butuh keputusan owner.**

---

## 2026-12-29 23:10 UTC — main `fbe7ded` (PR #178, #179, #180 / rilis v0.42.0–v0.44.0)

### Lingkup

Tiga PR merged baru sejak verifikasi terakhir (`cc4f947`, PR #177, 22:13:29 UTC):

| PR | merge | waktu (UTC) | isi |
|---|---|---|---|
| #178 | `46d95c3` | 22:36:42 | checkpoint validasi akhir bulan + rilis **v0.42.0** (tanpa perubahan kode C++) |
| #179 | `d9ff9dd` | 22:46:38 | T90 `POST /v1/vault/record` isi fakta invalid → **400** (bukan 500) + rilis **v0.43.0** |
| #180 | `fbe7ded` | 23:09:47 | T91 `rb1 vault ask … --record <facts.txt>` + rilis **v0.44.0** |

- `gh pr list --state merged` terbaru **#180**; **tidak ada PR open**; `git fetch origin --prune`
  hanya membawa tag `v0.44.0`.
- Diff `cc4f947..fbe7ded`: **41 berkas, +1756/−22** (`src/main.cpp`, `tests/accept/T90.sh`,
  `tests/accept/T91.sh`, `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md`,
  `reports/RB2_VAULT_RECORD_HTTP_V1.md`, `reports/RB2_VAULT_ASK_RECORD_V1.md`,
  `releases/v0.42.0/**`, `releases/v0.43.0/**`, `releases/v0.44.0/**`, dokumen + CHANGELOG).
- Worktree disinkronkan ke `fbe7ded` (detached, branch `verify/home-4-20261229-2310`, bersih),
  `build/` dihapus & dibangun ulang dari nol.

### Hasil verifikasi

- `bash scripts/verify.sh` → **VERIFIKASI LULUS T07–T91** pada run pertama (76 baris `LULUS T…`,
  rc=0, 30,7 dtk pada run pertama, **0 peringatan kompilasi**, host load ~2 / 4 inti — tanpa
  flake T75/T80).
- `ctest --test-dir build -C Release` → **1/1 Passed** (100%, 0 failed).
- `rb1 version` → Red Bean 1 **v0.44.0** (4 profil, 15 expert), biner **482.160 B**.
- `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.44.0`.
- `scripts/check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=44`.
- `scripts/audit_validation.sh` →
  `RB2_AUDIT_OK cross=667/667 sources=7 artifact=767829/34603008 checksums=44 openapi=ok ctest=ok`.
- `releases/v0.44.0/` → `sha256sum -c SHA256SUMS` **7/7 OK**; GitHub Release **v0.44.0** = 119 aset.
- Model card v0.44.0: `Binary Size: 482,160 bytes` (cocok `stat`), `Benchmark Version` =
  `` `verify.sh` T07–T91 `` — **catatan kosmetik berulang T07–T77 sudah beres**.
- 0 proses `rb1 serve` bocor setelah run; lock `/tmp/rb1-verify.lock` bebas.

### Probe manual (di luar tes)

**T90 — `POST /v1/vault/record` (`serve … --vault <abs>/vault.idx`)**

| body | kode | pesan |
|---|---|---|
| `facts:[{add,"bukan"}]` | **400** | `Invalid integer: bukan` |
| `facts:[{add,"1.5 2"}]` | **400** | `Decimal input requires --decimals N (1..6)` |
| `facts:[{add,"1 2"},{add,"bukan"}]` | **400** | atomik, berkas tidak dibuat |
| `facts:[{add,""}]` | **400** | `invalid fact at index 0` |
| `facts:[{jumlahkan,"21 31"}]` | **200** | `result:52`, `appended:true`, `facts.txt` berisi `jumlahkan | 21 31 | 52` |

`GET /v1/vault/facts?file=facts.txt` → 200 `status:"OK"`. **Temuan 500-vs-400 yang berulang sejak
v0.37 sudah ditutup**; `facts_file` relatif pada HTTP juga diterima (200).

**T91 — `rb1 vault ask … --record`**

- `--record` dengan path **absolut** → jawaban ask normal (`EXPERT=SUM RESULT=3 …`), fakta
  terekam, idempoten, konflik ditolak, path di luar vault ditolak, `--record`+`--decimals` ditolak
  (`Cannot combine --record with --decimals`), `--record` tanpa nilai ditolak (`Missing record facts file`).

### Temuan minor (non-blocker, 1 butir baru — temuan lama yang diperjelas)

- **`--record` menolak path relatif yang sebenarnya di dalam vault.** `record_vault_facts`
  (`src/main.cpp:6315`, dipakai `vault ask --record`, `vault record`, dan `POST /v1/vault/record`)
  meng-`weakly_canonical` `facts_path` langsung dari cwd, tanpa normalisasi
  `if (requested.is_relative()) requested = base_dir / requested;` yang sudah ada di
  `vault_facts` (≈6530) dan `compact_vault_facts` (≈6670). Bukti (cwd = direktori vault, semua
  berkas ada di dalam vault):

  | perintah | hasil |
  |---|---|
  | `vault ask vault.idx jumlahkan "1 2" --record rekam.txt` | **GAGAL** `Facts file must be inside vault directory: rekam.txt` |
  | `vault ask <abs>/vault.idx jumlahkan "1 2" --record rekam.txt` | **GAGAL** idem |
  | `vault ask vault.idx jumlahkan "1 2" --record <abs>/rekam.txt` | **OK** (fakta terekam) |
  | `vault facts vault.idx facts.txt` | OK |
  | `vault compact vault.idx facts.txt --check` | OK |

  Usul HOME-3: pakai normalisasi `base_dir / requested` yang sama di `record_vault_facts`
  (setara perbaikan `weakly_canonical` untuk `vault facts`/`compact`), agar `--record` konsisten
  dengan dua perintah vault lainnya. Tidak mempengaruhi tes (T90/T91 memakai path absolut).

### Catatan

- Tidak ada issue berlabel `verification-finding` terbuka (yang terbuka hanya #151 dan #142,
  label `owner-decision`). Tidak butuh keputusan owner.
- Log ini ditambahkan lewat branch `verify/home-4-20261229-2310` — **tidak ke main**, sesuai
  aturan satu arah.
