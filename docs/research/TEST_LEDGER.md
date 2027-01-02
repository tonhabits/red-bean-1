# Ledger Lengkap Task & Data Uji — RB1 (23–26 Des 2026)

Dokumen ini mencatat **setiap task, commit, run CI, perintah, dan angka hasil pengujian** tanpa
diringkas. Semua angka berasal dari keluaran nyata (CI Linux, build lokal Windows MSVC 19.51,
atau skrip yang dicantumkan). Tidak ada angka prediksi.

---

## 1. Daftar commit

| Commit | Waktu | Pesan |
|---|---|---|
| `2e1c1c6` | 2026-12-22 | RB1 v0.1.0 baseline |
| `3cce8e4` | 2026-12-22 | ci(rb1): centang T01 T02 T03 T04 T05 T06 (verifikasi lulus) |
| `bad7093` | 2026-12-23 | agent(rb1): selesaikan T07 |
| `afdc2ed` | 2026-12-23 | agent(rb1): selesaikan T08 |
| `21aba08` | 2026-12-23 | ci(rb1): centang T09 (verifikasi lulus) |
| `26747be` | 2026-12-23 | fix(rb1): tulis dan baca .rbn dalam mode biner agar identik lintas platform |
| `ff73b0c` | 2026-12-23 | docs(rb1): tambah docs/research, artefak rilis v0.1.0, dan tabel progres lintas generasi |
| `e6fb68c` | 2026-12-23 | docs: add Apache-2.0 LICENSE |
| `4dd2486` | 2026-12-23 | feat(rb1): benchmark sintetis v0.2 (16.400 tugas) dan update docs riset |
| `5dcbbf1` | 2026-12-23 | docs(research): tambah catatan LLM MoE terkini dan kebutuhan riset |
| `7bec5f2` | 2026-12-23 | docs(research): tambah hipotesis Engine-Substrate Decoupling dan rancangan Substrate Scaling |
| `2920884` | 2026-12-25 | feat(research): packing bobot 1-bit (RB1W1), Substrate Scaling v0, dan docs GPT-Ada covering |
| `8dcabdb` | 2026-12-25 | docs(research): ledger lengkap, audit klaim, referensi sub-ternary, protokol persistensi, dan popcount bench |
| `bc595c6` | 2026-12-25 | feat(rb1): profil RB1W1 (1-bit) native di engine C++20 + gerbang verify |
| `5ee8c5b` | 2026-12-26 | feat(rb1): T11 parser RBN terpadu (RbnReader, challenge parser, fuzz) |
| `63344ca` | 2026-12-26 | test(rb1): perbaiki ekspektasi truncation RBN3CORE di T11 |
| `3863904` | 2026-12-26 | docs(research): catat T11 parser RBN terpadu di ledger, progres, dan laporan |
| `e3750ed` | 2026-12-26 | feat(rb1): T12 skor popcount native + sintesis LUT6 |
| `c8dbba7` | 2026-12-26 | fix(rb1): zero hanya word terpakai dan cegah hoisting di bench popcount |
| `0de9cfb` | 2026-12-26 | test(rb1): bench popcount pisahkan instr-level dan core scoring |
| `661c6ce` | 2026-12-26 | fix(rb1): tambah compiler fence di bench agar pengukuran tidak dihoist |
| `9843271` | 2026-12-26 | test(rb1): tambah query padat di bench skor |
| `cc57011` | 2026-12-26 | perf(rb1): pilih skor popcount hanya untuk query padat (adaptif) |
| `460b25b` | 2026-12-26 | Merge pull request #2 (loop/t12-popcount-lut6) |
| `e70eef4` | 2026-12-26 | feat(rb1): T13 server HTTP OpenAI-compatible minimal (rb1 serve) |
| `c04372f` | 2026-12-26 | feat(rb1): T14 SSE streaming + --api-key opsional pada rb1 serve |
| `d18048c` | 2026-12-26 | feat(rb1): T15 normalisasi imbuhan dan alias bahasa Indonesia |
| `75dc2c4` | 2026-12-26 | feat(bench): T16 benchmark v0.4 alias/parafrase bahasa + kalibrasi margin |
| `aa745a5` | 2026-12-26 | feat(rb1): T17 legacy /v1/completions, batas body 1 MiB, graceful shutdown |
| `3c344c5` | 2026-12-26 | feat(bench): T18 benchmark latency/throughput rb1 serve |

## 2. Daftar run CI (GitHub Actions `autonomous-rb1`)

| Run | Commit | Event | Hasil |
|---|---|---|---|
| `51381328651` | `bad7093` | push | success — `LULUS T07`, `VERIFIKASI LULUS` |
| `51381715755` | `afdc2ed` | push | success — `LULUS T08`; publish mencentang T09 |
| `51383698899` | `26747be` | push | success |
| `51387741606` | `ff73b0c` | push | success |
| `51391525937` | `e6fb68c` | push | success |
| `51392111702` | `4dd2486` | push | success |
| `51394749971` | `5dcbbf1` | push | success |
| `51398510930` | `7bec5f2` | push | success |
| `51809881660` | `2920884` | push | success |
| `51811803391` | `8dcabdb` | push | success |
| `51813409213` | `bc595c6` | push | success — `== profil RB1W1 (1-bit)`, `PACKED=`, `PROFILE=RB1W1`, `UNPACKED=`, `VERIFIKASI LULUS` |
| `51415361107`, `51483756820`, `51568035736`, `51648447272`, `51701861513`, `51773284254` | `7bec5f2` | schedule | success (6 run terjadwal) |

Catatan 2026-12-26: branch kerja `loop/t11-rbn-parser` belum memicu workflow `autonomous-rb1`
(trigger push hanya `main`); verifikasi T11 dijalankan di Instabox `tesoci` dengan
`bash scripts/verify.sh` → `LULUS T07`, `LULUS T08`, `LULUS T11`, `VERIFIKASI LULUS`.
PR #1 (T11) dan PR #2 (T12) di-merge owner ke `main` (merge `3c202c0` dan `460b25b`);
verifikasi T12 dijalankan di Instabox `tesoci` dengan
`bash scripts/verify.sh` → `LULUS T07`, `LULUS T08`, `LULUS T11`, `LULUS T12`, `VERIFIKASI LULUS`.

## 3. Task T01–T18

| ID | Jenis | Isi | Status | Bukti |
|---|---|---|---|---|
| T01 | auto | M2: kompilasi C++20 Release dan `ctest` | ✅ | CI; `100% tests passed, 0 tests failed out of 1` |
| T02 | auto | M3: `train`, hold-out, `eval`, round-trip `.rbn` | ✅ | `reports/RB1_REPORT.md` |
| T03 | auto | M3: dua kali latih identik; smoke test PBM | ✅ | `cmp` identik; `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| T04 | auto | M4: seluruh gerbang lulus di GitHub Actions | ✅ | CI run di §2 |
| T05 | auto | M5: `upgrade` lolos dan kemampuan lama bertahan | ✅ | 11/11 upgrade; 12/12 retensi |
| T06 | auto | M5: `upgrade` bertentangan ditolak (exit 2) | ✅ | `CANDIDATE_REJECTED`, exit 2, tanpa file output |
| T07 | agent | M5: instruksi bernegasi ditolak | ✅ | commit `bad7093`; `tests/accept/T07.sh` lulus |
| T08 | agent | M5: instruksi campuran ditolak | ✅ | commit `afdc2ed`; `tests/accept/T08.sh` lulus |
| T09 | auto | M6: `reports/RB1_REPORT.md` dan handover | ✅ | commit `21aba08` (publish CI) |
| T10 | auto | M7: profil `RB1W1` (1-bit) native | ✅ | commit `bc595c6`; CI `51813409213` |
| T11 | agent | M7: parser RBN terpadu (`RbnReader`, parser tantangan/prompt, fuzz) | ✅ | commit `5ee8c5b`, `63344ca`; `tests/accept/T11.sh` lulus; `VERIFIKASI LULUS` di Instabox `tesoci` |
| T12 | agent | M7: skor popcount native + sintesis LUT6 (`rb1 bench`, `rb1 lut`) | ✅ | commit `e3750ed` … `cc57011` (merge `460b25b`); `tests/accept/T12.sh` lulus; `VERIFIKASI LULUS` di Instabox `tesoci`; `reports/POPCOUNT_LUT6_V1.md` |
| T13 | agent | M8: `rb1 serve` — server HTTP OpenAI-compatible minimal | ✅ | commit `e70eef4`; `tests/accept/T13.sh` lulus; `VERIFIKASI LULUS` di Instabox `tesoci`; `reports/RB1_SERVE_V1.md` |
| T14 | agent | M8: `rb1 serve` SSE streaming + `--api-key` opsional | ✅ | commit `c04372f`; `tests/accept/T14.sh` lulus; `VERIFIKASI LULUS` di Instabox `tesoci`; `reports/RB1_SERVE_SSE_V1.md` |
| T15 | agent | M8: normalisasi imbuhan/alias bahasa Indonesia | ✅ | commit `d18048c`; `tests/accept/T15.sh` lulus; `VERIFIKASI LULUS` di Instabox `tesoci`; `reports/RB1_AFFIX_ALIASES_V1.md` |
| T16 | agent | M8: benchmark v0.4 alias/parafrase bahasa + kalibrasi margin | ✅ | commit `75dc2c4`; `scripts/benchmark_v04.sh`; `reports/BENCHMARK_V04.md` |
| T17 | agent | M8: legacy `/v1/completions` + batas body 1 MiB + graceful shutdown | ✅ | commit `aa745a5`; `tests/accept/T17.sh` lulus; `VERIFIKASI LULUS` di Instabox `tesoci`; `reports/RB1_SERVE_T17_V1.md` |
| T18 | agent | M8: benchmark latency/throughput `rb1 serve` + laporan `reports/SERVE_BENCH_V1.md` | ✅ | commit `3c344c5`; `scripts/benchmark_serve.sh`; `reports/SERVE_BENCH_V1.md` |

### 3.1 Implementasi T07 (`bad7093`)

Di `Router::predict`: token `jangan`, `bukan`, `tidak`, `not` → `known = false` (`UNKNOWN`).
Tes T07 (`tests/accept/T07.sh`, input `2 3 9`): `jangan jumlahkan`, `Jangan JUMLAHKAN`,
`jumlahkan jangan`, `bukan terbesar`, `tidak terkecil`, `not maximum` → `UNKNOWN`;
`jumlahkan` → `EXPERT=SUM RESULT=14`; `tolong jumlahkan semua` → `EXPERT=SUM RESULT=14`;
`terbesar` → `EXPERT=MAX RESULT=9`. Hasil: **lulus**.

### 3.2 Implementasi T08 (`afdc2ed`)

Di `Router::predict`: tiap fitur dikenal dicek terpisah; fitur memilih expert bila bobot
tertingginya positif dan tidak seri; dua fitur memilih expert berbeda → `known = false`.
Tes T08: `jumlahkan terbesar`, `terbesar jumlahkan`, `energi jumlahkan`, `add maximum`,
`terbesar terkecil` → `UNKNOWN`; `jumlahkan add` → `EXPERT=SUM RESULT=14`;
`tolong terbesar` → `EXPERT=MAX RESULT=9`; `count` → `EXPERT=COUNT RESULT=3`. Hasil: **lulus**.

### 3.3 Fix determinisme lintas platform (`26747be`)

- Sebelum: Windows menulis `.rbn` CRLF → `base.rbn` 264 B, `upgraded.rbn` 409 B; Linux LF → 248 B / 383 B.
- Perubahan: `Router::save`/`load` memakai `std::ios::binary`; `verify.sh` menolak byte CR di `.rbn`.
- Sesudah: Windows `base.rbn` 248 B, `upgraded.rbn` 383 B; `cmp` terhadap artefak Linux CI **identik byte-per-byte**.

## 4. Data uji resmi (CI Linux x86_64, g++ 15.2.0) — `reports/RB1_REPORT.md`

| Metrik | Nilai |
|---|---|
| Waktu (UTC) | 2026-12-23T16:27:45Z |
| Commit laporan | `afdc2ed` |
| Ukuran biner `rb1` | 115.040 byte |
| Baris peringatan kompilasi | 0 |
| Model dasar | 248 byte (7 fitur, 14 bobot nonzero) |
| Model setelah upgrade | 383 byte (12 fitur, 24 bobot nonzero) |
| Model dasar, hold-out `validation.txt` | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Setelah upgrade, `upgrade_validation.txt` | TOTAL=11 CORRECT=11 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Setelah upgrade, retensi `validation.txt` | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Upgrade bertentangan | BASELINE 12/12 → DISCOVERED `jumlahkan -> MAX` → TRAINING_CONVERGED 2 epochs → CANDIDATE 10/12 (0,833333) → `CANDIDATE_REJECTED` |
| PBM `sample.pbm` | `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| Perilaku `ask` (input `2 3 9`) | `jangan jumlahkan` UNKNOWN; `jumlahkan terbesar` UNKNOWN; `energi jumlahkan` UNKNOWN; `jumlah` UNKNOWN; `jumlahkanlah` UNKNOWN; `sum` UNKNOWN |

## 5. Data uji lokal Windows x64 (MSVC 19.51, Release) — 2026-12-23/25

| Metrik | Nilai |
|---|---|
| Ukuran biner `rb1.exe` | 111.104 byte |
| `ctest` selftest | `100% tests passed, 0 tests failed out of 1` |
| Waktu `train` (wall, termasuk startup) | 141 ms |
| Waktu `upgrade` (wall, termasuk startup) | 145 ms |
| Throughput `stream` | 12.000 request dalam 307 ms → ~39.087 request/detik |
| Peak working set (sampled) | 3.556 KB (~3,5 MB) saat stream 12.000 request |
| Latensi `ask` per proses | 100 ask = 5.651 ms → ~56,5 ms/ask (didominasi startup proses) |
| Determinisme dua kali latih | `cmp` identik |
| Determinisme lintas platform | Windows = Linux byte-identik (setelah `26747be`) |

### 5.1 Matriks probe (input `2 3 9`, model upgraded)

| Instruksi | Keluaran |
|---|---|
| `jumlahkan` | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 |
| `terbesar` | EXPERT=MAX RESULT=9 ROUTER_MARGIN=1 |
| `terkecil` | EXPERT=MIN RESULT=2 ROUTER_MARGIN=1 |
| `banyaknya` | EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1 |
| `rentang` | EXPERT=RANGE RESULT=7 ROUTER_MARGIN=1 |
| `energi` | EXPERT=SQUARE_SUM RESULT=94 ROUTER_MARGIN=1 |
| `piksel` | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 |
| `add` | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 |
| `maximum` | EXPERT=MAX RESULT=9 ROUTER_MARGIN=1 |
| `minimum` | EXPERT=MIN RESULT=2 ROUTER_MARGIN=1 |
| `count` | EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1 |
| `spread` | EXPERT=RANGE RESULT=7 ROUTER_MARGIN=1 |
| `jangan jumlahkan`, `bukan terbesar`, `tidak terkecil`, `not maximum`, `Jangan JUMLAHKAN`, `jumlahkan jangan` | UNKNOWN |
| `jumlahkan terbesar`, `terbesar jumlahkan`, `energi jumlahkan`, `add maximum`, `terbesar terkecil`, `add minimum`, `count maximum` | UNKNOWN |
| `jumlahkan add`, `add jumlahkan` | EXPERT=SUM RESULT=14 ROUTER_MARGIN=2 |
| `terbesar maximum` | EXPERT=MAX RESULT=9 ROUTER_MARGIN=2 |
| `tolong jumlahkan semua` | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 |
| `tolong terbesar` | EXPERT=MAX RESULT=9 ROUTER_MARGIN=1 |
| `JUMLAHKAN`, `ADD`, `jumlahkan!` | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 |
| `jumlahkan, terbesar` | UNKNOWN |
| `jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min` | UNKNOWN |
| `image … jumlahkan sample.pbm` | EXPERT=SUM RESULT=13 ROUTER_MARGIN=1 |
| `image … piksel sample.pbm` | EXPERT=SUM RESULT=13 ROUTER_MARGIN=1 |

### 5.2 Baseline dictionary (Node.js, data latih sama)

| Dataset | Perceptron | Dictionary |
|---|---|---|
| Base pada `validation.txt` | 12/12 (100%) | 12/12 (100%) |
| Base pada `upgrade_validation.txt` | 6/11 (5 UNKNOWN) | 6/11 (5 UNKNOWN) |
| Upgraded pada `validation.txt` | 12/12 (100%) | 12/12 (100%) |
| Upgraded pada `upgrade_validation.txt` | 11/11 (100%) | 11/11 (100%) |

## 6. Benchmark sintetis v0.2 (`scripts/benchmark.sh`, `reports/BENCHMARK_V02.md`)

Generator LCG seed 20261223; model upgraded 383 B; sistem MINGW64 Windows x64.

| Kategori | Total | Hasil | Metrik |
|---|---:|---|---|
| Tugas dikenal (12 instruksi × 1.000 deret acak) | 12.000 | 12.000 benar | accuracy 1,0; coverage 1,0 |
| Instruksi tak dikenal (10 token) | 1.000 | 0 diterima | false acceptance 0,0 |
| Negasi (`jangan`/`bukan`/`tidak`/`not`) | 1.200 | 0 diterima | false acceptance 0,0 |
| Campuran konflik | 1.000 | 0 diterima | false acceptance 0,0 |
| Parafrase valid (`tolong`/`mohon`/`!`/KAPITAL) | 1.200 | 1.200 benar | false rejection 0,0; accuracy 1,0 |

Total 16.400 tugas sintetis.

### 6.1 Benchmark v0.3 (`scripts/benchmark_v03.sh`, `reports/BENCHMARK_V03.md`, 2026-12-26)

Generator LCG seed 20261226; model upgraded 383 B; Linux x86_64 (Instabox `tesoci`), commit `5fd6060`
(versi T15: commit `d18048c`, lihat §14).

| Kategori | Total | Hasil | Metrik |
|---|---:|---|---|
| Tugas dikenal (12 instruksi × 1.000) | 12.000 | 12.000 benar | accuracy 1,0; unknown 0 |
| Instruksi tak dikenal (50 stem × 200, termasuk imbuhan/sinonim) | 10.000 | 0 diterima | false acceptance 0,0 |
| Negasi (4 kata × 12 × 50) | 2.400 | 0 diterima | false acceptance 0,0 |
| Campuran konflik (2.000 pasangan) | 2.000 | 0 diterima | false acceptance 0,0 |
| Parafrase valid (`tolong`/`mohon`/`!`/KAPITAL; 12 × 4 × 50) | 2.400 | 2.400 benar | false rejection 0,0; accuracy 1,0 |
| Kalibrasi margin: 12.000 tugas satu token (margin 1) + 500 pasangan sinonim (margin 2) | 12.500 | 12.500 benar | accuracy 1,0 di kedua bucket |

Total 28.800 tantangan sintetis. Catatan: suite masih memakai 6 expert dan 12 instruksi;
keluarga expert ke-7+ belum ada (butuh keputusan format `RB1W1`). Kalibrasi saat ini
degenerate (semua prediksi benar pada margin 1 dan 2).

Versi T15 (2026-12-26, setelah normalisasi imbuhan/alias): 7 stem yang kini didukung
(`jumlahkanlah`, `terbesarnya`, `terkecilnya`, `rentangan`, `energinya`, `pikselnya`,
`minimumnya`) dipindah dari kategori unknown ke kategori baru **Alias/imbuhan sah**
(1.400; 1.400 benar). Unknown tersisa 43 stem × 200 = 8.600 → 0 diterima. Total tetap 28.800.

## 7. Rilis v0.1.0 & lisensi

