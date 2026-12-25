# Tabel Progres Riset Red Bean

Dokumen hidup — diperbarui setiap kali ada kemajuan pada generasi mana pun.
Terakhir diperbarui: **2026-12-23** (RB1 v0.1.0 + benchmark sintetis v0.2, RB3 fondasi terverifikasi).

## 1. Matriks status lintas generasi

| Generasi | Nama | Pertanyaan riset utama | Status | Bukti / artefak | Repo | Langkah berikutnya |
|---|---|---|---|---|---|---|
| **RB1** | The Seed | Seberapa kecil mesin kecerdasan yang masih dapat belajar? | **v0.1.0 + benchmark v0.2 — Level 1** (routing + RBN + benchmark 16.400 tugas sintetis) | `PLAN_RB1.md` T01–T09 selesai; CI hijau; `reports/RB1_REPORT.md`; `reports/BENCHMARK_V02.md`; model 248 B / 383 B; akurasi 12/12, 11/11, 12/12; 12.000/12.000 tugas sintetis; determinisme lintas platform | `tonhabits/red-bean-1` | **Sprint 5 jam** (lihat [`RB_RESEARCH_NEEDS.md`](RB_RESEARCH_NEEDS.md)): server OpenAI-compatible, fitur bahasa, benchmark v0.3 (10.000+ tantangan, 10+ expert, kalibrasi), rilis v0.2.0 |
| **RB2** | The Composer | Bagaimana kemampuan sederhana disusun menjadi kemampuan kompleks? | **Belum dimulai** | — | — | RPL/CoRE, komposisi operasi, skill crystallization |
| **RB3** | The Sovereign / **Hullian** | Seberapa jauh pengetahuan dapat dipisahkan dari mesin penalaran? | **Fondasi teruji; hipotesis MDCI belum diuji** | 7/7 unit test lulus; SHA-256, CRC-64/XZ, vault `.rbn` biner `RBN3CORE` berantai Merkle, codec `RBFACT1`/`RBRULE1`, logic engine Horn, grounded reasoner, CLI | `tonhabits/red-bean-3` @ `aec16bb` | retrieval/indeks, planner, pengukuran RSS/latensi/akurasi, interoperabilitas dengan RB1 |
| **RB4** | The Architect / **Ataris** | Bagaimana sistem menemukan dan menguji strategi yang lebih baik? | **Konsep** (comparement §19–24) | — | — | setelah RB3 punya bukti empiris; target: MirrorCode-like ≥90%, kernel speedup ≥4×, discovery per Wh/$ 100×, persistent reasoning 10.000+ langkah |
| **RB5** | The Ecosystem / **Ofcomosin** | Ekosistem kecerdasan modular, efisien, independen | **Konsep** (comparement §25–29) | — | — | setelah RB4 |
| **RB6+** | The Frontier | Ditentukan hasil riset sebelumnya | **Gagasan** | — | — | — |

## 2. Log milestone RB1 (`PLAN_RB1.md`)

| ID | Jenis | Milestone | Status | Bukti |
|---|---|---|---|---|
| T01 | auto | M2: kompilasi C++20 Release dan `ctest` | ✅ | CI run `51309730743` (dan semua run berikutnya) |
| T02 | auto | M3: `train`, hold-out, `eval`, round-trip `.rbn` | ✅ | `reports/RB1_REPORT.md` |
| T03 | auto | M3: dua kali latih identik; smoke test PBM | ✅ | `verify.sh` (determinisme + `RESULT=13`) |
| T04 | auto | M4: seluruh gerbang lulus di GitHub Actions | ✅ | CI run `51381328651`, `51381715755`, `51383698899` |
| T05 | auto | M5: `upgrade` lolos dan kemampuan lama bertahan | ✅ | 11/11 upgrade, 12/12 retensi |
| T06 | auto | M5: `upgrade` bertentangan ditolak (exit 2) | ✅ | `conflict.log` |
| T07 | agent | M5: instruksi bernegasi ditolak | ✅ | commit `bad7093`; `LULUS T07` |
| T08 | agent | M5: instruksi campuran ditolak | ✅ | commit `afdc2ed`; `LULUS T08` |
| T09 | auto | M6: `reports/RB1_REPORT.md` dan handover | ✅ | commit `21aba08` (publish CI) |
| — | fix | Determinisme `.rbn` lintas platform (mode biner) | ✅ | commit `26747be`; model Windows = Linux byte-identik |

