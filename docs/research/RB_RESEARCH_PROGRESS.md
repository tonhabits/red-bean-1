# Tabel Progres Riset Red Bean

Dokumen hidup — diperbarui setiap kali ada kemajuan pada generasi mana pun.
Terakhir diperbarui: **2026-12-26** (C04 RB3 retrieval index v0; RB1 T18 benchmark latency/throughput `rb1 serve`; T17 legacy /v1/completions + batas body + graceful shutdown; T16 benchmark v0.4; T15 normalisasi imbuhan/alias; T14 SSE + api-key; T13 HTTP OpenAI-compatible; T12 popcount/LUT6; RB3 fondasi terverifikasi).

## 1. Matriks status lintas generasi

| Generasi | Nama | Pertanyaan riset utama | Status | Bukti / artefak | Repo | Langkah berikutnya |
|---|---|---|---|---|---|---|
| **RB1** | The Seed | Seberapa kecil mesin kecerdasan yang masih dapat belajar? | **v0.1.0 + benchmark v0.4 + T10–T18 — Level 1** (routing + RBN + 32.940 tugas sintetis + parser RBN terpadu + skor popcount/LUT6 + server HTTP/SSE + normalisasi imbuhan/alias + benchmark serve) | T01–T18 selesai; CI hijau; `reports/RB1_REPORT.md`; `reports/BENCHMARK_V03.md`; `reports/BENCHMARK_V04.md`; `reports/RBN_PARSER_V1.md`; `reports/POPCOUNT_LUT6_V1.md`; `reports/RB1_SERVE_V1.md`; `reports/RB1_SERVE_SSE_V1.md`; `reports/RB1_SERVE_T17_V1.md`; `reports/SERVE_BENCH_V1.md`; `reports/RB1_AFFIX_ALIASES_V1.md`; model 248 B / 383 B; RB1W1 75 B / 113 B; akurasi 12/12, 11/11, 12/12; v0.4: dikenal 12.000 benar, unknown 8.600 → 0, negasi 2.400 → 0, negasi berimbuhan 880 → 0, campuran 2.000 → 0, alias 4.400 benar, parafrase 2.400 benar, parafrase+alias 440 benar; kalibrasi margin 1 (12.000) & 2 (500) accuracy 1,0; `RbnReader` tiga profil; fuzz 13.079 mutasi; LUT6-ROM 192/6 LUT; popcount identik tetapi tidak lebih cepat pada query jarang; `rb1 serve` (`/health`, `/v1/models`, `/v1/chat/completions`, SSE, `--api-key`, `/v1/completions`, batas body 1 MiB → 413, graceful shutdown); benchmark serve: 55–116 req/detik berurutan pada vCPU bersama; normalisasi imbuhan/alias (`data/aliases.txt`); biner Linux 230.000 B | `tonhabits/red-bean-1` | **RB3 retrieval/indeks**; 10+ expert menunggu keputusan format `RB1W1` |
| **RB2** | The Composer | Bagaimana kemampuan sederhana disusun menjadi kemampuan kompleks? | **Belum dimulai** | — | — | RPL/CoRE, komposisi operasi, skill crystallization |
| **RB3** | The Sovereign / **Hullian** | Seberapa jauh pengetahuan dapat dipisahkan dari mesin penalaran? | **Fondasi + retrieval + planner + Datalog; hipotesis MDCI belum diuji** | 10/10 unit test lulus; vault `RBN3CORE` berantai SHA-256 + CRC-64/XZ; codec `RBFACT1`/`RBRULE1` (kini mendukung variabel `?x`); `RetrievalIndex` (+ exact-atom fast-path); `Planner` backward chaining; `LogicEngine` dengan unifikasi; CLI `redbean retrieve/plan/query/reinforce`; evaluasi: skala planner 30–100 orang akurasi 1,0, query 30 negara 30/30, Datalog rantai 45/45 path; reinforce 20→35 blok | `tonhabits/red-bean-3` (+ PR #3–#14) | benchmark eksternal belum (AA/Epoch `NOT_TESTED`), interoperabilitas eksekusi dengan RB1 |
| **RB4** | The Architect / **Ataris** | Bagaimana sistem menemukan dan menguji strategi yang lebih baik? | **Konsep** (comparement §19–24) | — | — | setelah RB3 punya bukti empiris; target: MirrorCode-like ≥90%, kernel speedup ≥4×, discovery per Wh/$ 100×, persistent reasoning 10.000+ langkah |
| **RB5** | The Ecosystem / **Ofcomosin** | Ekosistem kecerdasan modular, efisien, independen | **Konsep** (comparement §25–29) | — | — | setelah RB4 |
| **RB6+** | The Frontier | Ditentukan hasil riset sebelumnya | **Gagasan** | — | — | — |

## 2. Log milestone RB1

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
| T10 | auto | M7: profil `RB1W1` (1-bit) native | ✅ | commit `bc595c6`; CI `51813409213` |
| T11 | agent | M7: parser RBN terpadu (`RbnReader`, parser tantangan/prompt, fuzz) | ✅ | commit `5ee8c5b`, `63344ca`; `tests/accept/T11.sh` lulus; `VERIFIKASI LULUS` di Instabox `tesoci` |
| T12 | agent | M7: skor popcount native + sintesis LUT6 | ✅ | commit `e3750ed` … `cc57011` (merge `460b25b`); `tests/accept/T12.sh` lulus; `reports/POPCOUNT_LUT6_V1.md` |
| T13 | agent | M8: `rb1 serve` — server HTTP OpenAI-compatible minimal | ✅ | commit `e70eef4`; `tests/accept/T13.sh` lulus; `reports/RB1_SERVE_V1.md` |
| T14 | agent | M8: `rb1 serve` SSE streaming + `--api-key` opsional | ✅ | commit `c04372f`; `tests/accept/T14.sh` lulus; `reports/RB1_SERVE_SSE_V1.md` |
| T15 | agent | M8: normalisasi imbuhan/alias bahasa Indonesia | ✅ | commit `d18048c`; `tests/accept/T15.sh` lulus; `reports/RB1_AFFIX_ALIASES_V1.md` |
| T16 | agent | M8: benchmark v0.4 alias/parafrase bahasa + kalibrasi margin | ✅ | commit `75dc2c4`; `scripts/benchmark_v04.sh`; `reports/BENCHMARK_V04.md` |
| T17 | agent | M8: legacy `/v1/completions` + batas body 1 MiB + graceful shutdown | ✅ | commit `aa745a5`; `tests/accept/T17.sh` lulus; `reports/RB1_SERVE_T17_V1.md` |
| T18 | agent | M8: benchmark latency/throughput `rb1 serve` | ✅ | commit `3c344c5`; `scripts/benchmark_serve.sh`; `reports/SERVE_BENCH_V1.md` |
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

### RB-FIND-000015 — Synthetic benchmark v0.3 (28.800 tugas + kalibrasi margin)

- **Status:** `TESTED` — 12.000 tugas dikenal benar semua; 10.000 instruksi tak dikenal (50 stem × 200, termasuk imbuhan/sinonim), 2.400 negasi, 2.000 campuran konflik → 0 diterima (false acceptance 0,0); 2.400 parafrase valid → 2.400 benar (false rejection 0,0); kalibrasi: 12.000 tugas satu token (margin 1) dan 500 pasangan sinonim (margin 2) keduanya accuracy 1,0
- **Bukti:** `scripts/benchmark_v03.sh`; `reports/BENCHMARK_V03.md`; commit `5fd6060` (Linux x86_64, Instabox `tesoci`)
- **Batas:** masih 6 expert dan 12 instruksi; kalibrasi degenerate (semua prediksi benar pada margin 1 dan 2); keluarga expert ke-7+ menunggu keputusan format `RB1W1`

### RB-FIND-000016 — `rb1 serve`: server HTTP OpenAI-compatible minimal (T13)

- **Status:** `TESTED` — `rb1 serve <model.rbn> [--port N]` (socket POSIX, C++20 stdlib, bind `127.0.0.1`): `GET /health` → `{"status":"ok"}`; `GET /v1/models` → model `rb1`; `POST /v1/chat/completions` → `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` untuk `jumlahkan | 2 3 9`, `UNKNOWN` untuk negasi; JSON rusak/payload rusak/tanpa `messages` → 400 JSON, route asing → 404, server tetap hidup; 12 kasus di `tests/accept/T13.sh` lulus; biner Linux 210.136 B
- **Bukti:** commit `e70eef4`; `tests/accept/T13.sh`; `reports/RB1_SERVE_V1.md`
- **Batas:** single-threaded, tanpa SSE/autentikasi/usage nyata; hanya pesan `user` terakhir; belum ada backend Winsock

### RB-FIND-000017 — `rb1 serve`: SSE streaming + `--api-key` opsional (T14)

- **Status:** `TESTED` — `stream: true` → `Content-Type: text/event-stream` dengan chunk `delta.content = "EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"`, `finish_reason: "stop"`, `data: [DONE]` (Content-Length 371); `--api-key KEY` → `/v1/*` tanpa key/salah key 401 JSON, dengan key 200; `/health` tetap 200 tanpa key; non-stream tetap 200; biner Linux 211.088 B
- **Bukti:** commit `c04372f`; `tests/accept/T14.sh`; `reports/RB1_SERVE_SSE_V1.md`
- **Batas:** satu chunk `delta` (bukan token-by-token), `Connection: close` (bukan chunked), perbandingan API key bukan constant-time, single-threaded

### RB-FIND-000018 — Normalisasi imbuhan dan alias bahasa Indonesia (T15)

- **Status:** `TESTED` — `Router::token_features` + `data/aliases.txt`: imbuhan sah (`jumlahkanlah`, `terbesarnya`, `terkecilnya`, `rentangan`, `energinya`, `pikselnya`, `minimumnya`, `menjumlahkan`, `dijumlahkan`) dan alias (`tertinggi`, `terendah`, `banyak`, `range`, `pixel`, `energy`) dirutekan ke expert kanonik; negasi+campuran berimbuhan tetap `UNKNOWN`; kata dasar asing (`jumlah`, `sum`, `penjumlahan`, `banyaknye`, `hitungan`) tetap `UNKNOWN`; benchmark v0.2 tidak berubah (12.000 benar, 0 false acceptance); benchmark v0.3: 7 stem dipindah ke kategori Alias/imbuhan sah (1.400 benar), unknown 8.600 → 0; biner Linux 225.360 B
- **Bukti:** commit `d18048c`; `tests/accept/T15.sh`; `reports/RB1_AFFIX_ALIASES_V1.md`
- **Batas:** bukan stemmer Indonesia umum; alias dimuat dari `data/aliases.txt` relatif cwd; kata dasar baru tetap `UNKNOWN`

### RB-FIND-000019 — Benchmark v0.4 alias/parafrase bahasa + kalibrasi margin (T16)

- **Status:** `TESTED` — `scripts/benchmark_v04.sh` (LCG seed 20261226, model upgraded 383 B, Linux `tesoci`): 32.940 tantangan — dikenal 12.000/12.000 benar; unknown 8.600 → 0 diterima; negasi 2.400 → 0; negasi berimbuhan 880 → 0; campuran 2.000 → 0; alias/imbuhan sah 22 bentuk 4.400 → 4.400 benar; parafrase 2.400 → 2.400 benar; parafrase+alias 440 → 440 benar; kalibrasi margin 1 (12.000) & 2 (500) accuracy 1,0
- **Bukti:** commit `75dc2c4`; `scripts/benchmark_v04.sh`; `reports/BENCHMARK_V04.md`
- **Batas:** sintetis; 22 alias menurut daftar skrip; kalibrasi degenerate (semua benar di margin 1 & 2); tidak menambah expert/format `RB1W1`

### RB-FIND-000020 — Legacy `/v1/completions`, batas body 1 MiB, graceful shutdown (T17)

- **Status:** `TESTED` — `POST /v1/completions` (`prompt` → router/ask) → `200 object=text_completion` `text="EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"` (negasi → `UNKNOWN`, tanpa/rusak prompt → 400); `Content-Length: 2000000` → `413 Payload Too Large` JSON `Request body exceeds 1 MiB`; `SIGTERM` menghentikan server dengan `exit=0` dan port tertutup; `verify.sh` `LULUS T07`–`T15`, `LULUS T17`; 0 warning; biner Linux 230.000 B
- **Bukti:** commit `aa745a5`; `tests/accept/T17.sh`; `reports/RB1_SERVE_T17_V1.md`
- **Batas:** `/v1/completions` belum mendukung SSE; server single-threaded; belum diuji di Windows

### RB-FIND-000021 — Benchmark latency/throughput `rb1 serve` (T18)

- **Status:** `TESTED` — `scripts/benchmark_serve.sh` (curl berurutan, koneksi baru, N=300, Linux `tesoci`): health p50 0,00 ms/p95 2,27 ms/avg 4,65 ms/85,32 req/detik; models p50 0,00/p95 4,00/avg 10,37/55,47 req/detik; chat p50 0,00/p95 20,00/avg 3,56/86,31 req/detik (satu run; run N=100: 90,25/114,16/113,64 req/detik); tanpa perubahan `src/`
- **Bukti:** commit `3c344c5`; `scripts/benchmark_serve.sh`; `reports/SERVE_BENCH_V1.md`
- **Batas:** server single-threaded, klien berurutan tanpa keep-alive; variasi besar di vCPU bersama; p50 tercetak 0,00 karena pembulatan < 5 µs

### RB-FIND-000012 — Profil RB1W1 native di engine C++20 (T10)

- **Status:** `TESTED` — `rb1 pack`/`unpack`/`inspect`/`ask`/`eval` untuk `.rbn1`; base 248→75 B, upgraded 383→113 B; round-trip byte-identik; 8/8 probe identik; kompatibel byte-identik dengan prototipe Node; input rusak ditolak; `verify.sh` menguji di CI
- **Bukti:** `src/main.cpp`, `scripts/verify.sh`, T10, `reports/ULTRALIGHT_WEIGHTS_V1.md`

### RB-FIND-000013 — Parser RBN terpadu + parser tantangan + fuzz (T11)

- **Status:** `TESTED` — `RbnReader` membaca `RB1_ROUTER_LAB_V1` (teks), `RB1W1` (biner 1-bit), dan `RBN3CORE` (vault berantai SHA-256 + CRC-64/XZ) dengan manifest `PROFILE`/`VERSION`/`SECTIONS`/`VALID`; fixture RBN3CORE 370 B (2 blok, tip `a5c461b68359a8b317aabf7c2797b8bfb06bcb5c173960351c2844bb279b9f0d`) lolos verifikasi silang RB3 + Node; parser blok tantangan/prompt bertipe (`rb1 parse`, `rb1 stream`); fuzz deterministik 13.079 mutasi tanpa crash; `verify.sh` lulus di Instabox `tesoci`; benchmark v0.2 tidak berubah (12.000/12.000 benar, 0 false acceptance, 1.200/1.200 parafrase); biner Linux 163.104 B (+48.064 B)
- **Bukti:** commit `5ee8c5b`, `63344ca`; `tests/accept/T11.sh`; `tests/accept/rbn3core_sample.rbn`; `reports/RBN_PARSER_V1.md`
- **Batas:** `RB1W1`/teks belum ber-checksum; RBN3CORE baru divalidasi/diringkas, belum dieksekusi; fuzz ≤ 4.096 B

### RB-FIND-000014 — Skor popcount native + sintesis LUT6 (T12)

- **Status:** `TESTED` (implementasi) + hasil negatif pada latensi — indeks bitmask + `std::popcount` terpasang di `Router` dan identik skor/keputusan dengan loop bobot (semua probe/eval, `SCORES_IDENTICAL=1`, `PREDICTIONS_IDENTICAL=1`); `rb1 lut` menyintesis tabel kebenaran semua 2^n state fitur: `upgraded.rbn` 4096 state (20 known, 4076 unknown), tabel 1.536 B ≈ 192 LUT6, `base.rbn` 128 state, 48 B ≈ 6 LUT6, `LUT_EQUIVALENT=1`; latensi: pada 12 fitur query jarang loop lebih cepat (core 11–20 ns vs popcount 27–43 ns), kernel Linux `popcount_bench` 6,72 vs 14,88 ns (0,45×, berlawanan dengan 2,07× di Windows MSVC) → `scores_from_tokens` adaptif (popcount hanya untuk query padat); biner Linux 181.728 B
- **Bukti:** commit `e3750ed` … `cc57011` (merge `460b25b`); `tests/accept/T12.sh`; `reports/POPCOUNT_LUT6_V1.md`
- **Batas:** benchmark in-process bervariasi pada vCPU bersama; LUT6-ROM bukan minimalisasi gerbang/FPGA; `rb1 lut` maksimum 16 fitur; format `RB1W1` tetap 6 expert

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

### RB-FIND-000022 — RB3 retrieval index v0 (C04)

- **Status:** `TESTED` — `RetrievalIndex` inverted index token→record atas `KnowledgeBase` (fakta + aturan Horn; aturan mengindeks kesimpulan & premis); `redbean retrieve <vault> <query> [limit]`; `ctest` 8/8 lulus (baru: `test_retrieval_index`); benchmark 30 negara→ibu kota (60 blok): 60/60 query hit rate 1,0000, avg 2,278 ms per panggilan CLI termasuk startup; repo `red-bean-3` PR #3
- **Bukti:** `red-bean-3` `src/core/retrieval_index.{hpp,cpp}`, `tests/test_retrieval_index.cpp`, `scripts/retrieval_bench.sh`, `reports/RETRIEVAL_INDEX_V0.md`
- **Batas:** indeks leksikal deterministik (belum semantik/embedding); dataset 60 blok; latensi termasuk startup proses; belum ada planner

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
| RB1 → RB3 | **Sebagian interoperabel (baca/manifest)** | RB1 T11 dapat membaca dan memverifikasi vault `RBN3CORE` (header, rantai SHA-256, CRC-64/XZ, manifest) tetapi belum mengeksekusi fakta/aturan Horn; format router RB1 tetap teks `RB1_ROUTER_LAB_V1`/`RB1W1` |
| RB2 → RB3 | Belum ada | RB2 belum dimulai |
| RB3 → RB4 | Belum ada | RB3 belum mencapai hipotesis MDCI |

## 5. Cara memperbarui tabel ini

1. Ubah status hanya berdasarkan bukti yang dapat diulang (commit, CI, laporan).
2. Cantumkan tautan commit/run CI di kolom bukti.
3. Jangan menulis angka prediksi; gunakan `null`/`NOT_TESTED` bila belum diukur.
4. Perbarui tanggal "Terakhir diperbarui" di atas.

## 6. C01/C02/C03 selesai (2026-12-28)

- Format `RB1W2` (indeks 4 bit/sisi) aktif untuk `pack`/`unpack`; `RbnReader` tetap membaca
  `RB1W1` lama. 11 expert: SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT, MEAN, MEDIAN, GCD, LCM.
- Bukti: `tests/accept/T19.sh`, `reports/EXPERTS_V2_RB1W2_V1.md`, ledger §20; `VERIFIKASI LULUS`.
- C03 (generator templat terstruktur, `rb1 ask ... --sentence`): `tests/accept/T20.sh`,
  `reports/TEMPLATE_GENERATOR_V1.md`, ledger §21.
- Benchmark v0.5 11 expert: `scripts/benchmark_v05.sh`, `reports/BENCHMARK_V05.md`,
  ledger §22 — hold-out sintetis 1.320/1.320, templat 11/11, RB1W2 1.320/1.320 (teks 350 B → 100 B).
- Benchmark v0.6 generalisasi parafrase: `scripts/benchmark_v06.sh`, `reports/BENCHMARK_V06.md`,
  ledger §24 — 6 kategori parafrase 1.320/1.320, kata tak dikenal 11/11 UNKNOWN.
- Benchmark v0.7 frasa bebas: `scripts/benchmark_v07.sh`, `reports/BENCHMARK_V07.md`,
  ledger §27 — 5 kategori 1.320/1.320; kata instruksi baru tetap ditolak (kosakata tertutup).
- Benchmark data nyata v1: `scripts/benchmark_realdata.sh`, `reports/BENCHMARK_REALDATA_V1.md`,
  ledger §28 — 7/7 agregat atas jumlah baris berkas repo cocok dengan perhitungan awk terpisah.
- Benchmark eksternal World Bank 2023: `scripts/benchmark_worldbank.sh`,
  `reports/BENCHMARK_WORLDBANK_V1.md`, ledger §31 — 7/7 agregat (nilai diskalakan ke juta jiwa
  karena batas parser <= 1.000.000).
- Benchmark tugas data nyata v1: `scripts/benchmark_worldbank_tasks.sh`,
  `reports/BENCHMARK_WORLDBANK_TASKS_V1.md`, ledger §35 — 70/70 agregat per negara.
- Berikutnya: generalisasi semantik (butuh representasi berbeda) dan tugas non-agregat (butuh expert
  baru) setelah arahan owner.

## 7. Berikutnya (2026-12-26)

Berikutnya: **perluas C04 — retrieval in-process + skala ribuan blok + rencana planner RB3**
(ukur latensi in-process, akurasi dataset lebih besar, lalu susun rencana planner di atas indeks).
Alasan: indeks RB3 baru berjalan lewat CLI dan dataset 60 blok; agar menjadi bagian engine RB3,
retrieval perlu bisa dipanggil in-process dan diukur pada skala lebih besar.
Risiko: sedang — perlu generator dataset besar; arah planner belum diputuskan.
Butuh keputusan: tidak untuk benchmark in-process; ya untuk arah planner RB3 dan expert >6 RB1.

## 8. Keputusan C07 (2026-12-28)

- Issue #40 (auto-approve opsi 1): fitur RB1 dibekukan. Loop hanya menjaga CI/verifikasi berkala
  dan menunggu owner menyatakan RB1 clear atau memberi arahan tahap baru.
- Kesenjangan yang diterima sebagai batasan RB1: kosakata instruksi tertutup, tanpa benchmark
  AA/Epoch-style, MEAN/MEDIAN truncation integer, belum ada angka desimal.

## 9. Expert v3 — non-agregat + RB1W2 15 expert (2026-12-28)

- Atas arahan owner untuk melanjutkan upgrade, empat expert baru ditambahkan: `MODE`, `DIFF`,
  `PERCENT`, `RANK` (total 15 expert, batas 4-bit `RB1W2`).
- Bukti: `tests/accept/T23.sh`, `reports/EXPERTS_V3_RB1W2_V1.md`, ledger §38; `VERIFIKASI LULUS`.
- Kompatibilitas: pembaca `RB1W2` menerima 6–15 expert; model 11 expert lama tetap terbaca.
- Berikutnya: dukungan angka desimal (format keluaran `--decimals`), benchmark data nyata untuk
  expert non-agregat, lalu rilis v0.2.0.

## 10. Format keluaran desimal (2026-12-28)

- `--decimals N` (0–6) pada `ask`/`stream`/`core`/`serve` dan field JSON `decimals` di HTTP;
  default 0 tidak mengubah keluaran integer. MEAN/MEDIAN dibulatkan setengah menjauhi nol.
- Bukti: `tests/accept/T24.sh`, `reports/DECIMALS_V1.md`, ledger §39; `VERIFIKASI LULUS`.
- Batasan: masukan masih integer; parsing angka desimal belum didukung.

## 11. Benchmark World Bank v2 — 110 tugas (2026-12-28)

- `scripts/benchmark_worldbank_tasks_v2.sh` / `reports/BENCHMARK_WORLDBANK_TASKS_V2.md`:
  10 negara × 11 tugas = **110/110** cocok, termasuk DIFF, PERCENT, MODE, dan RANK.
- Berikutnya: rilis v0.2.0 (model 15 expert + RB1W2 + server + laporan).

## 12. Rilis v0.2.0 — Fifteen Experts (2026-12-28)

- `releases/v0.2.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), model card, laporan,
  checksum; GitHub Release `v0.2.0` diterbitkan.
- Mencakup expert v3, format desimal, server HTTP/SSE, templat C03, batas 10^12, dan benchmark
  World Bank 110/110.
- Berikutnya: generalisasi semantik/kosakata terbuka (butuh representasi berbeda) atau tahap RB2
  sesuai arahan owner.

## 13. Benchmark serve v2 (2026-12-28)

- `scripts/benchmark_serve.sh` / `reports/SERVE_BENCH_V2.md`: model 15 expert v0.2.0,
  300 req/endpoint — health 149,66 req/s, models 136,28 req/s, chat 159,15 req/s (p50 0,26–0,31 ms).
- Berikutnya: pembaruan dashboard/OpenAPI, benchmark indikator World Bank lain, dan parsing masukan
  desimal.

## 14. Dashboard default REDB-3 + OpenAPI (2026-12-28)

- Dashboard default thread ID = REDB-3, jadwal automation `*/30 * * * *`, status v0.2.0.
- `docs/research/RB1_OPENAPI.yaml` (OpenAPI 3.0.3) ditambahkan dan ditautkan dari kontrak API.
- Berikutnya: benchmark indikator World Bank lain (GDP per kapita) dan parsing masukan desimal.

## 15. Benchmark PDB per kapita World Bank (2026-12-28)

- `data/worldbank_gdp_per_capita_2019_2023.txt`, `scripts/benchmark_worldbank_gdp_tasks.sh`,
  `reports/BENCHMARK_WORLDBANK_GDP_TASKS_V1.md`: 10 negara × 11 tugas = **110/110** cocok.
- Dataset eksternal kedua (setelah populasi); nilai dibulatkan ke dolar AS terdekat.
- Berikutnya: parsing masukan desimal (fixed-point) agar nilai seperti PDB per kapita bisa dipakai
  tanpa pembulatan.

## 16. Parsing masukan desimal fixed-point (2026-12-28)

- `--decimals N` (1–6) kini menerima masukan desimal (`1.5 2.5`) di CLI/HTTP/SSE; tanpa titik
  desimal perilaku lama tetap. Batas `|v| <= 10^12 / 10^N`.
- Bukti: `tests/accept/T25.sh`, `reports/DECIMAL_INPUT_V1.md`, ledger §45; `VERIFIKASI LULUS`.
- Berikutnya: rilis v0.3.0 atau v0.2.1 yang memuat masukan desimal + benchmark PDB per kapita
  tanpa pembulatan.

## 17. Benchmark PDB per kapita 2 desimal (2026-12-28)

- `data/worldbank_gdp_per_capita_2019_2023_2dp.txt`,
  `scripts/benchmark_worldbank_gdp_decimal_tasks.sh`,
  `reports/BENCHMARK_WORLDBANK_GDP_DECIMAL_V1.md`: 10 negara × 11 tugas = **110/110** cocok
  dengan `--decimals 2`.
- Berikutnya: rilis v0.3.0 (masukan desimal, benchmark PDB 2 desimal, serve bench v2, OpenAPI).

## 18. Rilis v0.3.0 — Decimal Input & Real Data (2026-12-28)

- `releases/v0.3.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), model card, laporan,
  checksum; GitHub Release `v0.3.0` diterbitkan.