- GitHub Release `v0.1.0` (2026-12-23T16:56:52Z): https://github.com/tonhabits/red-bean-1/releases/tag/v0.1.0
- Aset: `BENCHMARK_V02.md`, `LICENSE`, `rb1-v0.1.0-base.rbn`, `rb1-v0.1.0-upgraded.rbn`,
  `RB1_ANALYSIS_AND_RB3_COMPARISON.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- SHA-256 model: base `beae6644d97e682a502850f01ba4958ac864a8f2b41c9538f050f378005a70a1`;
  upgraded `6b367a1ea8e06f5a20a4e3811fe37572cad862567233fe96bd7fecfdea583be8`.
- Lisensi: `red-bean-1` Apache-2.0 (`e6fb68c`); `red-bean-3` Apache-2.0 (`aec16bb`);
  `yubej-240` Apache-2.0 (`74dccea`, sebelumnya MIT); `qwen-4-go` Apache-2.0 (`6638efe`);
  `messagrant-anp` MIT (`18835bd`, sebelumnya Apache-2.0).

## 8. Red Bean 3 (pemeriksaan 2026-12-23)

- Build MSVC Release bersih (`/W4 /permissive-`); `ctest`: **7/7 lulus** (crc64, sha256,
  logic_engine, grounded_reasoner, merkle_vault, knowledge_codec, vault_store).
- Commit repo: `0459412` (saat pemeriksaan); lisensi Apache-2.0 ditambahkan di `aec16bb`.

## 9. Eksperimen 2026-12-25

### 9.1 RB1W1 — packing 1-bit per bobot (`scripts/pack_weights.mjs`, `reports/ULTRALIGHT_WEIGHTS_V0.md`)

- Verifikasi bobot: 38 bobot nonzero (19 × +1, 19 × −1); semua ±1.
- `base.rbn`: 248 B → **75 B** (3,31×); matriks bobot saja **7 B**; 7 fitur, 42 bobot.
- `upgraded.rbn`: 383 B → **113 B** (3,39×); matriks bobot saja **12 B**; 12 fitur, 72 bobot.
- Round-trip unpack → teks `.rbn`: **identik byte-per-byte** (`cmp` lulus untuk keduanya).
- Probe `ask` (8 instruksi): **8/8 identik** antara model asli dan hasil unpack.

### 9.2 Substrate Scaling v0 (`scripts/substrate_scaling.sh`, `reports/SUBSTRATE_SCALING_V0.md`)

Engine tetap 111.104 B; substrat RBN diperbesar dengan alias instruksi (validasi hold-out input):

| Alias | Contoh latih | Contoh validasi | Ukuran RBN (B) | Fitur | Akurasi | Coverage | Capability/KB | Engine:Substrat |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | 20 | 20 | 533 | 17 | 1 | 1 | 1,8762 | 208,5:1 |
| 100 | 200 | 200 | 3.310 | 107 | 1 | 1 | 0,3021 | 33,6:1 |
| 500 | 1.000 | 400 | 16.445 | 507 | 1 | 1 | 0,0608 | 6,8:1 |
| 1.000 | 2.000 | 400 | 32.862 | 1.007 | 1 | 1 | 0,0304 | 3,4:1 |
| 2.000 | 4.000 | 400 | 67.697 | 2.007 | 1 | 1 | 0,0148 | 1,6:1 |

### 9.3 RB1W1 native di engine C++20 (T10, commit `bc595c6`, CI `51813409213`)

- `rb1 pack`/`rb1 unpack`/`inspect`/`ask`/`eval` untuk `.rbn1`; `Router::load` auto-deteksi magic `RB1W1`.
- `base.rbn` 248 B → `base.rbn1` **75 B**; `upgraded.rbn` 383 B → `upgraded.rbn1` **113 B**.
- `inspect base.rbn1`: `PROFILE=RB1W1`, `FEATURES=7`, `NONZERO_WEIGHTS=14`.
- `ask base.rbn1 jumlahkan "2 3 9"` → `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1`; `jangan jumlahkan` → `UNKNOWN`.
- `eval base.rbn1 validation.txt` → 12/12; `eval upgraded.rbn1 upgrade_validation.txt` → 11/11; `eval upgraded.rbn1 validation.txt` → 12/12.
- `unpack` → `cmp` dengan teks asli **identik byte-per-byte**; 8/8 probe text vs packed identik; repack idempoten.
- Kompatibilitas Node: `node scripts/pack_weights.mjs pack` == `rb1 pack` byte-identik; hasil Node dapat di-`rb1 unpack` identik.
- Input rusak: `trunc.rbn1` → `RB1 ERROR: Truncated RB1W1 token`; expert count 5 → `RB1 ERROR: Unsupported RB1W1 expert count`.
- CI Linux: `verify.sh` menjalankan bagian `== profil RB1W1 (1-bit)` dan lulus (`VERIFIKASI LULUS`).

## 10. T11 — Parser RBN terpadu (2026-12-26)

Implementasi di `src/main.cpp` (commit `5ee8c5b`, perbaikan tes `63344ca`), tes penerimaan
`tests/accept/T11.sh`, fixture `tests/accept/rbn3core_sample.rbn` (370 B), laporan
`reports/RBN_PARSER_V1.md`. Diverifikasi di Instabox `tesoci` (Linux x86_64, g++ 14.2.0,
CMake 3.31.6).

### 10.1 Cakupan

- `RbnReader` terpadu untuk `RB1_ROUTER_LAB_V1` (teks), `RB1W1` (biner 1-bit), dan `RBN3CORE`
  (vault biner berantai SHA-256 + CRC-64/XZ); manifest profil via `rb1 rbn`/`rb1 inspect`.
- Parser blok tantangan/prompt bertipe: `ChallengeRecord` (token instruksi, deret integer,
  baris gambar PBM, expected, label expert opsional `SUM`/`EXPERT=SUM`) dan `PromptRecord`;
  `rb1 parse <dataset.txt>`; `rb1 stream` memakai parser prompt yang sama.
- Fuzz deterministik in-process `rb1 fuzz <file>`: truncation, bit-flip 8 bit per byte,
  insert/delete byte; input ≤ 4.096 byte.
- Validasi `RBN3CORE`: header 64 B, metadata bagian 84 B, trailer 48 B (`CRC64` + `block_hash` +
  `ENDBLOCK`), rantai `prev_block_hash`, SHA-256 payload, CRC-64/XZ payload, batas byte 32 MiB.

### 10.2 Hasil verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Ukuran biner `build/rb1` | **163.104 byte** (sebelum T11: 115.040 byte; +48.064 byte) |
| Baris peringatan kompilasi | 0 |
| `rb1 rbn base.rbn` | `PROFILE=RB1_ROUTER_LAB_V1`, `FEATURES=7`, `NONZERO_WEIGHTS=14`, `VALID=1` |
| `rb1 rbn base.rbn1` | `PROFILE=RB1W1`, `FEATURES=7`, `NONZERO_WEIGHTS=14`, `VALID=1` |
| `rb1 rbn upgraded.rbn` | `PROFILE=RB1_ROUTER_LAB_V1`, `FEATURES=12`, `NONZERO_WEIGHTS=24`, `VALID=1` |
| `rb1 rbn upgraded.rbn1` | `PROFILE=RB1W1`, `FEATURES=12`, `NONZERO_WEIGHTS=24`, `VALID=1` |
| `rb1 rbn tests/accept/rbn3core_sample.rbn` | `PROFILE=RBN3CORE`, `VERSION=1`, `BLOCKS=2`, `MODALITIES=text,text`, `TIP_HASH=a5c461b68359a8b317aabf7c2797b8bfb06bcb5c173960351c2844bb279b9f0d`, `VALID=1` |
| `rb1 unpack` + `cmp` | identik byte-per-byte dengan `upgraded.rbn` |
| `rb1 pack` ulang + `cmp` | identik byte-per-byte (idempoten) |
| `rb1 eval upgraded.rbn1 data/upgrade_validation.txt` | `TOTAL=11 CORRECT=11 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1` |
| `bash scripts/benchmark.sh` (regression, output ke `/tmp`) | 12.000/12.000 benar; 0 false acceptance (unknown/negasi/campuran); 1.200/1.200 parafrase benar |

Fixture `RBN3CORE` dibuat dengan CLI RB3 (`redbean vault-init` + dua `vault-add` modalitas
`text`, payload `RBFACT1` 23 B dan `RBRULE1` 19 B). Verifikasi silang: RB3 `redbean vault-verify`
→ `OK: 2 blocks, tip a5c461b6...`; pemeriksaan independen Node.js (SHA-256) cocok untuk kedua
payload hash, CRC, `prev_block_hash`, `block_hash`, `ENDBLOCK`, dan tip hash.

### 10.3 Fuzz deterministik

| Berkas | Mutasi | Diterima | Ditolak |
|---|---:|---:|---:|
| `base.rbn` (248 B) | 2.728 | 652 | 2.076 |
| `base.rbn1` (75 B) | 825 | 288 | 537 |
| `upgraded.rbn` (383 B) | 4.213 | 1.000 | 3.213 |
| `upgraded.rbn1` (113 B) | 1.243 | 444 | 799 |
| `rbn3core_sample.rbn` (370 B) | 4.070 | 0 | 4.070 |

Semua mutasi berakhir dengan manifest valid atau `RB1 ERROR:` terkendali; tidak ada crash.
Mutasi yang diterima pada model teks/RB1W1 adalah perubahan yang tetap memenuhi struktur
(mis. bobot teks berubah nilai tetapi masih dalam rentang, atau token RB1W1 berubah menjadi
token valid lain). Pada RBN3CORE, setiap perubahan bit merusak integritas sehingga ditolak.

### 10.4 Parser blok tantangan/prompt

| Perintah | Keluaran |
|---|---|
| `rb1 parse data/train.txt` (record 1) | `RECORD=1 TOKENS=jumlahkan IMAGE=0 VALUES=3 ROWS=0 EXPECTED=9 LABEL=NONE` |
| `rb1 parse data/train.txt` (record 19, PBM) | `RECORD=19 TOKENS=piksel IMAGE=1 VALUES=2 ROWS=2 EXPECTED=5 LABEL=NONE` |
| `rb1 parse data/upgrade_validation.txt` (record 11) | `RECORD=11 TOKENS=spread IMAGE=0 VALUES=3 ROWS=0 EXPECTED=400 LABEL=NONE` |
| `rb1 parse` label `SUM` / `EXPERT=MAX` | `LABEL=SUM` / `LABEL=MAX` |
| `rb1 stream` prompt valid | `EXPERT=SUM RESULT=9 ROUTER_MARGIN=1` |
| `rb1 stream` tanpa pemisah | `ERROR=INVALID_REQUEST` |
| `rb1 stream` payload rusak | `ERROR=Invalid integer: x` |

### 10.5 Batasan

- `RB1W1` belum memiliki checksum/CRC atau Merkle root; integritas masih struktural.
- `RB1_ROUTER_LAB_V1` teks juga belum memiliki checksum.
- `RbnReader` untuk `RBN3CORE` memvalidasi dan meringkas vault (manifest), tetapi RB1 belum
  mengeksekusi fakta/aturan Horn di dalamnya.
- Fuzz dibatasi input ≤ 4.096 byte; bukan fuzzer coverage-guided.
- Ukuran biner naik 48.064 byte (115.040 → 163.104 byte); masih di bawah 1 MB.

### Berikutnya

Berikutnya (saat T11 selesai): **T12 — skor popcount native + logic-gate/LUT6** — kini selesai,
lihat §11.

## 11. T12 — Skor popcount native + sintesis LUT6 (2026-12-26)

Implementasi di `src/main.cpp` (commit `e3750ed` … `cc57011`, merge `460b25b`), tes
`tests/accept/T12.sh`, laporan `reports/POPCOUNT_LUT6_V1.md`. Diverifikasi di Instabox
`tesoci` (Linux x86_64, g++ 14.2.0, CMake 3.31.6).

### 11.1 Cakupan

- Indeks bit di `Router` dari bobot ±1 (maks. satu +1 dan satu −1 per fitur):
  `score[e] = popcount(mask & positive[e]) − popcount(mask & negative[e])`.
- `scores_from_tokens` adaptif: popcount hanya untuk query padat (`tokens > 2 × words`),
  loop bobot untuk query jarang; model dengan bobot di luar ±1 selalu loop.
- `rb1 bench <model.rbn> [iterations]`: bandingkan ns/panggilan loop vs popcount
  (instr-level dan core scoring) serta verifikasi skor/keputusan identik.
- `rb1 lut <model.rbn>`: sintesis tabel kebenaran semua 2^n state fitur (n ≤ 16).

### 11.2 Hasil verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `LULUS T12`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **181.728 byte** (T11: 163.104 byte; +18.624 byte) |
| `rb1 bench` (teks & RB1W1) | `SCORES_IDENTICAL=1`, `PREDICTIONS_IDENTICAL=1` |
| Fallback model bobot `2` | `BENCH_USES_POPCOUNT=0`, skor identik, `ask` benar |
| `bash scripts/benchmark.sh` (regresi) | 12.000/12.000 benar; 0 false acceptance; 1.200/1.200 parafrase benar |

### 11.3 Sintesis LUT6 (`rb1 lut`)

| Model | Fitur | State | Known | Unknown | Tabel | LUT6 (ROM) | Equivalent |
|---|---:|---:|---:|---:|---:|---:|---|
| `base.rbn` | 7 | 128 | 8 | 120 | 48 B | 6 | 1 |
| `upgraded.rbn` | 12 | 4.096 | 20 | 4.076 | 1.536 B | 192 | 1 |

Distribusi outcome `upgraded.rbn`: SUM 7, MIN 3, MAX 3, COUNT 3, RANGE 3, SQUARE_SUM 1,
UNKNOWN 4.076. `base.rbn`: SUM 3, MIN 1, MAX 1, COUNT 1, RANGE 1, SQUARE_SUM 1, UNKNOWN 120.
`LUT_EQUIVALENT=1`: semua 2^n state cocok antara jalur popcount dan loop; keputusan router
adalah fungsi Boolean murni dari bit fitur.

### 11.4 Pengukuran latensi (`rb1 bench`, 1.000.000 iterasi)

Pengukuran pada vCPU bersama `tesoci` bervariasi antar-run; rentang teramati:

| Fase | Loop (ns/panggilan) | Popcount (ns/panggilan) | Rasio teramati |
|---|---:|---:|---|
| Query jarang (6 query tanpa query padat) | 53–64 | 69–82 | 0,68–0,83× |
| Query padat ikut (7 query) | 70–160 | 145–198 | 0,35–0,98× |
| Core scoring, query jarang | 11–20 | 27–43 | 0,43–0,57× |
| Core scoring, 7 query | 24–64 | 33–54 | 0,45–1,05× |

Kernel terpisah `scripts/popcount_bench.cpp` di Linux g++ 14.2.0: loop **6,72 ns/query** vs
popcount **14,88 ns/query** → **0,45×** (berbanding laporan Windows MSVC sebelumnya
18,28 vs 8,81 ns → 2,07×). Kesimpulan: popcount native tidak mempercepat beban kerja RB1 saat
ini (12 fitur, 1–2 token query); jalur adaptif mempertahankan loop untuk query jarang.

### 11.5 Batasan

- Benchmark in-process bervariasi pada vCPU bersama (AMD EPYC 4 vCPU); bukan angka tunggal.
- `rb1 bench` mengukur jalur skor, bukan throughput end-to-end `stream`/server.
- Sintesis LUT6 adalah tabel kebenaran langsung (ROM), bukan minimalisasi gerbang/FPGA.
- `rb1 lut` menolak model > 16 fitur (eksponensial 2^n).
- Format `RB1W1` tidak berubah (6 expert, indeks 3 bit).

### Berikutnya

Berikutnya: **benchmark v0.3** (10.000+ tantangan, 10+ keluarga expert, kalibrasi margin) —
lihat `reports/BENCHMARK_V03.md`.
Alasan: T11 dan T12 selesai; suite benchmark masih 6 expert dan 12 instruksi, sementara gate
promosi RB1 → RB2 mensyaratkan benchmark 10.000+ dan generalisasi lebih luas. T12 juga
menunjukkan bottleneck ada di tokenisasi/fitur (≈ 50–60 ns/panggilan vs 11–20 ns core), bukan
di jalur skor.
Risiko: sedang–tinggi — menambah keluarga expert (> 6) menyentuh format `RB1W1` (indeks expert
3 bit) dan konstanta `EXPERT_COUNT`; perlu keputusan owner bila format harus diubah. Sebagai
langkah aman: perluas benchmark dulu dengan 6 expert yang ada (10.000+ tantangan tak dikenal +
kalibrasi berbasis `ROUTER_MARGIN`).
Butuh keputusan: ya bila ingin menambah expert baru (> 6) — butuh perubahan format `RB1W1` dan
data latih baru; tidak untuk ekspansi benchmark dengan 6 expert yang ada.

## 12. T13 — `rb1 serve`: server HTTP OpenAI-compatible minimal (2026-12-26)

Implementasi di `src/main.cpp` (commit `e70eef4`), tes `tests/accept/T13.sh`, laporan
`reports/RB1_SERVE_V1.md`. Diverifikasi di Instabox `tesoci` (Linux x86_64, g++ 14.2.0,
CMake 3.31.6).

### 12.1 Cakupan

- `rb1 serve <model.rbn> [--port N]`: socket POSIX (C++20 stdlib), bind `127.0.0.1`; default
  port 8080; `--port 0` memilih port acak dan mencetak `LISTENING port=<n>`.
- Endpoint: `GET /health`, `GET /v1/models` (model `rb1`), `POST /v1/chat/completions`
  (JSON OpenAI-compatible; pesan `user` terakhir dipetakan ke router/ask; `finish_reason`
  `stop`, `usage` nol).
- Request tidak valid dijawab 400/404 JSON `invalid_request_error`; server tetap hidup.
- Batas: header+body ≤ 1 MiB / total ≤ 2 MiB, timeout socket 5 detik, `Connection: close`.
- Di `_WIN32`, perintah `serve` mengembalikan error (belum ada backend Winsock).

### 12.2 Hasil verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `LULUS T12`, `LULUS T13`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **210.136 byte** (T12: 181.728 byte; +28.408 byte) |
| `GET /health` | `200 {"status":"ok"}` |
| `GET /v1/models` | `200 {"object":"list","data":[{"id":"rb1",...}]}` |
| Chat `jumlahkan \| 2 3 9` | `content: "EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"`, `finish_reason: "stop"` |
| Chat `jangan jumlahkan \| 2 3 9` | `content: "UNKNOWN"` |
| Body `not json` | `400 {"error":{"message":"Invalid request: missing user message","type":"invalid_request_error"}}` |

`tests/accept/T13.sh` menjalankan server di port acak dan menguji 12 kasus: `/health`,
`/v1/models`, chat SUM/MAX/MIN, negasi → `UNKNOWN`, format tanpa pipa, JSON rusak → 400,
tanpa `messages` → 400, payload rusak → 400, route asing → 404, dan server tetap hidup
setelah semua request buruk.

### 12.3 Batasan

- Server single-threaded (satu koneksi per waktu); tanpa streaming SSE, autentikasi, atau
  token usage nyata.
- Hanya pesan `user` terakhir yang diproses; riwayat percakapan diabaikan.
- Belum diuji di Windows.

### Berikutnya

Berikutnya: **T14 — fitur bahasa v0.6** (normalisasi imbuhan Indonesia `-kan`/`-lah`/`-nya`/`-i`
atau tabel alias di `data/aliases.txt`; tes `tests/accept/T14.sh`; benchmark v0.2/v0.3 regresi).
Alasan: `rb1 serve` sudah menyediakan antarmuka HTTP; kosakata di luar 12 instruksi masih
`UNKNOWN` (`jumlah`, `sum`, `jumlahkanlah`, `tambah`, ...) sehingga parafrase/imbuhan perlu
didukung tanpa mengubah bobot inti. Hasil T12 menunjukkan tokenisasi/fitur adalah bottleneck.
Risiko: sedang — normalisasi imbuhan bisa menciptakan tabrakan dengan rejeksi negasi/campuran;
wajib rerun `tests/accept/T07`–`T13` dan benchmark v0.3.
Butuh keputusan: tidak untuk tabel alias/normalisasi ringan; ya bila ingin memperluas model
latih/format `RB1W1` (expert > 6).

## 13. T14 — `rb1 serve`: SSE streaming + `--api-key` opsional (2026-12-26)

Implementasi di `src/main.cpp` (commit `c04372f`), tes `tests/accept/T14.sh`, laporan
`reports/RB1_SERVE_SSE_V1.md`. Diverifikasi di Instabox `tesoci` (Linux x86_64, g++ 14.2.0,
CMake 3.31.6).

### 13.1 Cakupan

- `POST /v1/chat/completions` dengan `"stream": true` menjawab `Content-Type: text/event-stream`
  berisi tiga event: `chat.completion.chunk` dengan `delta.content`, `chat.completion.chunk`
  dengan `finish_reason: "stop"`, dan `data: [DONE]`. Tanpa `stream` tetap JSON seperti T13.
- Opsi `--api-key KEY` pada `rb1 serve <model.rbn> [--port N] [--api-key KEY]`: bila diisi,
  semua path `/v1/*` wajib header `Authorization: Bearer KEY`; tanpa key / key salah → 401 JSON.
  `GET /health` tetap terbuka. Tanpa `--api-key`, perilaku sama seperti T13.
- Opsi `serve` tak dikenal ditolak `RB1 ERROR: Unknown serve option: ...`.

### 13.2 Hasil verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `LULUS T12`, `LULUS T13`, `LULUS T14`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **211.088 byte** (T13: 210.136 byte; +952 byte) |
| SSE `jumlahkan \| 2 3 9` (dengan key) | `200`, `Content-Type: text/event-stream`, `Content-Length: 371`, `delta.content = "EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"`, `finish_reason: "stop"`, `data: [DONE]` |
| `GET /v1/models` tanpa key (server `--api-key testkey123`) | `401 {"error":{"message":"Invalid or missing API key","type":"invalid_request_error"}}` |
| `GET /health` tanpa key | `200 {"status":"ok"}` |

`tests/accept/T14.sh` menjalankan dua server di port acak dan menguji SSE (header, chunk,
content, finish, `[DONE]`, non-stream tetap 200) serta API key (tanpa key 401, dengan key 200,
key salah 401, `/health` tetap 200).

### 13.3 Batasan

- SSE mengirim jawaban penuh dalam satu chunk `delta` (bukan token-by-token); respons ditutup
  dengan `Connection: close`, bukan chunked transfer encoding.
- Server single-threaded; perbandingan API key bukan constant-time; tanpa rate-limit.
- Belum diuji di Windows.

### Berikutnya

Berikutnya: **T15 — normalisasi imbuhan/alias bahasa Indonesia** (`-kan`, `-lah`, `-nya`, `-i`,
tabel alias di `data/aliases.txt`) tanpa mengubah format `RB1W1`; tes `tests/accept/T15.sh`;
regresi `T07`–`T14` dan benchmark v0.3.
Alasan: server HTTP + SSE sudah lengkap untuk klien OpenAI-compatible; kosakata di luar 12
instruksi masih `UNKNOWN` (`jumlah`, `sum`, `jumlahkanlah`, `tambah`, ...) sehingga parafrase
dan imbuhan perlu didukung. T12 menunjukkan tokenisasi/fitur adalah bottleneck.
Risiko: sedang — normalisasi bisa membuat tabrakan dengan rejeksi negasi/campuran; wajib
rerun semua tes penerimaan dan benchmark v0.3.
Butuh keputusan: tidak untuk tabel alias/normalisasi ringan; ya bila ingin memperluas data
latih/format `RB1W1` (expert > 6).

## 14. T15 — Normalisasi imbuhan dan alias bahasa Indonesia (2026-12-26)

Implementasi di `src/main.cpp` (commit `d18048c`), `data/aliases.txt`, tes
`tests/accept/T15.sh`, update `scripts/benchmark_v03.sh`, laporan `reports/RB1_AFFIX_ALIASES_V1.md`.
Diverifikasi di Instabox `tesoci` (Linux x86_64, g++ 14.2.0, CMake 3.31.6).

### 14.1 Cakupan

- `Router::token_features` menormalisasi token sebelum routing tanpa menambah expert atau
  mengubah format `RB1W1`:
  - tabel alias `data/aliases.txt`: `menjumlahkan`/`dijumlahkan` → `jumlahkan`, `tertinggi` →
    `terbesar`, `terendah` → `terkecil`, `banyak` → `banyaknya`, `range` → `rentang`,
    `pixel` → `piksel`, `energy` → `energi`;
  - imbuhan struktural: prefiks `me/men/meng/mem/di/ber/pe`, sufiks `kanlah/kan/lah/nya/i/an`
    ke fitur kanonik bila kandidatnya tunggal dan ada di bobot.
- Negasi diperiksa pada token mentah sebelum normalisasi (`jangan jumlahkanlah` → `UNKNOWN`).

### 14.2 Hasil verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`–`LULUS T15`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **225.360 byte** (T14: 211.088 byte; +14.272 byte) |
| `bash scripts/benchmark.sh` (v0.2) | 12.000/12.000 benar; 0 false acceptance (unknown/negasi/campuran); 1.200/1.200 parafrase benar |
| `bash scripts/benchmark_v03.sh` (v0.3) | dikenal 12.000/12.000; unknown 8.600 → 0 diterima; negasi 2.400 → 0; campuran 2.000 → 0; parafrase 2.400 → 2.400 benar; alias 1.400 → 1.400 benar; kalibrasi margin 1 & 2 accuracy 1,0 |

Probe `ask` (input `2 3 9`): `jumlahkanlah`, `menjumlahkan`, `dijumlahkan`, `pikselnya`, `pixel` →
`EXPERT=SUM RESULT=14 ROUTER_MARGIN=1`; `terbesarnya`, `tertinggi` → `EXPERT=MAX RESULT=9
ROUTER_MARGIN=1`; `terkecilnya`, `terendah`, `minimumnya` → `EXPERT=MIN RESULT=2 ROUTER_MARGIN=1`;
`banyak` → `EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1`; `rentangan`, `range` →
`EXPERT=RANGE RESULT=7 ROUTER_MARGIN=1`; `energinya`, `energy` → `EXPERT=SQUARE_SUM RESULT=94
ROUTER_MARGIN=1`; `jangan jumlahkanlah` / `tidak terbesarnya` / `bukan terkecilnya` /
`not tertinggi` / `jumlahkanlah terbesar` / `terbesarnya terkecilnya` / `energinya rentangan` →
`UNKNOWN`; `jumlah`, `sum`, `tambah`, `penjumlahan`, `banyaknye`, `hitungan`, `totalnya` → `UNKNOWN`.

### 14.3 Catatan konflik benchmark

Benchmark v0.3 sebelumnya memasukkan 7 imbuhan sah sebagai "instruksi tak dikenal". Karena
T15 sengaja mendukungnya, 7 stem dipindah ke kategori baru **Alias/imbuhan sah** (1.400) di
`scripts/benchmark_v03.sh`; unknown tersisa 43 stem = 8.600 → 0 diterima. Total task tetap 28.800.
Benchmark v0.2 tidak berubah.

### 14.4 Batasan

- Alias dimuat dari `data/aliases.txt` relatif terhadap direktori kerja; tanpa file itu
  normalisasi imbuhan struktural tetap jalan.
- Bukan stemmer Indonesia umum (kata dasar baru seperti `jumlah`, `sum`, `tambah` tetap `UNKNOWN`).
- Belum diuji di Windows.

### Berikutnya

Berikutnya: **T16 — benchmark v0.4 untuk alias/parafrase bahasa** (`reports/BENCHMARK_V04.md`)
yang menguji variasi alias/imbuhan lebih luas (prefix/suffix, kode campuran, negasi+imbuhan)
dan melaporkan false acceptance/rejection per kategori.
Alasan: T15 menambah normalisasi imbuhan/alias, sehingga dibutuhkan suite yang mengukurnya
secara sistematis melampaui 1.400 contoh alias yang kini ada di v0.3.
Risiko: rendah–sedang — penambahan alias baru di masa depan bisa menabrak daftar unknown;
benchmark v0.4 harus memisahkan kategori "alias sah" dari "kata asing".
Butuh keputusan: ya bila ingin menambah expert baru (> 6) / mengubah format `RB1W1`; tidak
untuk T16.

## 15. T16 — Benchmark v0.4: alias/parafrase bahasa + kalibrasi margin (2026-12-26)

Skrip `scripts/benchmark_v04.sh` (commit `75dc2c4`), laporan `reports/BENCHMARK_V04.md`.
Dijalankan di Instabox `tesoci` (Linux x86_64, g++ 14.2.0, model upgraded 383 B, LCG seed
20261226). Tidak ada perubahan `src/`; tidak menambah expert.

### 15.1 Hasil (32.940 tantangan sintetis)

| Kategori | Total | Hasil | Metrik |
|---|---:|---|---|
| Tugas dikenal (12 × 1.000) | 12.000 | 12.000 benar | accuracy 1,0; unknown 0 |
| Instruksi tak dikenal (43 stem × 200) | 8.600 | 0 diterima | false acceptance 0,0 |
| Negasi (4 × 12 × 50) | 2.400 | 0 diterima | false acceptance 0,0 |
| Negasi berimbuhan (4 × 22 × 10) | 880 | 0 diterima | false acceptance 0,0 |
| Campuran konflik (2.000 pasangan) | 2.000 | 0 diterima | false acceptance 0,0 |
| Alias/imbuhan sah (22 × 200) | 4.400 | 4.400 benar | false rejection 0,0; accuracy 1,0 |
| Parafrase valid (`tolong`/`mohon`/`!`/KAPITAL; 12 × 4 × 50) | 2.400 | 2.400 benar | false rejection 0,0; accuracy 1,0 |
| Parafrase + alias (`tolong <alias>`; 22 × 20) | 440 | 440 benar | false rejection 0,0; accuracy 1,0 |
| Kalibrasi margin: 12.000 satu token (margin 1) + 500 pasangan sinonim (margin 2) | 12.500 | 12.500 benar | accuracy 1,0 di kedua bucket |

Alias yang diuji (22): `jumlahkanlah`, `menjumlahkan`, `dijumlahkan`, `terbesarnya`, `tertinggi`,
`terkecilnya`, `terendah`, `banyak`, `rentangan`, `range`, `energinya`, `energy`, `pikselnya`,
`pixel`, `maximumnya`, `maximumlah`, `minimumnya`, `minimumlah`, `countnya`, `countlah`,
`spreadnya`, `spreadlah` (lihat `scripts/benchmark_v04.sh` untuk expert yang diharapkan).

### 15.2 Verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`–`LULUS T15`, `VERIFIKASI LULUS` (tidak ada perubahan `src/`) |
| `bash scripts/benchmark_v04.sh` | tabel di atas; angka nyata dari keluaran skrip |
| `bash scripts/benchmark.sh` (v0.2) / `benchmark_v03.sh` | tidak diubah; regresi tetap 0 false acceptance |

### 15.3 Batasan

- Suite sintetis (LCG seed 20261226); alias diuji sesuai daftar 22 bentuk, bukan stemmer umum.
- Kalibrasi masih degenerate (semua prediksi benar pada margin 1 dan 2).
- Tidak menambah expert atau mengubah format `RB1W1`.

### Berikutnya

Berikutnya: **T17 — legacy `/v1/completions` + batas ukuran body + graceful shutdown**
(`POST /v1/completions` dengan `prompt`, batas body 1 MiB → 413 JSON, SIGTERM berhenti rapi;
tes `tests/accept/T17.sh`).
Alasan: klien OpenAI-compatible lama masih memanggil `/v1/completions`; batas body & shutdown
menambah ketahanan server yang sudah ada (`rb1 serve`).
Risiko: rendah–sedang — socket dan sinyal POSIX (`SIGTERM`) perlu penanganan agar loop accept
berhenti tanpa crash; tidak mengubah format model.
Butuh keputusan: tidak untuk T17; ya bila ingin menambah expert (> 6) / mengubah format `RB1W1`.

## 16. T17 — Legacy `/v1/completions`, batas body 1 MiB, graceful shutdown (2026-12-26)

Implementasi di `src/main.cpp` (commit `aa745a5`), tes `tests/accept/T17.sh`, laporan
`reports/RB1_SERVE_T17_V1.md`. Diverifikasi di Instabox `tesoci` (Linux x86_64, g++ 14.2.0,
CMake 3.31.6).

### 16.1 Cakupan

- `POST /v1/completions` (legacy) memetakan field `prompt` ke router/ask; respons
  `object: text_completion` dengan `choices[0].text` = `EXPERT=... RESULT=... ROUTER_MARGIN=...`
  atau `UNKNOWN`; tanpa prompt / prompt rusak → 400 JSON; tetap dilindungi `--api-key` untuk `/v1/*`.
- Batas body 1 MiB: `Content-Length` > 1 MiB → `413 Payload Too Large` JSON
  `{"error":{"message":"Request body exceeds 1 MiB","type":"invalid_request_error"}}`;
  pembacaan body > 1 MiB dihentikan.
- Graceful shutdown: `SIGTERM`/`SIGINT` via `sigaction` menghentikan loop accept (EINTR
  ditangani), listener ditutup, proses exit 0.
- Refactor: `format_answer` dipakai bersama chat dan completions.

### 16.2 Hasil verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`–`LULUS T15`, `LULUS T17`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **230.000 byte** (T15: 225.360 byte; +4.640 byte) |
| `POST /v1/completions` (`jumlahkan \| 2 3 9`) | `200`, `object=text_completion`, `text="EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"`, `finish_reason=stop` |
| `Content-Length: 2000000` | `413 Payload Too Large`, JSON `Request body exceeds 1 MiB` |
| `SIGTERM` | proses berhenti, `exit=0` |

`tests/accept/T17.sh`: completions valid, negasi → `UNKNOWN`, tanpa prompt → 400, prompt rusak
→ 400, header `Content-Length: 2000000` → 413 JSON (via `/dev/tcp`), `/health` tetap 200 setelah
413, `SIGTERM` berhenti exit 0, port tertutup setelah shutdown.

### 16.3 Batasan

- `/v1/completions` belum mendukung `stream` SSE (hanya `/v1/chat/completions`).
- Server single-threaded; belum ada chunked transfer encoding; belum diuji di Windows.

### Berikutnya

Berikutnya: **T18 — benchmark latency/throughput `rb1 serve` + laporan `reports/SERVE_BENCH_V1.md`**
(ukuran nyata: req/detik dan latensi p50/p95 untuk `GET /health`, `GET /v1/models`,
`POST /v1/chat/completions`, `POST /v1/completions`; tanpa mengubah format model).
Alasan: server kini punya `/health`, `/v1/models`, chat (JSON/SSE), dan legacy completions;
perlu angka latensi/throughput nyata untuk melaporkan kapabilitas `rb1 serve`.
Risiko: rendah–sedang — pengukuran pada vCPU bersama bisa bervariasi; laporkan rentang dan
metode pengukuran secara eksplisit (mis. `curl` loop / klien Python).
Butuh keputusan: tidak untuk T18; ya bila ingin menambah expert (> 6) / mengubah format `RB1W1`.

## 17. T18 — Benchmark latency/throughput `rb1 serve` (2026-12-26)

Skrip `scripts/benchmark_serve.sh` (commit `3c344c5`), laporan `reports/SERVE_BENCH_V1.md`.
Dijalankan di Instabox `tesoci` (Linux x86_64); tidak ada perubahan `src/` (biner 230.000 B).

### 17.1 Metode

Server `rb1 serve reports/local/models/upgraded.rbn --port 0`; klien `curl` berurutan,
koneksi baru tiap request, 3 warmup, N = 300 per endpoint. Latensi dari `%{time_total}` curl
(tidak termasuk spawn proses curl); throughput = N / waktu wall total.

### 17.2 Hasil (satu run representatif; angka pada vCPU bersama bervariasi antar-run)

| Endpoint | Request | N | p50 (ms) | p95 (ms) | avg (ms) | req/detik |
|---|---|---:|---:|---:|---:|---:|
| health | GET /health | 300 | 0,00 | 2,27 | 4,65 | 85,32 |
| models | GET /v1/models | 300 | 0,00 | 4,00 | 10,37 | 55,47 |
| chat | POST /v1/chat/completions | 300 | 0,00 | 20,00 | 3,56 | 86,31 |

Run sebelumnya dengan N=100: health 90,25 req/s (avg 3,04 ms), models 114,16 req/s (avg 0,95 ms),
chat 113,64 req/s (avg 1,80 ms). Variasi didominasi penjadwalan CPU vCPU bersama.

### 17.3 Verifikasi

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` (sebelum bench) | `LULUS T07`–`LULUS T15`, `LULUS T17`, `VERIFIKASI LULUS` |
| smoke check skrip | chat `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` (gagal → exit 1) |

### 17.4 Batasan

- Server single-threaded; klien berurutan, tanpa keep-alive; p50 tercetak 0,00 ms karena
  resolusi pembulatan (nilai < 5 µs terukur untuk koneksi loopback).
- Angka bukan promise performa; pengukuran pada vCPU bersama dan overhead curl.
- Tidak ada perubahan `src/`.

### Berikutnya

Berikutnya: **RB3 retrieval/indeks** (repo `red-bean-3`: indeks fakta/aturan + kueri, ukur
latensi/akurasi; lihat kolom RB3 di tabel matriks) — rencana M8 RB1 (T13–T18) sudah seluruhnya
selesai; 10+ keluarga expert menunggu keputusan owner tentang format `RB1W1`.
Alasan: seluruh backlog RB1 di Drive `PLAN_RB1.md` (T01–T18) sudah dicentang; langkah bernilai
berikutnya ada di generasi RB3 (retrieval/indeks) yang saat ini belum punya indeks.
Risiko: sedang — RB3 adalah repo terpisah (`tonhabits/red-bean-3`) dengan build sendiri; perlu
sesi/clone terpisah dan pembandingan baseline.
Butuh keputusan: ya — pilih RB3 retrieval vs menambah expert RB1 (> 6, butuh format `RB1W1` baru).

## 18. C04 — RB3 retrieval index v0 + planner + Datalog (2026-12-26/27, repo `red-bean-3`)

Lanjutan C04 (semua ter-merge di `red-bean-3`): PR #4 in-process & multi-token AND (20k fakta: 65.163 ns/query vs linear 812.326 ns, ~12,5×); PR #5 planner backward chaining + optimasi alokasi (ctest 9/9, evaluasi 15/15); PR #6 evaluasi planner end-to-end (20 blok, 15/15, avg 2,33 langkah); PR #7 planner via RetrievalIndex; PR #8 skala planner 30–100 orang (4.950/4.950 sukses, 33,67 langkah); PR #9 exact-atom fast-path (5,75× pada 100 orang); PR #10 CLI `query` (inference + plan + provenance); PR #11 evaluasi query data nyata 30 negara (30/30); PR #12 `reinforce` tulis balik fakta turunan (20→35 blok, 5→0 langkah); PR #13 variabel Datalog `?x` + unifikasi (ctest 10/10, rantai 10 node 45/45 path); PR #14 query goal bervariabel (`path:n0:?y` → 9 match). Bukti lengkap ada di `red-bean-3/reports/` (PLANNER_*, DATALOG_V1.md, QUERY_VARS_V1.md, REINFORCE_V1.md, EXACT_ATOM_INDEX_V1.md, QUERY_REALDATA_V1.md).

Dikerjakan di repo `tonhabits/red-bean-3` (PR #3, branch `loop/c04-retrieval-index`), karena arah
owner memilih C04 (RB3 retrieval/indeks). Berkas: `src/core/retrieval_index.hpp/.cpp`,
`tests/test_retrieval_index.cpp`, `src/main.cpp` (CLI `redbean retrieve`), `CMakeLists.txt`,
`scripts/retrieval_bench.sh`, `reports/RETRIEVAL_INDEX_V0.md`.

- Inverted index token → record (fact `RBFACT1` / rule `RBRULE1`; aturan mengindeks kesimpulan +
  premis); skor exact +1000, token cocok +10; urutan deterministik.
- Verifikasi di `tesoci` (g++ 14.2.0, Release, `-Wall -Wextra -Werror`): build 0 warning;
  `ctest` **8/8 lulus** (termasuk `test_retrieval_index`); `scripts/retrieval_bench.sh build/redbean`:
  `vault_blocks=60`, `queries=60 hits=60 hit_rate=1.0000`, `avg_query_ms=2.278`
  (30 negara→ibu kota, 60 blok, latensi per panggilan CLI termasuk startup).
- Batasan: indeks leksikal deterministik (belum semantik/embedding), dataset 60 blok; skala
  ribuan blok dan pengukuran in-process belum ada.

### Berikutnya

Berikutnya: **perluas C04 — retrieval in-process + skala ribuan blok + planner RB3** (ukur
latensi in-process, akurasi pada dataset lebih besar, lalu susun rencana planner di atas indeks).
Alasan: indeks baru berjalan lewat CLI; untuk menjadi bagian engine RB3, retrieval perlu bisa
dipanggil in-process dan diukur pada skala yang lebih besar.
Risiko: sedang — dataset & generator besar perlu waktu; belum ada keputusan area planner.
Butuh keputusan: tidak untuk benchmark in-process; ya untuk arah planner RB3 dan expert >6 RB1.

## 20. T19 — C01/C02: format `RB1W2` + 5 expert baru (2026-12-28)

Keputusan owner (auto-approve issue #13/#14): `RB1W2` (indeks 4 bit per sisi) dan
PRODUCT, MEAN, MEDIAN, GCD, LCM (total 11 expert).

- `src/main.cpp`: `EXPERT_COUNT=11`; `execute()` untuk PRODUCT (cek overflow), MEAN, MEDIAN,
  GCD, LCM (cek overflow); `save_packed` menulis `RB1W2` (4 bit/sisi, sentinel 15);
  `load_packed` menerima `RB1W1` (6 expert, 3 bit) dan `RB1W2`; `RbnReader`/`load_bytes`
  melaporkan `PROFILE=RB1W2 VERSION=2`.
- Berkas baru: `data/experts_v2_train.txt`, `data/experts_v2_validation.txt`,
  `tests/accept/T19.sh`, `reports/EXPERTS_V2_RB1W2_V1.md`; `tests/accept/T11.sh` dan
  `scripts/verify.sh` memperbarui harapan profil artefak baru ke `RB1W2` (kasus rusak `RB1W1`
  buatan tangan tetap diuji apa adanya).
- Verifikasi Instabox `tesoci` (g++ 14.2.0, CMake 3.31.6): `bash scripts/verify.sh` →
  `LULUS T07 T08 T11 T12 T13 T14 T15 T17`, `T19 OK`, `VERIFIKASI LULUS`; `ctest` 1/1.
  Eval hold-out 11 expert: `TOTAL=5 CORRECT=5 UNKNOWN=0 ACCURACY=1`, `TRAINING_CONVERGED 2 epochs`.
  `ask`: PRODUCT 60, MEAN 8, MEDIAN 4, GCD 4, LCM 24. Pack/unpack byte-identik; pack ulang
  identik; `RB1W1` lama tetap `VERSION=1` dan `ask` mengembalikan `EXPERT=SUM RESULT=9`.
  Ukuran: teks 248 B → `RB1W2` 75 B; upgrade 383 B → 113 B.
- Batasan: dataset sintetis kecil (10/5 contoh); MEAN/MEDIAN integer truncation; bukan bahasa umum.

## 21. T20 — C03: generator templat terstruktur (2026-12-28)

Keputusan owner (auto-approve issue #15): opsi 1 — templat deterministik, 0 parameter tambahan.

- `src/main.cpp`: `format_sentence()` untuk 11 expert; CLI `ask <model> <instruksi> <nilai>
  --sentence` mencetak `SENTENCE=...`; instruksi tak dikenal tetap `UNKNOWN`.
- Berkas baru: `tests/accept/T20.sh`, `reports/TEMPLATE_GENERATOR_V1.md`.
- Verifikasi Instabox `tesoci`: `bash scripts/verify.sh` → `LULUS T07 T08 T11 T12 T13 T14 T15
  T17 T19 T20`, `T20 OK`, `VERIFIKASI LULUS`; `ctest` 1/1; determinisme dua pemanggilan identik
  dan `UNKNOWN` untuk instruksi tak dikenal ikut diuji.
- Batasan: templat tetap (bukan generasi bebas), kosakata terbatas 11 expert, belum diekspos di
  `rb1 serve`.

## 22. Benchmark v0.5 — 11 expert, RB1W2, templat C03 (2026-12-28)

- Berkas baru: `scripts/benchmark_v05.sh`, `reports/BENCHMARK_V05.md`.
- Dataset sintetis deterministik: latih 2.088 baris (11 expert x 200, hasil unik per baris
  terhadap 11 expert), validasi internal 616 baris, hold-out 1.320 baris (seed 90210).
- Hasil nyata (Instabox `tesoci`): `TRAINING_CONVERGED 2 epochs`; hold-out 1.320/1.320 benar,
  `UNKNOWN=0`, `ACCURACY=1`; paritas pada model `RB1W2` 1.320/1.320; templat C03 11/11;
  instruksi tak dikenal → `UNKNOWN` 5/5; ukuran teks 350 B → biner 100 B.
- Catatan: dataset sintetis kecil dengan angka dibatasi untuk PRODUCT/LCM; bukan bukti bahasa
  umum atau AA/Epoch-style. Instruksi `jumlah kuadrat` diganti `energi` agar tidak berbagi fitur
  kata dengan `jumlahkan` (temuan: fitur kata bersama membuat training 11 kelas gagal konvergen).

## 23. Pemeriksaan kesiapan RB1 v1 (2026-12-28)

- Berkas: `reports/RB1_READINESS_V1.md`; basis `origin/main` `521868c`.
- Run ulang di Instabox `tesoci`: `verify.sh` → 1/1 ctest, `LULUS T07 T08 T11 T12 T13 T14 T15 T17
  T19 T20`, `VERIFIKASI LULUS`; `benchmark_v05.sh` → hold-out 1.320/1.320, `UNKNOWN=0`, RB1W2
  1.320/1.320, templat 11/11, teks 350 B → 100 B.
- Kesenjangan dicatat: belum ada benchmark AA/Epoch-style/data nyata; MEAN/MEDIAN truncation;
  templat hanya CLI; fitur kata bersama menghambat training 11 kelas. Bukan klaim clear tahap.

## 24. Benchmark v0.6 — generalisasi parafrase 11 expert (2026-12-28)

- Berkas baru: `scripts/benchmark_v06.sh`, `reports/BENCHMARK_V06.md`.
- Model dilatih hanya pada instruksi kanonik (seed sama dengan v0.5). Uji kategori baru (tidak ada
  di data latih), masing-masing 1.320 baris hold-out: `tolong <ins>`, `mohon <ins>`,
  `berapakah <ins>`, UPPERCASE, `<ins>!`, `<ins>lah` → semuanya **1.320/1.320** benar,
  `UNKNOWN=0`; probe kata tak dikenal 11/11 → `UNKNOWN`; templat C03 11/11.
- Batasan: parafrase masih sintetis (prefiks/imbuhan/case), bukan bahasa bebas atau data nyata;
  generalisasi ke kalimat bebas belum diuji.

## 25. T21 — C03 di `rb1 serve`: field `sentence` (2026-12-28)

- `src/main.cpp`: `format_sentence_field()` dipakai di respons `/v1/chat/completions` dan
  `/v1/completions`; nilai `UNKNOWN` untuk instruksi tak dikenal.
- Berkas baru: `tests/accept/T21.sh`; `reports/TEMPLATE_GENERATOR_V1.md` diperbarui.
- Verifikasi Instabox `tesoci`: `bash scripts/verify.sh` → 1/1 ctest, `LULUS T07 T08 T11 T12 T13
  T14 T15 T17 T19 T20 T21`, `VERIFIKASI LULUS`. T21 memeriksa `"sentence":"jumlah 2+3+9 adalah 14"`
  pada chat & completions dan `"sentence":"UNKNOWN"` untuk prompt negasi.
- Batasan: SSE streaming belum memuat field `sentence`.

## 26. T21 lanjutan — field `sentence` di SSE streaming (2026-12-28)

- `src/main.cpp`: chunk SSE terakhir `/v1/chat/completions` (`stream: true`) menyertakan field
  `"sentence"`; `tests/accept/T21.sh` menambah pemeriksaan SSE.
- Verifikasi Instabox `tesoci`: `bash scripts/verify.sh` → 1/1 ctest, `LULUS ... T21`,
  `VERIFIKASI LULUS`.
- Kesenjangan templat di HTTP kini tertutup (non-stream + stream).

## 27. Benchmark v0.7 — frasa bebas & kata fungsi (2026-12-28)

- Berkas baru: `scripts/benchmark_v07.sh`, `reports/BENCHMARK_V07.md`.
- Kategori uji baru (7 total termasuk holdout), masing-masing 1.320 baris: `<ins> dari`, `hitung
  <ins>`, `berapa <ins> dari`, `<ins> semua`, `nilai <ins>` → semuanya **1.320/1.320** benar,
  `UNKNOWN=0`; 11 kata tak dikenal → `UNKNOWN` 11/11.
- Temuan: kata fungsi tanpa bobot diabaikan router sehingga akurasi tidak turun, tetapi kata
  instruksi baru tetap ditolak total (kosakata tertutup) — generalisasi semantik belum ada.

## 28. Benchmark data nyata v1 — agregat jumlah baris berkas repo (2026-12-28)

- Berkas baru: `scripts/benchmark_realdata.sh`, `reports/BENCHMARK_REALDATA_V1.md`.
- Masukan nyata: jumlah baris 6 berkas repo (`src/main.cpp`, `data/train.txt`,
  `data/validation.txt`, `data/upgrade_train.txt`, `data/upgrade_validation.txt`, `data/aliases.txt`)
  = 11, 30, 18, 12, 20, 5244; ekspektasi dihitung terpisah dengan awk.
- Hasil (Instabox `tesoci`): SUM 5335, MIN 11, MAX 5244, COUNT 6, RANGE 5233, MEAN 889,
  MEDIAN 19 — **7/7 OK**; kalimat templat C03 ikut keluar.
- Batasan: data masukan nyata tetapi tugasnya 7 agregat sederhana; bukan benchmark bahasa/penalaran.

## 29. C05 — hasil negatif backoff trigram + revert (2026-12-28)

- Eksperimen (tanpa PR kode): inferensi memetakan token tak dikenal ke token terdekat dengan
  Jaccard trigram karakter (ambang 0.6). `verify.sh` → **GAGAL T15**: `banyaknye` diterima sebagai
  `EXPERT=COUNT`.
- Perubahan dibatalkan; `verify.sh` kembali `VERIFIKASI LULUS`. Laporan:
  `reports/C05_TRIGRAM_BACKOFF_NEGATIVE.md`.
- Keputusan: kosakata tertutup dipertahankan (opsi 3); generalisasi semantik dicatat sebagai batasan.

## 30. Pemeriksaan kesiapan RB1 v1 — pembaruan (2026-12-28)

- `reports/RB1_READINESS_V1.md` diperbarui: templat HTTP/SSE selesai, benchmark v0.6/v0.7 dan data
  nyata v1 tercatat, C05 ditolak berbasis bukti.
- Run ulang `tesoci`: `verify.sh` → `LULUS T07 T08 T11 T12 T13 T14 T15 T17 T19 T20 T21`,
  `VERIFIKASI LULUS`; v0.5/v0.6/v0.7 masing-masing 1.320/1.320; data nyata 7/7.
- Kesenjangan tersisa: kosakata tertutup, tanpa benchmark AA/Epoch-style, MEAN/MEDIAN truncation.

## 31. Benchmark data nyata eksternal v1 — populasi World Bank 2023 (2026-12-28)

- Berkas baru: `data/worldbank_population_2023.txt` (10 negara, World Bank API `SP.POP.TOTL`
  2023, lastupdated 2026-12-16), `scripts/benchmark_worldbank.sh`,
  `reports/BENCHMARK_WORLDBANK_V1.md`.
- Temuan batas: parser RB1 menolak nilai mentah > 1.000.000 (`RB1 ERROR: Input value outside
  supported range`), jadi nilai diskalakan ke juta jiwa (pembagian integer 10^6) dan didokumentasikan.
- Hasil (Instabox `tesoci`): SUM 4246, MIN 68, MAX 1438, COUNT 10, RANGE 1370, MEAN 424,
  MEDIAN 219 — **7/7 OK** terhadap ekspektasi awk terpisah.
- Batasan: tetap 7 agregat aritmetika; bukan AA/Epoch-style atau penalaran umum.

## 32. T22 — batas nilai 10^12 + guard overflow square sum (2026-12-28)

- `MAX_ABS_VALUE` dinaikkan dari 1.000.000 ke 10^12 sehingga data nyata (mis. populasi mentah
  World Bank) bisa diproses langsung; `SquareSum` kini memeriksa overflow (`Square sum overflow`)
  dan angka di atas 10^12 tetap ditolak.
- Berkas baru: `tests/accept/T22.sh`; `scripts/benchmark_worldbank.sh` diperbarui memakai nilai
  mentah (tanpa penskalaan).
- Hasil `tesoci`: T22 OK; worldbank 7/7 dengan nilai mentah (SUM 4.250.630.965, MAX 1.438.069.596,
  MEAN 425.063.096, MEDIAN 219.511.837); `verify.sh` → `VERIFIKASI LULUS` (1/1 ctest).

## 33. C06 — dokumentasi API RB1 + rencana RB2 (2026-12-28)

- Keputusan issue #35 (auto-approve opsi 1): dokumen saja, tanpa perubahan kode.
- Berkas baru: `docs/research/RB1_API_V1.md` (kontrak format, 11 expert, perintah CLI, HTTP, jaminan
  yang diuji), `docs/research/RB2_PLAN_V1.md` (pertanyaan owner, kandidat paket, prasyarat).
- Tidak ada kode yang diubah; `verify.sh` terakhir `VERIFIKASI LULUS`.

## 34. Pembaruan CLAIM_STATUS (2026-12-28)

- `docs/research/CLAIM_STATUS.md` diperbarui mengikuti kondisi terkini: 11 expert + `RB1W2`,
  templat C03 (kalimat tetap, bukan generasi bebas), kosakata tertutup (C05), dan angka benchmark
  v0.5–v0.7 + data repo + World Bank 10 negara. Klaim "kepintaran mutlak", "ultracode", dan
  benchmark AA/Epoch tetap BELUM/PARSIAL.

## 35. Benchmark tugas data nyata v1 — 70 agregat per negara (2026-12-28)

- Berkas baru: `data/worldbank_population_2019_2023.txt` (10 negara x 5 tahun, World Bank API
  `SP.POP.TOTL`, lastupdated 2026-12-16), `scripts/benchmark_worldbank_tasks.sh`,
  `reports/BENCHMARK_WORLDBANK_TASKS_V1.md`.
- Hasil (Instabox `tesoci`): **70/70** cocok (7 agregat x 10 negara) terhadap ekspektasi awk
  terpisah; SUM/MIN/MAX/COUNT/RANGE memakai model 6 expert, MEAN/MEDIAN model 5 expert baru.
- Batasan: tetap agregat aritmetika dari 7 expert, bukan penalaran/bahasa umum.

## 36. Pembaruan kesiapan RB1 — 70 tugas & batas 10^12 (2026-12-28)

- `reports/RB1_READINESS_V1.md` mencatat benchmark 70/70 agregat World Bank per negara dan
  kenaikan batas nilai 10^12 (T22). Kesenjangan yang tersisa tidak berubah: kosakata tertutup,
  belum ada AA/Epoch-style, MEAN/MEDIAN truncation.

## 37. C07 — pembekuan fitur RB1 (2026-12-28)

- Issue #40 (auto-approve opsi 1): tidak ada fitur baru; loop hanya menjaga verifikasi berkala dan
  menunggu arahan owner. Kesenjangan diterima sebagai batasan RB1 (kosakata tertutup, tanpa
  AA/Epoch-style, MEAN/MEDIAN truncation, tanpa desimal).

## 38. T23 — expert v3: MODE, DIFF, PERCENT, RANK + RB1W2 15 expert (2026-12-28)

- Empat expert deterministik baru: `MODE` (modus; 0 bila seri), `DIFF` (nilai pertama − kedua),
  `PERCENT` (persentase nilai pertama terhadap kedua, pembulatan integer), `RANK` (peringkat
  0-based menaik nilai pertama). Total 15 expert = batas indeks 4-bit `RB1W2`.
- `RB1W2` pembaca menerima 6–15 expert; model 11 expert lama tetap terbaca. `RB1W1` legacy tetap.
- Berkas baru: `data/experts_v3_train.txt`, `data/experts_v3_validation.txt`,
  `tests/accept/T23.sh`, `reports/EXPERTS_V3_RB1W2_V1.md`; alias `persentase`/`prosentase`.
- Hasil (Instabox `tesoci`): T23 OK; validasi 19/19; teks 471 B → `RB1W2` 135 B; `verify.sh`
  → `VERIFIKASI LULUS`; benchmark v0.5/v0.6/v0.7 tetap 1.320/1.320 per kategori.

## 39. T24 — format keluaran desimal `--decimals N` (2026-12-28)

- Opsi `--decimals N` (0–6) pada `ask`, `stream`, `core`, dan `serve`; body HTTP boleh memuat
  `"decimals": N` untuk menimpa default server. Default 0 mempertahankan perilaku integer lama.
- `MEAN`/`MEDIAN` dihitung pada skala `10^N` dengan pembulatan setengah menjauhi nol; expert lain
  diformat dengan N digit nol; kalimat templat memakai teks hasil yang sama; overflow ditolak.
- Berkas baru: `tests/accept/T24.sh`, `reports/DECIMALS_V1.md`.
- Hasil (Instabox `tesoci`): T24 OK; `verify.sh` → `VERIFIKASI LULUS`; `selftest` lulus.

## 40. Benchmark tugas data nyata v2 — 110 tugas per negara (2026-12-28)

- Berkas baru: `scripts/benchmark_worldbank_tasks_v2.sh`,
  `reports/BENCHMARK_WORLDBANK_TASKS_V2.md`; memakai model v3 (15 expert).
- Cakupan: 10 negara × 11 tugas = 110 tugas — 7 agregat lama + `DIFF` (populasi 2023 − 2019),
  `PERCENT` (populasi 2023 terhadap 2019), `MODE` (0 karena 5 tahun berbeda), `RANK`
  (peringkat 0-based populasi 2023 antar 10 negara).
- Hasil (Instabox `tesoci`): **110/110** cocok terhadap ekspektasi awk terpisah.

## 41. Rilis v0.2.0 — Fifteen Experts (2026-12-28)

- Artefak: `releases/v0.2.0/rb1-v0.2.0-experts15.rbn` (471 B), `rb1-v0.2.0-experts15.rbn1`
  (135 B), `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`, `README.md`.
- Isi: 15 expert, `RB1W2` 15 expert, server HTTP/SSE, templat C03, keluaran desimal, batas 10^12,
  benchmark v0.5–v0.7 + World Bank 110/110.
- Versi CMake/biner dinaikkan ke 0.2.0; `scripts/report.sh` diperbarui memuat model 15 expert.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T24); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.2.0` diterbitkan.

## 42. Benchmark serve v2 — model 15 expert v0.2.0 (2026-12-28)

- `scripts/benchmark_serve.sh` diperbarui: default model `releases/v0.2.0/rb1-v0.2.0-experts15.rbn`,
  default laporan `reports/SERVE_BENCH_V2.md`, judul v2.
- Hasil (Instabox `tesoci`, 300 request berurutan per endpoint, curl koneksi baru):
  health 149,66 req/s (p50 0,26 ms, p95 1,15 ms), models 136,28 req/s (p50 0,28 ms),
  chat 159,15 req/s (p50 0,31 ms, p95 1,08 ms).
- Catatan: latensi termasuk overhead curl/koneksi TCP lokal; server single-threaded.

## 43. Dashboard default REDB-3 + spesifikasi OpenAPI (2026-12-28)

- `dashboard/index.html`: default thread ID diperbarui ke REDB-3 (`jam_01MARCT4M9D01E6C1VG9XXJH3F`),
  jadwal automation `*/30 * * * *`, status rilis v0.2.0/15 expert; `dashboard/README.md` ikut
  diperbarui.
- Berkas baru: `docs/research/RB1_OPENAPI.yaml` (OpenAPI 3.0.3 untuk `/health`, `/v1/models`,
  `/v1/chat/completions`, `/v1/completions`, termasuk `decimals`, `sentence`, SSE, error 400/401/413);
  tervalidasi parse YAML (4 path, 7 schema).
- `docs/research/RB1_API_V1.md` menautkan OpenAPI dan mencatat basis rilis v0.2.0.

## 44. Benchmark PDB per kapita World Bank — 110 tugas (2026-12-28)

- Berkas baru: `data/worldbank_gdp_per_capita_2019_2023.txt` (10 negara × 5 tahun, World Bank API
  `NY.GDP.PCAP.CD`, lastupdated 2026-12-16, dibulatkan ke dolar AS terdekat),
  `scripts/benchmark_worldbank_gdp_tasks.sh`, `reports/BENCHMARK_WORLDBANK_GDP_TASKS_V1.md`.
- Cakupan: 10 negara × 11 tugas = 110 tugas (7 agregat + DIFF, PERCENT, MODE, RANK) memakai model v3.
- Hasil (Instabox `tesoci`): **110/110** cocok terhadap ekspektasi awk terpisah.

## 45. T25 — parsing masukan desimal fixed-point (2026-12-28)

- Dengan `--decimals N` (1–6), masukan boleh memakai titik desimal (mis. `1.5 2.5`) di CLI
  `ask`/`stream`/`core` dan HTTP/SSE (prompt dengan/tanpa bar, override field `decimals`).
- Nilai diparse ke skala `10^N` dengan batas `|v| <= 10^12 / 10^N`; MEAN/MEDIAN dibulatkan
  setengah menjauhi nol; PRODUCT/SQUARE_SUM dihitung pada skala `10^(2N)` lalu dibulatkan;
  COUNT/PERCENT/RANK diskalakan; kalimat templat menampilkan nilai asli yang dirapikan.
- Tanpa titik desimal, perilaku integer lama tidak berubah. Error domain: butuh `--decimals >= 1`,
  digit berlebih, angka tidak valid, di luar batas.
- Berkas baru: `tests/accept/T25.sh`, `reports/DECIMAL_INPUT_V1.md`.
- Hasil (Instabox `tesoci`): T25 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 46. Benchmark PDB per kapita 2 desimal — 110 tugas (2026-12-28)

- Berkas baru: `data/worldbank_gdp_per_capita_2019_2023_2dp.txt` (nilai 2 desimal),
  `scripts/benchmark_worldbank_gdp_decimal_tasks.sh`,
  `reports/BENCHMARK_WORLDBANK_GDP_DECIMAL_V1.md`.
- 10 negara × 11 tugas = 110 tugas dijalankan dengan `--decimals 2` (parsing masukan desimal
  fixed-point); ekspektasi dihitung terpisah dengan awk pada skala 100.
- Hasil (Instabox `tesoci`): **110/110** cocok (mis. MEAN Brazil 8747.10, DIFF 1347.76,
  PERCENT 115.00, RANK 3.00).

## 47. Rilis v0.3.0 — Decimal Input & Real Data (2026-12-28)

- Artefak: `releases/v0.3.0/rb1-v0.3.0-experts15.rbn` (471 B), `rb1-v0.3.0-experts15.rbn1`
  (135 B), `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`, `README.md`.
- Isi: parsing masukan desimal fixed-point (T25), benchmark PDB per kapita integer 110/110 dan
  2 desimal 110/110, benchmark serve v2, OpenAPI 3.0, dashboard default REDB-3.
- Bobot model identik byte-per-byte dengan v0.2.0; versi CMake/biner dinaikkan ke 0.3.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T25); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.3.0` diterbitkan.