## 3. Temuan riset RB1 (format comparement §45)

### RB-FIND-000001 — Sparse lexical routing for arithmetic tasks

- **Hipotesis:** classifier linear kecil (perceptron multiclass) dapat merutekan instruksi aritmetika dasar ke expert yang tepat.
- **Status:** `TESTED_SMOKE`
- **Baseline:** exact dictionary (12 entri) — **setara 100%** pada semua set validasi
- **Kandidat:** multiclass perceptron (7 fitur / 14 bobot base; 12 fitur / 24 bobot upgraded)
- **Dataset:** train 21 contoh, validation 12, upgrade train 12, upgrade validation 11
- **Pengukuran:** accuracy 1.0 (12/12), coverage 1.0; peak working set ~3,5 MB; throughput stream ~39.000 req/s (Windows x64); model 248 B / 383 B
- **Kesimpulan:** pipeline belajar/induksi/upgrade bekerja pada skala smoke; **tidak ada keunggulan terukur atas lookup table** pada dataset ini; generalisasi bahasa belum terbukti
- **Failure cases:** kosakata di luar latih (`jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min`) → `UNKNOWN`
- **Pewarisan:** RB2, RB3
- **Reproduksi:** commit `26747be`; `bash scripts/verify.sh`

### RB-FIND-000002 — Negation rejection

- **Status:** `TESTED` (T07) — token `jangan`/`bukan`/`tidak`/`not` → `UNKNOWN`
- **Bukti:** `tests/accept/T07.sh`; commit `bad7093`

### RB-FIND-000003 — Mixed-instruction conflict rejection

- **Status:** `TESTED` (T08) — dua fitur memilih expert berbeda → `UNKNOWN`; fitur sepakat tetap dirutekan
- **Bukti:** `tests/accept/T08.sh`; commit `afdc2ed`

### RB-FIND-000004 — Cross-platform `.rbn` byte determinism

- **Status:** `TESTED` — mode biner pada `Router::save`/`load`; model Windows = Linux byte-identik
- **Bukti:** commit `26747be`; `verify.sh` menolak byte CR

### RB-FIND-000005 — Conflicting upgrade rejection

- **Status:** `TESTED` (T06) — upgrade yang menurunkan akurasi validasi ditolak exit 2 tanpa menulis model
- **Bukti:** `verify.sh`; `reports/RB1_REPORT.md`

### RB-FIND-000007 — Synthetic benchmark v0.2 (16.400 tugas)

- **Status:** `TESTED` — 12.000 tugas dikenal benar semua (accuracy 1,0; coverage 1,0); 1.000 instruksi tak dikenal, 1.200 negasi, 1.000 campuran konflik → 0 diterima (false acceptance 0,0); 1.200 parafrase valid (`tolong`/`mohon`/`!`/KAPITAL) → 1.200 benar (false rejection 0,0)
- **Bukti:** `scripts/benchmark.sh`; `reports/BENCHMARK_V02.md`; commit `e6fb68c`+
- **Batas:** hanya 12 instruksi dikenal; kosakata baru tetap `UNKNOWN`; bukan uji pemahaman bahasa umum

### RB-FIND-000012 — Profil RB1W1 native di engine C++20 (T10)

- **Status:** `TESTED` — `rb1 pack`/`unpack`/`inspect`/`ask`/`eval` untuk `.rbn1`; base 248→75 B, upgraded 383→113 B; round-trip byte-identik; 8/8 probe identik; kompatibel byte-identik dengan prototipe Node; input rusak ditolak; `verify.sh` menguji di CI
- **Bukti:** `src/main.cpp`, `scripts/verify.sh`, `PLAN_RB1.md` T10, `reports/ULTRALIGHT_WEIGHTS_V1.md`