- Mencakup masukan desimal fixed-point, benchmark PDB per kapita integer & 2 desimal (110/110),
  serve bench v2, OpenAPI 3.0, dashboard default REDB-3.
- Berikutnya: generalisasi semantik/kosakata terbuka (butuh representasi berbeda) atau tahap RB2
  sesuai arahan owner.

## 19. Pencocokan fuzzy opt-in (2026-12-28)

- `--fuzzy` / field JSON `fuzzy` mengoreksi typo kata instruksi (Levenshtein ≥ 0,75, tunggal)
  tanpa mengubah default kosakata tertutup; T15 tetap lulus.
- Bukti: `tests/accept/T26.sh`, `reports/FUZZY_V1.md`, ledger §48; `VERIFIKASI LULUS`.
- Batasan: hanya typo, bukan sinonim semantik; opt-in karena false acceptance typo disengaja.

## 20. Rilis v0.4.0 — Fuzzy Opt-in (2026-12-28)

- `releases/v0.4.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), model card, laporan,
  checksum; GitHub Release `v0.4.0` diterbitkan.
- Mencakup pencocokan fuzzy opt-in `--fuzzy` / field JSON `fuzzy` (T26), default tetap kosakata
  tertutup (T15 lulus), biner 280.520 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 21. Benchmark fuzzy v1 (2026-12-28)

- `scripts/benchmark_fuzzy.sh` / `reports/BENCHMARK_FUZZY_V1.md`: 15/15 typo dikoreksi dengan
  `--fuzzy`, 15/15 ditolak default, 10/10 negatif/konflik/sinonim/asing ditolak (0 false accept),
  15/15 instruksi kanonik tetap benar tanpa `--fuzzy`.
- Batasan: satu varian typo per expert; smoke benchmark, bukan klaim generalisasi typo.

## 22. Sinonim terkurasi opt-in (2026-12-28)

- `--synonyms` / field JSON `synonyms` memetakan sinonim eksplisit dari `data/synonyms.txt` ke
  instruksi kanonik (15 sinonim inti + imbuhan), bisa digabung `--fuzzy`; default tetap kosakata
  tertutup (T15 lulus).
- Bukti: `tests/accept/T27.sh`, `reports/SYNONYMS_V1.md`, ledger §51; `VERIFIKASI LULUS`.
- Batasan: bukan generalisasi semantik statistik; sinonim harus ditambahkan eksplisit.

## 23. Rilis v0.5.0 — Fuzzy + Synonyms Opt-in (2026-12-28)

- `releases/v0.5.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.5.0` diterbitkan.
- Mencakup sinonim terkurasi opt-in `--synonyms` (T27), benchmark fuzzy v1, default tetap
  kosakata tertutup (T15 lulus), biner 289.304 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 24. Benchmark sinonim v1 (2026-12-28)

- `scripts/benchmark_synonyms.sh` / `reports/BENCHMARK_SYNONYMS_V1.md`: 15/15 sinonim
  dipetakan dengan `--synonyms`, 15/15 ditolak default, 12/12 imbuhan, 7/7 negatif/konflik/asing
  ditolak (0 false accept), 15/15 kanonik tetap benar tanpa `--synonyms`.
- Batasan: tabel eksplisit, bukan generalisasi semantik statistik.

## 25. Perintah explain (2026-12-28)

- `rb1 explain <model> <instruksi> [--fuzzy] [--synonyms]` menampilkan token, normalisasi, fitur,
  skor 15 expert, dan keputusan router; default tetap kosakata tertutup.
- Bukti: `tests/accept/T28.sh`, `reports/EXPLAIN_V1.md`, ledger §54; `VERIFIKASI LULUS`.
- Batasan: diagnostik CLI saja, bukan endpoint HTTP; tidak mengubah keputusan router.

## 27. Mode batch JSONL (2026-12-28)

- `rb1 batch <model> [--decimals N] [--fuzzy] [--synonyms]` membaca `instruksi | nilai` dari
  stdin dan menulis JSONL (`answer`, `sentence`, `expert`, `result`, `margin`, `known`);
  default tetap kosakata tertutup.
- Bukti: `tests/accept/T29.sh`, `reports/BATCH_V1.md`, ledger §56; `VERIFIKASI LULUS`.
- Batasan: input tetap format baris, bukan JSON; tidak ada endpoint HTTP baru.

## 29. Endpoint HTTP explain (2026-12-28)

- `POST /v1/explain` mengembalikan `tokens`, `features`, `scores` 15 expert, `expert`, `margin`,
  `known`; mendukung `fuzzy`/`synonyms` per request dan default server.
- Bukti: `tests/accept/T30.sh`, `reports/EXPLAIN_HTTP_V1.md`, ledger §58; `VERIFIKASI LULUS`.
- Batasan: diagnostik; prompt tetap harus memuat `instruksi | nilai`.

## 30. Opsi opt-in pada image (2026-12-28)

- `rb1 image <model> <instruksi> <pbm> [--fuzzy] [--synonyms]` memperluas opt-in ke instruksi
  gambar PBM; default tetap kosakata tertutup.
- Bukti: `tests/accept/T31.sh`, `reports/IMAGE_OPT_IN_V1.md`, ledger §59; `VERIFIKASI LULUS`.
- Batasan: hanya instruksi teks; tidak ada `--decimals` pada `image`.

## 31. Rilis v0.8.0 — HTTP Explain + Image Opt-in (2026-12-28)

- `releases/v0.8.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.8.0` diterbitkan.
- Mencakup endpoint `POST /v1/explain` (T30), opsi `--fuzzy`/`--synonyms` pada `rb1 image` (T31),
  `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy & sinonim, default tetap kosakata
  tertutup (T15 lulus), biner 302.416 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 28. Rilis v0.7.0 — Batch JSONL + Explain (2026-12-28)