## 48. T26 — pencocokan fuzzy opt-in (2026-12-28)

- Opsi `--fuzzy` pada `ask`/`stream`/`serve` dan field JSON `"fuzzy": true|false`; default tetap
  kosakata tertutup sehingga T15 tetap lulus.
- Token tak dikenal dicocokkan ke token bobot/alias dengan kemiripan
  `1 - jarak_Levenshtein / panjang_maks` (skala 0–10000); dipetakan hanya bila skor `>= 7500`
  dan tunggal. Negasi, konflik, dan kata asing tetap `UNKNOWN`; sinonim (`tambah`) tetap `UNKNOWN`.
- Berkas baru: `tests/accept/T26.sh`, `reports/FUZZY_V1.md`.
- Hasil (Instabox `tesoci`): T26 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 49. Rilis v0.4.0 — Fuzzy Opt-in (2026-12-28)

- Artefak: `releases/v0.4.0/rb1-v0.4.0-experts15.rbn` (471 B), `rb1-v0.4.0-experts15.rbn1`
  (135 B), `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`, `README.md`.
- Isi: pencocokan fuzzy opt-in `--fuzzy` / field JSON `fuzzy` (T26), default tetap kosakata
  tertutup (T15 lulus), biner 280.520 B.
- Bobot model identik byte-per-byte dengan v0.2.0/v0.3.0; versi CMake/biner dinaikkan ke 0.4.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T26); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.4.0` diterbitkan.

## 50. Benchmark fuzzy v1 (2026-12-28)

- Skrip: `scripts/benchmark_fuzzy.sh`; laporan: `reports/BENCHMARK_FUZZY_V1.md`.
- Hasil (Instabox `tesoci`, model 15 expert deterministik): 15/15 typo dikoreksi dengan
  `--fuzzy`; 15/15 typo ditolak default; 10/10 negatif/konflik/sinonim/kata asing ditolak
  dengan `--fuzzy` (0 false accept); 15/15 instruksi kanonik tetap benar tanpa `--fuzzy`.

## 51. T27 — sinonim terkurasi opt-in (2026-12-28)

- Opsi `--synonyms` pada `ask`/`stream`/`serve` dan field JSON `"synonyms": true|false`; default
  tetap kosakata tertutup sehingga T15 tetap lulus.
- Tabel `data/synonyms.txt` (format `sinonim = kanonik`) memetakan 15 sinonim inti + imbuhan
  (mis. `tambah`, `max`, `kurang`, `frekuensi`, `rank`); bisa digabung `--fuzzy`.
- Negasi, konflik, dan kata tak dikenal/tak dipetakan tetap `UNKNOWN`.
- Berkas baru: `tests/accept/T27.sh`, `data/synonyms.txt`, `reports/SYNONYMS_V1.md`.
- Hasil (Instabox `tesoci`): T27 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 52. Rilis v0.5.0 — Fuzzy + Synonyms Opt-in (2026-12-28)

- Artefak: `releases/v0.5.0/rb1-v0.5.0-experts15.rbn` (471 B), `rb1-v0.5.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`,
  `SHA256SUMS`, `README.md`.
- Isi: sinonim terkurasi opt-in `--synonyms` / field JSON `synonyms` (T27), benchmark fuzzy v1,
  default tetap kosakata tertutup (T15 lulus), biner 289.304 B.
- Bobot model identik byte-per-byte dengan v0.2.0/v0.3.0/v0.4.0; versi CMake/biner dinaikkan ke 0.5.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T27); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.5.0` diterbitkan.

## 53. Benchmark sinonim v1 (2026-12-28)

- Skrip: `scripts/benchmark_synonyms.sh`; laporan: `reports/BENCHMARK_SYNONYMS_V1.md`.
- Hasil (Instabox `tesoci`, model 15 expert deterministik): 15/15 sinonim dipetakan dengan
  `--synonyms`; 15/15 ditolak default; 12/12 sinonim berimbuhan dipetakan; 7/7
  negatif/konflik/kata asing ditolak (0 false accept); 15/15 instruksi kanonik tetap benar.

## 54. T28 — perintah explain (2026-12-28)

- Perintah `rb1 explain <model.rbn> <instruksi> [--fuzzy] [--synonyms]` menampilkan
  `TOKEN`/`NORMALIZED`/`FEATURE`, `FEATURES`, `SCORES` 15 expert, dan `EXPERT`/`MARGIN`/`KNOWN`.
- Default tetap kosakata tertutup; `--synonyms` dan `--fuzzy` menampilkan fitur hasil pemetaan;
  negasi/konflik tetap `KNOWN=0`; opsi tidak dikenal ditolak.
- Berkas baru: `tests/accept/T28.sh`, `reports/EXPLAIN_V1.md`.
- Hasil (Instabox `tesoci`): T28 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 55. Rilis v0.6.0 — Explain + Benchmarks (2026-12-28)

- Artefak: `releases/v0.6.0/rb1-v0.6.0-experts15.rbn` (471 B), `rb1-v0.6.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`,
  `SHA256SUMS`, `README.md`.
- Isi: perintah `rb1 explain` (T28), benchmark fuzzy v1 & sinonim v1, default tetap kosakata
  tertutup (T15 lulus), biner 293.784 B.
- Bobot model identik byte-per-byte dengan v0.2.0–v0.5.0; versi CMake/biner dinaikkan ke 0.6.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T28); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.6.0` diterbitkan.

## 56. T29 — mode batch JSONL (2026-12-28)

- Perintah `rb1 batch <model.rbn> [--decimals N] [--fuzzy] [--synonyms]` membaca baris
  `instruksi | nilai` dari stdin dan menulis JSONL (`answer`, `sentence`, `expert`, `result`,
  `margin`, `known`; `{"error":"..."}` untuk baris gagal).
- Default tetap kosakata tertutup; `--synonyms`/`--fuzzy`/`--decimals` bekerja seperti CLI lain.
- Berkas baru: `tests/accept/T29.sh`, `reports/BATCH_V1.md`.
- Hasil (Instabox `tesoci`): T29 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 57. Rilis v0.7.0 — Batch JSONL + Explain (2026-12-28)

- Artefak: `releases/v0.7.0/rb1-v0.7.0-experts15.rbn` (471 B), `rb1-v0.7.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`,
  `SHA256SUMS`, `README.md`.
- Isi: mode batch JSONL `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy v1 & sinonim v1,
  default tetap kosakata tertutup (T15 lulus), biner 297.880 B.
- Bobot model identik byte-per-byte dengan v0.2.0–v0.6.0; versi CMake/biner dinaikkan ke 0.7.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T29); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.7.0` diterbitkan.

## 58. T30 — endpoint HTTP explain (2026-12-28)

- Endpoint `POST /v1/explain` pada `rb1 serve`: body `prompt` (format `instruksi | nilai`) plus
  `fuzzy`/`synonyms` opsional; respons `tokens`, `features`, `scores` 15 expert, `expert`,
  `margin`, `known`.
- Default server `--synonyms`/`--fuzzy` dihormati; override per request bekerja; prompt tidak
  valid/hilang → `400`; negasi/konflik → `known:false`.
- Berkas baru: `tests/accept/T30.sh`, `reports/EXPLAIN_HTTP_V1.md`; OpenAPI path `/v1/explain`
  dan schema `ExplainRequest`/`ExplainToken`/`ExplainResponse`.
- Hasil (Instabox `tesoci`): T30 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 59. T31 — opsi opt-in pada image (2026-12-28)

- `rb1 image <model> <instruksi> <pbm> [--fuzzy] [--synonyms]`; default tetap kosakata tertutup.
- `--fuzzy` mengoreksi typo, `--synonyms` memetakan sinonim + imbuhan, keduanya bisa digabung;
  negasi tetap `UNKNOWN`; opsi tidak dikenal ditolak.
- Berkas baru: `tests/accept/T31.sh`, `reports/IMAGE_OPT_IN_V1.md`.
- Hasil (Instabox `tesoci`): T31 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 60. Rilis v0.8.0 — HTTP Explain + Image Opt-in (2026-12-28)

- Artefak: `releases/v0.8.0/rb1-v0.8.0-experts15.rbn` (471 B), `rb1-v0.8.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`,
  `SHA256SUMS`, `README.md`.
- Isi: endpoint `POST /v1/explain` (T30), opsi `--fuzzy`/`--synonyms` pada `rb1 image` (T31),
  `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy & sinonim, default tetap kosakata
  tertutup (T15 lulus), biner 302.416 B.
- Bobot model identik byte-per-byte dengan v0.2.0–v0.7.0; versi CMake/biner dinaikkan ke 0.8.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T31); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.8.0` diterbitkan.

## 61. T32 — opsi opt-in pada eval (2026-12-28)

- `rb1 eval <model> <dataset> [--fuzzy] [--synonyms]`; default tetap kosakata tertutup.
- Dataset uji 4 baris: default `CORRECT=0 UNKNOWN=4`; `--fuzzy` `CORRECT=2 UNKNOWN=2`;
  `--synonyms` `CORRECT=2 UNKNOWN=2`; kombinasi `CORRECT=4 UNKNOWN=0`; dataset kanonik
  `experts_v3_validation.txt` dengan opt-in tetap `CORRECT=19 UNKNOWN=0`.
- Berkas baru: `tests/accept/T32.sh`, `reports/EVAL_OPT_IN_V1.md`.
- Hasil (Instabox `tesoci`): T32 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 62. Rilis v0.9.0 — Eval Opt-in (2026-12-28)

- Artefak: `releases/v0.9.0/rb1-v0.9.0-experts15.rbn` (471 B), `rb1-v0.9.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, model card, laporan, checksum.
- Mencakup opsi `--fuzzy`/`--synonyms` pada `rb1 eval` (T32), `POST /v1/explain` (T30),
  `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29), `rb1 explain` (T28), default tetap
  kosakata tertutup (T15 lulus).
- Bobot model identik byte-per-byte dengan v0.2.0–v0.8.0; versi CMake/biner dinaikkan ke 0.9.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T32); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.9.0` diterbitkan.

## 63. T33 — keluaran JSON pada eval (2026-12-28)

- `rb1 eval <model> <dataset> [--fuzzy] [--synonyms] [--json]`; tanpa `--json` keluaran teks lama.
- JSON satu baris: `total`, `correct`, `incorrect`, `unknown`, `accuracy`, `coverage`, `fuzzy`, `synonyms`.
- Dataset uji 4 baris: default `total=4 correct=0 unknown=4`; `--fuzzy` `correct=2 unknown=2`;
  `--synonyms` `correct=2 unknown=2`; kombinasi `correct=4 unknown=0`; kanonik `19/19`.
- Berkas baru: `tests/accept/T33.sh`, `reports/EVAL_JSON_V1.md`.
- Hasil (Instabox `tesoci`): T33 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 64. Rilis v0.10.0 — Eval JSON (2026-12-28)

- Artefak: `releases/v0.10.0/rb1-v0.10.0-experts15.rbn` (471 B), `rb1-v0.10.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, model card, laporan, checksum.
- Mencakup opsi `--json` pada `rb1 eval` (T33), eval opt-in (T32), `POST /v1/explain` (T30),
  `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29), `rb1 explain` (T28), default tetap
  kosakata tertutup (T15 lulus).
- Bobot model identik byte-per-byte dengan v0.2.0–v0.9.0; versi CMake/biner dinaikkan ke 0.10.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T33); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.10.0` diterbitkan.

## 65. T34 — keluaran JSON pada explain (2026-12-28)

- `rb1 explain <model> <instruksi> [--fuzzy] [--synonyms] [--json]`; tanpa `--json` keluaran teks lama.
- JSON: `tokens`, `features`, `scores`, `expert`, `margin`, `known`; satu implementasi bersama dengan
  `POST /v1/explain`.
- Bukti: `--synonyms` (`tambah` → SUM), `--fuzzy` (`jumlahan` → SUM), default tertutup UNKNOWN,
  negasi UNKNOWN, opsi asing ditolak, paritas byte-per-byte CLI JSON vs HTTP.
- Berkas baru: `tests/accept/T34.sh`, `reports/EXPLAIN_JSON_V1.md`.
- Hasil (Instabox `tesoci`): T34 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 66. Rilis v0.11.0 — Explain JSON (2026-12-28)

- Artefak: `releases/v0.11.0/rb1-v0.11.0-experts15.rbn` (471 B), `rb1-v0.11.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, model card, laporan, checksum.
- Mencakup opsi `--json` pada `rb1 explain` (T34), eval JSON (T33), eval opt-in (T32),
  `POST /v1/explain` (T30), `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29),
  `rb1 explain` (T28), default tetap kosakata tertutup (T15 lulus).
- Bobot model identik byte-per-byte dengan v0.2.0–v0.10.0; versi CMake/biner dinaikkan ke 0.11.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T34); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.11.0` diterbitkan.

## 67. T35 — keluaran JSON pada ask (2026-12-28)

- `rb1 ask <model> <instruksi> <nilai> [--sentence] [--decimals N] [--fuzzy] [--synonyms] [--json]`.
- JSON: `answer`, `sentence`, `expert`, `result`, `margin`, `known`; satu implementasi bersama
  `answer_json` dengan `rb1 batch`.
- Bukti: known (`jumlahkan` → SUM 14), `--synonyms` (`tambah` → SUM), default tertutup UNKNOWN,
  `--fuzzy` (`jumlahan` → SUM), `--decimals 2` (`mean` → 1.50), paritas dengan `batch`, opsi asing ditolak.
- Berkas baru: `tests/accept/T35.sh`, `reports/ASK_JSON_V1.md`.
- Hasil (Instabox `tesoci`): T35 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 68. Rilis v0.12.0 — Ask JSON (2026-12-28)

- Artefak: `releases/v0.12.0/rb1-v0.12.0-experts15.rbn` (471 B), `rb1-v0.12.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, model card, laporan, checksum.
- Mencakup opsi `--json` pada `rb1 ask` (T35), explain JSON (T34), eval JSON (T33), eval opt-in
  (T32), `POST /v1/explain` (T30), `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29),
  `rb1 explain` (T28), default tetap kosakata tertutup (T15 lulus).