### RB-FIND-000010 — Popcount router scoring vs loop bobot

- **Status:** `TESTED` (microbenchmark) — loop 18,28 ns/query vs bitmask+popcount 8,81 ns/query → **2,07×** (Windows x64, MSVC /O2, 50 juta iterasi, skor identik)
- **Bukti:** `scripts/popcount_bench.cpp`; `reports/POPCOUNT_BENCH_V0.md`

### RB-FIND-000011 — Audit status klaim Red Bean

- **Status:** `AUDITED` — lihat [`CLAIM_STATUS.md`](CLAIM_STATUS.md): terbukti (bukan LLM, ultralight, pemisahan RB3, 0% halusinasi terbatas), parsial (fastest, benchmark), belum/visi (kepintaran mutlak, persistensi GPT-Ada, pekerja kelas tinggi, "bukan eksperimental")

### RB-FIND-000008 — 1-bit router weight packing (RB1W1)

- **Status:** `TESTED` (prototipe) — seluruh bobot RB1 ±1; packing 1 bit/bobot (di bawah ternary 1,585 bit/bobot): `base.rbn` 248 B → 75 B (3,31×), `upgraded.rbn` 383 B → 113 B (3,39×); matriks bobot saja 7 B / 12 B; round-trip byte-identik; 8/8 probe identik
- **Bukti:** `scripts/pack_weights.mjs`; `reports/ULTRALIGHT_WEIGHTS_V0.md`

### RB-FIND-000009 — Substrate Scaling v0 (engine tetap, substrat RBN tumbuh)

- **Status:** `TESTED` (routing substrate) — engine 111.104 B tetap; alias 10 → 2.000 (RBN 533 B → 67.697 B, 127×): akurasi & coverage tetap 1,0; Capability/KB turun 1,876 → 0,015; Engine:Substrat 208,5:1 → 1,6:1
- **Bukti:** `scripts/substrate_scaling.sh`; `reports/SUBSTRATE_SCALING_V0.md`
- **Batas:** hanya routing alias (6 expert); knowledge substrate RB3 (fakta/aturan Horn) belum diuji

### RB-FIND-000006 — RB3 foundation: integrity vault + Horn inference

- **Status:** `TESTED` untuk infrastruktur; hipotesis MDCI `NOT_TESTED`
- **Bukti:** `red-bean-3` 7/7 test lulus (build MSVC Release, 2026-12-23); README/blueprint jujur memisahkan visi vs terukur

## 3b. Hipotesis aktif

- **Engine–Substrate Decoupling (ESD)** — mesin logika tipis & stabil antar generasi; kemampuan tumbuh
  dari substrat RBN + antarmuka. Status: `PROPOSED` (belum diuji); rencana uji: *Substrate Scaling v0*.
  Lihat [`ENGINE_SUBSTRATE_DECOUPLING.md`](ENGINE_SUBSTRATE_DECOUPLING.md).

## 4. Status kontrak handover (comparement §46)

| Kontrak | Status | Catatan |
|---|---|---|
| RB1 → RB2 | **Belum memenuhi promotion gate** | Artefak siap: `data/`, `tests/accept/`, `.rbn` (`RB1_ROUTER_LAB_V1`), laporan. Gate benchmark 10.000+ dan generalisasi bahasa belum terpenuhi |
| RB1 → RB3 | **Belum interoperabel** | RB1 memakai `.rbn` teks `RB1_ROUTER_LAB_V1`; RB3 memakai biner `RBN3CORE`. Perlu keputusan format/adapter |
| RB2 → RB3 | Belum ada | RB2 belum dimulai |
| RB3 → RB4 | Belum ada | RB3 belum mencapai hipotesis MDCI |

## 5. Cara memperbarui tabel ini

1. Ubah status hanya berdasarkan bukti yang dapat diulang (commit, CI, laporan).
2. Cantumkan tautan commit/run CI di kolom bukti.
3. Jangan menulis angka prediksi; gunakan `null`/`NOT_TESTED` bila belum diukur.
4. Perbarui tanggal "Terakhir diperbarui" di atas.