- `releases/v0.7.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.7.0` diterbitkan.
- Mencakup `rb1 batch` JSONL (T29), `rb1 explain` (T28), benchmark fuzzy v1 & sinonim v1,
  default tetap kosakata tertutup (T15 lulus), biner 297.880 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 26. Rilis v0.6.0 — Explain + Benchmarks (2026-12-28)

- `releases/v0.6.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.6.0` diterbitkan.
- Mencakup `rb1 explain` (T28), benchmark fuzzy v1 & sinonim v1, default tetap kosakata tertutup
  (T15 lulus), biner 293.784 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 32. Opsi opt-in pada eval (2026-12-28)

- `rb1 eval <model> <dataset> [--fuzzy] [--synonyms]` mengevaluasi dataset dengan mode opt-in;
  default tetap kosakata tertutup.
- Bukti: `tests/accept/T32.sh`, `reports/EVAL_OPT_IN_V1.md`, ledger §61; `VERIFIKASI LULUS`.
- Batasan: dataset tetap format baris dan nilai integer.

## 33. Rilis v0.9.0 — Eval Opt-in (2026-12-28)

- `releases/v0.9.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.9.0` diterbitkan.
- Mencakup opsi `--fuzzy`/`--synonyms` pada `rb1 eval` (T32), `POST /v1/explain` (T30),
  `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy
  & sinonim, default tetap kosakata tertutup (T15 lulus), biner 302.128 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 34. Keluaran JSON pada eval (2026-12-28)

- `rb1 eval ... --json` mengeluarkan satu objek JSON berisi `total`, `correct`, `incorrect`,
  `unknown`, `accuracy`, `coverage`, `fuzzy`, `synonyms` untuk otomasi/CI.
- Bukti: `tests/accept/T33.sh`, `reports/EVAL_JSON_V1.md`, ledger §63; `VERIFIKASI LULUS`.
- Batasan: hanya perintah `eval`; dataset tetap baris dan nilai integer.

## 35. Rilis v0.10.0 — Eval JSON (2026-12-28)

- `releases/v0.10.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.10.0` diterbitkan.
- Mencakup opsi `--json` pada `rb1 eval` (T33), eval opt-in (T32), `POST /v1/explain` (T30),
  `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy
  & sinonim, default tetap kosakata tertutup (T15 lulus), biner 306.304 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 36. Keluaran JSON pada explain (2026-12-28)

- `rb1 explain ... --json` mengeluarkan objek JSON yang sama dengan `POST /v1/explain`
  (`tokens`, `features`, `scores`, `expert`, `margin`, `known`).
- Bukti: `tests/accept/T34.sh`, `reports/EXPLAIN_JSON_V1.md`, ledger §65; `VERIFIKASI LULUS`.
- Batasan: tidak mengubah keputusan router; `scores` selalu 15 expert.

## 37. Rilis v0.11.0 — Explain JSON (2026-12-28)

- `releases/v0.11.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.11.0` diterbitkan.
- Mencakup opsi `--json` pada `rb1 explain` (T34), eval JSON (T33), eval opt-in (T32),
  `POST /v1/explain` (T30), `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29),
  `rb1 explain` (T28), benchmark fuzzy & sinonim, default tetap kosakata tertutup (T15 lulus),
  biner 306.472 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 38. Keluaran JSON pada ask (2026-12-28)

- `rb1 ask ... --json` mengeluarkan satu objek JSON yang sama dengan baris `rb1 batch`
  (`answer`, `sentence`, `expert`, `result`, `margin`, `known`).
- Bukti: `tests/accept/T35.sh`, `reports/ASK_JSON_V1.md`, ledger §67; `VERIFIKASI LULUS`.
- Batasan: `sentence` selalu disertakan di JSON; `--sentence` hanya memengaruhi keluaran teks.

## 39. Rilis v0.12.0 — Ask JSON (2026-12-28)

- `releases/v0.12.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.12.0` diterbitkan.
- Mencakup opsi `--json` pada `rb1 ask` (T35), explain JSON (T34), eval JSON (T33), eval opt-in
  (T32), `POST /v1/explain` (T30), `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29),
  `rb1 explain` (T28), benchmark fuzzy & sinonim, default tetap kosakata tertutup (T15 lulus),
  biner 306.752 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 40. Keluaran JSON pada image (2026-12-28)

- `rb1 image ... --json` mengeluarkan satu objek JSON yang sama dengan `rb1 ask --json`
  (`answer`, `sentence`, `expert`, `result`, `margin`, `known`).
- Bukti: `tests/accept/T36.sh`, `reports/IMAGE_JSON_V1.md`, ledger §69; `VERIFIKASI LULUS`.
- Batasan: input tetap PBM P1; tidak ada `--decimals` pada `image`.

## 41. Rilis v0.13.0 — Image JSON (2026-12-28)

- `releases/v0.13.0/`: model 15 expert teks (471 B) + `RB1W2` (135 B), `data/aliases.txt`,
  `data/synonyms.txt`, model card, laporan, checksum; GitHub Release `v0.13.0` diterbitkan.
- Mencakup opsi `--json` pada `rb1 image` (T36), ask JSON (T35), explain JSON (T34), eval JSON
  (T33), eval opt-in (T32), `POST /v1/explain` (T30), `rb1 image --fuzzy/--synonyms` (T31),
  `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy & sinonim, default tetap kosakata
  tertutup (T15 lulus), biner 306.752 B.
- Berikutnya: generalisasi semantik/kosakata terbuka atau tahap RB2 sesuai arahan owner.

## 42. Endpoint HTTP version (2026-12-28)

- `GET /v1/version` mengembalikan `version`, `profiles`, `experts`, `runtime`; mengikuti aturan
  `--api-key`.
- Versi memakai definisi compile `RB1_VERSION` (CMake `PROJECT_VERSION`) sebagai sumber tunggal.
- Bukti: `tests/accept/T37.sh`, `reports/VERSION_HTTP_V1.md`, ledger §71; `VERIFIKASI LULUS`.

## 9. Rilis v0.14.0 (2026-12-28)

- T37 `GET /v1/version` dan T38 `stream --sentence/--json`; artefak di `releases/v0.14.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T38), `sha256sum -c SHA256SUMS` OK.

## 10. Rilis v0.15.0 (2026-12-28)

- T39 `GET /v1/experts` dan T40 `inspect`/`rbn --json`; artefak di `releases/v0.15.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T40), `sha256sum -c SHA256SUMS` OK, biner 311.384 B.

## 11. Rilis v0.16.0 (2026-12-28)

- T41 `version --json`, T42 keep-alive HTTP/1.1, T43 benchmark keep-alive (2,60x), T44 batas `--idle-timeout`/`--max-requests`; artefak di `releases/v0.16.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T44), `sha256sum -c SHA256SUMS` OK, biner 315.640 B.

## 12. Rilis v0.17.0 (2026-12-28)

- T46 log request, T48 `--quiet`, T49 `--log-file`, T50 biaya logging (<1%), T51 `--log-format text|json`; artefak di `releases/v0.17.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T51), `sha256sum -c SHA256SUMS` OK, biner 324.960 B.

## 13. Rilis v0.18.0 (2026-12-28)

- T52 rotasi berkas log, T53 endpoint `GET /v1/stats`, T54 benchmark stats (1,02x vs `/v1/version`); artefak di `releases/v0.18.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T54), `sha256sum -c SHA256SUMS` OK, biner 330.712 B.

## 14. Rilis v0.19.0 (2026-12-28)

- T55–T60 keluaran JSON untuk `lut`, `bench`, `fuzz`, `parse`, `core`, `pack`/`unpack`; artefak di `releases/v0.19.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T60), `sha256sum -c SHA256SUMS` OK, biner 339.320 B.

## 15. Rilis v0.20.0 (2026-12-28)

- T61 `GET /v1/lut`, T62 `POST /v1/stats/reset`, T63 `train`/`upgrade --json`; artefak di `releases/v0.20.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T63), `sha256sum -c SHA256SUMS` OK, biner 344.400 B.

## 16. Rilis v0.21.0 (2026-12-28)

- T64 `POST /v1/ask`, T65 benchmark throughput 60.994,87 req/s; artefak di `releases/v0.21.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T64), `sha256sum -c SHA256SUMS` OK, biner 348.736 B.

## 17. Rilis v0.22.0 (2026-12-29)

- T66 alias CLI `--version`/`-v`, `--help`/`-h`; dokumen `docs/research/RB1_ARCHITECTURE_V1.md`; artefak di `releases/v0.22.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T66), `sha256sum -c SHA256SUMS` OK, biner 352.832 B.

## 18. Rilis v0.23.0 (2026-12-29)

- T67 `--force` pada `pack`/`unpack`, T68 pemeriksa drift OpenAPI, dossier clear RB1; artefak di `releases/v0.23.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T68), `sha256sum -c SHA256SUMS` OK, biner 344.784 B.

## 19. Rilis v0.24.0 (2026-12-29)

- RB2 slice B1: T69 `rb1 vault`, T70 `serve --vault` + `GET /v1/vault`; artefak di `releases/v0.24.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T70), `sha256sum -c SHA256SUMS` OK, biner 362.104 B.


## 20. RB2 slice B3 — `rb1 vault add` (2026-12-29)

- T71: `rb1 vault add <vault.idx> <model> <EXPERT> [--json]` menambah `LINK` ke vault relatif
  (path relatif di dalam vault, validasi `Router::load`, ukuran nyata, tulis atomik; BASE/duplikat
  ditolak); keluaran sama dengan `rb1 vault --json`.
- Bukti: `tests/accept/T71.sh`, `reports/RB2_VAULT_ADD_V1.md`, ledger §131; `VERIFIKASI LULUS`.
- Berikutnya: penulisan otomatis fakta turunan (B3 lanjutan) atau benchmark lintas sumber (B2).

## 21. Rilis v0.25.0 (2026-12-29)

- RB2 slice B3: T71 `rb1 vault add`; artefak di `releases/v0.25.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T71), `sha256sum -c SHA256SUMS` OK, biner 367.280 B.

## 22. RB2 slice B3 — `rb1 vault derive` (2026-12-29)

- T72: `rb1 vault derive` menguatkan model BASE dengan dataset fakta turunan, menyimpan model
  turunan ke vault sebagai LINK (deterministik, round-trip, evaluasi validasi wajib 100%).
- Bukti: `tests/accept/T72.sh`, `reports/RB2_VAULT_DERIVE_V1.md`, ledger §133; `VERIFIKASI LULUS`.
- Berikutnya: penulisan otomatis dari jawaban `ask`/`serve` (B3 lanjutan) atau benchmark lintas sumber (B2).

## 23. Benchmark vault relatif RB2 (2026-12-29)

- T73: `scripts/benchmark_rb2_vault.sh` — penguatan data 6/11 → 11/11 pada fakta turunan, retensi
  12/12, vault 631 B + indeks 49 B, derivasi deterministik.
- Bukti: `tests/accept/T73.sh`, `reports/RB2_VAULT_BENCH_V1.md`, ledger §134; `VERIFIKASI LULUS`.
- Berikutnya: penulisan otomatis dari jawaban `ask`/`serve` (B3 lanjutan) atau benchmark lintas sumber skala lebih besar (B2).

## 24. RB2 slice B3 — `rb1 vault ask` (2026-12-29)

- T74: `rb1 vault ask` menjawab lintas `BASE` + `LINK` (margin tertinggi, seri ke berkas lebih awal)
  dan melaporkan `SOURCE=<path>`; instruksi baru `add` dijawab `derived.rbn` saat `BASE` saja
  `UNKNOWN`.
- Bukti: `tests/accept/T74.sh`, `reports/RB2_VAULT_ASK_V1.md`, ledger §135; `VERIFIKASI LULUS`.
- Berikutnya: endpoint HTTP `vault ask` atau penulisan otomatis dari jawaban `ask`/`serve`.

## 25. RB2 slice B3 — `POST /v1/vault/ask` (2026-12-29)

- T75: endpoint HTTP `POST /v1/vault/ask` pada `serve --vault` sejajar dengan `rb1 vault ask --json`;
  tanpa `--vault` 404, vault rusak 500, body invalid 400; OpenAPI 13 path.
- Bukti: `tests/accept/T75.sh`, `reports/RB2_VAULT_ASK_HTTP_V1.md`, ledger §136; `VERIFIKASI LULUS`.
- Berikutnya: penulisan otomatis dari jawaban `ask`/`serve` (B3 lanjutan) atau benchmark lintas sumber skala lebih besar (B2).

## 26. Rilis v0.26.0 (2026-12-29)

- RB2 slice B3: T72 `rb1 vault derive`, T73 benchmark vault, T74 `rb1 vault ask`, T75 `POST /v1/vault/ask`; artefak di `releases/v0.26.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T75), `sha256sum -c SHA256SUMS` OK, biner 392.976 B, OpenAPI 13 path.

## 27. RB2 slice B3 — `rb1 vault record` (2026-12-29)

- T76: `rb1 vault record` merekam fakta turunan dari jawaban vault ke dataset di dalam vault
  (idempoten, tolak instruksi asing/konflik, tulis atomik); dataset langsung dipakai `vault derive`.
- Bukti: `tests/accept/T76.sh`, `reports/RB2_VAULT_RECORD_V1.md`, ledger §138; `VERIFIKASI LULUS`.
- Berikutnya: perekaman otomatis/batch atau endpoint HTTP tulis, atau benchmark lintas sumber (B2).

## 28. Rilis v0.27.0 (2026-12-29)