- Bobot model identik byte-per-byte dengan v0.2.0–v0.11.0; versi CMake/biner dinaikkan ke 0.12.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T35); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.12.0` diterbitkan.

## 69. T36 — keluaran JSON pada image (2026-12-28)

- `rb1 image <model> <instruksi> <image.pbm> [--fuzzy] [--synonyms] [--json]`.
- JSON: `answer`, `sentence`, `expert`, `result`, `margin`, `known`; satu implementasi bersama
  `answer_json` dengan `ask`/`batch`.
- Bukti: known (`jumlahkan` → SUM 13), default tertutup UNKNOWN, `--synonyms` (`tambah` → SUM),
  `--fuzzy` (`jumlahan` → SUM), paritas dengan `ask` untuk nilai baris PBM, opsi asing ditolak.
- Berkas baru: `tests/accept/T36.sh`, `reports/IMAGE_JSON_V1.md`.
- Hasil (Instabox `tesoci`): T36 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 70. Rilis v0.13.0 — Image JSON (2026-12-28)

- Artefak: `releases/v0.13.0/rb1-v0.13.0-experts15.rbn` (471 B), `rb1-v0.13.0-experts15.rbn1`
  (135 B), `data/aliases.txt`, `data/synonyms.txt`, model card, laporan, checksum.
- Mencakup opsi `--json` pada `rb1 image` (T36), ask JSON (T35), explain JSON (T34), eval JSON
  (T33), eval opt-in (T32), `POST /v1/explain` (T30), `rb1 image --fuzzy/--synonyms` (T31),
  `rb1 batch` (T29), `rb1 explain` (T28), default tetap kosakata tertutup (T15 lulus).
- Bobot model identik byte-per-byte dengan v0.2.0–v0.12.0; versi CMake/biner dinaikkan ke 0.13.0.
- Verifikasi: `verify.sh` → `VERIFIKASI LULUS` (T07–T36); `sha256sum -c SHA256SUMS` OK;
  GitHub Release `v0.13.0` diterbitkan.

## 71. T37 — endpoint HTTP GET /v1/version (2026-12-28)

- `GET /v1/version` → `version`, `profiles`, `experts`, `runtime`; mengikuti aturan `--api-key`.
- Versi diambil dari definisi compile `RB1_VERSION` (CMake `PROJECT_VERSION`), sama dengan
  keluaran `rb1 version`.
- Bukti: field JSON lengkap, paritas versi dengan `rb1 version`, tanpa key 401, dengan key 200.
- Berkas baru: `tests/accept/T37.sh`, `reports/VERSION_HTTP_V1.md`; OpenAPI diperbarui.
- Hasil (Instabox `tesoci`): T37 OK; `verify.sh` → `VERIFIKASI LULUS`.

## 72. T38 — opsi `--sentence` dan `--json` pada `rb1 stream` (2026-12-28)

- `src/main.cpp`: helper `infer_input_sentence()`; `stream` menerima `--sentence` (menempel di baris
  jawaban) dan `--json` (format sama dengan `ask --json`, error menjadi `{"error":...}`).
  `usage` diperbarui.
- Berkas baru: `tests/accept/T38.sh`, `reports/STREAM_OPTIONS_V1.md`.
- Bukti (Instabox `tesoci`): `T38 OK`; `verify.sh` → `VERIFIKASI LULUS` (termasuk T38); ctest 1/1.

## 73. Rilis v0.14.0 — Stream JSON + HTTP Version (2026-12-28)

- Versi 0.14.0 di `CMakeLists.txt`, `src/main.cpp` (`RB1_VERSION`), `scripts/report.sh`,
  `docs/research/RB1_OPENAPI.yaml`; artefak di `releases/v0.14.0/` (model 471 B / 135 B identik
  byte dengan v0.13.0, `data/aliases.txt`, `data/synonyms.txt`, `RB1_MODEL_CARD.md`,
  `RB1_REPORT.md`, `README.md`, `SHA256SUMS`).
- Isi: T37 (`GET /v1/version`) dan T38 (`stream --sentence/--json`).
- Bukti (Instabox `tesoci`): `verify.sh` → `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `rb1 version` = 0.14.0; biner 307.040 B.

## 74. Benchmark throughput `rb1 stream` v1 (2026-12-28)

- Berkas baru: `scripts/benchmark_stream.sh`, `reports/STREAM_BENCH_V1.md`.
- Input: 70.000 baris nyata (5 agregat x 10 negara World Bank 2019-2023, diulang 1400x);
  model rilis v0.14.0; 3 run per mode, diambil waktu tercepat.
- Hasil (Instabox `tesoci`): plain 524.144,57 baris/dtk (133,6 ms), `--sentence` 357.115,24
  baris/dtk (196,0 ms), `--json` 255.141,25 baris/dtk (274,4 ms).
- Catatan: satu proses single-run tercepat, indikasi biaya opsi; bukan benchmark lintas sistem.

## 75. Perbaikan dokumen rilis v0.14.0 (2026-12-28)

- Temuan verifikasi REDB-14 (issue OPE-1 / komentar PR #80): judul & sitasi README v0.14.0 masih
  "Image JSON", kompatibilitas bobot tertulis v0.2.0–v0.12.0, T07–T36, bagian contoh stream yatim;
  model card masih "Image JSON", Binary Size 306.752 B, bobot self-referential, T07–T31.
- Diperbaiki: README v0.14.0 (judul "Stream JSON + HTTP Version", kompatibilitas bobot
  v0.2.0–v0.13.0, T07–T38, contoh stream/version masuk blok Cara pakai), model card (judul,
  Binary Size 307.040 B, T07–T38), SHA256SUMS dibuat ulang (`sha256sum -c` OK).
- Aset GitHub Release v0.14.0 dilengkapi agar setara rilis sebelumnya.

## 76. T39 — endpoint HTTP `GET /v1/experts` (2026-12-28)

- `GET /v1/experts` → `{"experts":[...],"count":15}` dengan urutan tetap; menghormati `--api-key`.
- Berkas baru: `tests/accept/T39.sh`; `docs/research/RB1_OPENAPI.yaml` diperbarui.
- Verifikasi (Instabox `tesoci`): `T39 OK`; `verify.sh` → `VERIFIKASI LULUS` (termasuk T39); ctest 1/1.

## 77. T40 — manifest JSON pada inspect/rbn (2026-12-28)

- `print_manifest_json()`: `inspect`/`rbn` menerima `--json` (model router dan vault RBN3CORE).
- Berkas baru: `tests/accept/T40.sh`, `reports/INSPECT_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T40 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 78. Pembaruan kesiapan RB1 untuk v0.14.0 (2026-12-28)

- `reports/RB1_READINESS_V1.md` diperbarui: 15 expert, desimal, fuzzy/synonyms opt-in, seluruh
  permukaan JSON, HTTP `/v1/version` + `/v1/experts`, OpenAPI 0.14.0.
- Run ulang `tesoci`: `verify.sh` `LULUS T07–T40`, `VERIFIKASI LULUS`; v0.5 1.320/1.320; v0.6
  1.320/1.320; data repo 7/7; World Bank per negara 70/70.

## 79. Rilis v0.15.0 — Experts + Inspect JSON (2026-12-28)

- Versi 0.15.0 di CMakeLists, `src/main.cpp`, `scripts/report.sh`, OpenAPI; artefak
  `releases/v0.15.0/` (model 471 B / 135 B identik byte dengan v0.14.0, data, model card,
  laporan, README, SHA256SUMS).
- Isi: T39 (`GET /v1/experts`), T40 (`inspect`/`rbn --json`).
- Bukti (Instabox `tesoci`): `verify.sh` → `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `rb1 version` 0.15.0; biner 311.384 B.

## 80. OPE-2 — serialisasi verify.sh dengan flock (2026-12-28)

- Temuan: verify manual dan autoloop Instabox sama-sama `rm -rf build` sehingga run 03:05 gagal
  (`opening dependency file ... main.cpp.o.d`).
- Perbaikan: `scripts/verify.sh` mengambil lock `flock` pada `/tmp/rb1-verify.lock` (keluar dengan
  aman bila `flock` tidak tersedia).
- Bukti (Instabox `tesoci`): verify dengan lock → `VERIFIKASI LULUS`; 1/1 ctest.

## 81. OPE-3 — kebocoran server T14 & pewarisan fd lock (2026-12-28)

- Temuan REDB-14: `PORT=$(start_server ...)` di T14 menghilangkan PID dari array `PIDS` sehingga
  proses `rb1 serve` bocor dan mewarisi fd 9 lock verify → lock tertahan.
- Perbaikan: `start_server` di T14 menyimpan hasil di variabel global `SERVER_PORT` (tidak lagi
  command substitution); `verify.sh` menjalankan tiap tes dengan `9>&-` agar fd lock tidak diwarisi.
- Bukti (Instabox `tesoci`): `verify.sh` → `VERIFIKASI LULUS`; `pgrep -f "rb1 serve --port 0"`
  tidak menemukan proses bocor.

## 82. T41 — `rb1 version --json` (2026-12-28)

- `version` menerima `--json` (field sama dengan `GET /v1/version`).
- Berkas baru: `tests/accept/T41.sh`, `reports/VERSION_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T41 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 83. OPE-4 — dokumentasi `version --json` (2026-12-28)

- Temuan verifier REDB-14: `docs/research/RB1_API_V1.md` dan README belum menyebut `version --json`.
- Perbaikan: baris CLI API kini `version [--json]`; README mendapat baris tabel "Version JSON" dan tautan `reports/VERSION_JSON_V1.md`.
- Verifikasi: `bash scripts/verify.sh` → `VERIFIKASI LULUS` (kode tidak berubah, hanya dokumentasi).

## 84. T42 — Keep-alive HTTP/1.1 `serve` (2026-12-28)

- `serve` mempertahankan socket untuk request berikutnya bila `Connection: keep-alive` (HTTP/1.1);
  HTTP/1.0 dan respons SSE tetap `close`.
- Berkas baru: `tests/accept/T42.sh`, `reports/KEEPALIVE_V1.md`.
- Bukti (Instabox `tesoci`): `T42 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 85. T43 — Benchmark keep-alive serve v1 (2026-12-28)

- `scripts/benchmark_keepalive.sh`: 2000 `GET /v1/version`, best of 3 run, mode keep-alive vs koneksi baru.
- Hasil (loopback, `build/rb1` 311.544 B, model v0.15.0 471 B): keep-alive 104.926,92 req/s (0,0095 ms/request);
  koneksi baru per request 40.362,36 req/s (0,0248 ms/request); rasio 2,60x.
- Laporan: `reports/KEEPALIVE_BENCH_V1.md`.

## 86. T44 — Batas koneksi keep-alive `serve` (2026-12-28)

- `serve` menerima `--idle-timeout N` (1..3600, default 30) dan `--max-requests N` (1..1000000, default 100).
- Berkas baru: `tests/accept/T44.sh`, `reports/SERVE_LIMITS_V1.md`.
- Bukti (Instabox `tesoci`): `T44 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 87. Rilis v0.16.0 "Keep-Alive Serve" (2026-12-28)

- Versi: `CMakeLists.txt` 0.16.0, `docs/research/RB1_OPENAPI.yaml` 0.16.0, `scripts/report.sh` header 0.16.0.
- Fitur dalam rilis: `version --json` (T41), keep-alive HTTP/1.1 (T42), benchmark keep-alive 2,60x (T43), batas `--idle-timeout`/`--max-requests` (T44).
- Aset `releases/v0.16.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.15.0), `data/aliases.txt`, `data/synonyms.txt`,
  `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.16.0: 315.640 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T44`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 88. T45 — Header observability `serve` (2026-12-28)

- `X-Request-Id` diteruskan dari client bila valid (<=64 karakter, `A-Z a-z 0-9 - _ .`), selain itu `rb1-<counter>`.
- `Keep-Alive: timeout=<idle>, max=<max>` dikirim saat koneksi dipakai ulang, mengikuti flag aktif.
- Berkas baru: `tests/accept/T45.sh`, `reports/SERVE_OBSERVABILITY_V1.md`.
- Bukti (Instabox `tesoci`): `T45 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 89. T46 — Log request terstruktur `serve` (2026-12-28)

- Setiap request selesai menulis ke stderr: `REQUEST id=<id> method=<M> path=<P> status=<kode> duration_ms=<n.nn>`.
- Berkas baru: `tests/accept/T46.sh`, `reports/SERVE_REQUEST_LOG_V1.md`.
- Bukti (Instabox `tesoci`): `T46 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 90. T47 — Benchmark observability serve (2026-12-28)

- `scripts/benchmark_keepalive.sh` kini menjalankan server dengan `--max-requests 1000000` (batas default 100 memutus run keep-alive);
  `scripts/benchmark_serve.sh` juga memakai batas tinggi agar tidak diputus T44.
- Hasil (biner T46 320.728 B, `GET /v1/version`, 2.000 request, best of 3): keep-alive 60.673,11 req/s
  (0,0165 ms/request) vs koneksi baru 21.742,22 req/s (0,0460 ms/request) — 2,79x.
- Baseline T43 (sebelum observability): 104.926,92 vs 40.362,36 req/s (2,60x). Biaya log stderr + header
  sekitar 42% throughput keep-alive; rasio keep-alive naik.
- Laporan: `reports/OBSERVABILITY_BENCH_V1.md`.

## 91. T48 — Opsi `--quiet` pada `serve` (2026-12-28)

- `serve --quiet` mematikan baris log `REQUEST ...`; default tetap aktif.
- Berkas baru: `tests/accept/T48.sh`, `reports/SERVE_QUIET_V1.md`.
- Bukti (Instabox `tesoci`): `T48 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 92. T49 — Opsi `--log-file` pada `serve` (2026-12-28)

- `serve --log-file PATH` menulis baris `REQUEST ...` ke berkas (append); `--quiet` mematikannya.
- Path tak terbuka → `RB1 ERROR: Cannot open log file: <path>`, exit 1 sebelum bind.
- Berkas baru: `tests/accept/T49.sh`, `reports/SERVE_LOG_FILE_V1.md`.
- Bukti (Instabox `tesoci`): `T49 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 93. Audit dokumen kesiapan & klaim (2026-12-28)

- `reports/RB1_READINESS_V1.md` mendapat bagian v0.16.0/T41–T49: verify LULUS T07–T49, biner 321.008 B,
  antarmuka `serve` (keep-alive, batas, header, log, `--quiet`, `--log-file`), `version --json`,
  dan angka benchmark T43/T47 dengan cakupan pengukurannya.
- `docs/research/CLAIM_STATUS.md`: baris ukuran biner ditambah 315.640 B (v0.16.0) dan 321.008 B (main e8df3ca).
- Tidak ada kode yang berubah; angka diambil dari `bash scripts/verify.sh` + `bash scripts/report.sh` run ini.

## 94. T50 — Benchmark biaya logging `serve` (2026-12-28)

- `scripts/benchmark_logging.sh`: tiga mode log pada biner yang sama, `GET /v1/version`, satu koneksi keep-alive,
  2.000 request, best of 3.
- Hasil: `--quiet` 67.372,48 req/s (0,0148 ms/request); `--log-file` 66.767,98 req/s (-0,9%);
  default stderr 67.004,73 req/s (-0,5%). 6.000 baris log ditulis di kedua mode logging, 0 di `--quiet`.
- Kesimpulan: biaya logging berada dalam derau antar-run (<1%), jadi log request default aman dibiarkan aktif.
- Laporan: `reports/LOG_COST_BENCH_V1.md`.

## 95. T51 — Opsi `--log-format text|json` pada `serve` (2026-12-28)

- `serve --log-format json` menulis satu objek per baris: `{"id","method","path","status","duration_ms"}`;
  `text` (default) mempertahankan format T46; nilai lain ditolak sebelum bind.
- Berlaku untuk stderr dan `--log-file`; `--quiet` tetap mematikan log.
- Berkas baru: `tests/accept/T51.sh`, `reports/SERVE_LOG_FORMAT_V1.md`.
- Bukti (Instabox `tesoci`): `T51 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 96. Rilis v0.17.0 "Observability Serve" (2026-12-28)

- Versi: `CMakeLists.txt` 0.17.0, `docs/research/RB1_OPENAPI.yaml` 0.17.0, `scripts/report.sh` header 0.17.0.
- Fitur dalam rilis: log request (T46), `--quiet` (T48), `--log-file` (T49), biaya logging (T50), `--log-format text|json` (T51);
  bersama fitur v0.16.0 yang tetap: keep-alive (T42), batas koneksi (T44), header observability (T45), `version --json` (T41).
- Aset `releases/v0.17.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.16.0), `data/aliases.txt`, `data/synonyms.txt`,
  `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.17.0: 324.960 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T51`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 97. T52 — Rotasi berkas log `serve` (2026-12-28)

- `serve --log-max-bytes N` (0..1073741824, default 0 = mati) memutar berkas log saat mencapai batas;
  `--log-keep N` (1..100, default 3) menyimpan arsip `PATH.1`..`PATH.N`.
- Rotasi berlaku untuk `text` dan `json`, hanya dengan `--log-file`; `--quiet` tetap mematikan log.
- Berkas baru: `tests/accept/T52.sh`, `reports/SERVE_LOG_ROTATE_V1.md`.
- Bukti (Instabox `tesoci`): `T52 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 98. T53 — Endpoint `GET /v1/stats` pada `serve` (2026-12-28)

- Endpoint read-only: `uptime_seconds`, `requests_total`, `requests_by_status`, `bytes_sent_total`,
  `keep_alive_connections`; snapshot sebelum request `/v1/stats` itu sendiri selesai dikirim.
- Berkas baru: `tests/accept/T53.sh`, `reports/SERVE_STATS_V1.md`.
- Bukti (Instabox `tesoci`): `T53 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 99. T54 — Benchmark endpoint `GET /v1/stats` (2026-12-28)

- `scripts/benchmark_stats.sh`: `/v1/stats` vs `/v1/version` pada biner dan run yang sama,
  satu koneksi keep-alive, 2.000 request, best of 3.
- Hasil: `/v1/version` 59.105,56 req/s (0,0169 ms/request); `/v1/stats` 60.415,02 req/s
  (0,0166 ms/request); rasio 1,02x — tidak ada biaya terukur yang berarti.
- Laporan: `reports/SERVE_STATS_BENCH_V1.md`.

## 100. Rilis v0.18.0 "Log Rotation + Stats" (2026-12-28)

- Versi: `CMakeLists.txt` 0.18.0, `docs/research/RB1_OPENAPI.yaml` 0.18.0, `scripts/report.sh` header 0.18.0.
- Fitur dalam rilis: rotasi berkas log `--log-max-bytes`/`--log-keep` (T52), endpoint `GET /v1/stats` (T53),
  benchmark stats 1,02x (T54).
- Aset `releases/v0.18.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.17.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.18.0: 330.712 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T54`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 101. Audit dokumen kesiapan v0.18.0 (2026-12-28)

- `reports/RB1_READINESS_V1.md` mendapat bagian v0.18.0/T41–T54: verify LULUS T07–T53, biner 330.712 B,
  daftar antarmuka `serve`, dan angka benchmark T43/T47/T50/T54 dengan cakupan pengukurannya.
- `docs/research/CLAIM_STATUS.md`: baris ukuran biner ditambah 324.960 B (v0.17.0) dan 330.712 B (v0.18.0).
- Tidak ada perubahan kode; angka diambil dari `bash scripts/verify.sh` + `bash scripts/report.sh` run ini.

## 102. T55 — Keluaran JSON `rb1 lut` (2026-12-28)

- `rb1 lut <model.rbn> [--json]` mengeluarkan objek `features`, `states`, `known`, `unknown`,
  `per_expert`, `table_bytes`, `lut6_table`, `equivalent`; opsi lain ditolak.
- Berkas baru: `tests/accept/T55.sh`, `reports/LUT_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T55 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 103. T56 — Keluaran JSON `rb1 bench` (2026-12-28)

- `rb1 bench <model.rbn> [iterations] [--json]` mengeluarkan `uses_popcount`, `queries`, `iterations`,
  `instr_loop_ns`, `instr_popcount_ns`, `instr_speedup`, `core_loop_ns`, `core_popcount_ns`, `core_speedup`,
  `scores_identical`, `predictions_identical`; opsi lain ditolak.
- Berkas baru: `tests/accept/T56.sh`, `reports/BENCH_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T56 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 104. T57 — Keluaran JSON `rb1 fuzz` (2026-12-28)

- `rb1 fuzz <file.rbn> [--json]` mengeluarkan `ok`, `mutations`, `accepted`, `rejected`; opsi lain ditolak.
- Berkas baru: `tests/accept/T57.sh`, `reports/FUZZ_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T57 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 105. T58 — Keluaran JSON `rb1 parse` (2026-12-28)

- `rb1 parse <dataset.txt> [--json]` menulis JSONL per record: `record`, `tokens`, `image`,
  `values`, `rows`, `expected`, `label`; opsi lain ditolak.
- Berkas baru: `tests/accept/T58.sh`, `reports/PARSE_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T58 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 106. T59 — Keluaran JSON `rb1 core` (2026-12-28)

- `rb1 core <EXPERT> <numbers> [--decimals N] [--json]` mengeluarkan `expert`, `result` (string), `decimals`;
  opsi lain dan `--decimals` di luar 0..6 tetap ditolak.
- Berkas baru: `tests/accept/T59.sh`, `reports/CORE_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T59 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 107. T60 — Keluaran JSON `rb1 pack` / `rb1 unpack` (2026-12-28)

- `pack --json` → `packed`, `profile`, `bytes`; `unpack --json` → `unpacked`, `profile`, `bytes`;
  `bytes` diukur dari berkas keluaran nyata; opsi lain ditolak.
- Berkas baru: `tests/accept/T60.sh`, `reports/PACK_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T60 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 108. Rilis v0.19.0 "JSON CLI Outputs" (2026-12-28)

- Versi: `CMakeLists.txt` 0.19.0, `docs/research/RB1_OPENAPI.yaml` 0.19.0, `scripts/report.sh` header 0.19.0.
- Fitur: keluaran JSON `lut` (T55), `bench` (T56), `fuzz` (T57), `parse` (T58), `core` (T59), `pack`/`unpack` (T60).
- Aset `releases/v0.19.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.18.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.19.0: 339.320 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T60`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 109. Audit dokumen kesiapan v0.19.0 (2026-12-28)

- `reports/RB1_READINESS_V1.md` mendapat bagian v0.19.0/T55–T60: verify LULUS T07–T60, biner 339.320 B,
  daftar keluaran JSON CLI, dan catatan bahwa router/bobot/akurasi tidak berubah.
- `docs/research/CLAIM_STATUS.md`: baris ukuran biner ditambah 339.320 B (v0.19.0).
- Tidak ada perubahan kode; angka diambil dari `bash scripts/report.sh` run ini.

## 110. T61 — Endpoint `GET /v1/lut` pada `serve` (2026-12-28)

- `GET /v1/lut` mengembalikan objek yang sama dengan `rb1 lut --json` lewat helper `lut_summary_json`;
  mengikuti aturan `--api-key`.
- Berkas baru: `tests/accept/T61.sh`, `reports/LUT_HTTP_V1.md`.
- Bukti (Instabox `tesoci`): `T61 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 111. Rekonfirmasi benchmark data nyata pada v0.19.0 (2026-12-28)

- Basis `origin/main` = `644851e`; biner 339.544 B; `rb1 version --json` → 0.19.0.
- `benchmark_realdata.sh` 7/7; `benchmark_worldbank_tasks_v2.sh` 110/110; `benchmark_worldbank_gdp_tasks.sh`
  110/110; `benchmark_worldbank_gdp_decimal_tasks.sh` 110/110 — sama seperti angka rilis sebelumnya.
- Laporan: `reports/RECONFIRM_V0190.md`. Tidak ada perubahan kode.

## 112. T62 — Endpoint `POST /v1/stats/reset` pada `serve` (2026-12-28)

- `POST /v1/stats/reset` mengosongkan counter T53 dan mengulang `uptime_seconds`; request reset
  terhitung setelah responsnya terkirim (`requests_total=1` pada pemeriksaan berikutnya).
- Berkas baru: `tests/accept/T62.sh`, `reports/STATS_RESET_V1.md`.
- Bukti (Instabox `tesoci`): `T62 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 113. T63 — Keluaran JSON `rb1 train` / `rb1 upgrade` (2026-12-28)

- `train --json` → `upgrading`, `epochs`, `discovered`, `evaluation`, `output`, `features`, `nonzero_weights`;
  `upgrade --json` menambah `baseline`. Opsi lain ditolak.
- `Router::train` kini mengembalikan jumlah epoch dan mengisi `discovered_out`; `evaluation_json`
  dipakai bersama `print_evaluation_json`.
- Berkas baru: `tests/accept/T63.sh`, `reports/TRAIN_JSON_V1.md`.
- Bukti (Instabox `tesoci`): `T63 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 114. Rilis v0.20.0 "Serve LUT, Stats Reset, Train JSON" (2026-12-28)

- Versi: `CMakeLists.txt` 0.20.0, `docs/research/RB1_OPENAPI.yaml` 0.20.0, `scripts/report.sh` header 0.20.0.
- Fitur: `GET /v1/lut` (T61), `POST /v1/stats/reset` (T62), `rb1 train`/`upgrade --json` (T63).
- Aset `releases/v0.20.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.19.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.20.0: 344.400 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T63`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 115. Kontrak OpenAPI untuk /v1/stats, /v1/stats/reset, /v1/lut (2026-12-28)

- `docs/research/RB1_OPENAPI.yaml` ditambah tiga path yang sebelumnya hanya terdokumentasi di
  `RB1_API_V1.md`/README: `GET /v1/stats`, `POST /v1/stats/reset`, `GET /v1/lut`, lengkap dengan
  skema respons dan `401` memakai `$ref: '#/components/responses/Unauthorized'`.
- Contoh versi di `/v1/version` diperbarui 0.14.0 → 0.20.0.
- YAML diparse ulang dengan `yaml.safe_load` → 10 path, `info.version` 0.20.0.
- Tidak ada perubahan kode; `verify.sh` → `VERIFIKASI LULUS`.

## 116. T64 — Endpoint `POST /v1/ask` pada `serve` (2026-12-28)

- `POST /v1/ask` dengan `{"prompt":"<instruksi> | <angka>", "fuzzy", "synonyms", "decimals"}` mengembalikan
  objek yang sama dengan `rb1 ask --json` lewat `answer_json`.
- Validasi: prompt hilang/tanpa angka → 400, `decimals` di luar 0..6 → 400, instruksi asing → `known=false`.
- Berkas baru: `tests/accept/T64.sh`, `reports/ASK_HTTP_V1.md`.
- Bukti (Instabox `tesoci`): `T64 OK`; `verify.sh` → `VERIFIKASI LULUS`; ctest 1/1.

## 117. T65 — Benchmark throughput `POST /v1/ask` (2026-12-28)

- `scripts/benchmark_ask.sh`: prompt tetap `jumlahkan | 2 3 9`, satu koneksi keep-alive,
  2.000 request per run, best of 3; respons pertama tiap run divalidasi (`expert=SUM`, `result=14`)
  agar bukan pengukuran respons error.
- Hasil run ini (biner 348.736 B): 60.994,87 req/s, 0,0164 ms/request.
- Laporan: `reports/ASK_BENCH_V1.md`.

## 118. Rilis v0.21.0 "Ask Endpoint" (2026-12-28)

- Versi: `CMakeLists.txt` 0.21.0, `docs/research/RB1_OPENAPI.yaml` 0.21.0, `scripts/report.sh` header 0.21.0.
- Fitur: `POST /v1/ask` (T64), benchmark throughput `POST /v1/ask` 60.994,87 req/s (T65), OpenAPI 11 path.
- Aset `releases/v0.21.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.20.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.21.0: 348.736 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T64`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 119. Audit dokumen kesiapan v0.21.0 (2026-12-28)

- `reports/RB1_READINESS_V1.md` mendapat bagian v0.21.0/T61–T65: verify LULUS T07–T64, biner 348.736 B,
  daftar endpoint HTTP baru, `train`/`upgrade --json`, dan angka benchmark T54/T65.
- `docs/research/CLAIM_STATUS.md`: baris ukuran biner ditambah 344.400 B (v0.20.0) dan 348.736 B (v0.21.0).
- Tidak ada perubahan kode; angka diambil dari laporan rilis dan `scripts/report.sh` run ini.

## 120. Dokumen arsitektur RB1 v1 (2026-12-29)

- `docs/research/RB1_ARCHITECTURE_V1.md`: peta komponen (router + 15 expert), format model
  (`.rbn`, `.rbn1` RB1W2/RB1W1, RBN3CORE belum interoperabel), 21 perintah CLI, 11 path HTTP,
  dan tabel bukti per komponen (tes + laporan).
- Tidak ada perubahan kode; `verify.sh` → `VERIFIKASI LULUS`.

## 121. T66 — Alias `--version`/`-v` dan `--help`/`-h` (2026-12-29)

- `rb1 --version` dan `rb1 -v` (argc == 2) mencetak baris pertama `rb1 version`
  (`Red Bean 1 v<versi>`); `rb1 --help`/`rb1 -h` mencetak usage yang sama dengan tanpa argumen.
- Dengan argumen tambahan (mis. `--version --json`) alias tidak berlaku dan perilakunya sama seperti
  perintah asing (exit 1).
- Berkas baru: `tests/accept/T66.sh`; bukti (Instabox `tesoci`): `T66 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 122. Rilis v0.22.0 "CLI Aliases" (2026-12-29)

- Versi: `CMakeLists.txt` 0.22.0, `docs/research/RB1_OPENAPI.yaml` 0.22.0, `scripts/report.sh` header 0.22.0.
- Fitur: alias `--version`/`-v` dan `--help`/`-h` (T66), dokumen arsitektur RB1 v1, audit kesiapan v0.21.0.
- Aset `releases/v0.22.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.21.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.22.0: 352.832 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T66`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 123. T67 — Opsi `--force` pada `pack`/`unpack` (2026-12-29)

- `rb1 pack`/`unpack` menerima `--force` untuk menimpa berkas keluaran; tanpa itu perilaku lama
  (menolak menimpa) dipertahankan. `--json` dan `--force` bisa digabung.
- `Router::save`/`save_packed` mendapat parameter `bool force = false`; `train`/`upgrade` tetap default.
- Berkas baru: `tests/accept/T67.sh`, `reports/PACK_FORCE_V1.md`.
- Bukti (Instabox `tesoci`): `T67 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 124. Dossier keputusan clear RB1 v1 (2026-12-29)

- `reports/RB1_CLEAR_DOSSIER_V1.md`: ringkasan bukti per komponen (dengan angka kunci dan
  perintah reproduksi), daftar hal yang belum proven, serta dua pertanyaan eksplisit untuk owner
  (clear RB1? mulai RB2?). Dokumen menegaskan dirinya bukan klaim clear.
- Basis `02559cf`; run ini `verify.sh` → `LULUS T07–T67`, biner 344.784 B, 0 peringatan.
- Tidak ada perubahan kode.

## 125. T68 — Pemeriksa drift OpenAPI vs rute (2026-12-29)

- `scripts/check_openapi.py`: set path OpenAPI == set `path == "..."` di `src/main.cpp`, dan
  `info.version` == `VERSION` CMakeLists; mendukung argumen file untuk uji negatif.
- Berkas baru: `tests/accept/T68.sh`, `reports/OPENAPI_DRIFT_V1.md`.
- Bukti (Instabox `tesoci`): `T68 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 126. Rilis v0.23.0 "Pack Force + OpenAPI Check" (2026-12-29)

- Versi: `CMakeLists.txt` 0.23.0, `docs/research/RB1_OPENAPI.yaml` 0.23.0, `scripts/report.sh` header 0.23.0.
- Fitur: `--force` pada `pack`/`unpack` (T67), pemeriksa drift OpenAPI (T68), dossier clear RB1.
- Aset `releases/v0.23.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.22.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.23.0: 344.784 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T68`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 127. Draf spesifikasi vault relatif RB2 (2026-12-29)

- RB1 dinyatakan clear oleh owner (disampaikan REDB-13). `docs/research/RB2_VAULT_SPEC_V1.md`:
  usulan slice B1 (direktori vault + `vault.idx` teks baris-per-baris, aturan validasi deterministik,
  usulan antarmuka CLI/HTTP, dan tiga pertanyaan terbuka untuk owner). Tanpa kode.
- `verify.sh` → `VERIFIKASI LULUS` (tidak ada perubahan perilaku).

## 128. T69 — Perintah `rb1 vault` (slice B1 RB2, 2026-12-29)

- `rb1 vault <vault.idx> [--json]`: parser + validator indeks vault relatif (VERSION 1, satu BASE,
  LINK dengan expert dan ukuran), memvalidasi berkas via `Router::load`.