- RB2 slice B3: T76 `rb1 vault record`; artefak di `releases/v0.27.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T76), `sha256sum -c SHA256SUMS` OK, biner 414.808 B, OpenAPI 13 path.

## 29. Benchmark lintas sumber RB2 (B2, 2026-12-29)

- T77: dataset World Bank baru `SP.URB.TOTL` + `scripts/benchmark_rb2_crosssource.sh` — 447/447
  tugas lulus dari 5 sumber data nyata (repo + populasi + PDB integer + PDB 2 desimal + urban).
- Bukti: `tests/accept/T77.sh`, `reports/RB2_CROSSSOURCE_BENCH_V1.md`, ledger §140; `VERIFIKASI LULUS`.
- Berikutnya: perekaman batch/HTTP tulis (B3) atau perluasan benchmark ke sumber data lain (B2).

## 30. Rilis v0.28.0 (2026-12-29)

- RB2 slice B2: T77 benchmark lintas sumber 447/447; artefak di `releases/v0.28.0/`.
- Verifikasi: `verify.sh` LULUS (T07–T77), `sha256sum -c SHA256SUMS` OK, biner 414.808 B, OpenAPI 13 path.

## 31. RB2 slice B3 — `rb1 vault record --batch` (2026-12-29)

- T78: perekaman fakta batch via stdin (`instruksi | angka`), atomik (semua baris divalidasi dulu;
  satu gagal → seluruh batch ditolak), duplikat ditandai `appended=false`, keluaran JSONL/teks.
- Bukti: `tests/accept/T78.sh`, `reports/RB2_VAULT_RECORD_BATCH_V1.md`, ledger §142; `VERIFIKASI LULUS`.
- Berikutnya: endpoint HTTP tulis atau indikator/sumber data lain (B2).

## 32. Rilis v0.29.0 (2026-12-29)

- RB2 slice B3: T78 `rb1 vault record --batch`; artefak di `releases/v0.29.0/`; `CHANGELOG.md` ditambahkan.
- Verifikasi: `verify.sh` LULUS (T07–T78), `sha256sum -c SHA256SUMS` OK, biner 425.408 B, OpenAPI 13 path.

## 33. T79 + Rilis v0.30.0 (2026-12-30)

- RB2 slice B3: `POST /v1/vault/record` (perekaman fakta batch via HTTP, validasi atomik sama dengan
  CLI `--batch`), OpenAPI 14 path; hardening loop tunggu server di tes penerimaan (30 dtk).
- Artefak di `releases/v0.30.0/`; `CHANGELOG.md` entri 0.30.0; verifikasi: `verify.sh` LULUS
  (T07–T79), `sha256sum -c SHA256SUMS` OK, biner 442.360 B, OpenAPI 14 path.

## 34. T80 + Rilis v0.31.0 (2026-12-30)

- RB2 slice B3: `serve --vault … --record-facts <facts.txt>` merekam otomatis jawaban vault yang
  `known=true` (validasi + tulis atomik sama); UNKNOWN/non-integer tidak terekam.
- Artefak di `releases/v0.31.0/`; `CHANGELOG.md` entri 0.31.0; verifikasi: `verify.sh` LULUS
  (T07–T80), `sha256sum -c SHA256SUMS` OK, biner 446.544 B, OpenAPI 14 path.

## 35. T81 + Rilis v0.32.0 (2026-12-30)

- RB2 slice B2: dataset World Bank `SP.RUR.TOTL` 2019–2023 + benchmark rural 110/110 +
  benchmark lintas sumber v2 **557/557** dari 6 sumber data nyata.
- Artefak di `releases/v0.32.0/`; `CHANGELOG.md` entri 0.32.0; verifikasi: `verify.sh` LULUS
  (T07–T81), `sha256sum -c SHA256SUMS` OK, biner 446.544 B, OpenAPI 14 path.

## 36. T82 + Rilis v0.33.0 (2026-12-30)

- RB2 slice B4: `scripts/benchmark_artifact_size.sh` mengukur total paket RB1 terhadap plafon 33 MB
  → **710.423 B (2,05%)**, sisa 33.892.585 B; gagal bila melewati plafon.
- Artefak di `releases/v0.33.0/`; `CHANGELOG.md` entri 0.33.0; verifikasi: `verify.sh` LULUS
  (T07–T82), `sha256sum -c SHA256SUMS` OK, biner 446.544 B, OpenAPI 14 path.

## 37. OPE-7 + Rilis v0.34.0 (2026-12-30)

- Perbaikan integritas rilis: `scripts/check_release_checksums.sh` memeriksa `SHA256SUMS` semua
  rilis (34 direktori) dan dipanggil T82; `releases/v0.1.0` + `v0.33.0` diperbaiki dan aset GitHub
  Release disinkronkan.
- Artefak di `releases/v0.34.0/`; `CHANGELOG.md` entri 0.34.0; verifikasi: `verify.sh` LULUS
  (T07–T82), `check_release_checksums.sh` OK, `sha256sum -c SHA256SUMS` OK, OpenAPI 14 path.

## 38. T83 + Rilis v0.35.0 (2026-12-30)

- RB2 slice B2: dataset World Bank `SP.DYN.LE00.IN` 1 desimal + benchmark harapan hidup 110/110 +
  benchmark lintas sumber v3 **667/667** dari 7 sumber data nyata; ukuran artefak B4 711.932 B (2,06%).
- Artefak di `releases/v0.35.0/`; `CHANGELOG.md` entri 0.35.0; verifikasi: `verify.sh` LULUS
  (T07–T83), `check_release_checksums.sh` OK, `sha256sum -c SHA256SUMS` OK, OpenAPI 14 path.

## 39. T84 + Rilis v0.36.0 (2026-12-30)

- Audit validasi menyeluruh RB2: `scripts/audit_validation.sh` (ctest + benchmark v3 667/667 +
  ukuran artefak 711.932 B + checksum 36 direktori + OpenAPI) → `reports/RB2_AUDIT_V1.md`;
  T79/T80 membersihkan proses `rb1 serve` di trap.
- Artefak di `releases/v0.36.0/`; `CHANGELOG.md` entri 0.36.0; verifikasi: `verify.sh` LULUS
  (T07–T84), `audit_validation.sh` `RB2_AUDIT_OK`, `check_release_checksums.sh` OK, OpenAPI 14 path.

## 40. T85 + Rilis v0.37.0 (2026-12-30)

- RB2 slice B3: `rb1 vault facts <vault.idx> <facts.txt> [--json]` memvalidasi dataset fakta
  terhadap jawaban vault (status `OK`/`CONFLICT`/`UNKNOWN`/`INVALID`, exit 1 bila tidak valid).
- Ukuran artefak B4 732.745 B (2,12%) dari 33 MB; biner 459.808 B.
- Artefak di `releases/v0.37.0/`; `CHANGELOG.md` entri 0.37.0; model card v0.36.0/v0.37.0 dirapikan
  dan aset v0.36.0 disinkronkan.

## 41. T86 + Rilis v0.38.0 (2026-12-30)

- RB2 slice B3: `GET /v1/vault/facts?file=<facts.txt>` (paritas JSON dengan `rb1 vault facts --json`,
  kontrak 404/400/500, OpenAPI 15 path) + laporan `reports/RB2_VAULT_FACTS_V1.md`.
- Ukuran artefak B4 739.439 B (2,14%) dari 33 MB; biner 464.664 B.
- Artefak di `releases/v0.38.0/`; `CHANGELOG.md` entri 0.38.0; verifikasi: `verify.sh` LULUS
  (T07–T86), `check_release_checksums.sh` OK, OpenAPI 15 path.

## 42. T87 + Rilis v0.39.0 (2026-12-30)

- RB2 slice B3: `rb1 vault compact <vault.idx> <facts.txt> [--json]` memvalidasi lalu menghapus
  duplikat fakta (komentar dipertahankan, tulis atomik bila ada yang dihapus); dataset tidak valid
  ditolak tanpa mengubah berkas.
- Ukuran artefak B4 758.919 B (2,19%) dari 33 MB; biner 477.544 B.
- Artefak di `releases/v0.39.0/`; `CHANGELOG.md` entri 0.39.0; verifikasi: `verify.sh` LULUS
  (T07–T87), `check_release_checksums.sh` OK, OpenAPI 15 path.

## 43. T88 + Rilis v0.40.0 (2026-12-30)

- RB2 slice B3: `rb1 vault compact … --check [--json]` melaporkan duplikat tanpa menulis berkas
  (validasi tetap dijalankan); perilaku `compact` tanpa `--check` tidak berubah.
- Ukuran artefak B4 759.545 B (2,20%) dari 33 MB; biner 477.544 B.
- Artefak di `releases/v0.40.0/`; `CHANGELOG.md` entri 0.40.0; verifikasi: `verify.sh` LULUS
  (T07–T88), `check_release_checksums.sh` OK, OpenAPI 15 path.

## 44. T89 + Rilis v0.41.0 (2026-12-30)

- RB2 slice B3: `rb1 vault compact … --out <keluaran.txt>` menulis hasil deduplikasi ke berkas lain
  di dalam vault tanpa mengubah sumber; laporan T88 (`RB2_VAULT_COMPACT_CHECK_V1.md`) dan T89
  (`RB2_VAULT_COMPACT_OUT_V1.md`) ditambahkan.
- Ukuran artefak B4 761.397 B (2,20%) dari 33 MB; biner 477.232 B.
- Artefak di `releases/v0.41.0/`; `CHANGELOG.md` entri 0.41.0; verifikasi: `verify.sh` LULUS
  (T07–T89), `check_release_checksums.sh` OK, OpenAPI 15 path.

## 45. Checkpoint akhir bulan + Rilis v0.42.0 (2026-12-30)

- Audit validasi menyeluruh hari validasi: T07–T89 LULUS, ctest 1/1, 667/667 (7 sumber), artefak
  761.397 B (2,20%), checksum 42 direktori rilis, OpenAPI 15 path, biner 477.232 B, 0 warning;
  laporan `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md`.
- Artefak di `releases/v0.42.0/`; `CHANGELOG.md` entri 0.42.0; tanpa perubahan kode C++.

## 46. T90 + Rilis v0.43.0 (2026-12-30)

- RB2 slice B3: `POST /v1/vault/record` menjawab 400 untuk isi fakta invalid dari klien (angka
  bukan bilangan, desimal tanpa `--decimals`, di luar rentang, batch campuran) secara atomik;
  vault rusak tetap 500; menutup temuan minor berulang HOME-4/REDB-14.
- Ukuran artefak B4 761.896 B (2,20%) dari 33 MB; biner 477.232 B; model card `Benchmark Version`
  ke T07–T90.
- Artefak di `releases/v0.43.0/`; `CHANGELOG.md` entri 0.43.0; verifikasi: `verify.sh` LULUS
  (T07–T90), `check_release_checksums.sh` OK (43 direktori), OpenAPI 15 path.

## 47. T91 + Rilis v0.44.0 (2026-12-30)

- RB2 slice B3: `rb1 vault ask … --record <facts.txt>` merekam otomatis jawaban `known` ke berkas
  fakta di dalam vault (idempoten, tolak konflik/instruksi asing/path di luar vault, tulis atomik);
  `UNKNOWN` tidak merekam; `--record`+`--decimals` ditolak.
- Ukuran artefak B4 767.829 B (2,22%) dari 33 MB; biner 482.160 B; laporan
  `reports/RB2_VAULT_ASK_RECORD_V1.md` (T91).
- Artefak di `releases/v0.44.0/`; `CHANGELOG.md` entri 0.44.0; verifikasi: `verify.sh` LULUS
  (T07–T91), `check_release_checksums.sh` OK (44 direktori), OpenAPI 15 path.

## 48. T92 + Rilis v0.45.0 (2026-12-30)

- RB2 slice B3: field opsional `record_facts` per permintaan pada `POST /v1/vault/ask` merekam
  jawaban `known` ke berkas fakta di dalam direktori vault (menimpa `--record-facts` global;
  `UNKNOWN` tidak merekam; kegagalan rekam tidak mengubah jawaban); laporan
  `reports/RB2_VAULT_ASK_RECORD_HTTP_V1.md` (T92).
- Ukuran artefak B4 768.302 B (2,22%) dari 33 MB; biner 482.160 B.
- Artefak di `releases/v0.45.0/`; `CHANGELOG.md` entri 0.45.0; verifikasi: `verify.sh` LULUS
  (T07–T92), `check_release_checksums.sh` OK (45 direktori), OpenAPI 15 path.

## 49. T93 + Rilis v0.46.0 (2026-12-30)

- RB2 slice B3: `POST /v1/vault/compact` (`file`, `check`, `out`) dengan paritas penuh `rb1 vault
  compact`; OpenAPI 16 path; laporan `reports/RB2_VAULT_COMPACT_HTTP_V1.md` (T93).
- Ukuran artefak B4 770.796 B (2,23%) dari 33 MB; biner 482.064 B.
- Artefak di `releases/v0.46.0/`; `CHANGELOG.md` entri 0.46.0; verifikasi: `verify.sh` LULUS
  (T07–T93), `check_release_checksums.sh` OK (46 direktori), OpenAPI 16 path.

## 50. T94 + Rilis v0.47.0 (2026-12-30)

- RB2 B2 gelombang 4: indikator World Bank baru `SL.UEM.TOTL.ZS` (pengangguran, 2 desimal) +
  `benchmark_rb2_crosssource_v4.sh` — **777/777 tugas dari 8 sumber data nyata**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V4.md` (T94).
- Audit validasi memakai v4 (`cross=777/777 sources=8`); artefak B4 772.326 B (2,23%) dari 33 MB
  (7 dataset World Bank); biner 482.064 B.
- Artefak di `releases/v0.47.0/`; `CHANGELOG.md` entri 0.47.0; verifikasi: `verify.sh` LULUS
  (T07–T94), `check_release_checksums.sh` OK (47 direktori), OpenAPI 16 path.

## 51. Laporan kesiapan RB1/RB2 v2 + Rilis v0.48.0 (2026-12-30)

- Laporan `reports/RB1_READINESS_V2.md`: bukti terkini (T07–T94, 777/777 dari 8 sumber, artefak
  772.326 B / 2,23%, 48 rilis terchecksum, OpenAPI 16 path, biner Linux+Windows terverifikasi),
  klaim vs bukti, kesenjangan, rekomendasi menutup RB1/RB2 lalu membuka Red Bean 2.
- Tanpa perubahan kode C++ (biner tetap 482.064 B); artefak di `releases/v0.48.0/`;
  `CHANGELOG.md` entri 0.48.0; verifikasi: `verify.sh` LULUS (T07–T94),
  `check_release_checksums.sh` OK (48 direktori), OpenAPI 16 path.

## 52. T95 + Rilis v0.49.0 (2026-12-30)

- RB2 B2 gelombang 5: indikator World Bank baru `SL.TLF.CACT.ZS` (partisipasi angkatan kerja,
  1 desimal) + `benchmark_rb2_crosssource_v5.sh` — **887/887 tugas dari 9 sumber data nyata**;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V5.md` (T95).
- Audit validasi memakai v5 (`cross=887/887 sources=9`); artefak B4 773.864 B (2,24%) dari 33 MB
  (8 dataset World Bank); biner 482.064 B.
- Artefak di `releases/v0.49.0/`; `CHANGELOG.md` entri 0.49.0; verifikasi: `verify.sh` LULUS
  (T07–T95), `check_release_checksums.sh` OK (49 direktori), OpenAPI 16 path.

## 53. T96 + Rilis v0.50.0 (2026-12-30)

- RB2 B2 gelombang 6: indikator World Bank baru `SL.TLF.CACT.FE.ZS` (partisipasi angkatan kerja
  perempuan, 1 desimal) + `benchmark_rb2_crosssource_v6.sh` — **997/997 tugas dari 10 sumber data
  nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V6.md` (T96).
- Audit validasi memakai v6 (`cross=997/997 sources=10`); artefak B4 775.428 B (2,24%) dari 33 MB
  (9 dataset World Bank); biner 482.064 B.
- Artefak di `releases/v0.50.0/`; `CHANGELOG.md` entri 0.50.0; verifikasi: `verify.sh` LULUS
  (T07–T96), `check_release_checksums.sh` OK (50 direktori), OpenAPI 16 path.

## 54. T97 + Rilis v0.51.0 (2026-12-30)

- RB2 slice B3: `record_vault_facts` menormalkan path relatif terhadap direktori vault
  (`base_dir / requested`) — `vault ask --record` dan `vault record` relatif bekerja dengan cwd =
  direktori vault; menutup temuan minor HOME-4.
- Hardening flake OPE-8: semua `start_server()` truncate `server.out`/`server.err` + cek
  `kill -0 $SERVER_PID`; laporan `reports/RB2_VAULT_RECORD_RELATIVE_V1.md` (T97).
- Audit validasi: `cross=997/997 sources=10`; artefak B4 775.546 B (2,24%); biner 482.064 B.
- Artefak di `releases/v0.51.0/`; `CHANGELOG.md` entri 0.51.0; verifikasi: `verify.sh` LULUS
  (T07–T97), `check_release_checksums.sh` OK (51 direktori), OpenAPI 16 path.

## 55. T98 + Rilis v0.52.0 (2026-12-30)

- RB2 B2 gelombang 7: indikator World Bank baru `SL.UEM.1524.ZS` (pengangguran usia muda,
  2 desimal) + `benchmark_rb2_crosssource_v7.sh` — **1107/1107 tugas dari 11 sumber data nyata**;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V7.md` (T98).
- Audit validasi memakai v7 (`cross=1107/1107 sources=11`); artefak B4 777.133 B (2,25%) dari 33 MB
  (10 dataset World Bank); biner 482.064 B.
- Artefak di `releases/v0.52.0/`; `CHANGELOG.md` entri 0.52.0; verifikasi: `verify.sh` LULUS
  (T07–T98), `check_release_checksums.sh` OK (52 direktori), OpenAPI 16 path.

## 56. T99 + Rilis v0.53.0 (2026-12-30)

- RB2 B2 gelombang 8: indikator World Bank baru `SL.TLF.CACT.MA.ZS` (partisipasi angkatan kerja
  laki-laki, 1 desimal) + `benchmark_rb2_crosssource_v8.sh` — **1217/1217 tugas dari 12 sumber data
  nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V8.md` (T99).