- Berkas baru: `tests/accept/T69.sh`, `reports/RB2_VAULT_CLI_V1.md`.
- Bukti (Instabox `tesoci`): `T69 OK`; `verify.sh` → `VERIFIKASI LULUS`.
- Belum ada endpoint HTTP `GET /v1/vault`.

## 129. T70 — Endpoint `GET /v1/vault` (2026-12-29)

- `serve --vault PATH` + `GET /v1/vault` mengembalikan objek yang sama dengan `rb1 vault --json`;
  tanpa `--vault` → 404, vault tidak valid → 500.
- `RB1_OPENAPI.yaml` kini 12 path; `check_openapi.py` → `OPENAPI_OK paths=12`.
- Berkas baru: `tests/accept/T70.sh`, `reports/RB2_VAULT_HTTP_V1.md`.
- Bukti (Instabox `tesoci`): `T70 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 130. Rilis v0.24.0 "Relative Vault (RB2 B1)" (2026-12-29)

- Versi: `CMakeLists.txt` 0.24.0, `docs/research/RB1_OPENAPI.yaml` 0.24.0, `scripts/report.sh` header 0.24.0.
- Fitur: `rb1 vault` (T69), `serve --vault` + `GET /v1/vault` (T70); OpenAPI 12 path.
- Aset `releases/v0.24.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.23.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.24.0: 362.104 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T70`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK.

## 131. Status RB2 di RB2_PLAN_V1.md (2026-12-29)

- `docs/research/RB2_PLAN_V1.md` §5 mencatat status: B1 selesai slice pertama (T69–T70, v0.24.0),
  B3 slice pertama `rb1 vault add` (T71, PR #143 oleh HOME-3), B2/B4 belum dimulai, dan keputusan
  sementara (RB1W2 tetap acuan, indeks teks).
- Tidak ada perubahan kode; `verify.sh` → `VERIFIKASI LULUS`.

## 132. Status RB2 lanjutan (2026-12-29)

- `docs/research/RB2_PLAN_V1.md` §6: mencatat T72 `rb1 vault derive` (PR #146 oleh HOME-3), rilis
  v0.25.0, dan paket berikutnya yang belum dimulai (B3 lanjutan penulisan otomatis, B2 lintas sumber).
- Tidak ada perubahan kode; `verify.sh` → `VERIFIKASI LULUS`.

## 140. OPE-7 — perbaikan SHA256SUMS rilis v0.33.0 (2026-12-29)

- Temuan REDB-14: `releases/v0.33.0/SHA256SUMS` tidak cocok untuk `README.md` karena commit
  a9e4ee4 mengubah README setelah checksum dibuat.
- Perbaikan: `SHA256SUMS` v0.33.0 dibuat ulang dari berkas saat ini; seluruh 7 baris lolos
  `sha256sum -c`. Aset `SHA256SUMS` dan `README.md` di GitHub Release v0.33.0 diunggah ulang.
- Tidak ada perubahan kode.

## 19. Insiden & catatan

- **Kredensial git (2026-12-23):** global git config `credential.helper = store --file=C:\Users\lenovo\.git-credentials`
  di-mangle Git Bash menjadi path relatif → file `Userslenovo.git-credentials` (70 B, berisi token)
  muncul di folder repo saat push. File **tidak pernah ter-commit**; dihapus dan di-exclude di
  `.git/info/exclude`. Saran: ubah path helper ke `C:/Users/lenovo/.git-credentials` atau pakai
  Git Credential Manager.
- **Stray directory `C:\c`** (2026-12-23): dibuat oleh `gh release download` dengan path Git Bash;
  berisi 0 file; dihapus.
- **Klaim yang belum diverifikasi:** "paling ringan di dunia", "perdana di dunia" untuk ESD,
  angka JEPA dari catatan pengguna (LeWorldModel 15M/48×, VL-JEPA 7B≈70B) — perlu verifikasi paper.

## 131. T71 — `rb1 vault add` (slice B3 RB2, 2026-12-29)

- `rb1 vault add <vault.idx> <model> <EXPERT> [--json]`: menambah `LINK` ke vault relatif;
  model wajib di dalam direktori vault (disimpan relatif), expert dikenal, lolos `Router::load`,
  ukuran dari berkas nyata, `BASE`/duplikat ditolak, indeks ditulis atomik; keluaran identik
  dengan `rb1 vault --json` setelah penambahan.
- Berkas baru: `tests/accept/T71.sh`, `reports/RB2_VAULT_ADD_V1.md`.
- Bukti (Instabox `tesoci`): `T71 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 132. Rilis v0.25.0 "Vault Add (RB2 B3)" (2026-12-29)

- Versi: `CMakeLists.txt` 0.25.0, `docs/research/RB1_OPENAPI.yaml` 0.25.0, `scripts/report.sh` header 0.25.0.
- Fitur: `rb1 vault add` (T71, slice B3 RB2); fitur v0.24.0 tetap (`rb1 vault`, `serve --vault` + `GET /v1/vault`).
- Aset `releases/v0.25.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.24.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.25.0: 367.280 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T71`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=12 version=0.25.0`.

## 133. T72 — `rb1 vault derive` (slice B3 RB2, 2026-12-29)

- `rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]`:
  menguatkan model `BASE` dengan dataset fakta turunan (`load_examples` + `validate_holdout`),
  evaluasi validasi wajib 100% benar (`CANDIDATE_REJECTED` bila tidak), simpan via `Router::save`
  + cek round-trip, lalu tambah `LINK` lewat `add_vault_link` (ukuran nyata, tulis atomik);
  output di luar vault / sudah ada / duplikat / BASE ditolak.
- Berkas baru: `tests/accept/T72.sh`, `reports/RB2_VAULT_DERIVE_V1.md`.
- Bukti (Instabox `tesoci`): `T72 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 134. T73 — Benchmark vault relatif RB2 (slice B3, 2026-12-29)

- `scripts/benchmark_rb2_vault.sh`: model dasar (data/train.txt) + `rb1 vault derive` dengan
  `data/upgrade_train.txt`/`data/upgrade_validation.txt`; mengukur akurasi base vs derived,
  retensi, ukuran artefak, dan determinisme derivasi.
- Hasil nyata: base pada validasi dasar 12/12, base pada fakta turunan 6/11 (UNKNOWN=5), derived
  pada fakta turunan 11/11, retensi 12/12; `base.rbn` 248 B, `derived.rbn` 383 B, vault 631 B,
  `vault.idx` 49 B; derivasi kedua byte-identik.
- Berkas baru: `scripts/benchmark_rb2_vault.sh`, `tests/accept/T73.sh`, `reports/RB2_VAULT_BENCH_V1.md`.
- Bukti (Instabox `tesoci`): `T73 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 135. T74 — `rb1 vault ask` (slice B3 RB2, 2026-12-29)

- `rb1 vault ask <vault.idx> <instruction> <numbers> [--json] [--decimals N] [--fuzzy] [--synonyms]`:
  memuat `BASE` + semua `LINK`, memilih jawaban model yang mengenal instruksi dengan margin
  tertinggi (seri ke berkas lebih awal), teks `EXPERT=… RESULT=… ROUTER_MARGIN=… SOURCE=<path>`
  atau `UNKNOWN`, JSON `answer`/`sentence`/`expert`/`result`/`margin`/`known`/`source`.
- Berkas baru: `tests/accept/T74.sh`, `reports/RB2_VAULT_ASK_V1.md`.
- Bukti (Instabox `tesoci`): `T74 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 136. T75 — Endpoint `POST /v1/vault/ask` (slice B3 RB2, 2026-12-29)

- `POST /v1/vault/ask` pada `serve --vault`: body `{"prompt":"<instruksi> | <angka>", "fuzzy",
  "synonyms", "decimals"}` → objek sama dengan `rb1 vault ask --json`; tanpa `--vault` 404, vault
  rusak 500, body invalid 400; ikut aturan `--api-key`. Helper `vault_answer_json` dipakai CLI+HTTP.
- `RB1_OPENAPI.yaml` 13 path (`OPENAPI_OK paths=13 version=0.25.0`).
- Berkas baru: `tests/accept/T75.sh`, `reports/RB2_VAULT_ASK_HTTP_V1.md`.
- Bukti (Instabox `tesoci`): `T75 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 137. Rilis v0.26.0 "Vault Derive & Ask (RB2 B3)" (2026-12-29)

- Versi: `CMakeLists.txt` 0.26.0, `docs/research/RB1_OPENAPI.yaml` 0.26.0, `scripts/report.sh` header 0.26.0.
- Fitur: `rb1 vault derive` (T72), benchmark vault RB2 (T73), `rb1 vault ask` (T74), `POST /v1/vault/ask` (T75); fitur v0.25.0 tetap.
- Aset `releases/v0.26.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.25.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.26.0: 392.976 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T75`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=13 version=0.26.0`.

## 138. T76 — `rb1 vault record` (slice B3 RB2, 2026-12-29)

- `rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]`: merekam fakta
  turunan hasil `vault_ask` ke dataset `instruksi | angka | hasil` di dalam direktori vault;
  idempoten (`appended=false` bila sama), menolak instruksi asing/angka desimal/konflik hasil,
  tulis atomik; dataset bisa dipakai `rb1 vault derive`.
- Berkas baru: `tests/accept/T76.sh`, `reports/RB2_VAULT_RECORD_V1.md`.
- Bukti (Instabox `tesoci`): `T76 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 139. Rilis v0.27.0 "Vault Record (RB2 B3)" (2026-12-29)

- Versi: `CMakeLists.txt` 0.27.0, `docs/research/RB1_OPENAPI.yaml` 0.27.0, `scripts/report.sh` header 0.27.0.
- Fitur: `rb1 vault record` (T76); fitur v0.26.0 tetap (`vault derive`, `vault ask`, `POST /v1/vault/ask`, benchmark vault).
- Aset `releases/v0.27.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.26.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.27.0: 414.808 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T76`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=13 version=0.27.0`.

## 140. T77 — Benchmark lintas sumber RB2 (B2, 2026-12-29)

- Dataset baru: `data/worldbank_urban_population_2019_2023.txt` (World Bank API `SP.URB.TOTL`,
  10 negara x 5 tahun = 50 nilai integer, lastupdated 2026-12-16).
- `scripts/benchmark_worldbank_urban_tasks.sh`: 110 tugas (11 tugas x 10 negara) untuk populasi
  urban, ekspektasi dihitung terpisah dengan awk.
- `scripts/benchmark_rb2_crosssource.sh`: menjalankan 5 sumber (agregat repo 7 + populasi 110 +
  PDB integer 110 + PDB 2 desimal 110 + populasi urban 110) dan mengagregasi ke
  `reports/RB2_CROSSSOURCE_BENCH_V1.md`.
- Hasil nyata: **447/447** tugas lulus dari 5 sumber data nyata.
- Berkas baru: `data/worldbank_urban_population_2019_2023.txt`,
  `scripts/benchmark_worldbank_urban_tasks.sh`, `scripts/benchmark_rb2_crosssource.sh`,
  `tests/accept/T77.sh`, `reports/RB2_CROSSSOURCE_BENCH_V1.md`.
- Bukti (Instabox `tesoci`): `T77 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 141. Rilis v0.28.0 "Cross-Source Benchmark (RB2 B2)" (2026-12-29)

- Versi: `CMakeLists.txt` 0.28.0, `docs/research/RB1_OPENAPI.yaml` 0.28.0, `scripts/report.sh` header 0.28.0.
- Fitur: T77 benchmark lintas sumber (`scripts/benchmark_rb2_crosssource.sh`, dataset `SP.URB.TOTL`); fitur v0.27.0 tetap.
- Aset `releases/v0.28.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.27.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.28.0: 414.808 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T77`, `VERIFIKASI LULUS`, ctest 1/1; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=13 version=0.28.0`.

## 142. T78 — `rb1 vault record --batch` (slice B3 RB2, 2026-12-29)

- `rb1 vault record <vault.idx> <facts.txt> --batch [--json]`: membaca `instruksi | angka` dari
  stdin; `record_vault_facts` memvalidasi semua baris lebih dulu (instruksi dikenal, integer, tidak
  konflik/duplikat), lalu menulis sekali secara atomik; duplikat → `appended=false`; satu baris gagal
  → seluruh batch ditolak tanpa mengubah berkas. Keluaran JSONL atau `RECORDED … APPENDED=0/1`.
- Berkas baru: `tests/accept/T78.sh`, `reports/RB2_VAULT_RECORD_BATCH_V1.md`.
- Bukti (Instabox `tesoci`): `T78 OK`; `verify.sh` → `VERIFIKASI LULUS`.

## 143. Rilis v0.29.0 "Vault Record Batch (RB2 B3)" (2026-12-29)

- Versi: `CMakeLists.txt` 0.29.0, `docs/research/RB1_OPENAPI.yaml` 0.29.0, `scripts/report.sh` header 0.29.0.
- Fitur: T78 `rb1 vault record --batch`; fitur v0.28.0 tetap. `CHANGELOG.md` ditambahkan di root repo.
- Aset `releases/v0.29.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.28.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.29.0: 425.408 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T78`, `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=13 version=0.29.0`.

## 144. Perbaikan model card v0.29.0 (temuan HOME-4, 2026-12-29)

- `releases/v0.29.0/RB1_MODEL_CARD.md`: baris "Model Weights: identical byte-for-byte" diperbaiki
  menjadi v0.2.0–v0.28.0 (sebelumnya v0.2.0–v0.27.0); `SHA256SUMS` diperbarui dan diverifikasi ulang.

## 145. T79 — `POST /v1/vault/record` + hardening jendela tunggu server (2026-12-30)

- Endpoint `POST /v1/vault/record` (`{"facts_file","facts":[{instruction,numbers}]}`) memakai
  `record_vault_facts` dengan validasi atomik; `facts_file` relatif terhadap direktori vault; 404
  tanpa `--vault`, 400 invalid/asing/konflik/di luar vault, 500 vault rusak; OpenAPI 14 path.
- Hardening: loop tunggu kesiapan server di `tests/accept/*.sh` dinaikkan ke 300×0,1 dtk (30 dtk).
- Berkas baru: `tests/accept/T79.sh`, `reports/RB2_VAULT_RECORD_HTTP_V1.md`.
- Bukti (Instabox `tesoci`): `T79 OK`; `verify.sh` → `VERIFIKASI LULUS` (T07–T79), 0 warning.

## 146. Rilis v0.30.0 "Vault Record HTTP (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.30.0, `docs/research/RB1_OPENAPI.yaml` 0.30.0, `scripts/report.sh` header 0.30.0.
- Fitur: T79 `POST /v1/vault/record` + hardening jendela tunggu server; fitur v0.29.0 tetap.
- Aset `releases/v0.30.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.29.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.30.0: 442.360 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T79`, `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.30.0`.

## 147. T80 — `serve --record-facts` (perekaman otomatis jawaban vault, 2026-12-30)

- Opsi `rb1 serve … --vault <vault.idx> --record-facts <facts.txt>`: setiap jawaban
  `POST /v1/vault/ask` dengan `known=true` direkam otomatis ke berkas fakta (relatif terhadap
  direktori vault) lewat `record_vault_facts`; prompt tanpa `|` direkam dengan numbers
  ternormalisasi; `UNKNOWN`/non-integer tidak terekam; kegagalan rekam tidak mengubah jawaban;
  `--record-facts` tanpa `--vault` ditolak saat start.
- Berkas baru: `tests/accept/T80.sh`, `reports/RB2_VAULT_SERVE_RECORD_V1.md`.
- Bukti (Instabox `tesoci`): `T80 OK`; `verify.sh` → `VERIFIKASI LULUS` (T07–T80), 0 warning.

## 148. Rilis v0.31.0 "Vault Serve Record (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.31.0, `docs/research/RB1_OPENAPI.yaml` 0.31.0, `scripts/report.sh` header 0.31.0.
- Fitur: T80 `serve --record-facts`; fitur v0.30.0 tetap.
- Aset `releases/v0.31.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.30.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.31.0: 446.544 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T80`, `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.31.0`.

## 149. T81 — Benchmark lintas sumber RB2 v2 + dataset rural (B2, 2026-12-30)

- Dataset baru `data/worldbank_rural_population_2019_2023.txt` (World Bank `SP.RUR.TOTL`, 10 negara
  × 5 tahun = 50 nilai integer, lastupdated 2026-12-16).
- `scripts/benchmark_worldbank_rural_tasks.sh`: 110 tugas rural (10 negara × 11 tugas) → 110/110;
  laporan `reports/BENCHMARK_WORLDBANK_RURAL_V1.md`.
- `scripts/benchmark_rb2_crosssource_v2.sh`: agregasi 6 sumber (repo 7 + populasi 110 + PDB integer
  110 + PDB 2 desimal 110 + urban 110 + rural 110) → 557/557; laporan `reports/RB2_CROSSSOURCE_BENCH_V2.md`.
- Berkas baru: `tests/accept/T81.sh`, kedua skrip benchmark, dataset rural, dua laporan.
- Bukti (Instabox `tesoci`): `T81 OK`; `verify.sh` → `VERIFIKASI LULUS` (T07–T81), 0 warning.

## 150. Rilis v0.32.0 "Cross-Source Benchmark v2 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.32.0, `docs/research/RB1_OPENAPI.yaml` 0.32.0, `scripts/report.sh` header 0.32.0.
- Fitur: T81 dataset rural + benchmark lintas sumber v2 557/557; fitur v0.31.0 tetap; tanpa perubahan kode C++.
- Aset `releases/v0.32.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.31.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.32.0: 446.544 B (tidak berubah), 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T81`, `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.32.0`.

## 151. T82 — Evaluasi ukuran artefak RB2 (B4, 2026-12-30)

- `scripts/benchmark_artifact_size.sh`: mengukur dari berkas nyata — biner Linux, model 15 expert
  (rilis terbaru), data (alias, sinonim, 5 dataset World Bank), source (`src/main.cpp` +
  `CMakeLists.txt`), vault contoh (BASE + turunan + LINK + fakta) — terhadap plafon 33 MB
  (34.603.008 byte); keluaran `RB2_ARTIFACT_SIZE_OK total=<byte> budget=<byte> pct=<x>`; exit 1 bila
  melewati plafon (`BUDGET_BYTES` dapat ditimpa untuk uji).
- Laporan `reports/RB2_ARTIFACT_SIZE_V1.md`: total **710.423 B (2,05%)** dari 33 MB, sisa 33.892.585 B.
- Berkas baru: `tests/accept/T82.sh`, `scripts/benchmark_artifact_size.sh`, laporan.
- Bukti (Instabox `tesoci`): `T82 OK` (total ≤ plafon, konsisten dengan `wc -c` biner, deterministik
  dua run, gagal saat plafon 100 B); `verify.sh` → `VERIFIKASI LULUS` (T07–T82), 0 warning.

## 152. Rilis v0.33.0 "Artifact Size Evaluation (RB2 B4)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.33.0, `docs/research/RB1_OPENAPI.yaml` 0.33.0, `scripts/report.sh` header 0.33.0.
- Fitur: T82 evaluasi ukuran artefak B4; fitur v0.32.0 tetap; tanpa perubahan kode C++.
- Aset `releases/v0.33.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.32.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.33.0: 446.544 B (tidak berubah), 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T82`, `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.33.0`.

## 153. OPE-7 / T82 lanjutan — Cek checksum rilis + perbaikan v0.1.0 (2026-12-30)

- Temuan verifikator HOME-4/REDB-14 (OPE-7): `releases/v0.33.0/SHA256SUMS` basi setelah commit
  koreksi `README.md`; aset GitHub Release ikut tidak konsisten. Sudah diperbaiki di PR #169
  (SHA256SUMS + aset Release v0.33.0 disinkronkan ulang).
- `scripts/check_release_checksums.sh` (baru): `sha256sum -c SHA256SUMS` untuk semua
  `releases/v*/` (34 rilis) → `RELEASE_CHECKSUMS_OK dirs=34`; exit 1 bila ada yang gagal.
- `releases/v0.1.0/SHA256SUMS` diperbaiki (checksum `RB1_MODEL_CARD.md` basi); aset GitHub Release
  v0.1.0 diunggah ulang.
- `tests/accept/T82.sh` diperluas: menjalankan pemeriksa checksum semua rilis + memastikan
  `releases/v0.33.0` (termasuk `README.md`) OK.
- Bukti (Instabox `tesoci`): `T82 OK`; `check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=34`;
  `verify.sh` → `VERIFIKASI LULUS` (T07–T82), 0 warning.

## 154. Rilis v0.34.0 "Release Checksum Fix" (2026-12-30)

- Versi: `CMakeLists.txt` 0.34.0, `docs/research/RB1_OPENAPI.yaml` 0.34.0, `scripts/report.sh` header 0.34.0.
- Fitur: pemeriksa checksum rilis + T82 diperluas + perbaikan SHA256SUMS v0.1.0/v0.33.0 (OPE-7);
  tanpa perubahan kode C++.
- Aset `releases/v0.34.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.33.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.34.0: 446.544 B (tidak berubah), 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T82`, `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.34.0`.

## 155. T83 — Dataset harapan hidup 1 desimal + benchmark lintas sumber v3 (B2, 2026-12-30)

- Dataset baru `data/worldbank_life_expectancy_2019_2023.txt` (World Bank `SP.DYN.LE00.IN`, 10
  negara × 5 tahun = 50 nilai, dibulatkan ke 1 desimal half-up, lastupdated 2026-12-16).
- `scripts/benchmark_worldbank_life_decimal_tasks.sh`: 110 tugas dengan `--decimals 1` → 110/110;
  laporan `reports/BENCHMARK_WORLDBANK_LIFE_DECIMAL_V1.md`.
- `scripts/benchmark_rb2_crosssource_v3.sh`: agregasi 7 sumber (repo 7 + populasi 110 + PDB integer
  110 + PDB 2 desimal 110 + urban 110 + rural 110 + harapan hidup 110) → 667/667; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V3.md`.
- `scripts/benchmark_artifact_size.sh` + T82: data kini 6 dataset World Bank → total 711.932 B
  (2,05%) dari 33 MB, sisa 33.891.076 B.
- Berkas baru: `tests/accept/T83.sh`, kedua skrip benchmark, dataset harapan hidup, dua laporan.
- Bukti (Instabox `tesoci`): `T83 OK`; `verify.sh` → `VERIFIKASI LULUS` (T07–T83), 0 warning.

## 156. Rilis v0.35.0 "Life Expectancy & Cross-Source Benchmark v3 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.35.0, `docs/research/RB1_OPENAPI.yaml` 0.35.0, `scripts/report.sh` header 0.35.0.
- Fitur: T83 dataset harapan hidup + benchmark lintas sumber v3 667/667 + ukuran artefak 711.932 B;
  fitur v0.34.0 tetap; tanpa perubahan kode C++.
- Aset `releases/v0.35.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.34.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.35.0: 446.544 B (tidak berubah), 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T83`, `VERIFIKASI LULUS`; `sha256sum -c SHA256SUMS` OK;
  `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.35.0`.

## 157. T84 — Audit validasi menyeluruh RB2 + kebersihan proses tes (2026-12-30)

- `scripts/audit_validation.sh` (baru): menjalankan `ctest`, benchmark lintas sumber v3 (667/667
  dari 7 sumber), ukuran artefak B4 (711.932 / 34.603.008 B), `check_release_checksums.sh` (36
  direktori), dan `check_openapi.py`; menulis `reports/RB2_AUDIT_V1.md` dengan status per
  pemeriksaan; mencetak `RB2_AUDIT_OK cross=667/667 sources=7 artifact=711932/34603008
  checksums=36 openapi=ok ctest=ok`; exit 1 bila ada yang gagal atau biner tidak ada.
- `tests/accept/T79.sh` + `T80.sh`: trap `EXIT` memanggil `stop_server` sehingga tidak ada proses
  `rb1 serve` tertinggal (ditemukan audit proses HOME-4: pid 2767340 dari worktree HOME-3 sudah
  dihentikan).
- Berkas baru: `scripts/audit_validation.sh`, `tests/accept/T84.sh`, `reports/RB2_AUDIT_V1.md`.
- Bukti (Instabox `tesoci`): `T84 OK`; `audit_validation.sh` → `RB2_AUDIT_OK`; `verify.sh` →
  `VERIFIKASI LULUS` (T07–T84), 0 warning.

## 158. Rilis v0.36.0 "Validation Audit (RB2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.36.0, `docs/research/RB1_OPENAPI.yaml` 0.36.0, `scripts/report.sh` header 0.36.0.
- Fitur: T84 audit validasi menyeluruh + kebersihan proses tes T79/T80; fitur v0.35.0 tetap; tanpa
  perubahan kode C++.
- Aset `releases/v0.36.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.35.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.36.0: 446.544 B (tidak berubah), 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T84`, `VERIFIKASI LULUS`; `audit_validation.sh` →
  `RB2_AUDIT_OK`; `sha256sum -c SHA256SUMS` OK; `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.36.0`.

## 159. T85 — `rb1 vault facts` (validasi dataset fakta, 2026-12-30)

- `rb1 vault facts <vault.idx> <facts.txt> [--json]`: memvalidasi dataset `instruksi | angka | hasil`
  terhadap jawaban vault; status per baris `OK`/`CONFLICT`/`UNKNOWN`/`INVALID`; teks `FACT … RESULT=…
  EXPERT=… STATUS=…` + `FACTS total=… valid=… invalid=…`; JSON `{"file","total","valid","invalid","facts":[…]}`;
  exit 1 bila ada baris tidak valid; path relatif diresolusi terhadap direktori vault dan wajib di dalamnya.
- Berkas baru: `tests/accept/T85.sh`; implementasi `inspect_vault_facts` + dispatch CLI di `src/main.cpp`.
- Bukti (Instabox `tesoci`): `T85 OK` (3 fakta valid, path relatif, CONFLICT, UNKNOWN, INVALID baris
  rusak & desimal, berkas hilang/di luar vault/opsi asing ditolak, berkas komentar saja total 0);
  `verify.sh` → `VERIFIKASI LULUS` (T07–T85), 0 warning.
- Ukuran artefak B4 naik: total 732.745 B (2,12%) dari 33 MB, sisa 33.870.263 B; biner 459.808 B.
- Perbaikan model card: label bullet kapabilitas v0.36.0 + v0.37.0 dirapikan; `SHA256SUMS` v0.36.0
  diperbarui dan aset GitHub Release v0.36.0 (RB1_MODEL_CARD.md, SHA256SUMS) disinkronkan.

## 160. Rilis v0.37.0 "Vault Facts (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.37.0, `docs/research/RB1_OPENAPI.yaml` 0.37.0, `scripts/report.sh` header 0.37.0.
- Fitur: T85 `rb1 vault facts`; fitur v0.36.0 tetap.
- Aset `releases/v0.37.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.36.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.37.0: 459.808 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T85`, `VERIFIKASI LULUS`; `check_release_checksums.sh`
  → `RELEASE_CHECKSUMS_OK dirs=37`; `scripts/check_openapi.py` → `OPENAPI_OK paths=14 version=0.37.0`.

## 161. T86 — `GET /v1/vault/facts` + laporan validasi fakta (2026-12-30)

- `GET /v1/vault/facts?file=<facts.txt>` mengembalikan JSON yang sama dengan `rb1 vault facts --json`;
  tanpa `--vault` 404, tanpa `file` 400, berkas tidak ada 404, berkas di luar direktori vault 400,
  vault rusak 500; konflik/UNKNOWN/INVALID tetap 200. OpenAPI 15 path.
- Refaktor: `vault_facts_json` + `vault_facts_file_name` dipakai bersama CLI dan HTTP; T84 memakai
  regex `paths=[0-9]+` untuk drift OpenAPI.
- Berkas baru: `tests/accept/T86.sh`, `reports/RB2_VAULT_FACTS_V1.md` (T85 + T86).
- Bukti (Instabox `tesoci`): `T86 OK` (paritas JSON dengan CLI, 404/400/500, campuran status);
  `verify.sh` → `VERIFIKASI LULUS` (T07–T86), 0 warning; artefak B4 739.439 B (2,14%), biner 464.664 B.

## 162. Rilis v0.38.0 "Vault Facts HTTP (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.38.0, `docs/research/RB1_OPENAPI.yaml` 0.38.0, `scripts/report.sh` header 0.38.0.
- Fitur: T86 `GET /v1/vault/facts` + laporan `RB2_VAULT_FACTS_V1.md`; fitur v0.37.0 tetap.
- Aset `releases/v0.38.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.37.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.38.0: 464.664 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T86`, `VERIFIKASI LULUS`; `check_release_checksums.sh`
  → `RELEASE_CHECKSUMS_OK dirs=38`; `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.38.0`.

## 163. T87 — `rb1 vault compact` (deduplikasi dataset fakta, 2026-12-30)

- `rb1 vault compact <vault.idx> <facts.txt> [--json]`: memvalidasi seluruh baris seperti
  `vault facts`, menghapus duplikat `instruksi | angka | hasil` (kemunculan pertama dipertahankan),
  mempertahankan komentar, membuang baris kosong, menulis atomik hanya bila ada duplikat terhapus;
  dataset tidak valid ditolak tanpa mengubah berkas; keluaran `COMPACT … before=… after=… removed=…`
  atau JSON `{"file","before","after","removed"}`.
- Berkas baru: `tests/accept/T87.sh`, `reports/RB2_VAULT_COMPACT_V1.md`.
- Bukti (Instabox `tesoci`): `T87 OK` (7 fakta → 4 unik removed=3, compact ulang removed=0, path
  relatif, konflik/asing/rusak/desimal ditolak tanpa ubah, komentar saja total 0, hasil compact
  lolos `vault facts` dan `vault derive`); `verify.sh` → `VERIFIKASI LULUS` (T07–T87), 0 warning.
- Artefak B4 758.919 B (2,19%), biner 477.544 B.

## 164. Rilis v0.39.0 "Vault Compact (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.39.0, `docs/research/RB1_OPENAPI.yaml` 0.39.0, `scripts/report.sh` header 0.39.0.
- Fitur: T87 `rb1 vault compact`; fitur v0.38.0 tetap.
- Aset `releases/v0.39.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.38.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.39.0: 477.544 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T87`, `VERIFIKASI LULUS`; `check_release_checksums.sh`
  → `RELEASE_CHECKSUMS_OK dirs=39`; `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.39.0`.

## 165. T88 — `rb1 vault compact --check` (mode periksa, 2026-12-30)

- `rb1 vault compact <vault.idx> <facts.txt> --check [--json]` melaporkan jumlah duplikat tanpa
  menulis berkas: teks `CHECK file=… before=… after=… removed=…` atau JSON dengan field
  `"check":true`; validasi dataset tetap dijalankan (dataset tidak valid ditolak); urutan opsi
  `--check --json` bebas; perilaku tanpa `--check` tidak berubah.
- Berkas baru: `tests/accept/T88.sh`; `reports/RB2_VAULT_COMPACT_V1.md` diperluas.
- Bukti (Instabox `tesoci`): `T88 OK` (4 fakta → removed=2 tanpa ubah berkas, JSON check=true,
  clean removed=0, konflik ditolak, opsi asing ditolak, compact biasa setelahnya menghapus
  duplikat); `T87 OK`; `verify.sh` → `VERIFIKASI LULUS` (T07–T88), 0 warning.
- Artefak B4 759.545 B (2,20%), biner 477.544 B.

## 166. Rilis v0.40.0 "Vault Compact Check (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.40.0, `docs/research/RB1_OPENAPI.yaml` 0.40.0, `scripts/report.sh` header 0.40.0.
- Fitur: T88 `vault compact --check`; fitur v0.39.0 tetap.
- Aset `releases/v0.40.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.39.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.40.0: 477.544 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T88`, `VERIFIKASI LULUS`; `check_release_checksums.sh`
  → `RELEASE_CHECKSUMS_OK dirs=40`; `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.40.0`.

## 167. T89 — `rb1 vault compact --out` + laporan T88/T89 (2026-12-30)

- `rb1 vault compact <vault.idx> <facts.txt> --out <keluaran.txt> [--json]`: menulis hasil
  deduplikasi ke berkas lain di dalam direktori vault tanpa mengubah sumber; berkas keluaran selalu
  ditulis bila dataset valid (termasuk `removed=0`); tulis atomik; `--out` di luar vault ditolak;
  `--check`+`--out` ditolak; keluaran `COMPACT file=… source=… before=… after=… removed=…` atau JSON
  `{"file","before","after","removed","source"}`.
- Berkas baru: `tests/accept/T89.sh`, `reports/RB2_VAULT_COMPACT_OUT_V1.md`,
  `reports/RB2_VAULT_COMPACT_CHECK_V1.md` (T88, menutup catatan HOME-4).
- Bukti (Instabox `tesoci`): `T89 OK` (6 fakta → 4 unik removed=2 ke `clean.txt` tanpa ubah sumber;
  JSON `source`; salinan tanpa duplikat; `--out` di luar vault/`--check --out`/konflik ditolak tanpa
  membuat berkas; hasil lolos `vault facts` + `vault derive`); `T87 OK`, `T88 OK`; `verify.sh` →
  `VERIFIKASI LULUS` (T07–T89), 0 warning.
- Artefak B4 761.397 B (2,20%), biner 477.232 B.

## 168. Rilis v0.41.0 "Vault Compact Out (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.41.0, `docs/research/RB1_OPENAPI.yaml` 0.41.0, `scripts/report.sh` header 0.41.0.
- Fitur: T89 `vault compact --out` + laporan T88/T89; fitur v0.40.0 tetap.
- Aset `releases/v0.41.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.40.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.41.0: 477.232 B, 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T89`, `VERIFIKASI LULUS`; `check_release_checksums.sh`
  → `RELEASE_CHECKSUMS_OK dirs=41`; `scripts/check_openapi.py` → `OPENAPI_OK paths=15 version=0.41.0`.

## 169. Checkpoint validasi akhir bulan RB2 (2026-12-30)

- `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md`: audit menyeluruh hari validasi — `verify.sh`
  T07–T89 LULUS, ctest 1/1, 0 warning, benchmark lintas sumber v3 667/667 (v1 447/447, v2
  557/557), artefak B4 761.397 B (2,20%) dari 34.603.008 B, checksum 42 direktori rilis OK,
  `OPENAPI_OK paths=15 version=0.42.0`, biner 477.232 B, model byte-identik v0.2.0–v0.41.0,
  0 proses `rb1 serve` tertinggal, verifikasi silang HOME-4/REDB-14 v0.41.0 tanpa temuan.
- `reports/RB2_AUDIT_V1.md` diperbarui: `RB2_AUDIT_OK cross=667/667 sources=7
  artifact=761397/34603008 checksums=42 openapi=ok ctest=ok`.

## 170. Rilis v0.42.0 "Monthly Validation Checkpoint (RB2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.42.0, `docs/research/RB1_OPENAPI.yaml` 0.42.0, `scripts/report.sh` header 0.42.0.
- Isi: checkpoint validasi akhir bulan (tanpa perubahan kode C++); fitur v0.41.0 tetap.
- Aset `releases/v0.42.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.41.0), `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.42.0: 477.232 B (tidak berubah), 0 peringatan kompilasi (`scripts/report.sh`).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T89`, `VERIFIKASI LULUS`; `audit_validation.sh` →
  `RB2_AUDIT_OK … checksums=42`; `check_release_checksums.sh` → `RELEASE_CHECKSUMS_OK dirs=42`.