- Audit validasi memakai v8 (`cross=1217/1217 sources=12`); artefak B4 778.697 B (2,25%) dari 33 MB
  (11 dataset World Bank); biner 482.064 B.
- Artefak di `releases/v0.53.0/`; `CHANGELOG.md` entri 0.53.0; verifikasi: `verify.sh` LULUS
  (T07–T99), `check_release_checksums.sh` OK (53 direktori), OpenAPI 16 path.

## 57. T100 + Rilis v0.54.0 (2026-12-30)

- RB2 B2 gelombang 9: indikator World Bank baru `IT.NET.USER.ZS` (pengguna internet % populasi,
  1 desimal) + `benchmark_rb2_crosssource_v9.sh` — **1327/1327 tugas dari 13 sumber data nyata**;
  laporan `reports/RB2_CROSSSOURCE_BENCH_V9.md` (T100).
- Audit validasi memakai v9 (`cross=1327/1327 sources=13`); artefak B4 780.198 B (2,25%) dari 33 MB
  (12 dataset World Bank); biner 482.064 B.
- Laporan benchmark World Bank yang hilang (perempuan, usia muda, laki-laki, urban) dihasilkan
  ulang dan di-commit (temuan HOME-4); tiga di antaranya diunggah ke aset rilis v0.53.0.
- Artefak di `releases/v0.54.0/`; `CHANGELOG.md` entri 0.54.0; verifikasi: `verify.sh` LULUS
  (T07–T100), `check_release_checksums.sh` OK (54 direktori), OpenAPI 16 path.

## 58. T101 + Rilis v0.55.0 (2026-12-30)

- RB2 B2 gelombang 10: indikator World Bank baru `EN.GHG.CO2.PC.CE.AR5` (emisi CO2 per kapita
  AR5, 1 desimal) + `benchmark_rb2_crosssource_v10.sh` — **1437/1437 tugas dari 14 sumber data
  nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V10.md` (T101).
- `docs/INSIGHTS.md` siklus 1 (arahan owner): 7 sumber nyata + kebutuhan pengguna + 5 usulan;
  P1 (`--expect` audit hasil) direncanakan untuk v0.56.0.
- Audit validasi memakai v10 (`cross=1437/1437 sources=14`); artefak B4 781.685 B (2,25%) dari
  33 MB (13 dataset World Bank); biner 482.064 B.
- Artefak di `releases/v0.55.0/`; `CHANGELOG.md` entri 0.55.0; verifikasi: `verify.sh` LULUS
  (T07–T101), `check_release_checksums.sh` OK (55 direktori), OpenAPI 16 path.

## 59. T102 + Rilis v0.56.0 (2026-12-30)

- INSIGHTS P1 diwujudkan: `rb1 ask … --expect <nilai>` — audit hasil klaim (AUDIT=COCOK/BEDA,
  exit 0/1; JSON `expect`/`match`; normalisasi numerik; desimal & negatif); T102.
- Workflow rilis menambah **Smoke test arsip** (ekstrak arsip Linux/Windows → version, --help,
  train, ask --expect 15/16) sesuai arahan owner 30 Des 11:57 WIB.
- Benchmark lintas sumber tetap v10 (1437/1437 dari 14 sumber); artefak B4 781.685 B (2,25%);
  biner 482.064 B.
- Artefak di `releases/v0.56.0/`; `CHANGELOG.md` entri 0.56.0; verifikasi: `verify.sh` LULUS
  (T07–T102), `check_release_checksums.sh` OK (56 direktori), OpenAPI 16 path.

## 60. T103 + Rilis v0.57.0 (2026-12-30)

- INSIGHTS P2 diwujudkan: `rb1 ask … --from-file <path>` — angka dari berkas teks/CSV (pemisah
  spasi/koma/titik koma/baris, komentar `#`), kompatibel `--decimals`/`--expect`/`--json`; T103.
- Benchmark lintas sumber tetap v10 (1437/1437 dari 14 sumber); artefak B4 796.609 B (2,30%);
  biner 490.984 B.
- Artefak di `releases/v0.57.0/`; `CHANGELOG.md` entri 0.57.0; verifikasi: `verify.sh` LULUS
  (T07–T103), `check_release_checksums.sh` OK (57 direktori), OpenAPI 16 path.

## 61. T104 + Rilis v0.58.0 (2026-12-30)

- INSIGHTS P3 diwujudkan: `rb1 ask … --round half-up|half-even|trunc` untuk keluaran desimal
  (MEAN/MEDIAN, PRODUCT/SQUARE_SUM desimal, PERCENT; konsisten di `--expect`/`--json`/
  `--sentence`/`--from-file`; default half-up = perilaku lama); T104.
- Benchmark lintas sumber tetap v10 (1437/1437 dari 14 sumber); artefak B4 798.251 B (2,31%);
  biner 491.424 B.
- Artefak di `releases/v0.58.0/`; `CHANGELOG.md` entri 0.58.0; verifikasi: `verify.sh` LULUS
  (T07–T104), `check_release_checksums.sh` OK (58 direktori), OpenAPI 16 path.

## 62. T105 + Rilis v0.59.0 (2026-12-30)

- INSIGHTS P4 diwujudkan: `rb1 batch --expect` / `--expect-file` (audit batch `instruksi | angka |
  harapan`; JSONL + `expect`/`match`; ringkasan `BATCH_AUDIT`; exit 0/1) dan `--round` di batch;
  T105.
- Benchmark lintas sumber tetap v10 (1437/1437 dari 14 sumber); artefak B4 807.103 B (2,33%);
  biner 495.736 B.
- Artefak di `releases/v0.59.0/`; `CHANGELOG.md` entri 0.59.0; verifikasi: `verify.sh` LULUS
  (T07–T105), `check_release_checksums.sh` OK (59 direktori), OpenAPI 16 path.

## 63. T106 + Rilis v0.60.0 (2026-12-30)

- RB2 B2 gelombang 11: indikator World Bank baru `EG.ELC.ACCS.ZS` (akses listrik % populasi,
  1 desimal) + `benchmark_rb2_crosssource_v11.sh` — **1547/1547 tugas dari 15 sumber data
  nyata**; laporan `reports/RB2_CROSSSOURCE_BENCH_V11.md` (T106).
- `docs/INSIGHTS.md` siklus 5: Tracking SDG7 2026 + World Bank Data `EG.ELC.ACCS.ZS`; P1–P4
  selesai; kandidat siklus 6 (P6 HTTP round/expect, P7 batch CSV, P8 ringkasan JSON, P9 v12).
- Audit validasi memakai v11 (`cross=1547/1547 sources=15`); artefak B4 808.632 B (2,34%) dari
  33 MB (14 dataset World Bank); biner 495.736 B.
- Artefak di `releases/v0.60.0/`; `CHANGELOG.md` entri 0.60.0; verifikasi: `verify.sh` LULUS
  (T07–T106), `check_release_checksums.sh` OK (60 direktori), OpenAPI 16 path.

## 64. T107 + Rilis v0.61.0 (2026-12-30)

- INSIGHTS P6 diwujudkan: `POST /v1/ask` menerima `round` (`half-up|half-even|trunc`) dan
  `expect` (angka) — respons `expect`/`match`, `UNKNOWN` → `match:false`, nilai invalid → 400;
  OpenAPI `/v1/ask` diperbarui (path tetap 16); T107.
- `docs/INSIGHTS.md` siklus 6: IEEE Std 754-2019, OpenAPI Specification v3.1.0, RFC 9457;
  P6 selesai; kandidat siklus 7 (P7 batch CSV, P8 ringkasan audit JSON, P9 benchmark v12,
  P10 round/expect di `/v1/vault/ask`).
- Benchmark lintas sumber tetap v11 (1547/1547 dari 15 sumber); artefak B4 812.041 B (2,35%);
  biner 495.976 B.
- Artefak di `releases/v0.61.0/`; `CHANGELOG.md` entri 0.61.0; verifikasi: `verify.sh` LULUS
  (T07–T107), `check_release_checksums.sh` OK (61 direktori), OpenAPI 16 path.

## 65. T108 + Rilis v0.62.0 (2026-12-30)

- INSIGHTS P7 diwujudkan: `rb1 batch --csv` — CSV RFC 4180 berheader
  `instruksi,angka,harapan,hasil,status` (OK/UNKNOWN, COCOK/BEDA, ERROR: <pesan>), quoting koma/
  kutip, `BATCH_AUDIT` + exit 0/1 tetap; T108.
- `docs/INSIGHTS.md` siklus 7: RFC 4180 + OWASP CSV Injection; P7 selesai; kandidat siklus 8
  (P8 ringkasan audit JSON, P9 benchmark v12, P10 round/expect di `/v1/vault/ask`, P11 `--csv --out`).
- Benchmark lintas sumber tetap v11 (1547/1547 dari 15 sumber); artefak B4 825.388 B (2,39%);
  biner 504.704 B.
- Artefak di `releases/v0.62.0/`; `CHANGELOG.md` entri 0.62.0; verifikasi: `verify.sh` LULUS
  (T07–T108), `check_release_checksums.sh` OK (62 direktori), OpenAPI 16 path.

## 66. T109 + Rilis v0.63.0 (2026-12-30)

- Kepatuhan LTC untuk klaster red-bean (arahan owner 30 Des 19:38 WIB): salinan LTC v0.2.1 di
  `ltc/`, workflow `ltc-acceptance.yml` (`ci_acceptance.sh` standalone → PASS 9 langkah), gate
  pre-commit `scripts/ltc_gate.py` (profile `red-bean`, freepi dilarang permanen), panduan
  `docs/LTC_REDBEAN.md`, tes T109.
- Status proprietary (pilot) dicatat di README; repo masih PUBLIC + LICENSE Apache-2.0 (keputusan
  owner/Captain).
- Benchmark lintas sumber tetap v11 (1547/1547 dari 15 sumber); artefak B4 825.388 B (2,39%);
  biner 504.704 B (tidak berubah).
- Artefak di `releases/v0.63.0/`; `CHANGELOG.md` entri 0.63.0; verifikasi: `verify.sh` LULUS
  (T07–T109), `check_release_checksums.sh` OK (63 direktori), OpenAPI 16 path.

## 67. T110 + Rilis v0.64.0 (2026-12-31)

- INSIGHTS P10 diwujudkan: `POST /v1/vault/ask` menerima `round` (`half-up|half-even|trunc`)
  dan `expect` (angka) — respons `expect`/`match`, `UNKNOWN` → `match:false`, nilai invalid →
  400, `source` tetap dikembalikan; OpenAPI `/v1/vault/ask` diperbarui (path tetap 16); T110.
- `docs/INSIGHTS.md` siklus 8: RFC 9110 HTTP Semantics + W3C PROV-O; P10 selesai; kandidat
  siklus 9 (P8 ringkasan audit JSON, P9 benchmark v12, P11 `--csv --out`, P12 `vault ask --round/--expect` CLI).
- Benchmark lintas sumber tetap v11 (1547/1547 dari 15 sumber); artefak B4 832.076 B (2,40%);
  biner 508.952 B.
- Artefak di `releases/v0.64.0/`; `CHANGELOG.md` entri 0.64.0; verifikasi: `verify.sh` LULUS
  (T07–T110), `check_release_checksums.sh` OK (64 direktori), OpenAPI 16 path.
- v0.64.0 juga memperbaiki temuan minor HOME-4 v0.63.0: `__pycache__/*.pyc` dihapus dari repo
  + `.gitignore`; gate LTC memindai baris baru diff staged + berkas baru penuh.

## 68. T111 + Rilis v0.65.0 (2026-12-31)

- INSIGHTS P12 diwujudkan: `rb1 vault ask --round half-up|half-even|trunc` + `--expect <nilai>`
  — teks `AUDIT=COCOK`/`AUDIT=BEDA` + exit 0/1, JSON `expect`/`match` dengan `source` tetap,
  `UNKNOWN` + `--expect` → exit 1, `--record` + `--expect` tetap merekam fakta; T111.
- `docs/INSIGHTS.md` siklus 9: The Twelve-Factor App X (Dev/prod parity) + POSIX.1-2024 Exit
  Status; P12 selesai; kandidat siklus 10 (P8 ringkasan audit JSON, P9 benchmark v12, P11
  `--csv --out`, P13 `vault ask --from-file`).
- Benchmark lintas sumber tetap v11 (1547/1547 dari 15 sumber); artefak B4 834.077 B (2,41%);
  biner 508.952 B.
- Artefak di `releases/v0.65.0/`; `CHANGELOG.md` entri 0.65.0; verifikasi: `verify.sh` LULUS
  (T07–T111), `check_release_checksums.sh` OK (65 direktori), OpenAPI 16 path.

## 69. T112 + Rilis v0.66.0 (2026-12-31)

- INSIGHTS P8 + P11 diwujudkan: `BATCH_AUDIT_JSON {"total":…,"cocok":…,"beda":…}` di stderr
  setiap audit `rb1 batch`; `rb1 batch --csv --out <path>` menulis CSV ke berkas (stdout
  kosong, overwrite, galat path jelas); T112.
- `docs/INSIGHTS.md` siklus 10: The Twelve-Factor App XI Logs + JSON Lines; P8 + P11 selesai;
  kandidat siklus 11 (P9 benchmark v12, P13 `vault ask --from-file`, P14 `--allow-beda N`).
- Benchmark lintas sumber tetap v11 (1547/1547 dari 15 sumber); artefak B4 835.741 B (2,42%);
  biner 509.208 B.
- Artefak di `releases/v0.66.0/`; `CHANGELOG.md` entri 0.66.0; verifikasi: `verify.sh` LULUS
  (T07–T112), `check_release_checksums.sh` OK (66 direktori), OpenAPI 16 path.

## 70. T113 + Rilis v0.67.0 (2026-12-31)

- B2 gelombang 12 / INSIGHTS P9 diwujudkan: dataset World Bank baru `AG.LND.FRST.K2` (luas
  hutan, 10 negara × 5 tahun, 50 baris 1 desimal) + benchmark 110/110 +
  `benchmark_rb2_crosssource_v12.sh` 16 sumber, **1657/1657 tugas**; T113.
- `docs/INSIGHTS.md` siklus 11: World Bank `AG.LND.FRST.K2` (FAOSTAT, CC BY-4.0) + FAO Global
  Forest Resources Assessment 2025 (data nasional resmi, SDG 15.1.1/15.2.1); P9 selesai;
  kandidat siklus 12 (P13 `vault ask --from-file`, P14 `batch --allow-beda N`).
- Audit validasi memakai v12 (`RB2_AUDIT_OK cross=1657/1657 sources=16`); artefak B4 837.445 B
  (2,42%, 15 dataset World Bank); biner 509.208 B.
- Artefak di `releases/v0.67.0/`; `CHANGELOG.md` entri 0.67.0; verifikasi: `verify.sh` LULUS
  (T07–T113), `check_release_checksums.sh` OK (67 direktori), OpenAPI 16 path.

## 71. T114 + Rilis v0.68.0 (2026-12-31)

- INSIGHTS P13 diwujudkan: `rb1 vault ask --from-file <path>` — angka dari berkas teks/CSV
  (pemisah spasi/tab/koma/titik koma, komentar `#`), kompatibel `--decimals`/`--round`/
  `--expect`/`--json`/`--record`; galat jelas; T114 (15 kelompok skenario).
- `docs/INSIGHTS.md` siklus 12: Python argparse "Arguments read from a file" + curl
  `-K, --config <file>`; P13 selesai; kandidat siklus 13 (P14 `batch --allow-beda N`,
  P15 `batch --from-file`).
- Benchmark lintas sumber tetap v12 (1657/1657 dari 16 sumber); artefak B4 842.843 B (2,44%);
  biner 513.392 B.
- Artefak di `releases/v0.68.0/`; `CHANGELOG.md` entri 0.68.0; verifikasi: `verify.sh` LULUS
  (T07–T114), `check_release_checksums.sh` OK (68 direktori), OpenAPI 16 path.

## 72. T115 + Rilis v0.69.0 (2026-12-31)