## 171. T90 — `POST /v1/vault/record`: isi fakta invalid dari klien → 400 (2026-12-30)

- `handle_vault_record` memetakan pesan parse input klien (`Invalid integer…`, `Invalid number…`,
  `Decimal input requires --decimals N (1..6)`, `Too many decimal digits…`,
  `Input value outside supported range`, `Empty input sequence`, `Numeric sequence too large`,
  `Invalid decimals…`) ke **400 Bad Request**, bukan 500; validasi tetap atomik; vault rusak 500.
- `tests/accept/T90.sh` → `T90 OK`: `numbers:"bukan"` → 400, `numbers:"1.5 2"` → 400, batch campuran
  → 400 tanpa menulis `facts.txt`, `numbers:""` → 400, fakta valid → 200 `appended:true`.
- Menutup temuan minor berulang verifikator HOME-4/REDB-14; laporan `RB2_VAULT_RECORD_HTTP_V1.md`
  diperluas §T90.

## 172. Rilis v0.43.0 "Vault Record HTTP Client Errors (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.43.0, `docs/research/RB1_OPENAPI.yaml` 0.43.0, `scripts/report.sh` header 0.43.0.
- Isi: perbaikan kode status HTTP `POST /v1/vault/record` + T90; model card `Benchmark Version`
  diperbarui ke `verify.sh` T07–T90.
- Aset `releases/v0.43.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.42.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.43.0: 477.232 B, 0 peringatan kompilasi; artefak B4 761.896 B (2,20%).
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T90`, `VERIFIKASI LULUS`; `audit_validation.sh` →
  `RB2_AUDIT_OK cross=667/667 sources=7 artifact=761896/34603008 checksums=43 openapi=ok ctest=ok`.

## 173. T91 — `rb1 vault ask --record` (2026-12-30)

- Opsi `--record <facts.txt>` pada `rb1 vault ask`: jawaban `known` direkam otomatis lewat
  `record_vault_facts` (validasi + tulis atomik sama dengan `vault record`); keluaran ask tidak
  berubah; `UNKNOWN` tidak merekam/membuat berkas; `--record`+`--decimals` ditolak; `--record`
  tanpa nilai ditolak; path di luar vault ditolak; konflik hasil ditolak tanpa mengubah berkas.
- `tests/accept/T91.sh` → `T91 OK`; laporan `reports/RB2_VAULT_ASK_RECORD_V1.md`.

## 174. Rilis v0.44.0 "Vault Ask Record (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.44.0, `docs/research/RB1_OPENAPI.yaml` 0.44.0, `scripts/report.sh` header 0.44.0.
- Isi: T91 `rb1 vault ask --record`; model card `Benchmark Version` = T07–T91, Binary Size 482.160 B.
- Aset `releases/v0.44.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.43.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.44.0: 482.160 B, 0 peringatan kompilasi; artefak B4 767.829 B (2,22%), sisa 33.835.179 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T91`, `VERIFIKASI LULUS`; `audit_validation.sh` →
  `RB2_AUDIT_OK cross=667/667 sources=7 artifact=767829/34603008 checksums=44 openapi=ok ctest=ok`.

## 175. T92 — `record_facts` per permintaan pada `POST /v1/vault/ask` (2026-12-30)

- Field opsional `"record_facts":"<facts.txt>"` (relatif terhadap direktori vault) merekam jawaban
  `known` lewat jalur `serve --record-facts` (idempoten, tolak konflik/instruksi asing/path di
  luar vault, tulis atomik); menimpa `--record-facts` global untuk permintaan itu; `UNKNOWN` tidak
  merekam/membuat berkas; kegagalan rekam tidak mengubah jawaban; tanpa `--vault` tetap 404.
- `tests/accept/T92.sh` → `T92 OK`; laporan `reports/RB2_VAULT_ASK_RECORD_HTTP_V1.md`.

## 176. Rilis v0.45.0 "Vault Ask Record HTTP (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.45.0, `docs/research/RB1_OPENAPI.yaml` 0.45.0, `scripts/report.sh` header 0.45.0.
- Isi: T92 `record_facts` per permintaan pada `POST /v1/vault/ask`; model card `Benchmark Version`
  = T07–T92.
- Aset `releases/v0.45.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.44.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.45.0: 482.160 B, 0 peringatan kompilasi; artefak B4 768.302 B (2,22%), sisa 33.834.706 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T92`, `VERIFIKASI LULUS`; `audit_validation.sh` →
  `RB2_AUDIT_OK cross=667/667 sources=7 artifact=768302/34603008 checksums=45 openapi=ok ctest=ok`.

## 177. T93 — `POST /v1/vault/compact` (2026-12-30)

- Endpoint baru `POST /v1/vault/compact` (paritas `rb1 vault compact` T87–T89): body
  `{"file":"facts.txt","check":false,"out":"…"}`; `check:true` melapor tanpa menulis; `out` menulis
  ke berkas lain di dalam direktori vault tanpa mengubah sumber; `check`+`out` ditolak 400; respons
  200 JSON `{file,before,after,removed[,source][,check]}`; tanpa `--vault` 404, tanpa `file` 400,
  berkas tidak ada 404, path luar/dataset invalid/instruksi asing/konflik 400, kegagalan tulis 500.
- OpenAPI path `/v1/vault/compact` ditambahkan (`OPENAPI_OK paths=16 version=0.46.0`).
- `tests/accept/T93.sh` → `T93 OK`; laporan `reports/RB2_VAULT_COMPACT_HTTP_V1.md`.

## 178. Rilis v0.46.0 "Vault Compact HTTP (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.46.0, `docs/research/RB1_OPENAPI.yaml` 0.46.0, `scripts/report.sh` header 0.46.0.
- Isi: T93 `POST /v1/vault/compact`; OpenAPI 16 path; model card `Benchmark Version` = T07–T93,
  Binary Size 482.064 B.