- INSIGHTS P14 diwujudkan: `rb1 batch --allow-beda N` — exit 0 bila `beda <= N`, exit 1 bila
  `beda > N` (default 0); ringkasan `BATCH_AUDIT`/`BATCH_AUDIT_JSON` dan keluaran tidak
  berubah; tanpa audit ditolak; galat nilai jelas; T115 (12 kelompok skenario).
- `docs/INSIGHTS.md` siklus 13: ESLint CLI `--max-warnings` + GitLab CI/CD
  `allow_failure:exit_codes`; P14 selesai; kandidat siklus 14 (P15 `batch --from-file`,
  P16 B2 gelombang 13).
- Benchmark lintas sumber tetap v12 (1657/1657 dari 16 sumber); artefak B4 843.785 B (2,44%);
  biner 513.392 B.
- Artefak di `releases/v0.69.0/`; `CHANGELOG.md` entri 0.69.0; verifikasi: `verify.sh` LULUS
  (T07–T115), `check_release_checksums.sh` OK (69 direktori), OpenAPI 16 path.

## 73. T116 + Rilis v0.70.0 (2026-12-31)

- INSIGHTS P15 diwujudkan: `rb1 batch --from-file <path>` — baris input batch dari berkas,
  stdin tidak dibaca, kompatibel `--expect`/`--allow-beda`/`--csv`/`--out`/`--decimals`/
  `--round`; gabungan `--expect-file` ditolak; T116 (12 kelompok skenario).
- `docs/INSIGHTS.md` siklus 14: Python `fileinput` + xargs `-a/--arg-file`; P15 selesai;
  kandidat siklus 15 (P16 B2 gelombang 13, P17 `vault record --from-file`).
- Benchmark lintas sumber tetap v12 (1657/1657 dari 16 sumber); artefak B4 844.779 B (2,44%);
  biner 513.232 B.
- Artefak di `releases/v0.70.0/`; `CHANGELOG.md` entri 0.70.0; verifikasi: `verify.sh` LULUS
  (T07–T116), `check_release_checksums.sh` OK (70 direktori), OpenAPI 16 path.

## 74. T117 + Rilis v0.71.0 (2026-12-31)

- B2 gelombang 13 / INSIGHTS P16 diwujudkan: dataset World Bank baru `FP.CPI.TOTL.ZG`
  (inflasi, 10 negara × 5 tahun, 50 baris 1 desimal termasuk negatif/nol) + benchmark
  110/110 + `benchmark_rb2_crosssource_v13.sh` 17 sumber, **1767/1767 tugas**; T117.
- `docs/INSIGHTS.md` siklus 15: World Bank `FP.CPI.TOTL.ZG` (IMF IFS, CC BY-4.0) + World
  Bank Indicators API documentation; P16 selesai; kandidat siklus 16 (P17 `vault record
  --from-file`, P18 B2 gelombang 14).
- Audit validasi memakai v13 (`RB2_AUDIT_OK cross=1767/1767 sources=17`); artefak B4 846.240 B
  (2,44%, 16 dataset World Bank); biner 513.232 B.
- Artefak di `releases/v0.71.0/`; `CHANGELOG.md` entri 0.71.0; verifikasi: `verify.sh` LULUS
  (T07–T117), `check_release_checksums.sh` OK (71 direktori), OpenAPI 16 path.

## 75. T118 + Rilis v0.72.0 (2026-12-31)

- INSIGHTS P17 diwujudkan: `rb1 vault record --from-file <path>` — fakta batch dari berkas
  (komentar `#`, baris kosong, CRLF), validasi atomik tetap, keluaran sama dengan `--batch`,
  berkas kosong → exit 0; gabungan `--batch` ditolak; T118 (13 kelompok skenario).
- `docs/INSIGHTS.md` siklus 16: PostgreSQL psql `-f/--file` + SQLite CLI `.read FILE`; P17
  selesai; kandidat siklus 17 (P18 B2 gelombang 14, P19 validasi akhir bulan + dossier
  kesiapan).
- Benchmark lintas sumber tetap v13 (1767/1767 dari 17 sumber); artefak B4 848.526 B (2,45%);
  biner 513.232 B.
- Artefak di `releases/v0.72.0/`; `CHANGELOG.md` entri 0.72.0; verifikasi: `verify.sh` LULUS
  (T07–T118), `check_release_checksums.sh` OK (72 direktori), OpenAPI 16 path.

## 76. T119 + Rilis v0.73.0 (2026-12-31)

- INSIGHTS P18 diwujudkan: dataset World Bank `SH.XPD.CHEX.GD.ZS` (current health expenditure
  % of GDP, 1 desimal, 10 negara × 5 tahun = 50 baris) + `scripts/benchmark_worldbank_health_tasks.sh`
  (110/110) + `scripts/benchmark_rb2_crosssource_v14.sh` (18 sumber, 1877/1877) + T119.
- `docs/INSIGHTS.md` siklus 17: World Bank API `SH.XPD.CHEX.GD.ZS` + WHO Global Health
  Expenditure Database; P18 selesai; kandidat siklus 18 (P19 validasi akhir bulan + dossier
  kesiapan RB1/RB2, P20 B2 gelombang 15).
- Audit validasi memakai v14 (`RB2_AUDIT_OK cross=1877/1877 sources=18`); artefak B4 850.026 B
  (2,46%, 17 dataset World Bank); biner 513.232 B.
- Artefak di `releases/v0.73.0/`; `CHANGELOG.md` entri 0.73.0; verifikasi: `verify.sh` LULUS
  (T07–T119), `check_release_checksums.sh` OK (73 direktori), OpenAPI 16 path.

## 77. Rilis v0.74.0 — Dossier kesiapan RB1/RB2 v3 + INSIGHTS siklus 18 (2026-12-31)

- INSIGHTS P19 diwujudkan: `reports/RB1_READINESS_V3.md` (bukti v0.73.0: T07–T119, 1877/1877
  dari 18 sumber, artefak 850.026 B / 2,46%, 73 rilis terchecksum, OpenAPI 16 path, biner
  Linux/Windows + smoke arsip, LTC gate/CI, verifikasi silang HOME-4) + `docs/INSIGHTS.md`
  siklus 18 (SLSA v1.0 + NIST SP 800-218 SSDF v1.1).
- Rilis docs-only: model byte-identik v0.2.0–v0.73.0; biner 513.232 B; audit v14
  (`RB2_AUDIT_OK cross=1877/1877 sources=18 checksums=74`); OpenAPI 16 path versi 0.74.0.
- Artefak di `releases/v0.74.0/`; `CHANGELOG.md` entri 0.74.0; kandidat siklus 19: P20 B2
  gelombang 15, P21 OPE-9 + validasi berkala.

## 78. T120 + Rilis v0.75.0 (2026-12-31)

- INSIGHTS P20 diwujudkan: dataset World Bank `NY.GDP.MKTP.KD.ZG` (GDP growth annual %, 1
  desimal, 50 baris, 11 negatif) + `scripts/benchmark_worldbank_gdp_growth_tasks.sh` (110/110)
  + `scripts/benchmark_rb2_crosssource_v15.sh` (19 sumber, 1987/1987) + T120.
- `docs/INSIGHTS.md` siklus 19: World Bank API `NY.GDP.MKTP.KD.ZG` + WDI Economy; P20 selesai;
  kandidat siklus 20 (P21 OPE-9 + validasi berkala, P22 B2 gelombang 16).
- Audit validasi memakai v15 (`RB2_AUDIT_OK cross=1987/1987 sources=19`); artefak B4 851.492 B
  (2,46%, 18 dataset World Bank); biner 513.232 B.
- Artefak di `releases/v0.75.0/`; `CHANGELOG.md` entri 0.75.0; verifikasi: `verify.sh` LULUS
  (T07–T120), `check_release_checksums.sh` OK (75 direktori), OpenAPI 16 path.

## 79. Rilis v0.76.0 — P21: OPE-10 + OPE-9 + validasi berkala + INSIGHTS siklus 20 (2026-12-31)