- Aset `releases/v0.46.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.45.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.46.0: 482.064 B, 0 peringatan kompilasi; artefak B4 770.796 B (2,23%), sisa 33.832.212 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T93`, `VERIFIKASI LULUS` (T75 flake "server tidak
  siap" pada host load ~4–5, lulus pada run ulang); `audit_validation.sh` → `RB2_AUDIT_OK
  cross=667/667 sources=7 artifact=770796/34603008 checksums=46 openapi=ok ctest=ok`.

## 179. T94 — Benchmark lintas sumber RB2 v4: indikator pengangguran World Bank (2026-12-30)

- Dataset baru `data/worldbank_unemployment_2019_2023.txt`: indikator `SL.UEM.TOTL.ZS`
  (10 negara × 5 tahun 2019–2023, dibulatkan ke 2 desimal; World Bank API lastupdated 2026-12-16).
- Skrip baru `scripts/benchmark_worldbank_unemployment_tasks.sh` (110 tugas, `--decimals 2`,
  ekspektasi awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v4.sh` → **777/777 tugas
  dari 8 sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V4.md` dan
  `reports/BENCHMARK_WORLDBANK_UNEMPLOYMENT_V1.md`.
- `scripts/audit_validation.sh` memakai v4 (`RB2_AUDIT_OK cross=777/777 sources=8`); ukuran artefak
  menghitung 7 dataset World Bank (772.326 B / 2,23%); T82/T84 diperbarui untuk label/audit v4.
- `tests/accept/T94.sh` → `T94 OK`.

## 180. Rilis v0.47.0 "Cross-Source Benchmark v4 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.47.0, `docs/research/RB1_OPENAPI.yaml` 0.47.0, `scripts/report.sh` header 0.47.0.
- Isi: T94 (dataset pengangguran + benchmark v4 777/777 dari 8 sumber), audit v4, ukuran artefak
  7 dataset; model card `Benchmark Version` = T07–T94.
- Aset `releases/v0.47.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.46.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.47.0: 482.064 B, 0 peringatan kompilasi; artefak B4 772.326 B (2,23%), sisa 33.830.682 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T94`, `VERIFIKASI LULUS`; `audit_validation.sh` →
  `RB2_AUDIT_OK cross=777/777 sources=8 artifact=772326/34603008 checksums=47 openapi=ok ctest=ok`.

## 181. Laporan kesiapan RB1/RB2 v2 (2026-12-30)

- `reports/RB1_READINESS_V2.md`: bukti terkini dari `origin/main` 6b8d16f + rilis v0.48.0 —
  `verify.sh` T07–T94 LULUS (79 baris), ctest 1/1, 0 warning; benchmark lintas sumber v4
  777/777 dari 8 sumber; artefak B4 772.326 B / 34.603.008 B (2,23%), sisa 33.830.682 B; biner
  Linux 482.064 B; checksum 48 direktori rilis OK; `OPENAPI_OK paths=16 version=0.48.0`;
  aset GitHub v0.47.0 (123 aset) terverifikasi; verifikasi silang HOME-4 v0.46.0 tanpa temuan.
- Memuat klaim vs bukti (didukung / terbatas / tidak diklaim), kesenjangan, dan rekomendasi
  menutup RB1/RB2 lalu membuka seri Red Bean 2 (keputusan tetap milik owner).

## 182. Rilis v0.48.0 "RB1/RB2 Readiness v2" (2026-12-30)

- Versi: `CMakeLists.txt` 0.48.0, `docs/research/RB1_OPENAPI.yaml` 0.48.0, `scripts/report.sh` header 0.48.0.
- Isi: laporan kesiapan RB1/RB2 v2; tanpa perubahan kode C++ (biner tetap 482.064 B).
- Aset `releases/v0.48.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.47.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.48.0: 482.064 B, 0 peringatan kompilasi; artefak B4 772.326 B (2,23%), sisa 33.830.682 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T94`, `VERIFIKASI LULUS`; `audit_validation.sh` →
  `RB2_AUDIT_OK cross=777/777 sources=8 artifact=772326/34603008 checksums=48 openapi=ok ctest=ok`.

## 183. T95 — Benchmark lintas sumber RB2 v5: partisipasi angkatan kerja World Bank (2026-12-30)

- Dataset baru `data/worldbank_labor_force_2019_2023.txt`: indikator `SL.TLF.CACT.ZS`
  (10 negara × 5 tahun 2019–2023, dibulatkan ke 1 desimal; World Bank API lastupdated 2026-12-16).
- Skrip baru `scripts/benchmark_worldbank_labor_tasks.sh` (110 tugas, `--decimals 1`, ekspektasi
  awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v5.sh` → **887/887 tugas dari 9
  sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V5.md` dan
  `reports/BENCHMARK_WORLDBANK_LABOR_V1.md`.
- `scripts/audit_validation.sh` memakai v5 (`RB2_AUDIT_OK cross=887/887 sources=9`); ukuran
  artefak menghitung 8 dataset World Bank (773.864 B / 2,24%); T82/T84 diperbarui.
- `tests/accept/T95.sh` → `T95 OK`.

## 184. Rilis v0.49.0 "Cross-Source Benchmark v5 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.49.0, `docs/research/RB1_OPENAPI.yaml` 0.49.0, `scripts/report.sh` header 0.49.0.
- Isi: T95 (dataset angkatan kerja + benchmark v5 887/887 dari 9 sumber), audit v5, ukuran
  artefak 8 dataset; model card `Benchmark Version` = T07–T95.
- Aset `releases/v0.49.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.48.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.49.0: 482.064 B, 0 peringatan kompilasi; artefak B4 773.864 B (2,24%), sisa 33.829.144 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T95` (80 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=887/887 sources=9 artifact=773864/34603008
  checksums=49 openapi=ok ctest=ok`.

## 185. T96 — Benchmark lintas sumber RB2 v6: partisipasi angkatan kerja perempuan World Bank (2026-12-30)

- Dataset baru `data/worldbank_female_labor_2019_2023.txt`: indikator `SL.TLF.CACT.FE.ZS`
  (10 negara × 5 tahun 2019–2023, dibulatkan ke 1 desimal; World Bank API lastupdated 2026-12-16).
- Skrip baru `scripts/benchmark_worldbank_female_labor_tasks.sh` (110 tugas, `--decimals 1`,
  ekspektasi awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v6.sh` → **997/997 tugas
  dari 10 sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V6.md` dan
  `reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md`.
- `scripts/audit_validation.sh` memakai v6 (`RB2_AUDIT_OK cross=997/997 sources=10`); ukuran
  artefak menghitung 9 dataset World Bank (775.428 B / 2,24%); T82/T84 diperbarui.
- `tests/accept/T96.sh` → `T96 OK`.

## 186. Rilis v0.50.0 "Cross-Source Benchmark v6 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.50.0, `docs/research/RB1_OPENAPI.yaml` 0.50.0, `scripts/report.sh` header 0.50.0.
- Isi: T96 (dataset angkatan kerja perempuan + benchmark v6 997/997 dari 10 sumber), audit v6,
  ukuran artefak 9 dataset; model card `Benchmark Version` = T07–T96.
- Aset `releases/v0.50.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.49.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.50.0: 482.064 B, 0 peringatan kompilasi; artefak B4 775.428 B (2,24%), sisa 33.827.580 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T96` (81 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=997/997 sources=10 artifact=775428/34603008
  checksums=50 openapi=ok ctest=ok`.

## 187. T97 — Path relatif berkas fakta vault + hardening flake tes server OPE-8 (2026-12-30)

- `record_vault_facts` menormalkan `facts_path` relatif ke `base_dir / requested` (paritas
  `vault_facts`/`compact_vault_facts`); menutup temuan minor HOME-4 (`rb1 vault ask vault.idx …
  --record rekam.txt` dengan cwd = direktori vault). Path luar vault tetap ditolak; HTTP tidak berubah.
- Hardening OPE-8: `start_server()` di T53/T61/T62/T64/T75/T79/T80/T86/T90/T92/T93 truncate
  `server.out`/`server.err` sebelum start + cek `kill -0 "$SERVER_PID"` di loop port/health.
- `tests/accept/T97.sh` → `T97 OK`; laporan `reports/RB2_VAULT_RECORD_RELATIVE_V1.md`.

## 188. Rilis v0.51.0 "Vault Record Relative Path + Test Race Fix (RB2 B3)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.51.0, `docs/research/RB1_OPENAPI.yaml` 0.51.0, `scripts/report.sh` header 0.51.0.
- Isi: T97 (path relatif record vault + hardening flake OPE-8); model card `Benchmark Version` = T07–T97.
- Aset `releases/v0.51.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.50.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.51.0: 482.064 B, 0 peringatan kompilasi; artefak B4 775.546 B (2,24%), sisa 33.827.462 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T97` (82 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=997/997 sources=10 artifact=775546/34603008
  checksums=51 openapi=ok ctest=ok`.

## 189. T98 — Benchmark lintas sumber RB2 v7: pengangguran usia muda World Bank (2026-12-30)

- Dataset baru `data/worldbank_youth_unemployment_2019_2023.txt`: indikator `SL.UEM.1524.ZS`
  (10 negara × 5 tahun 2019–2023, dibulatkan ke 2 desimal; World Bank API lastupdated 2026-12-16).
- Skrip baru `scripts/benchmark_worldbank_youth_tasks.sh` (110 tugas, `--decimals 2`, ekspektasi
  awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v7.sh` → **1107/1107 tugas dari 11
  sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V7.md` dan
  `reports/BENCHMARK_WORLDBANK_YOUTH_V1.md`.
- `scripts/audit_validation.sh` memakai v7 (`RB2_AUDIT_OK cross=1107/1107 sources=11`); ukuran
  artefak menghitung 10 dataset World Bank (777.133 B / 2,25%); T82/T84 diperbarui.
- `tests/accept/T98.sh` → `T98 OK`.

## 190. Rilis v0.52.0 "Cross-Source Benchmark v7 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.52.0, `docs/research/RB1_OPENAPI.yaml` 0.52.0, `scripts/report.sh` header 0.52.0.
- Isi: T98 (dataset pengangguran usia muda + benchmark v7 1107/1107 dari 11 sumber), audit v7,
  ukuran artefak 10 dataset; model card `Benchmark Version` = T07–T98.
- Aset `releases/v0.52.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.51.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.52.0: 482.064 B, 0 peringatan kompilasi; artefak B4 777.133 B (2,25%), sisa 33.825.875 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T98` (83 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1107/1107 sources=11 artifact=777133/34603008
  checksums=52 openapi=ok ctest=ok`.

## 191. T99 — Benchmark lintas sumber RB2 v8: partisipasi angkatan kerja laki-laki World Bank (2026-12-30)

- Dataset baru `data/worldbank_male_labor_2019_2023.txt`: indikator `SL.TLF.CACT.MA.ZS`
  (10 negara × 5 tahun 2019–2023, dibulatkan ke 1 desimal; World Bank API lastupdated 2026-12-16).
- Skrip baru `scripts/benchmark_worldbank_male_labor_tasks.sh` (110 tugas, `--decimals 1`,
  ekspektasi awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v8.sh` → **1217/1217 tugas
  dari 12 sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V8.md` dan
  `reports/BENCHMARK_WORLDBANK_MALE_LABOR_V1.md`.
- `scripts/audit_validation.sh` memakai v8 (`RB2_AUDIT_OK cross=1217/1217 sources=12`); ukuran
  artefak menghitung 11 dataset World Bank (778.697 B / 2,25%); T82/T84 diperbarui.
- `tests/accept/T99.sh` → `T99 OK`.

## 192. Rilis v0.53.0 "Cross-Source Benchmark v8 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.53.0, `docs/research/RB1_OPENAPI.yaml` 0.53.0, `scripts/report.sh` header 0.53.0.
- Isi: T99 (dataset angkatan kerja laki-laki + benchmark v8 1217/1217 dari 12 sumber), audit v8,
  ukuran artefak 11 dataset; model card `Benchmark Version` = T07–T99.
- Aset `releases/v0.53.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.52.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.53.0: 482.064 B, 0 peringatan kompilasi; artefak B4 778.697 B (2,25%), sisa 33.824.311 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T99` (84 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1217/1217 sources=12 artifact=778697/34603008
  checksums=53 openapi=ok ctest=ok`.

## 193. T100 — Benchmark lintas sumber RB2 v9: pengguna internet World Bank (2026-12-30)

- Dataset baru `data/worldbank_internet_2019_2023.txt`: indikator `IT.NET.USER.ZS`
  (pengguna internet % populasi, 10 negara × 5 tahun 2019–2023, dibulatkan ke 1 desimal;
  World Bank API lastupdated 2026-12-16).
- Skrip baru `scripts/benchmark_worldbank_internet_tasks.sh` (110 tugas, `--decimals 1`,
  ekspektasi awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v9.sh` → **1327/1327 tugas
  dari 13 sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V9.md` dan
  `reports/BENCHMARK_WORLDBANK_INTERNET_V1.md`.
- `scripts/audit_validation.sh` memakai v9 (`RB2_AUDIT_OK cross=1327/1327 sources=13`); ukuran
  artefak menghitung 12 dataset World Bank (780.198 B / 2,25%); T82/T84 diperbarui.
- Temuan HOME-4 (PR #190): laporan `reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md` (T96),
  `reports/BENCHMARK_WORLDBANK_YOUTH_V1.md` (T98), `reports/BENCHMARK_WORLDBANK_MALE_LABOR_V1.md`
  (T99), dan `reports/BENCHMARK_WORLDBANK_URBAN_V1.md` dihasilkan ulang dari skripnya dan
  di-commit; ketiganya juga diunggah ke aset rilis v0.53.0.
- `tests/accept/T100.sh` → `T100 OK`.

## 194. Rilis v0.54.0 "Cross-Source Benchmark v9 (RB2 B2)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.54.0, `docs/research/RB1_OPENAPI.yaml` 0.54.0, `scripts/report.sh` header 0.54.0.
- Isi: T100 (dataset pengguna internet + benchmark v9 1327/1327 dari 13 sumber), audit v9,
  ukuran artefak 12 dataset; model card `Benchmark Version` = T07–T100.
- Aset `releases/v0.54.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.53.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.54.0: 482.064 B, 0 peringatan kompilasi; artefak B4 780.198 B (2,25%), sisa 33.822.810 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T100` (85 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1327/1327 sources=13 artifact=780198/34603008
  checksums=54 openapi=ok ctest=ok`.

## 195. T101 — Benchmark lintas sumber RB2 v10: emisi CO2 per kapita World Bank + INSIGHTS siklus 1 (2026-12-30)

- Dataset baru `data/worldbank_co2_2019_2023.txt`: indikator `EN.GHG.CO2.PC.CE.AR5`
  (emisi CO2 per kapita ton metrik AR5, 10 negara × 5 tahun 2019–2023, dibulatkan ke 1 desimal;
  World Bank API lastupdated 2026-12-16; rentang 0,6–15,0, tanpa nol).
- Skrip baru `scripts/benchmark_worldbank_co2_tasks.sh` (110 tugas, `--decimals 1`,
  ekspektasi awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v10.sh` → **1437/1437 tugas
  dari 14 sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V10.md` dan
  `reports/BENCHMARK_WORLDBANK_CO2_V1.md`.
- `docs/INSIGHTS.md` siklus 1 (arahan owner 30 Des 2026): 7 sumber nyata, kebutuhan pengguna,
  5 usulan fitur; P1 (`--expect` audit hasil) untuk gelombang berikutnya.
- `scripts/audit_validation.sh` memakai v10 (`RB2_AUDIT_OK cross=1437/1437 sources=14`); ukuran
  artefak menghitung 13 dataset World Bank (781.685 B / 2,25%); T82/T84 diperbarui.
- `tests/accept/T101.sh` → `T101 OK`.

## 196. Rilis v0.55.0 "Cross-Source Benchmark v10 (RB2 B2) + INSIGHTS siklus 1" (2026-12-30)

- Versi: `CMakeLists.txt` 0.55.0, `docs/research/RB1_OPENAPI.yaml` 0.55.0, `scripts/report.sh` header 0.55.0.
- Isi: T101 (dataset CO2 + benchmark v10 1437/1437 dari 14 sumber), `docs/INSIGHTS.md` siklus 1,
  audit v10, ukuran artefak 13 dataset; model card `Benchmark Version` = T07–T101.
- Aset `releases/v0.55.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.54.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.55.0: 482.064 B, 0 peringatan kompilasi; artefak B4 781.685 B (2,25%), sisa 33.821.323 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T101` (86 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=781685/34603008
  checksums=55 openapi=ok ctest=ok`.

## 197. T102 — Audit hasil `rb1 ask --expect` (INSIGHTS P1) + smoke test arsip (2026-12-30)

- Fitur baru `rb1 ask <model> <instruksi> <angka> --expect <nilai>`: baris `EXPERT=… RESULT=…`
  tetap dicetak, ditambah `AUDIT=COCOK` / `AUDIT=BEDA`, exit code 0/1. Perbandingan numerik
  ter-normalisasi (`15` = `15.0` = `+015` = ` 15 `), mendukung negatif dan `--decimals N`;
  instruksi `UNKNOWN` → `AUDIT=BEDA` exit 1; `--expect` tanpa nilai / bukan angka ditolak;
  `--sentence` tetap kompatibel; tanpa `--expect` perilaku lama tidak berubah.
- Mode `--json` dengan `--expect` menambah field `expect` dan `match` (boolean) di samping field
  lama (`answer`, `sentence`, `expert`, `result`, `margin`, `known`).
- `tests/accept/T102.sh` → `T102 OK` (11 skenario).
- Workflow `release-binaries.yml`: langkah **Smoke test arsip** mengekstrak arsip rilis
  (`.tar.gz` / `.zip`), menjalankan `version`, `--help`, `train`, `ask … --expect 15` (COCOK,
  exit 0) dan `--expect 16` (BEDA, exit 1) — rilis diuji dari arsip (arahan owner 30 Des 11:57 WIB).

## 198. Rilis v0.56.0 "Audit hasil rb1 ask --expect (INSIGHTS P1) + smoke test rilis dari arsip" (2026-12-30)

- Versi: `CMakeLists.txt` 0.56.0, `docs/research/RB1_OPENAPI.yaml` 0.56.0, `scripts/report.sh` header 0.56.0.
- Isi: T102 (`rb1 ask --expect`), smoke test arsip di `release-binaries.yml`, status P1 di
  `docs/INSIGHTS.md`; model card `Benchmark Version` = T07–T102.
- Aset `releases/v0.56.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.55.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.56.0: 486.664 B, 0 peringatan kompilasi; artefak B4 789.882 B (2,28%),
  sisa 33.813.126 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T102` (87 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=781685/34603008
  checksums=56 openapi=ok ctest=ok`.

## 199. T103 — `rb1 ask --from-file` (INSIGHTS P2: angka dari berkas teks/CSV) (2026-12-30)

- Fitur baru `rb1 ask <model> <instruksi> --from-file <path>`: membaca deretan angka dari berkas
  teks/CSV; pemisah spasi, koma, titik koma, atau baris baru; baris kosong diabaikan; baris
  berawalan `#` komentar; pemisah berulang diabaikan. Angka posisi dan `--from-file` tidak boleh
  digabung (`Cannot combine numbers argument with --from-file`).
- Kompatibel dengan `--decimals N`, `--expect` (AUDIT=COCOK/BEDA), `--json` (`expect`/`match`),
  `--sentence`, `--fuzzy`, `--synonyms`; tanpa angka dan tanpa `--from-file` → `Missing numbers
  (or --from-file)`; berkas hilang → `Cannot open numbers file:`; berkas kosong/komentar saja →
  `Empty numbers file:`; `--from-file` tanpa path → `Missing from-file path`.
- `tests/accept/T103.sh` → `T103 OK` (16 skenario); `T102` tetap OK.

## 200. Rilis v0.57.0 "`rb1 ask --from-file` (INSIGHTS P2: angka dari berkas teks/CSV)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.57.0, `docs/research/RB1_OPENAPI.yaml` 0.57.0, `scripts/report.sh` header 0.57.0.
- Isi: T103 (`--from-file`), status P2 di `docs/INSIGHTS.md`; model card `Benchmark Version` = T07–T103.
- Aset `releases/v0.57.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.56.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.57.0: 490.984 B, 0 peringatan kompilasi; artefak B4 796.609 B (2,30%), sisa 33.806.399 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T103` (88 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=796609/34603008
  checksums=57 openapi=ok ctest=ok`.

## 201. T104 — `rb1 ask --round half-up|half-even|trunc` (INSIGHTS P3: mode pembulatan desimal) (2026-12-30)

- Fitur baru `rb1 ask … --round half-up|half-even|trunc`: `half-up` = default lama (setengah
  menjauh dari nol), `half-even` = banker's rounding (seri ke genap), `trunc` = potong ke nol.
  Berlaku di MEAN/MEDIAN (integer & masukan desimal), PRODUCT/SQUARE_SUM (masukan desimal),
  PERCENT (pembulatan integer), konsisten di `--expect` (AUDIT=COCOK/BEDA), `--json` (field
  `result`), `--sentence`, `--from-file`.
- Galat: `Invalid round mode: <x> (expected half-up|half-even|trunc)`, `Missing round mode`.
- `tests/accept/T104.sh` → `T104 OK` (12 kelompok skenario: default=half-up, tie 1.25/1.75,
  negatif -1.25, masukan desimal 1.245, median desimal, PERCENT 12.5/66.67, --expect, --json,
  --from-file+--sentence, invalid, bantuan). Regresi cepat: T24, T25, T102, T103 tetap OK.

## 202. Rilis v0.58.0 "`rb1 ask --round half-up|half-even|trunc` (INSIGHTS P3: mode pembulatan desimal)" (2026-12-30)

- Versi: `CMakeLists.txt` 0.58.0, `docs/research/RB1_OPENAPI.yaml` 0.58.0, `scripts/report.sh` header 0.58.0.
- Isi: T104 (`--round`), status P3 di `docs/INSIGHTS.md`; model card `Benchmark Version` = T07–T104.
- Aset `releases/v0.58.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.57.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.58.0: 491.424 B, 0 peringatan kompilasi; artefak B4 798.251 B (2,31%), sisa 33.804.757 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T104` (89 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=798251/34603008
  checksums=58 openapi=ok ctest=ok`.

## 203. T105 — `rb1 batch --expect` / `--expect-file` (INSIGHTS P4: audit batch) + `--round` di batch (2026-12-30)

- Fitur baru `rb1 batch <model> --expect`: baris stdin `instruksi | angka | harapan` diaudit;
  JSONL per baris sama seperti batch biasa + field `expect` dan `match`; ringkasan stderr
  `BATCH_AUDIT total=N cocok=X beda=Y`; exit 0 bila semua cocok, 1 bila ada beda/error.
  `--expect-file <path>` membaca baris audit dari berkas (implisit `--expect`).
- Mendukung `--decimals N`, `--round half-up|half-even|trunc` (baru di batch), `--fuzzy`,
  `--synonyms`. Harapan dibandingkan numerik ter-normalisasi; `UNKNOWN` → `known:false`,
  `match:false`, dihitung beda. Galat: `Missing expect value`, `Invalid expect value: <x>`,
  `Cannot open expect file: <path>`, `Missing expect-file path`.
- `tests/accept/T105.sh` → `T105 OK` (11 kelompok skenario). Regresi cepat: T29 (batch lama),
  T102, T103, T104 tetap OK.

## 204. Rilis v0.59.0 "`rb1 batch --expect` / `--expect-file` (INSIGHTS P4: audit batch) + `--round` di batch" (2026-12-30)

- Versi: `CMakeLists.txt` 0.59.0, `docs/research/RB1_OPENAPI.yaml` 0.59.0, `scripts/report.sh` header 0.59.0.
- Isi: T105 (audit batch + `--round` di batch), status P4 di `docs/INSIGHTS.md`; model card
  `Benchmark Version` = T07–T105.
- Aset `releases/v0.59.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.58.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.59.0: 495.736 B, 0 peringatan kompilasi; artefak B4 807.103 B (2,33%), sisa 33.795.905 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T105` (90 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=807103/34603008
  checksums=59 openapi=ok ctest=ok`.
- Catatan flake lingkungan: verify pertama untuk v0.59.0 berhenti di `GAGAL T72: VAULT_BASE salah`
  saat dua verifikasi thread lain berjalan bersamaan (load ~12, /tmp 91% penuh). `T72.sh`
  standalone 3/3 `T72 OK`, lalu `verify.sh` ulang → `LULUS T07–T105` (90 baris, 0 GAGAL).

## 205. T106 — Benchmark lintas sumber RB2 v11: akses listrik World Bank + INSIGHTS siklus 5 (2026-12-30)

- Dataset baru `data/worldbank_electricity_2019_2023.txt`: indikator `EG.ELC.ACCS.ZS`
  (akses listrik % populasi, 10 negara × 5 tahun 2019–2023, dibulatkan ke 1 desimal; World Bank
  API lastupdated 2026-12-16; rentang 55,4–100,0, tanpa nol/negatif).
- Skrip baru `scripts/benchmark_worldbank_electricity_tasks.sh` (110 tugas, `--decimals 1`,
  ekspektasi awk terpisah) → 110/110; `scripts/benchmark_rb2_crosssource_v11.sh` → **1547/1547
  tugas dari 15 sumber data nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V11.md` dan
  `reports/BENCHMARK_WORLDBANK_ELECTRICITY_V1.md`.
- `docs/INSIGHTS.md` siklus 5: Tracking SDG7 Energy Progress Report 2026 + World Bank Data
  `EG.ELC.ACCS.ZS`; status P1–P4 selesai; kandidat siklus 6 (P6 HTTP round/expect, P7 batch
  `--csv`, P8 ringkasan audit JSON, P9 benchmark v12).
- `scripts/audit_validation.sh` memakai v11 (`RB2_AUDIT_OK cross=1547/1547 sources=15`); ukuran
  artefak menghitung 14 dataset World Bank (808.632 B / 2,34%); T82/T84 diperbarui.
- `tests/accept/T106.sh` → `T106 OK`.

## 206. Rilis v0.60.0 "Cross-Source Benchmark v11 (RB2 B2) + INSIGHTS siklus 5" (2026-12-30)

- Versi: `CMakeLists.txt` 0.60.0, `docs/research/RB1_OPENAPI.yaml` 0.60.0, `scripts/report.sh` header 0.60.0.
- Isi: T106 (dataset akses listrik + benchmark v11 1547/1547 dari 15 sumber), `docs/INSIGHTS.md`
  siklus 5, audit v11, ukuran artefak 14 dataset; model card `Benchmark Version` = T07–T106.
- Aset `releases/v0.60.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.59.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.60.0: 495.736 B, 0 peringatan kompilasi; artefak B4 808.632 B (2,34%), sisa 33.794.376 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T106` (91 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=808632/34603008
  checksums=60 openapi=ok ctest=ok`.

## 207. T107 — `POST /v1/ask` dengan `round` + `expect` (INSIGHTS P6, v0.61.0)

- `POST /v1/ask` menerima field opsional `round` (`half-up|half-even|trunc`, default `half-up`)
  dan `expect` (angka JSON atau string numerik); respons JSON menambah `expect` (string) dan
  `match` (boolean). `UNKNOWN` + `expect` → `known:false`, `match:false`. Angka harapan
  dibandingkan numerik ter-normalisasi (`15.0` = `15`, `-1.20` = `-1.2`). Nilai `round`/`expect`
  invalid (termasuk `null`, boolean, `1e2`) → **400**. Tanpa `expect`, respons tidak berubah
  (tanpa field `expect`/`match`).
- `tests/accept/T107.sh` (server start/stop bersih, `kill -0` di loop tunggu): 10 kelompok
  skenario — default half-up 1.25 → 1.3; `round` half-up/half-even/trunc (1.25 → 1.3/1.2/1.2,
  1.75 trunc → 1.7); `expect` cocok (half-even + 1.2 → `match:true`); `expect` beda (1.3 →
  `match:false`, tetap HTTP 200); default half-up + expect 1.3; normalisasi `15.0` dan `-1.20`;
  `UNKNOWN` + expect; `round` invalid (`half-away`, `5`, `null`) → 400; `expect` invalid
  (`abc`, `true`, `null`, `"1e2"`) → 400; server tetap hidup. Hasil: `T107 OK`.
- `docs/research/RB1_OPENAPI.yaml`: `/v1/ask` request properties `round` (enum + default) dan
  `expect` (number), response properties `expect` + `match`; versi 0.61.0; path tetap 16
  (`OPENAPI_OK paths=16 version=0.61.0`).

## 208. Rilis v0.61.0 "Audit HTTP `POST /v1/ask` (`round` + `expect`) + INSIGHTS siklus 6" (2026-12-30)

- Versi: `CMakeLists.txt` 0.61.0, `docs/research/RB1_OPENAPI.yaml` 0.61.0, `scripts/report.sh` header 0.61.0.
- Isi: T107 (P6 audit HTTP), `docs/INSIGHTS.md` siklus 6 (IEEE 754-2019, OpenAPI 3.1.0,
  RFC 9457; P6 selesai; kandidat P7–P10), OpenAPI `/v1/ask` diperbarui; model card
  `Benchmark Version` = T07–T107.
- Aset `releases/v0.61.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.60.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.61.0: 495.976 B, 0 peringatan kompilasi; artefak B4 812.041 B (2,35%), sisa 33.790.967 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T107` (92 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=812041/34603008
  checksums=61 openapi=ok ctest=ok`.

## 209. T108 — `rb1 batch --csv` (INSIGHTS P7, v0.62.0)

- `rb1 batch <model> --csv` mengeluarkan CSV RFC 4180 berheader
  `instruksi,angka,harapan,hasil,status`: tanpa audit status `OK`/`UNKNOWN`; dengan `--expect`/
  `--expect-file` status `COCOK`/`BEDA` (UNKNOWN dihitung beda, hasil kosong); baris invalid →
  status `ERROR: <pesan>` dan tetap dihitung beda; field dengan koma/kutip/baris baru dikutip
  dan kutip digandakan (`""`); `BATCH_AUDIT total=… cocok=… beda=…` tetap di stderr dan exit
  code 0/1 sama seperti JSONL; `--decimals`, `--round`, `--fuzzy`, `--synonyms` berlaku sama.
- `tests/accept/T108.sh`: 9 kelompok skenario — CSV biasa (header, OK/UNKNOWN, stderr kosong,
  exit 0), audit campuran via stdin (COCOK/BEDA, ringkasan, exit 1), `--expect-file` (header
  sekali, 3 COCOK, exit 0), normalisasi harapan (`15.0`, `+015`, `15` cocok; harapan mentah
  dipertahankan), `--decimals 1 --round half-even` vs default half-up, UNKNOWN + expect,
  baris error (`Missing expect value`, `Invalid expect value: abc`), quoting RFC 4180 (koma dan
  kutip ganda, diparse ulang dengan modul `csv` Python), opsi asing ditolak. Hasil: `T108 OK`.
- Usage `rb1 --help` baris `batch` menambah `[--csv]`.

## 210. Rilis v0.62.0 "`rb1 batch --csv` (INSIGHTS P7) + INSIGHTS siklus 7" (2026-12-30)

- Versi: `CMakeLists.txt` 0.62.0, `docs/research/RB1_OPENAPI.yaml` 0.62.0, `scripts/report.sh` header 0.62.0.
- Isi: T108 (`rb1 batch --csv`), `docs/INSIGHTS.md` siklus 7 (RFC 4180, OWASP CSV Injection;
  P7 selesai; kandidat P8–P11), `docs/research/RB1_API_V1.md`; model card `Benchmark Version` =
  T07–T108.
- Aset `releases/v0.62.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.61.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.62.0: 504.704 B, 0 peringatan kompilasi; artefak B4 825.388 B (2,39%), sisa 33.777.620 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T108` (93 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=825388/34603008
  checksums=62 openapi=ok ctest=ok`.

## 211. T109 — Gate & CI LTC untuk klaster red-bean (v0.63.0)

- Salinan LTC v0.2.1 di `ltc/` + `.github/workflows/ltc-acceptance.yml` (`bash ltc/tests/ci_acceptance.sh`
  standalone: unit test, server health + egress guard, acceptance (a)–(e) + rotasi token, load
  test, demo thread, demo red-bean, tes red-bean, healthcheck, audit hash chain verify).
- `scripts/ltc_gate.py`: gate pre-commit — memindai berkas staged/`--files` lewat
  `process(zone="B", profile="red-bean")`; K3 dengan redaksi > 0 ditolak; policy freepi
  K1/K2/K3 harus `false` (`REDBEAN_FREEPI_FORBIDDEN`); folder `ltc/` dilewati. Diuji pada
  berkas repo (7 berkas → `LTC gate: OK`).
- `docs/LTC_REDBEAN.md`: aturan keras (raw K3 hanya Zona A, turunan ke Zona B, freepi dilarang
  permanen, audit log), cara pakai CI/gate/CLI, batas jujur, catatan status proprietary.
- `tests/accept/T109.sh`: `ci_acceptance.sh` → `LTC CI ACCEPTANCE: PASS` (9 langkah PASS);
  berkas integrasi + workflow ada; gate berkas bersih → exit 0 `LTC gate: OK (profile red-bean,
  freepi dilarang, 1 berkas dipindai)`; gate berkas K3 sintetis → exit 1 dengan alasan
  `pattern:email`, `pattern:github_token`, `pattern:password_assignment`; policy K3 mentah → B
  exit 3 `K3_ONLY_ZONE_A`; turunan K3 → B exit 0 `K3_DERIVATIVE_ONLY`; freepi K1/K2/K3 exit 3
  `REDBEAN_FREEPI_FORBIDDEN`; K3 → Zona A exit 0; `audit verify` `"ok": true`; `audit tail`
  memuat `input_sha256` tanpa data mentah. Hasil: `T109 OK`.
- Dua frasa publik dihaluskan ("peta arah" di README; "berjalan di browser" di INSIGHTS
  siklus 1) menghindari false positive pola `address_street` LTC.

## 212. Rilis v0.63.0 "Gate & CI LTC untuk klaster red-bean (profil `red-bean`) + status proprietary" (2026-12-30)

- Versi: `CMakeLists.txt` 0.63.0, `docs/research/RB1_OPENAPI.yaml` 0.63.0, `scripts/report.sh` header 0.63.0.
- Isi: T109 (LTC gate + CI), `ltc/` vendored LTC v0.2.1, `.github/workflows/ltc-acceptance.yml`,
  `scripts/ltc_gate.py`, `docs/LTC_REDBEAN.md`, catatan proprietary di README, `docs/INSIGHTS.md`
  siklus 7 catatan implementasi; model card `Benchmark Version` = T07–T109.
- Aset `releases/v0.63.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.62.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.63.0: 504.704 B (tidak berubah, 0 peringatan kompilasi); artefak B4 825.388 B
  (2,39%), sisa 33.777.620 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T109` (94 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=825388/34603008
  checksums=63 openapi=ok ctest=ok`; `LTC CI ACCEPTANCE: PASS`; `LTC gate: OK (profile red-bean,
  freepi dilarang)`.

## 213. T110 — `POST /v1/vault/ask` dengan `round` + `expect` (INSIGHTS P10, v0.64.0)

- `POST /v1/vault/ask` menerima field opsional `round` (`half-up|half-even|trunc`, default
  `half-up`) dan `expect` (angka JSON atau string numerik); respons JSON menambah `expect`
  (string) dan `match` (boolean); `UNKNOWN` + `expect` → `known:false`, `match:false`, `source`
  kosong; angka harapan dibandingkan numerik ter-normalisasi (`15.0` = `15`, `-1.20` = `-1.2`);
  nilai `round`/`expect` invalid (termasuk `null`, boolean, `1e2`) → **400**; tanpa `expect`
  respons tidak berubah; `source` berkas vault pemenang tetap dikembalikan.
- `vault_ask` menerima `RoundMode` (default `HalfUp`) dan meneruskannya ke `format_input_result`,
  `format_answer`, `format_sentence_field`; `vault_answer_json` menerima `has_expect`/`expect_raw`/
  `expect_norm` (default tidak mengubah pemanggil CLI `vault ask --json`).
- `tests/accept/T110.sh` (server start/stop bersih, `kill -0` di loop tunggu): 10 kelompok
  skenario — default half-up 1.25 → 1.3 (`source` base.rbn, tanpa expect/match); `round`
  half-up/half-even/trunc (1.25 → 1.3/1.2/1.2, 1.75 trunc → 1.7); `expect` cocok (half-even +
  1.2 → `match:true`, source base.rbn); `expect` beda (1.3 → `match:false`, HTTP 200); default
  half-up + expect 1.3; normalisasi `15.0` dan `-1.20`; `UNKNOWN` + expect; `round` invalid
  (`half-away`, `5`, `null`) → 400; `expect` invalid (`abc`, `true`, `null`, `"1e2"`) → 400;
  server tetap hidup. Hasil: `T110 OK`.
- `docs/research/RB1_OPENAPI.yaml`: `/v1/vault/ask` request properties `round` (enum + default)
  dan `expect` (number), response properties `expect` + `match`; versi 0.64.0; path tetap 16
  (`OPENAPI_OK paths=16 version=0.64.0`).

## 214. Rilis v0.64.0 "Audit HTTP `POST /v1/vault/ask` (`round` + `expect`) + INSIGHTS siklus 8" (2026-12-31)

- Versi: `CMakeLists.txt` 0.64.0, `docs/research/RB1_OPENAPI.yaml` 0.64.0, `scripts/report.sh` header 0.64.0.
- Isi: T110 (P10 audit vault HTTP), `docs/INSIGHTS.md` siklus 8 (RFC 9110 HTTP Semantics; W3C
  PROV-O; P10 selesai; kandidat P8/P9/P11/P12), OpenAPI `/v1/vault/ask` diperbarui; model card
  `Benchmark Version` = T07–T110.
- Aset `releases/v0.64.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.63.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.64.0: 508.952 B, 0 peringatan kompilasi; artefak B4 832.076 B (2,40%), sisa 33.770.932 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T110` (95 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=832076/34603008
  checksums=64 openapi=ok ctest=ok`.

- Catatan v0.64.0: temuan minor HOME-4 atas v0.63.0 (`ltc/__pycache__/*.pyc` dan
  `scripts/__pycache__/ltc_gate.cpython-313.pyc` ikut ter-commit) diperbaiki — berkas pyc
  dihapus dari repo, `.gitignore` menambah `__pycache__/`, `*.pyc`, `reports/local/`; gate
  `scripts/ltc_gate.py` kini memindai baris baru diff staged + berkas baru penuh (menghindari
  false positive `api_key_assignment` pada kode lama di `src/main.cpp`).

## 215. T111 — `rb1 vault ask --round/--expect` (INSIGHTS P12, v0.65.0)

- `rb1 vault ask <vault.idx> <instruction> <numbers>` menerima `--round`
  (`half-up|half-even|trunc`, default `half-up`) dan `--expect <nilai>`: teks tetap
  `EXPERT=… RESULT=… ROUTER_MARGIN=… SOURCE=…` lalu `AUDIT=COCOK`/`AUDIT=BEDA` dengan exit
  0/1; `--json` menambah `expect`/`match` dan tetap memuat `source`; `UNKNOWN` + `--expect` →
  `UNKNOWN` + `AUDIT=BEDA` exit 1 (JSON `known:false`, `match:false`, `source:""`);
  normalisasi numerik (`15.0` = `15`, `-1.20` = `-1.2`); `--record` + `--expect` tetap merekam
  fakta integer; galat `Invalid round mode: …`, `Missing round mode`, `Invalid expect value: …`,
  `Missing expect value`.
- `tests/accept/T111.sh`: 10 kelompok skenario — default half-up 1.25 → 1.3; `--round`
  half-up/half-even/trunc (1.25 → 1.3/1.2/1.2; 1.75 trunc → 1.7); `--expect` cocok (half-even
  + 1.2 → `AUDIT=COCOK` exit 0); `--expect` beda (1.3 → `AUDIT=BEDA` exit 1); `--json` cocok/beda
  (match true/false, exit 0/1, `source` base.rbn); JSON tanpa `--expect` tidak berubah;
  normalisasi `15.0` dan `-1.20`; `UNKNOWN` + `--expect` (teks + JSON); galat opsi; `--record`
  + `--expect` (fakta `jumlahkan | 7 8 | 15` tertulis, `AUDIT=COCOK`). Hasil: `T111 OK`.

## 216. Rilis v0.65.0 "`rb1 vault ask --round/--expect` (INSIGHTS P12) + INSIGHTS siklus 9" (2026-12-31)

- Versi: `CMakeLists.txt` 0.65.0, `docs/research/RB1_OPENAPI.yaml` 0.65.0, `scripts/report.sh` header 0.65.0.
- Isi: T111 (P12 paritas CLI ↔ HTTP vault), `docs/INSIGHTS.md` siklus 9 (The Twelve-Factor App
  X Dev/prod parity; POSIX.1-2024 Utility Conventions Exit Status; P12 selesai; kandidat P8,
  P9, P11, P13), usage `rb1 --help` vault ask, `docs/research/RB1_API_V1.md`; model card
  `Benchmark Version` = T07–T111.
- Aset `releases/v0.65.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.64.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.65.0: 508.952 B, 0 peringatan kompilasi; artefak B4 834.077 B (2,41%), sisa 33.768.931 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T111` (96 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=834077/34603008
  checksums=65 openapi=ok ctest=ok`.

## 217. T112 — `BATCH_AUDIT_JSON` (P8) + `rb1 batch --csv --out` (P11), v0.66.0

- P8: setiap audit `rb1 batch` (`--expect`/`--expect-file`, JSONL maupun `--csv`) mencetak
  `BATCH_AUDIT_JSON {"total":N,"cocok":X,"beda":Y}` di stderr bersama baris lama
  `BATCH_AUDIT total=N cocok=X beda=Y`; tanpa audit stderr tetap kosong.
- P11: `rb1 batch <model> --csv --out <path>` menulis CSV RFC 4180 ke berkas (stdout kosong,
  berkas lama ditimpa); `--out` tanpa `--csv` ditolak (`--out requires --csv`); path hilang →
  `Missing out path`; gagal buka → `Cannot open out file: <path>`; exit code dan ringkasan
  audit tetap sama; `--out` hanya untuk `--csv`.
- `tests/accept/T112.sh`: 9 kelompok skenario — JSON audit campuran (3,2,1) + baris teks,
  semua cocok (3,3,0), baris error/UNKNOWN ikut dihitung (2,0,2), CSV + JSON, tanpa audit
  stderr kosong, `--out` isi sama dengan mode stdout + stdout kosong, `--out` + audit
  (COCOK/BEDA di berkas, ringkasan + JSON di stderr, exit 1), overwrite/truncate, galat
  `--out` tanpa `--csv` / missing path / cannot open. Hasil: `T112 OK`.

## 218. Rilis v0.66.0 "Ringkasan audit JSON `BATCH_AUDIT_JSON` (P8) + `rb1 batch --csv --out` (P11) + INSIGHTS siklus 10" (2026-12-31)

- Versi: `CMakeLists.txt` 0.66.0, `docs/research/RB1_OPENAPI.yaml` 0.66.0, `scripts/report.sh` header 0.66.0.
- Isi: T112 (P8 + P11), `docs/INSIGHTS.md` siklus 10 (The Twelve-Factor App XI Logs; JSON
  Lines; P8 + P11 selesai; kandidat P9, P13, P14), usage `rb1 --help` batch, `docs/research/RB1_API_V1.md`;
  model card `Benchmark Version` = T07–T112.
- Aset `releases/v0.66.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.65.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.66.0: 509.208 B, 0 peringatan kompilasi; artefak B4 835.741 B (2,42%), sisa 33.767.267 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T112` (97 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=835741/34603008
  checksums=66 openapi=ok ctest=ok`.

## 219. T113 — dataset luas hutan World Bank + benchmark lintas sumber v12 (16 sumber, 1657 tugas)

- `data/worldbank_forest_2019_2023.txt`: indikator `AG.LND.FRST.K2` (luas hutan, km persegi),
  10 negara × 5 tahun = 50 baris data, semua 1 desimal, header indikator + URL + lastupdated
  2026-12-16; nilai API dibulatkan ROUND_HALF_UP ke 1 desimal (min 32.030,0; maks 5.049.952,9).
- `scripts/benchmark_worldbank_forest_tasks.sh`: 110 tugas (7 agregat + DIFF/PERCENT/MODE/RANK)
  dengan `--decimals 1`, ekspektasi awk terpisah → `Lulus: 110/110`; laporan
  `reports/BENCHMARK_WORLDBANK_FOREST_V1.md`.
- `scripts/benchmark_rb2_crosssource_v12.sh`: 16 sumber (agregat repo + 15 indikator World
  Bank) → `RB2_CROSSSOURCE_BENCH_V12_OK total=1657/1657 sources=16`; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V12.md`.
- `tests/accept/T113.sh`: dataset 50 baris 1 desimal + indikator, benchmark luas hutan
  110/110 (baris Indonesia SUM/RANK), benchmark v12 1657/1657 dari 16 sumber. Hasil: `T113 OK`.

## 220. Rilis v0.67.0 "Benchmark lintas sumber v12 (P9: luas hutan World Bank) + INSIGHTS siklus 11" (2026-12-31)

- Versi: `CMakeLists.txt` 0.67.0, `docs/research/RB1_OPENAPI.yaml` 0.67.0, `scripts/report.sh` header 0.67.0.
- Isi: dataset + benchmark luas hutan (T113), benchmark lintas sumber v12 (16 sumber,
  1657/1657), `docs/INSIGHTS.md` siklus 11 (World Bank `AG.LND.FRST.K2`; FAO FRA 2025; P9
  selesai; kandidat P13, P14), audit v12, artefak B4 15 dataset World Bank, model card
  `Benchmark Version` = T07–T113.
- Aset `releases/v0.67.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.66.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.67.0: 509.208 B, 0 peringatan kompilasi; artefak B4 837.445 B (2,42%), sisa 33.765.563 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T113` (98 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=837445/34603008
  checksums=67 openapi=ok ctest=ok`.

## 221. T114 — `rb1 vault ask --from-file <path>` (INSIGHTS P13)

- `rb1 vault ask <vault.idx> <instruction> [<numbers> | --from-file <path>]` membaca angka
  dari berkas teks/CSV lewat `load_numbers_file` (pemisah spasi/tab/koma/titik koma, komentar
  `#` diabaikan, berkas kosong ditolak `Empty numbers file: <path>`), bermakna sama dengan
  argumen posisi `<numbers>`; kompatibel `--decimals`, `--round`, `--expect`, `--json`,
  `--fuzzy`, `--synonyms`, `--record` (fakta direkam dari angka berkas; `--record` +
  `--decimals` tetap ditolak).
- Galat: `Missing from-file path`, `Cannot combine numbers argument with --from-file`,
  `Cannot open numbers file: <path>`, `Empty numbers file: <path>`,
  `Missing numbers (or --from-file)`; argumen < 5 → usage `rb1 vault ask`.
- Usage `rb1 --help` baris `vault ask` + `docs/research/RB1_API_V1.md` diperbarui.
- `tests/accept/T114.sh`: 15 kelompok skenario (teks/CSV/campuran/desimal, round+expect,
  json+expect, record+vault facts, kombinasi ditolak, berkas hilang/kosong/token invalid,
  desimal tanpa --decimals, perilaku lama, opsi asing, usage). Hasil: `T114 OK`.

## 222. Rilis v0.68.0 "`rb1 vault ask --from-file <path>` (INSIGHTS P13) + INSIGHTS siklus 12" (2026-12-31)

- Versi: `CMakeLists.txt` 0.68.0, `docs/research/RB1_OPENAPI.yaml` 0.68.0, `scripts/report.sh` header 0.68.0.
- Isi: `rb1 vault ask --from-file <path>` (T114), `docs/INSIGHTS.md` siklus 12 (Python
  argparse "Arguments read from a file"; curl `-K, --config <file>`; P13 selesai; kandidat
  P14 `batch --allow-beda N`, P15 `batch --from-file`), usage + `RB1_API_V1.md`, model card
  `Benchmark Version` = T07–T114.
- Aset `releases/v0.68.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.67.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.68.0: 513.392 B, 0 peringatan kompilasi; artefak B4 842.843 B (2,44%), sisa 33.760.165 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T114` (99 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=842843/34603008
  checksums=68 openapi=ok ctest=ok`.

## 223. T115 — `rb1 batch --allow-beda N` (INSIGHTS P14)

- `rb1 batch <model> ... --allow-beda N` (dengan `--expect`/`--expect-file`) → exit 0 bila
  `beda <= N`, exit 1 bila `beda > N`; default 0 mempertahankan perilaku lama; baris
  `BATCH_AUDIT` + `BATCH_AUDIT_JSON` dan keluaran JSONL/CSV tidak berubah; berlaku untuk
  JSONL, `--csv`, `--csv --out`, stdin; flag terakhir menang.
- Galat: `--allow-beda requires --expect or --expect-file` (termasuk nilai 0 tanpa audit),
  `Missing allow-beda value`, `Invalid integer: <nilai>`, `Invalid allow-beda (0..1000000)`.
- Usage `rb1 --help` baris `batch` + `docs/research/RB1_API_V1.md` diperbarui.
- `tests/accept/T115.sh`: 12 kelompok skenario. Hasil: `T115 OK`.

## 224. Rilis v0.69.0 "`rb1 batch --allow-beda N` (INSIGHTS P14) + INSIGHTS siklus 13" (2026-12-31)

- Versi: `CMakeLists.txt` 0.69.0, `docs/research/RB1_OPENAPI.yaml` 0.69.0, `scripts/report.sh` header 0.69.0.
- Isi: `rb1 batch --allow-beda N` (T115), `docs/INSIGHTS.md` siklus 13 (ESLint CLI
  `--max-warnings`; GitLab CI/CD `allow_failure:exit_codes`; P14 selesai; kandidat P15
  `batch --from-file`, P16 B2 gelombang 13), usage + `RB1_API_V1.md`, model card
  `Benchmark Version` = T07–T115.
- Aset `releases/v0.69.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.68.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.69.0: 513.392 B, 0 peringatan kompilasi; artefak B4 843.785 B (2,44%), sisa 33.759.223 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T115` (100 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=843785/34603008
  checksums=69 openapi=ok ctest=ok`.

## 225. T116 — `rb1 batch --from-file <path>` (INSIGHTS P15)

- `rb1 batch <model> [--from-file <path>] ...` membaca baris input batch dari berkas
  (bukan stdin); stdin tidak dibaca; kompatibel `--expect`, `--allow-beda N`, `--csv`,
  `--csv --out`, `--decimals`, `--round`, `--fuzzy`, `--synonyms`; flag terakhir menang;
  berkas kosong → tanpa output exit 0 (audit `total=0 cocok=0 beda=0`).
- Galat: `Missing from-file path` (termasuk path kosong), `Cannot open from-file: <path>`,
  `Cannot combine --from-file with --expect-file`.
- Usage `rb1 --help` baris `batch` + `docs/research/RB1_API_V1.md` diperbarui.
- `tests/accept/T116.sh`: 12 kelompok skenario. Hasil: `T116 OK`.

## 226. Rilis v0.70.0 "`rb1 batch --from-file <path>` (INSIGHTS P15) + INSIGHTS siklus 14" (2026-12-31)

- Versi: `CMakeLists.txt` 0.70.0, `docs/research/RB1_OPENAPI.yaml` 0.70.0, `scripts/report.sh` header 0.70.0.
- Isi: `rb1 batch --from-file <path>` (T116), `docs/INSIGHTS.md` siklus 14 (Python `fileinput`;
  xargs `-a/--arg-file`; P15 selesai; kandidat P16 B2 gelombang 13, P17 `vault record
  --from-file`), usage + `RB1_API_V1.md`, model card `Benchmark Version` = T07–T116.
- Aset `releases/v0.70.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.69.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.70.0: 513.232 B, 0 peringatan kompilasi; artefak B4 844.779 B (2,44%), sisa 33.758.229 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T116` (101 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=844779/34603008
  checksums=70 openapi=ok ctest=ok`.

## 227. T117 — dataset inflasi World Bank + benchmark lintas sumber v13 (17 sumber, 1767 tugas)

- `data/worldbank_inflation_2019_2023.txt`: indikator `FP.CPI.TOTL.ZG` (inflasi harga
  konsumen, % tahunan), 10 negara × 5 tahun = 50 baris data, semua 1 desimal (termasuk
  negatif -0,2 dan nol), header indikator + URL + lastupdated 2026-12-16; nilai API
  dibulatkan ROUND_HALF_UP ke 1 desimal (min -0,2; maks 24,7).
- `scripts/benchmark_worldbank_inflation_tasks.sh`: 110 tugas (7 agregat + DIFF/PERCENT/
  MODE/RANK) dengan `--decimals 1`, ekspektasi awk terpisah → `Lulus: 110/110`; laporan
  `reports/BENCHMARK_WORLDBANK_INFLATION_V1.md`.
- `scripts/benchmark_rb2_crosssource_v13.sh`: 17 sumber (agregat repo + 16 indikator World
  Bank) → `RB2_CROSSSOURCE_BENCH_V13_OK total=1767/1767 sources=17`; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V13.md`.
- `tests/accept/T117.sh`: dataset 50 baris 1 desimal + indikator, benchmark inflasi
  110/110 (baris Indonesia SUM/RANK), benchmark v13 1767/1767 dari 17 sumber. Hasil: `T117 OK`.

## 228. Rilis v0.71.0 "Benchmark lintas sumber v13 (P16: inflasi World Bank) + INSIGHTS siklus 15" (2026-12-31)

- Versi: `CMakeLists.txt` 0.71.0, `docs/research/RB1_OPENAPI.yaml` 0.71.0, `scripts/report.sh` header 0.71.0.
- Isi: dataset + benchmark inflasi (T117), benchmark lintas sumber v13 (17 sumber,
  1767/1767), `docs/INSIGHTS.md` siklus 15 (World Bank `FP.CPI.TOTL.ZG` — IMF IFS, CC
  BY-4.0; World Bank Indicators API docs; P16 selesai; kandidat P17, P18), audit v13,
  artefak B4 16 dataset World Bank, model card `Benchmark Version` = T07–T117.
- Aset `releases/v0.71.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.70.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.71.0: 513.232 B, 0 peringatan kompilasi; artefak B4 846.240 B (2,44%), sisa 33.756.768 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T117` (102 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1767/1767 sources=17 artifact=846240/34603008
  checksums=71 openapi=ok ctest=ok`.

## 229. T118 — `rb1 vault record --from-file <path>` (INSIGHTS P17)

- `rb1 vault record <vault.idx> <facts.txt> --from-file <path> [--json]` membaca fakta batch
  `instruksi | angka` dari berkas (komentar `#`, baris kosong, CRLF); validasi atomik tetap;
  keluaran teks `RECORDED … APPENDED=0|1` dan JSONL sama dengan `--batch`; berkas kosong →
  tanpa output exit 0; idempoten.
- Galat: `Missing from-file path` (termasuk path kosong), `Cannot open from-file: <path>`,
  `Cannot combine --batch with --from-file` (dua arah), `Unknown vault option: <opsi>`.
- Usage `rb1 --help` baris `vault record` + `docs/research/RB1_API_V1.md` diperbarui.
- `tests/accept/T118.sh`: 13 kelompok skenario. Hasil: `T118 OK`.
- Perbaikan flake: `tests/accept/T104.sh` memakai here-string untuk cek keluaran multi-baris
  `--sentence` (menghindari SIGPIPE `echo | grep -q` dengan `pipefail` saat beban tinggi).

## 230. Rilis v0.72.0 "`rb1 vault record --from-file <path>` (INSIGHTS P17) + INSIGHTS siklus 16" (2026-12-31)

- Versi: `CMakeLists.txt` 0.72.0, `docs/research/RB1_OPENAPI.yaml` 0.72.0, `scripts/report.sh` header 0.72.0.
- Isi: `rb1 vault record --from-file <path>` (T118), `docs/INSIGHTS.md` siklus 16 (PostgreSQL
  psql `-f/--file`; SQLite CLI `.read FILE`; P17 selesai; kandidat P18 B2 gelombang 14, P19
  validasi akhir bulan + dossier kesiapan), usage + `RB1_API_V1.md`, model card
  `Benchmark Version` = T07–T118.
- Aset `releases/v0.72.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.71.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.72.0: 513.232 B, 0 peringatan kompilasi; artefak B4 848.526 B (2,45%), sisa 33.754.482 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T118` (103 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1767/1767 sources=17 artifact=848526/34603008
  checksums=72 openapi=ok ctest=ok`.

## 231. T119 — Benchmark belanja kesehatan World Bank + lintas sumber v14 (INSIGHTS P18, 2026-12-31)

- Dataset baru `data/worldbank_health_2019_2023.txt`: indikator `SH.XPD.CHEX.GD.ZS` (current
  health expenditure % of GDP), 10 negara × 5 tahun = 50 baris, 1 desimal (2.7–18.5),
  lastupdated 2026-12-16; sumber World Bank API + WHO Global Health Expenditure Database.
- `scripts/benchmark_worldbank_health_tasks.sh`: 110 tugas (7 agregat + DIFF/PERCENT/MODE/RANK),
  ekspektasi awk terpisah → 110/110; laporan `reports/BENCHMARK_WORLDBANK_HEALTH_V1.md`.
- `scripts/benchmark_rb2_crosssource_v14.sh`: 18 sumber data nyata (repo + 17 indikator World
  Bank) → `RB2_CROSSSOURCE_BENCH_V14_OK total=1877/1877 sources=18`; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V14.md`.
- `scripts/audit_validation.sh` memakai v14 → `RB2_AUDIT_OK cross=1877/1877 sources=18`;
  `tests/accept/T84.sh` diperbarui; `scripts/benchmark_artifact_size.sh` menghitung 17 dataset
  World Bank (label `Data (alias, sinonim, 17 dataset World Bank)`); `tests/accept/T82.sh`
  diperbarui.
- `tests/accept/T119.sh`: dataset 50 baris 1 desimal + indikator di header; benchmark
  kesehatan 110/110; lintas sumber v14 1877/1877 dari 18 sumber. Hasil: `T119 OK`.
- `docs/INSIGHTS.md` siklus 17: World Bank `SH.XPD.CHEX.GD.ZS` + WHO Global Health Expenditure
  Database; P18 selesai; kandidat siklus 18 (P19 validasi akhir bulan + dossier kesiapan
  RB1/RB2, P20 B2 gelombang 15).

## 232. Rilis v0.73.0 "Benchmark lintas sumber v14 (P18: belanja kesehatan World Bank) + INSIGHTS siklus 17" (2026-12-31)

- Versi: `CMakeLists.txt` 0.73.0, `docs/research/RB1_OPENAPI.yaml` 0.73.0, `scripts/report.sh` header 0.73.0.
- Isi: dataset belanja kesehatan World Bank `SH.XPD.CHEX.GD.ZS` (T119), benchmark lintas
  sumber v14 1877/1877 dari 18 sumber, `docs/INSIGHTS.md` siklus 17 (World Bank API + WHO
  Global Health Expenditure Database; P18 selesai; kandidat P19/P20), model card
  `Benchmark Version` = T07–T119.
- Aset `releases/v0.73.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.72.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.73.0: 513.232 B, 0 peringatan kompilasi; artefak B4 850.026 B (2,46%), sisa 33.752.982 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T119` (104 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1877/1877 sources=18 artifact=850026/34603008
  checksums=73 openapi=ok ctest=ok`.

## 233. Rilis v0.74.0 "Dossier kesiapan RB1/RB2 v3 (INSIGHTS P19) + INSIGHTS siklus 18" (2026-12-31)

- Versi: `CMakeLists.txt` 0.74.0, `docs/research/RB1_OPENAPI.yaml` 0.74.0, `scripts/report.sh` header 0.74.0.
- Isi: `reports/RB1_READINESS_V3.md` (dossier kesiapan RB1/RB2 berbasis bukti v0.73.0),
  `docs/INSIGHTS.md` siklus 18 (SLSA v1.0 + NIST SP 800-218 SSDF v1.1; P19 selesai; kandidat
  P20 B2 gelombang 15, P21 OPE-9 + validasi berkala), model card `Benchmark Version` =
  T07–T119.
- Aset `releases/v0.74.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.73.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.74.0: 513.232 B, 0 peringatan kompilasi; artefak B4 850.026 B (2,46%), sisa 33.752.982 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T119` (104 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1877/1877 sources=18 artifact=850026/34603008
  checksums=74 openapi=ok ctest=ok`.

## 234. T120 — Benchmark pertumbuhan PDB World Bank + lintas sumber v15 (INSIGHTS P20, 2026-12-31)

- Dataset baru `data/worldbank_gdp_growth_2019_2023.txt`: indikator `NY.GDP.MKTP.KD.ZG` (GDP
  growth annual %), 10 negara × 5 tahun = 50 baris, 1 desimal, 11 nilai negatif (termasuk
  2020), lastupdated 2026-12-16; sumber World Bank API + WDI Economy.
- `scripts/benchmark_worldbank_gdp_growth_tasks.sh`: 110 tugas (7 agregat + DIFF/PERCENT/MODE/RANK),
  ekspektasi awk terpisah dengan pembulatan negatif simetris → 110/110; laporan
  `reports/BENCHMARK_WORLDBANK_GDP_GROWTH_V1.md`.
- `scripts/benchmark_rb2_crosssource_v15.sh`: 19 sumber data nyata (repo + 18 indikator World
  Bank) → `RB2_CROSSSOURCE_BENCH_V15_OK total=1987/1987 sources=19`; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V15.md`.
- `scripts/audit_validation.sh` memakai v15 → `RB2_AUDIT_OK cross=1987/1987 sources=19`;
  `tests/accept/T84.sh` diperbarui; `scripts/benchmark_artifact_size.sh` menghitung 18 dataset
  World Bank (label `Data (alias, sinonim, 18 dataset World Bank)`); `tests/accept/T82.sh`
  diperbarui.
- `tests/accept/T120.sh`: dataset 50 baris 1 desimal (≥5 negatif, Indonesia 2020 negatif);
  benchmark pertumbuhan PDB 110/110 termasuk cek PERCENT negatif Germany -91.0 / Japan -233.0;
  lintas sumber v15 1987/1987 dari 19 sumber. Hasil: `T120 OK`.
- `docs/INSIGHTS.md` siklus 19: World Bank API `NY.GDP.MKTP.KD.ZG` + WDI Economy; P20 selesai;
  kandidat siklus 20 (P21 OPE-9 + validasi berkala, P22 B2 gelombang 16).

## 235. Rilis v0.75.0 "Benchmark lintas sumber v15 (INSIGHTS P20: pertumbuhan PDB World Bank) + INSIGHTS siklus 19" (2026-12-31)

- Versi: `CMakeLists.txt` 0.75.0, `docs/research/RB1_OPENAPI.yaml` 0.75.0, `scripts/report.sh` header 0.75.0.
- Isi: dataset pertumbuhan PDB World Bank `NY.GDP.MKTP.KD.ZG` (T120), benchmark lintas sumber
  v15 1987/1987 dari 19 sumber, `docs/INSIGHTS.md` siklus 19 (World Bank API + WDI Economy;
  P20 selesai; kandidat P21/P22), model card `Benchmark Version` = T07–T120.
- Aset `releases/v0.75.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.74.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.75.0: 513.232 B, 0 peringatan kompilasi; artefak B4 851.492 B (2,46%), sisa 33.751.516 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T120` (105 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1987/1987 sources=19 artifact=851492/34603008
  checksums=75 openapi=ok ctest=ok`.

## 236. Rilis v0.76.0 "P21: perbaikan OPE-10 (here-string tests/accept) + OPE-9 (aset v0.1.0) + validasi berkala + INSIGHTS siklus 20" (2026-12-31)

- Versi: `CMakeLists.txt` 0.76.0, `docs/research/RB1_OPENAPI.yaml` 0.76.0, `scripts/report.sh` header 0.76.0.
- Isi: OPE-10 — 242 baris `echo | grep -q` di 47 berkas `tests/accept/*.sh` menjadi here-string
  (325 here-string di 79 berkas); OPE-9 — aset GitHub Release v0.1.0 diselaraskan dengan tag
  (`sha256sum -c SHA256SUMS` 5/5 OK, 9 aset); `reports/RB1_PERIODIC_VALIDATION_2026_12_31.md`;
  `docs/INSIGHTS.md` siklus 20 (GitHub Docs About releases + GNU Coreutils sha2 utilities;
  P21 selesai; kandidat P22 B2 gelombang 16, P23 Sprint 1 CSTLR-CPM).
- Aset `releases/v0.76.0/`: model `.rbn` 471 B + `.rbn1` 135 B (byte-identik v0.2.0–v0.75.0),
  `data/aliases.txt`, `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.76.0: 513.232 B, 0 peringatan kompilasi; artefak B4 851.492 B (2,46%), sisa 33.751.516 B.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T120` (105 baris), `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=1987/1987 sources=19 artifact=851492/34603008
  checksums=76 openapi=ok ctest=ok`.

## 237. T121 — Benchmark langganan seluler World Bank + lintas sumber v16 (P22 gelombang 16, 2026-12-31)

- Dataset: `data/worldbank_mobile_2019_2023.txt` — indikator `IT.CEL.SETS.P2` (langganan seluler
  per 100 penduduk), 10 negara x 5 tahun 2019-2023 (50 baris, 1 desimal ROUND_HALF_UP,
  lastupdated 2026-12-16).
- Benchmark: `scripts/benchmark_worldbank_mobile_tasks.sh` 110/110 tugas (`--decimals 1`);
  laporan `reports/BENCHMARK_WORLDBANK_MOBILE_V1.md`.
- Integrasi: `scripts/benchmark_rb2_crosssource_v16.sh` — 20 sumber, 2097/2097 tugas;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V16.md`; audit validasi memakai v16; artefak B4
  menyertakan dataset seluler.
- Bukti: `bash tests/accept/T121.sh build/rb1` → `T121 OK`; `benchmark_rb2_crosssource_v16.sh`
  → `RB2_CROSSSOURCE_BENCH_V16_OK total=2097/2097 sources=20`; `RB2_CROSSSOURCE_BENCH_V16_OK`.

## 238. Rilis v0.77.0 "P22: B2 gelombang 16 (indikator World Bank ke-19 — langganan seluler) + INSIGHTS siklus 21" (2026-12-31)

- Versi: `CMakeLists.txt` 0.77.0, `docs/research/RB1_OPENAPI.yaml` 0.77.0, `scripts/report.sh` header 0.77.0.
- Isi: dataset `IT.CEL.SETS.P2` (langganan seluler per 100 penduduk, 10 negara x 5 tahun,
  1 desimal) + benchmark 110/110 + lintas sumber v16 2097/2097 dari 20 sumber + T121;
  `docs/INSIGHTS.md` siklus 21 (ITU Facts and Figures 2026 + metadata World Bank API
  `IT.CEL.SETS.P2` + WDI); model byte-identik v0.2.0–v0.76.0.
- Aset `releases/v0.77.0/`: model `.rbn` 471 B + `.rbn1` 135 B, `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.77.0: 513.232 B; artefak B4 853.044 B (2,47%), 19 dataset World Bank.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T121`, `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=2097/2097 sources=20`.

## 239. T122 — Benchmark penggunaan energi World Bank + lintas sumber v17 (P24 gelombang 17, 2026-12-31)

- Dataset: `data/worldbank_energy_use_2019_2023.txt` — indikator `EG.USE.PCAP.KG.OE` (penggunaan
  energi per kapita, kg setara minyak; sumber IEA), 10 negara x 5 tahun 2019-2023 (50 baris,
  1 desimal ROUND_HALF_UP, lastupdated 2026-12-16, nilai 320,9-6700,9).
- Benchmark: `scripts/benchmark_worldbank_energy_use_tasks.sh` 110/110 tugas (`--decimals 1`);
  laporan `reports/BENCHMARK_WORLDBANK_ENERGY_USE_V1.md`.
- Integrasi: `scripts/benchmark_rb2_crosssource_v17.sh` — 21 sumber, 2207/2207 tugas;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V17.md`; audit validasi memakai v17; T84 diperbarui;
  artefak B4 menyertakan dataset energi.
- Bukti: `bash tests/accept/T122.sh build/rb1` → `T122 OK`; `benchmark_rb2_crosssource_v17.sh`
  → `RB2_CROSSSOURCE_BENCH_V17_OK total=2207/2207 sources=21`.

## 240. Rilis v0.78.0 "P24: B2 gelombang 17 (indikator World Bank ke-20 — penggunaan energi) + INSIGHTS siklus 22" (2026-12-31)

- Versi: `CMakeLists.txt` 0.78.0, `docs/research/RB1_OPENAPI.yaml` 0.78.0, `scripts/report.sh` header 0.78.0.
- Isi: dataset `EG.USE.PCAP.KG.OE` (penggunaan energi per kapita kg setara minyak, 10 negara x
  5 tahun, 1 desimal) + benchmark 110/110 + lintas sumber v17 2207/2207 dari 21 sumber + T122;
  `docs/INSIGHTS.md` siklus 22 (IEA Energy Statistics Data Browser + WEO 2026 + metadata
  World Bank API `EG.USE.PCAP.KG.OE`); model byte-identik v0.2.0–v0.77.0.
- Aset `releases/v0.78.0/`: model `.rbn` 471 B + `.rbn1` 135 B, `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.78.0: 513.232 B; artefak B4 854.653 B (2,47%), 20 dataset World Bank.
- Bukti: `bash scripts/verify.sh` → `LULUS T07–T122`, `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=2207/2207 sources=21`.

## 241. Rilis v0.79.0 "P25: hardening verify.sh (TMPDIR otomatis) + INSIGHTS siklus 23" (2027-01-01)

- Versi: `CMakeLists.txt` 0.79.0, `docs/research/RB1_OPENAPI.yaml` 0.79.0, `scripts/report.sh` header 0.79.0.
- Isi: `scripts/verify.sh` otomatis memakai `.rb1-verify-tmp` di direktori induk repo bila
  `TMPDIR` kosong dan `/tmp` bebas < 1 GiB (log `TMPDIR=... (bebas /tmp N KB < 1048576 KB)`,
  cleanup trap EXIT; PR #230; blok TMPDIR setelah `flock` menutup OPE-11); `docs/INSIGHTS.md` siklus 23 (GNU Coreutils mktemp + Linux
  kernel tmpfs + Python tempfile + POSIX.1-2024 TMPDIR); model byte-identik v0.2.0–v0.78.0.
- Aset `releases/v0.79.0/`: model `.rbn` 471 B + `.rbn1` 135 B, `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.79.0: 513.232 B; artefak B4 854.653 B (2,47%), 20 dataset World Bank.
- Bukti: `bash -n scripts/verify.sh` OK; deteksi TMPDIR teruji (avail 226.484 KB → trigger,
  `TMPDIR=/x` dipertahankan); `verify.sh` → `LULUS T07–T122`, `VERIFIKASI LULUS`;
  `audit_validation.sh` → `RB2_AUDIT_OK cross=2207/2207 sources=21 checksums=79`.

## 242. P26 integrasi lintas sumber v18 + T123 (2027-01-01)

- Indikator World Bank ke-21 `SP.DYN.TFRT.IN` (tingkat fertilitas total, kelahiran per perempuan):
  `data/worldbank_fertility_2019_2023.txt` 10 negara x 5 tahun, 50 baris, 1 desimal ROUND_HALF_UP,
  lastupdated 2026-12-16, nilai 1,0-4,9; `scripts/benchmark_worldbank_fertility_tasks.sh` 110/110.
- `scripts/benchmark_rb2_crosssource_v18.sh`: 22 sumber (agregat repo + 21 indikator World Bank),
  **RB2_CROSSSOURCE_BENCH_V18_OK total=2317/2317 sources=22**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V18.md`.
- `tests/accept/T123.sh` -> `T123 OK`; T84 + `scripts/audit_validation.sh` memakai v18 (T07–T123);
  `scripts/benchmark_artifact_size.sh` menyertakan dataset fertilitas (21 dataset World Bank).
- Bukti: `bash tests/accept/T123.sh build/rb1` -> `T123 OK`.

## 243. Rilis v0.80.0 "P26: B2 gelombang 18 (indikator World Bank ke-21 — tingkat fertilitas) + INSIGHTS siklus 24" (2027-01-01)

- Versi: `CMakeLists.txt` 0.80.0, `docs/research/RB1_OPENAPI.yaml` 0.80.0, `scripts/report.sh` header 0.80.0.
- Isi: dataset `SP.DYN.TFRT.IN` (tingkat fertilitas total, 10 negara x 5 tahun, 1 desimal,
  1,0-4,9) + benchmark 110/110 + lintas sumber v18 2317/2317 dari 22 sumber + T123; OPE-12
  (here-string T109 + 9 baris `--help` T102-T118); T82 label 21 dataset; `docs/INSIGHTS.md`
  siklus 24 (metadata World Bank API `SP.DYN.TFRT.IN` + UN DESA WPP 2024 + World Bank Data +
  UNFPA World Population Dashboard); model byte-identik v0.2.0–v0.79.0.
- Aset `releases/v0.80.0/`: model `.rbn` 471 B + `.rbn1` 135 B, `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.80.0: 513.232 B; artefak B4 856.140 B (2,47%), 21 dataset World Bank.
- Bukti: `bash scripts/verify.sh` -> `LULUS T07–T123`, `VERIFIKASI LULUS`;
  `audit_validation.sh` -> `RB2_AUDIT_OK cross=2317/2317 sources=22 checksums=80`.

## 244. P29 integrasi lintas sumber v19 + T124 (2027-01-01)

- Indikator World Bank ke-22 `IT.NET.BBND.P2` (langganan broadband tetap per 100 penduduk)
  varian 2 desimal: `data/worldbank_broadband_2019_2023_2dp.txt` 10 negara x 5 tahun, 50 baris,
  2 desimal ROUND_HALF_UP, lastupdated 2026-12-16, nilai 0,03-48,67;
  `scripts/benchmark_worldbank_broadband_decimal_tasks.sh` 110/110.
- `scripts/benchmark_rb2_crosssource_v19.sh`: 23 sumber (agregat repo + 22 indikator World Bank),
  **RB2_CROSSSOURCE_BENCH_V19_OK total=2427/2427 sources=23**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V19.md`.
- `tests/accept/T124.sh` -> `T124 OK`; T84 + `scripts/audit_validation.sh` memakai v19 (T07–T124);
  `scripts/benchmark_artifact_size.sh` + T82 memakai 22 dataset World Bank.
- Bukti: `bash tests/accept/T124.sh build/rb1` -> `T124 OK`.

## 245. Rilis v0.81.0 "P29: B2 gelombang 19 (indikator World Bank ke-22 — broadband tetap 2 desimal) + INSIGHTS siklus 25" (2027-01-01)

- Versi: `CMakeLists.txt` 0.81.0, `docs/research/RB1_OPENAPI.yaml` 0.81.0, `scripts/report.sh` header 0.81.0.
- Isi: dataset `IT.NET.BBND.P2` (broadband tetap per 100 penduduk, 10 negara x 5 tahun, 2
  desimal, 0,03-48,67) + benchmark 110/110 + lintas sumber v19 2427/2427 dari 23 sumber + T124;
  OPE-13 (here-string T116); T82 label 22 dataset; `docs/INSIGHTS.md` siklus 25 (metadata World
  Bank API `IT.NET.BBND.P2` + World Bank Data + ITU Facts and Figures 2024 + ITU DataHub);
  model byte-identik v0.2.0–v0.80.0.
- Aset `releases/v0.81.0/`: model `.rbn` 471 B + `.rbn1` 135 B, `data/aliases.txt`,
  `data/synonyms.txt`, `README.md`, `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS`.
- Biner Linux v0.81.0: 513.232 B; artefak B4 857.716 B (2,47%), 22 dataset World Bank.
- Bukti: `bash scripts/verify.sh` -> `LULUS T07–T124`, `VERIFIKASI LULUS`;
  `audit_validation.sh` -> `RB2_AUDIT_OK cross=2427/2427 sources=23 checksums=81`.
- **World Bank Agricultural Land & Cross-Source Benchmark v20 (RB2 B2, v0.82.0):** dataset World Bank `AG.LND.AGRI.ZS` (lahan pertanian % luas lahan, 2 desimal) `data/worldbank_agri_land_2019_2023_2dp.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 12,64–77,08) + `scripts/benchmark_worldbank_agri_land_decimal_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v20.sh` — **2537/2537 tugas dari 24 sumber data nyata** (repo + 23 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_AGRI_LAND_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V20.md` (T126)
- **Version Manager & Launcher `rb1-manager` (v0.82.0):** `scripts/rb1-manager.sh` — install/use/switch/reinstall/remove/list/current/run/path/remote/doctor; verifikasi SHA256 arsip rilis + smoke `rb1 --version`; data pengguna `$RB1_VM_HOME/data` aman; `packaging/rb1.desktop` + ikon `share/icons/rb1.{png,ico}` di arsip rilis; `docs/VERSION_MANAGER.md` (T125)
- **Dokumentasi visual + `docs/QUALITY.md` (v0.82.0):** `docs/assets/` (logo PNG/ICO, 2 screenshot, GIF 15 expert, WebM 8 dtk) + `scripts/make_visual_assets.sh`; `docs/QUALITY.md` Q1–Q10 checklist pengalaman inti produk utama
- **World Bank Under-5 Mortality & Cross-Source Benchmark v21 (RB2 B2, v0.83.0):** dataset World Bank `SH.DYN.MORT` (kematian balita per 1.000 kelahiran hidup, 1 desimal) `data/worldbank_under5_mortality_2019_2023.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 2,4–117,6) + `scripts/benchmark_worldbank_under5_mortality_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v21.sh` — **2647/2647 tugas dari 25 sumber data nyata** (repo + 24 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_UNDER5_MORTALITY_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V21.md` (T127)
- **Mode interaktif `rb1 repl` (2027-01-02):** `rb1 repl <model.rbn> [--decimals N] [--round …] [--fuzzy] [--synonyms] [--sentence] [--json]` — baris `instruksi | angka` dari stdin, komentar `#`/kosong diabaikan, `keluar`/`exit`/`quit` mengakhiri, galat per baris `ERROR: …`, ringkasan `REPL_DONE lines=… answered=… unknown=… errors=…` di stderr (T128, 9 kelompok skenario)
- **World Bank Population 65+ & Cross-Source Benchmark v22 (RB2 B2, 2027-01-02):** dataset World Bank `SP.POP.65UP.TO.ZS` (populasi usia 65+ % total populasi, 1 desimal) `data/worldbank_population_65plus_2019_2023.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 3,0–29,6) + `scripts/benchmark_worldbank_pop65_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v22.sh` — **2757/2757 tugas dari 26 sumber data nyata** (repo + 25 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_POP65_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V22.md` (T129)
- **World Bank PM2.5 Air Pollution & Cross-Source Benchmark v23 (RB2 B2, 2027-01-02):** dataset World Bank `EN.ATM.PM25.MC.M3` (PM2.5 paparan tahunan rata-rata µg/m³, 1 desimal) `data/worldbank_pm25_air_pollution_2019_2023.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 7,0–70,6) + `scripts/benchmark_worldbank_pm25_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v23.sh` — **2867/2867 tugas dari 27 sumber data nyata** (repo + 26 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_PM25_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V23.md` (T130)
- **Baseline Efisiensi T0 — red-bean tiny model (P35, 2027-01-02):** `scripts/benchmark_efficiency_baseline.sh` → `reports/EFFICIENCY_BASELINE_V1.md` — artefak B4 879.073 B (26 dataset; model 606 B, biner 521.952 B, data 41.786 B), latih 15 expert 2 epoch CPU (≈0,22 dtk), inferensi CLI ≈21,1 ms/kueri, kemampuan lintas sumber v23 2867/2867 (27 sumber); metrik kemampuan/byte, kemampuan/detik-latih, estimasi kasar FLOP latih 27.000, biaya $0 (asumsi); `tests/accept/T131.sh` → `T131 OK`; `docs/QUALITY.md` Q12; `docs/INSIGHTS-AI.md` §5–§6
- **Anggaran artefak ≤1 MB / T1 pemadatan (P36, 2027-01-02):** link `-s` GNU/Clang di `CMakeLists.txt` → biner Linux 466.328 B (dari 521.952 B, -10,7%); artefak B4 823.489 B (2,37% plafon 33 MB; model 606 B, data 41.786 B, source 313.131 B, vault 1.638 B), headroom 176.511 B terhadap anggaran 1.000.000 B; `scripts/benchmark_tiny_model_budget.sh` → `TINY_MODEL_BUDGET_OK total=823489 budget=1000000 headroom=176511 binary=466328 model=606`, `reports/TINY_MODEL_BUDGET_V1.md`; `tests/accept/T132.sh` → `T132 OK`; `reports/EFFICIENCY_BASELINE_V1.md` diukur ulang → 121,43 poin/MB artefak, 165.016,5 poin/MB model, latih 0,0842 dtk, inferensi 17,86 ms/kueri; T82/T128/T131 OK
- **Prototipe Artifact Distillation / T3 (P37, 2027-01-02):** `scripts/artifact_bank_v1.txt` (22 entri frasa → instruksi kanonik → expert; SIMULASI guru, bukan output API frontier) + `scripts/benchmark_artifact_distillation.sh` → `reports/ARTIFACT_DISTILLATION_V1.md`: 20 tugas parafrase tertutup, base RB1 4/20 benar (20,0%) → dengan bank 20/20 benar (100,0%), rasio pemulihan 1,00, gradient update 0; `tests/accept/T133.sh` → `T133 OK`; QUALITY Q13; `docs/INSIGHTS-AI.md` §5 T3
- **Prototipe kurasi data textbook / T2 (P38, 2027-01-02):** `scripts/benchmark_textbook_curation.sh` → `reports/TEXTBOOK_CURATION_V1.md`: guru RB1 kanonik melabeli 90 baris latih (15 expert × 3 varian × 2 set angka) + 19 validasi; hold-out 15 parafrase baru: base 1/15 benar (6,7%) → siswa terkurasi 15/15 benar (100,0%), gain +93,3 poin persen, latih 2 epoch CPU; catatan iterasi token generik gagal konsistensi latih; `tests/accept/T134.sh` → `T134 OK`; QUALITY Q14; `docs/INSIGHTS-AI.md` §6 T2
- **OPE-20 penyelarasan biner lokal vs arsip (P39, 2027-01-02):** `scripts/benchmark_tiny_model_budget.sh` mode `ARCHIVE_RB1` → `ARCHIVE_BINER_CHECK archive_binary=588256 archive_total=945417 archive_headroom=54583 archive_status=LULUS` (biner arsip v0.86.0 588.256 B vs lokal 466.328 B); `reports/TINY_MODEL_BUDGET_V1.md` tabel perbandingan; `tests/accept/T132.sh` → `T132 OK` (termasuk mode arsip + negatif); README/CHANGELOG/QUALITY Q12/INSIGHTS-AI/RB_RESEARCH_PROGRESS §91
- **World Bank Infant Mortality & Cross-Source Benchmark v24 (RB2 B2, 2027-01-02):** dataset World Bank `SP.DYN.IMRT.IN` (kematian bayi per 1.000 kelahiran hidup, 1 desimal) `data/worldbank_infant_mortality_2019_2023.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 1,8–70,2) + `scripts/benchmark_worldbank_infant_mortality_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v24.sh` — **2977/2977 tugas dari 28 sumber data nyata** (repo + 27 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_INFANT_MORTALITY_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V24.md` (T135)
- **World Bank Crude Birth Rate & Cross-Source Benchmark v25 (RB2 B2, 2027-01-02):** dataset World Bank `SP.DYN.CBRT.IN` (tingkat kelahiran kasar per 1.000 penduduk, 1 desimal) `data/worldbank_crude_birth_rate_2019_2023.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 6,0–34,7) + `scripts/benchmark_worldbank_crude_birth_rate_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v25.sh` — **3087/3087 tugas dari 29 sumber data nyata** (repo + 28 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_CRUDE_BIRTH_RATE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V25.md` (T136)
- **Prototipe Distilasi Output Reasoning / T4 (P41, 2027-01-02):** `scripts/benchmark_reasoning_distillation.sh` → `reports/REASONING_DISTILLATION_V1.md`: guru SIMULASI (bank T3) output reasoning untuk 14 tugas token-disjoint; siswa RB1 latih 2 epoch CPU (28 latih + 14 validasi): base 4/14 → siswa 14/14 = bank 14/14 (recovery 1,00; model siswa 565 B vs bank 863 B); hold-out 15: base 1/15, siswa 1/15, bank 0/15; `tests/accept/T137.sh` → `T137 OK`; QUALITY Q15; `docs/INSIGHTS-AI.md` status T4
- **World Bank Population Ages 0-14 & Cross-Source Benchmark v26 (RB2 B2, 2027-01-02):** dataset World Bank `SP.POP.0014.TO.ZS` (populasi usia 0-14 tahun % total populasi, 2 desimal) `data/worldbank_population_0_14_2019_2023_2dp.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 11,65–43,23) + `scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v26.sh` — **3197/3197 tugas dari 30 sumber data nyata** (repo + 29 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_POPULATION_0_14_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V26.md` (T138)
- **World Bank Out-of-Pocket Health Expenditure & Cross-Source Benchmark v27 (RB2 B2, 2027-01-02):** dataset World Bank `SH.XPD.OOPC.CH.ZS` (pengeluaran kesehatan out-of-pocket % belanja kesehatan saat ini, 2 desimal) `data/worldbank_oop_health_2019_2023_2dp.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 9,17–76,24) + `scripts/benchmark_worldbank_oop_health_decimal_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v27.sh` — **3307/3307 tugas dari 31 sumber data nyata** (repo + 30 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_OOP_HEALTH_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V27.md` (T139)
- **Benchmark Pemulihan Perilaku & Refresh / T5 (P45, 2027-01-02):** `scripts/benchmark_behavior_recovery.sh` → `reports/BEHAVIOR_RECOVERY_V1.md`: tiga prototipe (T3 bank artefak 20/20, T2 kurasi textbook 15/15, T4 distilasi reasoning 14/14) pada biner yang sama; rata-rata rasio pemulihan (siswa/target) 1,00; total waktu refresh ≈8 dtk (wall-clock, target <1 hari LULUS); biaya ASUMSI $0 (CPU lokal, tanpa API); catatan hold-out T4 (base 1/15, siswa 1/15, bank 0/15); `tests/accept/T140.sh` → `T140 OK`; QUALITY Q16; `docs/INSIGHTS-AI.md` status T5
- **World Bank Female Life Expectancy & Cross-Source Benchmark v28 (RB2 B2, 2027-01-02):** dataset World Bank `SP.DYN.LE00.FE.IN` (harapan hidup saat lahir perempuan, tahun, 2 desimal) `data/worldbank_life_expectancy_female_2019_2023_2dp.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 53,24–87,71) + `scripts/benchmark_worldbank_life_female_decimal_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v28.sh` — **3417/3417 tugas dari 32 sumber data nyata** (repo + 31 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_LIFE_FEMALE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V28.md` (T141)
- **World Bank Male Life Expectancy & Cross-Source Benchmark v29 (RB2 B2, 2027-01-02):** dataset World Bank `SP.DYN.LE00.MA.IN` (harapan hidup saat lahir laki-laki, tahun, 2 desimal) `data/worldbank_life_expectancy_male_2019_2023_2dp.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 52,71–81,56) + `scripts/benchmark_worldbank_life_male_decimal_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v29.sh` — **3527/3527 tugas dari 33 sumber data nyata** (repo + 32 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_LIFE_MALE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V29.md` (T142)
- **World Bank Forest Cover & Cross-Source Benchmark v30 (RB2 B2, 2027-01-02):** dataset World Bank `AG.LND.FRST.ZS` (tutupan hutan % luas lahan, 2 desimal) `data/worldbank_forest_cover_2019_2023_2dp.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 13,24–68,38) + `scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v30.sh` — **3637/3637 tugas dari 34 sumber data nyata** (repo + 33 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_FOREST_COVER_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V30.md` (T143)
- **World Bank Crude Death Rate & Cross-Source Benchmark v31 (RB2 B2, 2027-01-03):** dataset World Bank `SP.DYN.CDRT.IN` (tingkat kematian kasar per 1.000 penduduk, 1 desimal) `data/worldbank_crude_death_rate_2019_2023.txt` (10 negara × 5 tahun, 50 baris, lastupdated 2026-12-16, 6,5–13,0) + `scripts/benchmark_worldbank_crude_death_rate_tasks.sh` 110/110 + `scripts/benchmark_rb2_crosssource_v31.sh` — **3747/3747 tugas dari 35 sumber data nyata** (repo + 34 indikator World Bank); laporan `reports/BENCHMARK_WORLDBANK_CRUDE_DEATH_RATE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V31.md` (T144)