- OPE-10 diperbaiki (PR #218): 242 baris `echo | grep -q` → here-string di 47 berkas tes.
- OPE-9 selesai (PR #219): aset v0.1.0 selaras tag, `sha256sum -c` 5/5 OK; laporan
  `reports/RB1_PERIODIC_VALIDATION_2026_12_31.md` ditambahkan.
- `docs/INSIGHTS.md` siklus 20: GitHub Docs About releases + GNU Coreutils sha2 utilities;
  P21 selesai; kandidat siklus 21 (P22 B2 gelombang 16, P23 Sprint 1 CSTLR-CPM).
- Rilis docs/hygiene: model byte-identik v0.2.0–v0.75.0; biner 513.232 B; audit v15
  (`RB2_AUDIT_OK cross=1987/1987 sources=19 checksums=76`); OpenAPI 16 path versi 0.76.0.
- Artefak di `releases/v0.76.0/`; `CHANGELOG.md` entri 0.76.0.

## 80. Rilis v0.77.0 — P22: B2 gelombang 16 (langganan seluler World Bank) + INSIGHTS siklus 21 (2026-12-31)

- INSIGHTS P22 diwujudkan: dataset `IT.CEL.SETS.P2` (langganan seluler per 100 penduduk, 50
  baris, 1 desimal) + benchmark 110/110 + lintas sumber v16 (20 sumber, 2097/2097) + T121;
  T84 diperbarui ke audit v16 (PR #223).
- `docs/INSIGHTS.md` siklus 21: ITU Facts and Figures 2026 + metadata World Bank API
  `IT.CEL.SETS.P2` + halaman WDI; P22 selesai; kandidat siklus 22 (P23 Sprint 1 CSTLR-CPM,
  P24 B2 gelombang 17, P25 hardening TMPDIR verify.sh).
- Rilis docs/data: model byte-identik v0.2.0–v0.76.0; biner 513.232 B; artefak B4 853.044 B
  (2,47%, 19 dataset); audit v16 (`RB2_AUDIT_OK cross=2097/2097 sources=20 checksums=77`);
  OpenAPI 16 path versi 0.77.0.
- Artefak di `releases/v0.77.0/`; `CHANGELOG.md` entri 0.77.0.

## 81. Rilis v0.78.0 — P24: B2 gelombang 17 (penggunaan energi World Bank) + INSIGHTS siklus 22 (2026-12-31)

- INSIGHTS P24 diwujudkan: dataset `EG.USE.PCAP.KG.OE` (penggunaan energi per kapita, 50
  baris, 1 desimal) + benchmark 110/110 + lintas sumber v17 (21 sumber, 2207/2207) + T122;
  T84 diperbarui ke audit v17 (PR #227).
- `docs/INSIGHTS.md` siklus 22: IEA Energy Statistics Data Browser + IEA World Energy Outlook
  2026 + metadata World Bank API `EG.USE.PCAP.KG.OE`; P24 selesai; kandidat siklus 23 (P25
  hardening TMPDIR verify.sh, P26 B2 gelombang 18, P27 Sprint 2 CSTLR-CPM).
- Rilis docs/data: model byte-identik v0.2.0–v0.77.0; biner 513.232 B; artefak B4 854.653 B
  (2,47%, 20 dataset); audit v17 (`RB2_AUDIT_OK cross=2207/2207 sources=21 checksums=78`);
  OpenAPI 16 path versi 0.78.0.
- Artefak di `releases/v0.78.0/`; `CHANGELOG.md` entri 0.78.0.

## 82. Rilis v0.79.0 — P25: hardening verify.sh (TMPDIR otomatis) + INSIGHTS siklus 23 (2027-01-01)

- INSIGHTS P25 diwujudkan: `scripts/verify.sh` memilih `.rb1-verify-tmp` di direktori induk
  repo bila `TMPDIR` kosong dan `/tmp` bebas < 1 GiB, mencetak `TMPDIR=... (bebas /tmp N KB <
  1048576 KB)`, dan membersihkannya lewat trap EXIT; `TMPDIR` eksplisit / `/tmp` lega tidak
  berubah (PR #230, commit 111d360).
- `docs/INSIGHTS.md` siklus 23: GNU Coreutils "mktemp" + Linux kernel "Tmpfs" + Python
  "tempfile" + POSIX.1-2024 Environment Variables (`TMPDIR`); P25 selesai; kandidat siklus 24
  (P26 B2 gelombang 18, P27 Sprint 2 CSTLR-CPM, P28 ringkasan JSON verify.sh).
- Rilis docs: model byte-identik v0.2.0–v0.78.0; biner 513.232 B; artefak B4 854.653 B
  (2,47%, 20 dataset); audit v17 (`RB2_AUDIT_OK cross=2207/2207 sources=21 checksums=79`);
  OpenAPI 16 path versi 0.79.0.
- Artefak di `releases/v0.79.0/`; `CHANGELOG.md` entri 0.79.0.

## 83. Rilis v0.80.0 — P26: B2 gelombang 18 (tingkat fertilitas World Bank) + INSIGHTS siklus 24 (2027-01-01)

- INSIGHTS P26 diwujudkan: dataset `SP.DYN.TFRT.IN` (tingkat fertilitas total, 50 baris, 1
  desimal) + benchmark 110/110 + lintas sumber v18 (22 sumber, 2317/2317) + T123; OPE-12
  here-string T109 + 9 baris `--help` T102–T118; T82 label 21 dataset.
- `docs/INSIGHTS.md` siklus 24: metadata World Bank API `SP.DYN.TFRT.IN` + UN DESA World
  Population Prospects 2024 + World Bank Data indikator + UNFPA World Population Dashboard;
  P26 selesai; kandidat siklus 25 (P27 Sprint 2 CSTLR-CPM, P28 ringkasan JSON verify.sh, P29
  B2 gelombang 19 broadband 2 desimal).
- Rilis docs: model byte-identik v0.2.0–v0.79.0; biner 513.232 B; artefak B4 856.140 B
  (2,47%, 21 dataset); audit v18 (`RB2_AUDIT_OK cross=2317/2317 sources=22 checksums=80`);
  OpenAPI 16 path versi 0.80.0.
- Artefak di `releases/v0.80.0/`; `CHANGELOG.md` entri 0.80.0.

## 84. Rilis v0.81.0 — P29: B2 gelombang 19 (broadband tetap World Bank 2 desimal) + INSIGHTS siklus 25 (2027-01-01)

- INSIGHTS P29 diwujudkan: dataset `IT.NET.BBND.P2` 2 desimal (50 baris) + benchmark 110/110 +
  lintas sumber v19 (23 sumber, 2427/2427) + T124; OPE-13 here-string T116; T82 label 22
  dataset.
- `docs/INSIGHTS.md` siklus 25: metadata World Bank API `IT.NET.BBND.P2` + World Bank Data +
  ITU "Measuring digital development: Facts and Figures 2024" + ITU DataHub; P29 selesai;
  kandidat siklus 26 (P27 Sprint 2 CSTLR-CPM lanjutan — UTAMA, P30 B2 gelombang 20 — UTAMA,
  P28 ringkasan JSON verify.sh — SEKUNDER).
- Rilis docs: model byte-identik v0.2.0–v0.80.0; biner 513.232 B; artefak B4 857.716 B
  (2,47%, 22 dataset); audit v19 (`RB2_AUDIT_OK cross=2427/2427 sources=23 checksums=81`);
  OpenAPI 16 path versi 0.81.0.
- Artefak di `releases/v0.81.0/`; `CHANGELOG.md` entri 0.81.0.

## 85. Rilis v0.82.0 — P30: B2 gelombang 20 (lahan pertanian World Bank 2 desimal) + version manager/launcher + docs visual/QUALITY (2027-01-01)

- INSIGHTS P30 diwujudkan: dataset `AG.LND.AGRI.ZS` 2 desimal (50 baris) + benchmark 110/110 +
  lintas sumber v20 (24 sumber, 2537/2537) + T126; T82 label 23 dataset; OPE-19 regenerate
  laporan v20; `scripts/benchmark_artifact_size.sh` menyertakan dataset lahan pertanian.
- `docs/INSIGHTS.md` siklus 26: metadata World Bank API `AG.LND.AGRI.ZS` + data API 2019–2023 +
  halaman indikator World Bank (FAO, CC BY-4.0); P30 selesai; kandidat siklus 27 (rilis v0.82.0,
  P27 sisa Sprint 6 cstlr-cpm + rilis v0.7.0, P31 B2 gelombang 21 — UTAMA; P28 — SEKUNDER).
- Arahan owner 15:38 UTC: version manager/launcher `rb1-manager` (`scripts/rb1-manager.sh`,
  T125) + `packaging/rb1.desktop` + ikon di arsip rilis; docs visual `docs/assets/` + logo/ikon
  + `docs/QUALITY.md` Q1–Q10.
- Rilis docs: model byte-identik v0.2.0–v0.81.0; biner 513.232 B; artefak B4 859.315 B
  (2,48%, 23 dataset); audit v20 (`RB2_AUDIT_OK cross=2537/2537 sources=24 checksums=82`);
  OpenAPI 16 path versi 0.82.0.
- Artefak di `releases/v0.82.0/`; `CHANGELOG.md` entri 0.82.0.

## 86. Rilis v0.83.0 — P31: B2 gelombang 21 (kematian balita World Bank 1 desimal) + INSIGHTS siklus 27 (2027-01-02)

- INSIGHTS P31 diwujudkan: dataset `SH.DYN.MORT` 1 desimal (50 baris) + benchmark 110/110 +
  lintas sumber v21 (25 sumber, 2647/2647) + T127; T84 audit v21; T82 label 24 dataset;
  `scripts/benchmark_artifact_size.sh` menyertakan dataset kematian balita.
- `docs/INSIGHTS.md` siklus 27: metadata World Bank API `SH.DYN.MORT` + data API 2019–2023 +
  UNICEF DATA under-five mortality; P31 selesai; kandidat siklus 28 (rilis v0.83.0, P32 B2
  gelombang 22, P33 `rb1 repl` interaktif — UTAMA; P28 — SEKUNDER).
- Rilis docs: model byte-identik v0.2.0–v0.82.0; biner 513.232 B; artefak B4 860.842 B
  (2,48%, 24 dataset); audit v21 (`RB2_AUDIT_OK cross=2647/2647 sources=25 checksums=83`);
  OpenAPI 16 path versi 0.83.0.
- Artefak di `releases/v0.83.0/`; `CHANGELOG.md` entri 0.83.0.

## 87. Rilis v0.84.0 — P32: `rb1 repl` mode interaktif (P33) + gelombang 21 (2027-01-02)

- P33 diwujudkan dalam rilis: `rb1 repl` deterministik (`instruksi | angka`, `keluar`/`exit`/`quit`,
  `--decimals/--round/--fuzzy/--synonyms/--sentence/--json`, galat per baris `ERROR: …`, ringkasan
  `REPL_DONE lines=… answered=… unknown=… errors=…`); `tests/accept/T128.sh` T128 OK (9 kelompok
  skenario); README bagian **Mode interaktif (`rb1 repl`)**; `docs/QUALITY.md` Q11 selesai.
- `docs/INSIGHTS.md` siklus 27 selesai; P31 gelombang 21 (`SH.DYN.MORT` 1 desimal, lintas sumber v21
  25 sumber 2647/2647) ikut dirilis; kandidat siklus 28: P32 B2 gelombang 22 (indikator World Bank
  ke-25) — UTAMA; P34 berikutnya — UTAMA; P28 ringkasan JSON verify.sh — SEKUNDER.
- Rilis docs: model byte-identik v0.2.0–v0.83.0 (471 B teks / 135 B `RB1W2`); biner Linux
  521.952 B; artefak B4 875.953 B (2,53%, 24 dataset); audit v21 (`RB2_AUDIT_OK cross=2647/2647
  sources=25 checksums=84 openapi=ok ctest=ok`); OpenAPI 16 path versi 0.84.0; T82 OK.
- Artefak di `releases/v0.84.0/`; `CHANGELOG.md` entri 0.84.0.

## 88. Rilis v0.85.0 — P33: B2 gelombang 22 (populasi usia 65+ World Bank 1 desimal) + INSIGHTS siklus 28 (2027-01-02)

- INSIGHTS P32 diwujudkan: dataset `SP.POP.65UP.TO.ZS` 1 desimal (50 baris) + benchmark 110/110 +
  lintas sumber v22 (26 sumber, 2757/2757) + T129; T84 audit v22; T82 label 25 dataset;
  `scripts/benchmark_artifact_size.sh` menyertakan dataset populasi usia 65+.
- `docs/INSIGHTS.md` siklus 28: metadata World Bank API `SP.POP.65UP.TO.ZS` + data API 2019–2023 +
  halaman World Bank Data (CC BY-4.0) + UN DESA World Population Prospects 2024; P32 selesai;
  kandidat siklus 29 (rilis v0.85.0 — UTAMA, P35 B2 gelombang 23 — UTAMA, P36 INSIGHTS siklus 29 +
  QUALITY — UTAMA, P28 — SEKUNDER).
- Rilis docs: model byte-identik v0.2.0–v0.84.0; biner 521.952 B; artefak B4 877.502 B
  (2,54%, 25 dataset); audit v22 (`RB2_AUDIT_OK cross=2757/2757 sources=26 checksums=85`);
  OpenAPI 16 path versi 0.85.0.
- Artefak di `releases/v0.85.0/`; `CHANGELOG.md` entri 0.85.0.

## 89. Rilis v0.86.0 — P38: B2 gelombang 23 (PM2.5 EN.ATM.PM25.MC.M3 1 desimal) + T0 baseline efisiensi + T1 artefak ≤1 MB + T3 Artifact Distillation (2027-01-02)

- P34 gelombang 23: dataset `EN.ATM.PM25.MC.M3` 1 desimal (50 baris, 7,0–70,6) + benchmark
  110/110 + lintas sumber v23 (27 sumber, 2867/2867) + T130; T84 audit v23; T82 label 26 dataset.
- P35 T0 baseline efisiensi: `scripts/benchmark_efficiency_baseline.sh` →
  `reports/EFFICIENCY_BASELINE_V1.md` (artefak 823.489 B, model 606 B, latih 2 epoch CPU,
  inferensi CLI 17,86 ms/kueri, 2867/2867 → 121,43 poin/MB artefak; T131).
- P36 T1 pemadatan ≤1 MB: link `-s` GNU/Clang → biner Linux 466.328 B (-10,7% dari 521.952 B);
  artefak B4 823.489 B (2,38% plafon 33 MB; headroom 176.511 B terhadap 1.000.000 B);
  `scripts/benchmark_tiny_model_budget.sh` → `reports/TINY_MODEL_BUDGET_V1.md`; T132.
- P37 T3 prototipe Artifact Distillation: `scripts/artifact_bank_v1.txt` 22 entri (SIMULASI guru) +
  `scripts/benchmark_artifact_distillation.sh` → base 4/20 → bank 20/20 (recovery 1,00, gradient 0);
  T133; `docs/INSIGHTS-AI.md` siklus 29; QUALITY Q12–Q13.
- Rilis docs: model byte-identik v0.2.0–v0.85.0; biner Linux 466.328 B; artefak B4 823.489 B
  (2,38%, 26 dataset); audit v23 (`RB2_AUDIT_OK cross=2867/2867 sources=27 checksums=86`);
  OpenAPI 16 path versi 0.86.0; T07–T133.
- Artefak di `releases/v0.86.0/`; `CHANGELOG.md` entri 0.86.0.

## 90. P38 — T2 kurasi data textbook (red-bean tiny model) (2027-01-02)

- `scripts/benchmark_textbook_curation.sh` → `reports/TEXTBOOK_CURATION_V1.md`: guru RB1 kanonik
  (model 15 expert latih standar, deterministik) melabeli 90 baris latih terkurasi (15 expert ×
  3 varian instruksi × 2 set angka) + 19 baris validasi; hold-out 15 parafrase baru yang tidak ada
  di data latih: base 1/15 benar (6,7%) → siswa terkurasi 15/15 benar (100,0%), gain +93,3 poin
  persen, latih 2 epoch CPU.
- Catatan negatif: varian yang berbagi token generik ("paling", "hitung", "nilai") gagal pada
  konsistensi latih (`Training consistency failure`); kurasi harus memakai token pembeda unik per
  expert. Hold-out kecil dan berbagi token dengan varian — bukan klaim generalisasi bahasa umum.
- `tests/accept/T134.sh` → `T134 OK`; QUALITY Q14; `docs/INSIGHTS-AI.md` §6 status T2; README.
- Belum rilis: kumpulkan 2–3 item material untuk v0.87.0 (churn note); kandidat berikutnya T4
  distilasi output reasoning atau B2 gelombang 24.

## 91. P39 — OPE-20 penyelarasan angka biner lokal vs biner arsip rilis (2027-01-02)

- Temuan audit HOME-4 v0.86.0 (OPE-20, low): angka T0/T1 466.328 B / 823.489 B adalah build lokal
  GCC 14.2.0; biner arsip rilis CI v0.86.0 588.256 B → total artefak 945.417 B (2,73% plafon 33 MB;
  94,54% anggaran 1 MB; headroom 54.583 B; tetap LULUS).
- `scripts/benchmark_tiny_model_budget.sh` menerima `ARCHIVE_RB1=<biner arsip>`; laporan
  `reports/TINY_MODEL_BUDGET_V1.md` memuat tabel perbandingan build lokal vs arsip (diukur ulang
  dari arsip v0.86.0 yang diunduh); `ARCHIVE_BINER_CHECK archive_binary=588256 archive_total=945417
  archive_headroom=54583 archive_status=LULUS`.
- `tests/accept/T132.sh` menguji mode arsip + biner arsip tidak ada; README, CHANGELOG
  `[Unreleased]`, QUALITY Q12, `docs/INSIGHTS-AI.md`, `reports/EFFICIENCY_BASELINE_V1.md`,
  `reports/RB2_ARTIFACT_SIZE_V1.md` diselaraskan. Catatan: aset rilis v0.86.0 (termasuk README
  yang tercatat di SHA256SUMS) tidak diubah; koreksi angka masuk ke dokumen repo dan catatan rilis
  v0.87.0.

## 92. P35 — B2 gelombang 24: kematian bayi World Bank `SP.DYN.IMRT.IN` 1 desimal (2027-01-02)

- Dataset `data/worldbank_infant_mortality_2019_2023.txt`: indikator `SP.DYN.IMRT.IN`
  (Mortality rate, infant per 1.000 live births), 10 negara × 5 tahun 2019–2023, 50 baris,
  1 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 1,8–70,2 (Japan 1,8; Nigeria 70,2).
- `scripts/benchmark_worldbank_infant_mortality_tasks.sh` 110/110 →
  `reports/BENCHMARK_WORLDBANK_INFANT_MORTALITY_V1.md`; `scripts/benchmark_rb2_crosssource_v24.sh`
  28 sumber data nyata (repo + 27 indikator World Bank), 2977/2977 →
  `reports/RB2_CROSSSOURCE_BENCH_V24.md`; `tests/accept/T135.sh` → T135 OK; audit validasi v24;
  T84 ekspektasi 2977/2977 sources=28; T82 label 27 dataset; `docs/INSIGHTS.md` siklus 30 dengan
  sumber nyata (World Bank API metadata + data API + World Bank Data CC BY-4.0, WHO child
  mortality fact sheet 1 May 2026, UNICEF DATA under-five mortality).
- Belum rilis: kumpulkan 3 item material (T2 + OPE-20 + gelombang 24) untuk v0.87.0.

## 93. Rilis v0.87.0 — P39/P40: T2 kurasi data textbook + OPE-20 + B2 gelombang 24 (SP.DYN.IMRT.IN 1 desimal) (2027-01-02)

- P39 OPE-20: mode `ARCHIVE_RB1` di `scripts/benchmark_tiny_model_budget.sh`; angka build lokal
  GCC 14.2.0 466.328 B → artefak 825.015 B (27 dataset, 2,38%, headroom 174.985 B) vs biner arsip
  CI 588.256 B → 946.943 B (2,74%, headroom 53.057 B, LULUS ≤1 MB); T132 diperluas.
- P38 T2 kurasi data textbook: `scripts/benchmark_textbook_curation.sh` → base 1/15 (6,7%) →
  siswa 15/15 (100,0%), gain +93,3 poin persen, latih 2 epoch CPU; catatan negatif token generik;
  T134.
- P35 B2 gelombang 24: dataset `SP.DYN.IMRT.IN` kematian bayi 1 desimal (50 baris, 1,8–70,2,
  lastupdated 2026-12-16) + benchmark 110/110 + lintas sumber v24 (28 sumber, 2977/2977) + T135;
  audit v24; T84 2977/2977 sources=28; T82 27 dataset; INSIGHTS siklus 30 (5 sumber nyata).
- Rilis docs: model byte-identik v0.2.0–v0.86.0; biner Linux 466.328 B; artefak B4 825.015 B
  (2,38%, 27 dataset); audit v24 (`RB2_AUDIT_OK cross=2977/2977 sources=28
  artifact=825015/34603008 checksums=87 openapi=ok ctest=ok`); OpenAPI 16 path versi 0.87.0;
  T07–T135.
- Artefak di `releases/v0.87.0/`; `CHANGELOG.md` entri 0.87.0.

## 94. P36 — B2 gelombang 25: tingkat kelahiran kasar World Bank `SP.DYN.CBRT.IN` 1 desimal (2027-01-02)

- Dataset `data/worldbank_crude_birth_rate_2019_2023.txt`: indikator `SP.DYN.CBRT.IN` (Birth rate,
  crude per 1.000 people), 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal, lastupdated
  2026-12-16, 50/50 terisi, rentang 6,0–34,7 (Japan 6,0; Nigeria 34,7).
- `scripts/benchmark_worldbank_crude_birth_rate_tasks.sh` 110/110 →
  `reports/BENCHMARK_WORLDBANK_CRUDE_BIRTH_RATE_V1.md`; `scripts/benchmark_rb2_crosssource_v25.sh`
  29 sumber data nyata (repo + 28 indikator World Bank), 3087/3087 →
  `reports/RB2_CROSSSOURCE_BENCH_V25.md`; `tests/accept/T136.sh` → T136 OK; audit validasi v25;
  T84 ekspektasi 3087/3087 sources=29; T82 label 28 dataset; `docs/INSIGHTS.md` siklus 31 dengan
  sumber nyata (World Bank API metadata + data API + World Bank Data CC BY-4.0, UN DESA WPP 2024).
- Artefak B4 dengan dataset ke-28: 826.551 B lokal (2,39%, headroom 173.449 B) / 948.479 B biner
  arsip v0.87.0 (2,74%, headroom 51.521 B, LULUS ≤1 MB).

## 95. P41 — T4 prototipe Distilasi Output Reasoning (red-bean tiny model) (2027-01-02)

- `scripts/benchmark_reasoning_distillation.sh` → `reports/REASONING_DISTILLATION_V1.md`: guru
  SIMULASI (bank artefak T3, deterministik) menghasilkan output reasoning untuk 14 tugas tertutup
  token-disjoint; siswa RB1 dilatih ringan dari output guru (2 set angka per frasa, 28 baris latih
  + 14 validasi, 2 epoch CPU): base 4/14 (28,6%) → siswa 14/14 (100,0%) = bank T3 14/14 (recovery
  1,00; model siswa 565 B vs bank 863 B vs model guru 471 B).
- Hold-out 15 parafrase baru: base 1/15, siswa 1/15 (tugas berbeda: tambahin ya vs range ya), bank
  0/15. Catatan batas: siswa dilatih dari nol (bukan fine-tune model guru) sehingga token khusus
  guru (mis. "range") tidak terbawa; distilasi memulihkan tugas tertutup dengan model lebih kecil
  dari bank, belum menambah generalisasi parafrase.
- Catatan metodologi: tugas T4 dipilih token-disjoint karena router RB1 menolak token yang
  memberi top-expert berbeda (fitur "paling" pada MAX vs MIN gagal konsistensi latih); pelajaran
  sama dengan T2. `tests/accept/T137.sh` → T137 OK; QUALITY Q15; INSIGHTS-AI status T4.

## 96. Rilis v0.88.0 — P42: B2 gelombang 25 (SP.DYN.CBRT.IN 1 desimal) + T4 distilasi output reasoning (2027-01-02)

- P36 gelombang 25: dataset `SP.DYN.CBRT.IN` tingkat kelahiran kasar 1 desimal (50 baris, 6,0–34,7,
  lastupdated 2026-12-16) + benchmark 110/110 + lintas sumber v25 (29 sumber, 3087/3087) + T136;
  audit v25; T84 3087/3087 sources=29; T82 28 dataset; INSIGHTS siklus 31 (4 sumber nyata).
- P41 T4 distilasi output reasoning: guru SIMULASI (bank T3) untuk 14 tugas tertutup token-disjoint;
  siswa RB1 latih 2 epoch CPU (28 latih + 14 validasi): base 4/14 → siswa 14/14 = bank 14/14
  (recovery 1,00; model siswa 565 B vs bank 863 B); hold-out 15: base 1/15, siswa 1/15, bank 0/15;
  T137; QUALITY Q15; INSIGHTS-AI status T4.
- Rilis docs: model byte-identik v0.2.0–v0.87.0; biner Linux 466.328 B; artefak B4 826.551 B
  (2,39%, 28 dataset) lokal / 948.479 B arsip (2,74%, headroom 51.521 B); audit v25
  (`RB2_AUDIT_OK cross=3087/3087 sources=29 artifact=826551/34603008 checksums=88 openapi=ok
  ctest=ok`); OpenAPI 16 path versi 0.88.0; T07–T137.
- Artefak di `releases/v0.88.0/`; `CHANGELOG.md` entri 0.88.0.


## 97. B2 gelombang 26 — P43: populasi usia 0-14 tahun `SP.POP.0014.TO.ZS` 2 desimal (2027-01-02)

- Dataset `data/worldbank_population_0_14_2019_2023_2dp.txt`: indikator `SP.POP.0014.TO.ZS`
  (Population ages 0-14, % of total population), 10 negara × 2019–2023, 50 baris, 2 desimal,
  lastupdated 2026-12-16, 50/50 terisi, rentang 11,65–43,23 (Japan 2023 11,65; Nigeria 2019 43,23;
  Indonesia 2023 24,93).
- `scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh` 110/110 →
  `reports/BENCHMARK_WORLDBANK_POPULATION_0_14_V1.md` (SUM Indonesia 127,70; PERCENT Japan 94,00;
  RANK Nigeria 9,00).
- `scripts/benchmark_rb2_crosssource_v26.sh` 30 sumber data nyata (repo + 29 indikator World Bank),
  3197/3197 → `reports/RB2_CROSSSOURCE_BENCH_V26.md`; audit validasi v26; T84 3197/3197 sources=30;
  T82 29 dataset; T138 OK.
- Artefak B4 828.174 B lokal (2,39%, headroom 171.826 B ≤1 MB) / 950.102 B dengan biner arsip
  v0.88.0 (2,75%, headroom 49.898 B, LULUS); INSIGHTS siklus 32 (4 sumber nyata: World Bank API
  metadata + data API + World Bank Data Catalog + World Bank Terms & Conditions for datasets).


## 98. B2 gelombang 27 — P44: pengeluaran kesehatan out-of-pocket `SH.XPD.OOPC.CH.ZS` 2 desimal (2027-01-02)

- Dataset `data/worldbank_oop_health_2019_2023_2dp.txt`: indikator `SH.XPD.OOPC.CH.ZS`
  (Out-of-pocket expenditure, % of current health expenditure), 10 negara × 2019–2023, 50 baris,
  2 desimal, lastupdated 2026-12-16, 50/50 terisi, rentang 9,17–76,24 (Nigeria 2021 76,24;
  Indonesia 2023 31,08; Japan 2021 10,82).
- `scripts/benchmark_worldbank_oop_health_decimal_tasks.sh` 110/110 →
  `reports/BENCHMARK_WORLDBANK_OOP_HEALTH_V1.md` (SUM Indonesia 156,96; PERCENT Japan 95,00;
  RANK Nigeria 9,00).
- `scripts/benchmark_rb2_crosssource_v27.sh` 31 sumber data nyata (repo + 30 indikator World Bank),
  3307/3307 → `reports/RB2_CROSSSOURCE_BENCH_V27.md`; audit validasi v27; T84 3307/3307 sources=31;
  T82 30 dataset; T139 OK.
- Artefak B4 829.816 B lokal (2,40%, headroom 170.184 B ≤1 MB) / 951.744 B dengan biner arsip
  v0.88.0 (2,75%, headroom 48.256 B, LULUS); INSIGHTS siklus 33 (5 sumber nyata: World Bank API
  metadata + data API + WHO GHED + WHO Health Financing + World Bank Data Catalog).


## 99. T5 — benchmark pemulihan perilaku & refresh (P45, 2027-01-02)

- `scripts/benchmark_behavior_recovery.sh` → `reports/BEHAVIOR_RECOVERY_V1.md`: menjalankan tiga
  prototipe (T3 Artifact Distillation, T2 kurasi textbook, T4 distilasi output reasoning) pada
  biner yang sama dan mengukur rasio pemulihan (siswa/target), waktu refresh (latih/refresh +
  evaluasi, wall-clock), update bobot, dan biaya.
- Hasil: rata-rata rasio pemulihan **1,00** (T3 20/20, T2 15/15, T4 14/14); total waktu refresh
  ≈8 dtk (maksimum <5 dtk; target <1 hari LULUS); biaya **ASUMSI $0** (CPU lokal, tanpa API);
  catatan kejujuran hold-out T4 (base 1/15, siswa 1/15, bank 0/15) dan waktu bervariasi antar
  mesin/run.
- `tests/accept/T140.sh` T140 OK; QUALITY Q16; INSIGHTS-AI status T5. Kumulatif [Unreleased]
  red-bean-1: gelombang 26 + gelombang 27 + T5 = 3 item material → siap bump/rilis v0.89.0.


## 100. Rilis v0.89.0 — P46: B2 gelombang 26 (SP.POP.0014.TO.ZS 2 desimal) + gelombang 27 (SH.XPD.OOPC.CH.ZS 2 desimal) + T5 pemulihan perilaku & refresh (2027-01-02)

- P43 gelombang 26: dataset `SP.POP.0014.TO.ZS` populasi usia 0-14 tahun 2 desimal (50 baris,
  11,65–43,23, lastupdated 2026-12-16) + benchmark 110/110 + lintas sumber v26 (30 sumber,
  3197/3197) + T138; audit v26; T84 3197/3197 sources=30; T82 29 dataset; INSIGHTS siklus 32
  (4 sumber nyata).
- P44 gelombang 27: dataset `SH.XPD.OOPC.CH.ZS` pengeluaran kesehatan out-of-pocket 2 desimal
  (50 baris, 9,17–76,24, lastupdated 2026-12-16) + benchmark 110/110 + lintas sumber v27
  (31 sumber, 3307/3307) + T139; audit v27; T84 3307/3307 sources=31; T82 30 dataset; INSIGHTS
  siklus 33 (5 sumber nyata).
- P45 T5: benchmark pemulihan perilaku & refresh (T3/T2/T4 pada biner yang sama; rata-rata
  recovery 1,00; total refresh ≈8 dtk; biaya ASUMSI $0; T140; QUALITY Q16; INSIGHTS-AI status T5).
- Rilis docs: model byte-identik v0.2.0–v0.88.0; biner Linux 466.328 B; artefak B4 829.816 B
  (2,40%, 30 dataset) lokal / 951.744 B arsip v0.88.0 (2,75%, headroom 48.256 B); audit v27
  (`RB2_AUDIT_OK cross=3307/3307 sources=31 artifact=829816/34603008 checksums=89 openapi=ok
  ctest=ok`); OpenAPI 16 path versi 0.89.0; T07–T140.
- Artefak di `releases/v0.89.0/`; `CHANGELOG.md` entri 0.89.0.


## 101. B2 gelombang 28 — P47: harapan hidup perempuan `SP.DYN.LE00.FE.IN` 2 desimal (2027-01-02)

- Dataset `data/worldbank_life_expectancy_female_2019_2023_2dp.txt`: indikator `SP.DYN.LE00.FE.IN`
  (Life expectancy at birth, female, years), 10 negara × 2019–2023, 50 baris, 2 desimal,
  lastupdated 2026-12-16, 50/50 terisi, rentang 53,24–87,71 (Nigeria 2019 53,24; Japan 2020 87,71;
  Indonesia 2023 73,27).
- `scripts/benchmark_worldbank_life_female_decimal_tasks.sh` 110/110 →
  `reports/BENCHMARK_WORLDBANK_LIFE_FEMALE_V1.md` (SUM Indonesia 359,18; PERCENT Japan 100,00;
  RANK Nigeria 0,00).
- `scripts/benchmark_rb2_crosssource_v28.sh` 32 sumber data nyata (repo + 31 indikator World Bank),
  3417/3417 → `reports/RB2_CROSSSOURCE_BENCH_V28.md`; audit validasi v28; T84 3417/3417 sources=32;
  T82 31 dataset; T141 OK.
- Artefak B4 831.433 B lokal (2,40%, headroom 168.567 B ≤1 MB) / 953.361 B dengan biner arsip
  v0.89.0 (2,76%, headroom 46.639 B, LULUS); INSIGHTS siklus 34 (4 sumber nyata: World Bank API
  metadata + data API + World Bank Data Catalog + UN DESA World Population Prospects).


## 102. B2 gelombang 29 — P48: harapan hidup laki-laki `SP.DYN.LE00.MA.IN` 2 desimal (2027-01-02)

- Dataset `data/worldbank_life_expectancy_male_2019_2023_2dp.txt`: indikator `SP.DYN.LE00.MA.IN`
  (Life expectancy at birth, male, years), 10 negara × 2019–2023, 50 baris, 2 desimal,
  lastupdated 2026-12-16, 50/50 terisi, rentang 52,71–81,56 (Nigeria 2020 52,71; Japan 2020 81,56;
  Indonesia 2023 69,04).
- `scripts/benchmark_worldbank_life_male_decimal_tasks.sh` 110/110 →
  `reports/BENCHMARK_WORLDBANK_LIFE_MALE_V1.md` (SUM Indonesia 338,43; PERCENT Japan 100,00;
  RANK Nigeria 0,00).
- `scripts/benchmark_rb2_crosssource_v29.sh` 33 sumber data nyata (repo + 32 indikator World Bank),
  3527/3527 → `reports/RB2_CROSSSOURCE_BENCH_V29.md`; audit validasi v29; T84 3527/3527 sources=33;
  T82 32 dataset; T142 OK; OPE-21 komentar T139/T141 dirapikan.
- Artefak B4 833.050 B lokal (2,40%, headroom 166.950 B ≤1 MB) / 954.978 B dengan biner arsip
  v0.89.0 (2,76%, headroom 45.022 B, LULUS); INSIGHTS siklus 35 (4 sumber nyata: World Bank API
  metadata + data API + World Bank Data Catalog + UN DESA World Population Prospects).


## 103. B2 gelombang 30 — P50: tutupan hutan `AG.LND.FRST.ZS` 2 desimal (2027-01-02)

- Dataset `data/worldbank_forest_cover_2019_2023_2dp.txt`: indikator `AG.LND.FRST.ZS`
  (Forest area, % of land area), 10 negara × 2019–2023, 50 baris, 2 desimal, lastupdated
  2026-12-16, 50/50 terisi, rentang 13,24–68,38 (United Kingdom 2019 13,24; Japan 2019 68,38;
  Indonesia 2023 50,63).
- `scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh` 110/110 →
  `reports/BENCHMARK_WORLDBANK_FOREST_COVER_V1.md` (SUM Indonesia 253,49; PERCENT Japan 100,00;
  RANK Nigeria 1,00).
- `scripts/benchmark_rb2_crosssource_v30.sh` 34 sumber data nyata (repo + 33 indikator World Bank),
  3637/3637 → `reports/RB2_CROSSSOURCE_BENCH_V30.md`; audit validasi v30; T84 3637/3637 sources=34;
  T82 33 dataset; T143 OK.
- Artefak B4 834.647 B lokal (2,41%, headroom 165.353 B ≤1 MB) / 956.575 B dengan biner arsip
  v0.89.0 (2,76%, headroom 43.425 B, LULUS); INSIGHTS siklus 36 (4 sumber nyata: World Bank API
  metadata + data API + FAO Global Forest Resources Assessment + FAOSTAT).
- Kumulatif [Unreleased] red-bean-1: gelombang 28 + gelombang 29 + gelombang 30 = 3 item material
  → siap bump/rilis v0.90.0.


## 104. Rilis v0.90.0 — P51: B2 gelombang 28 (SP.DYN.LE00.FE.IN 2 desimal) + gelombang 29 (SP.DYN.LE00.MA.IN 2 desimal) + gelombang 30 (AG.LND.FRST.ZS 2 desimal) (2027-01-02)

- P47 gelombang 28: dataset `SP.DYN.LE00.FE.IN` harapan hidup perempuan 2 desimal (50 baris,
  53,24–87,71, lastupdated 2026-12-16) + benchmark 110/110 + lintas sumber v28 (32 sumber,
  3417/3417) + T141; audit v28; T84 3417/3417 sources=32; T82 31 dataset; INSIGHTS siklus 34
  (4 sumber nyata).
- P48 gelombang 29: dataset `SP.DYN.LE00.MA.IN` harapan hidup laki-laki 2 desimal (50 baris,
  52,71–81,56, lastupdated 2026-12-16) + benchmark 110/110 + lintas sumber v29 (33 sumber,
  3527/3527) + T142; audit v29; T84 3527/3527 sources=33; T82 32 dataset; INSIGHTS siklus 35
  (4 sumber nyata); OPE-21 komentar T139/T141 dirapikan.
- P50 gelombang 30: dataset `AG.LND.FRST.ZS` tutupan hutan 2 desimal (50 baris, 13,24–68,38,
  lastupdated 2026-12-16) + benchmark 110/110 + lintas sumber v30 (34 sumber, 3637/3637) + T143;
  audit v30; T84 3637/3637 sources=34; T82 33 dataset; INSIGHTS siklus 36 (4 sumber nyata).
- Rilis docs: model byte-identik v0.2.0–v0.89.0; biner Linux 466.328 B; artefak B4 834.647 B
  (2,41%, 33 dataset) lokal / 956.575 B arsip v0.89.0 (2,76%, headroom 43.425 B); audit v30
  (`RB2_AUDIT_OK cross=3637/3637 sources=34 artifact=834647/34603008 checksums=90 openapi=ok
  ctest=ok`); OpenAPI 16 path versi 0.90.0; T07–T143.
- Artefak di `releases/v0.90.0/`; `CHANGELOG.md` entri 0.90.0.

## 105. P52 B2 gelombang 31 — tingkat kematian kasar `SP.DYN.CDRT.IN` 1 desimal (2027-01-03)

- Dataset `data/worldbank_crude_death_rate_2019_2023.txt`: indikator `SP.DYN.CDRT.IN` (Death rate,
  crude, per 1,000 people) 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal, lastupdated
  2026-12-16, 50/50 terisi, rentang 6,5–13,0 (Brazil 2019 6,5; Japan 2023 13,0).
- Benchmark `scripts/benchmark_worldbank_crude_death_rate_tasks.sh`: 110/110 →
  `reports/BENCHMARK_WORLDBANK_CRUDE_DEATH_RATE_V1.md` (Indonesia SUM 41,4 / PERCENT 99,0 /
  RANK 2,0; Japan SUM 59,9 / PERCENT 116,0 / RANK 9,0; Nigeria SUM 61,3 / PERCENT 92,0 /
  RANK 7,0).
- Lintas sumber `scripts/benchmark_rb2_crosssource_v31.sh`: 35 sumber data nyata (repo + 34
  indikator World Bank), 3747/3747 → `reports/RB2_CROSSSOURCE_BENCH_V31.md`.
- Integrasi: `tests/accept/T144.sh`; audit validasi v31; T84 3747/3747 sources=35; T82 label 34
  dataset; artefak B4 836.166 B lokal (2,42%, headroom 163.834 B) / 958.094 B arsip v0.90.0
  (2,77%, headroom 41.906 B ≤1 MB); INSIGHTS siklus 37 (4 sumber nyata).
- Status: [Unreleased] 1 item material menuju v0.91.0 (target 2–3 item; kandidat berikutnya
  T6 atau B2 gelombang 32).

