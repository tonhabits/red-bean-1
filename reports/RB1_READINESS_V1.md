# Pemeriksaan Kesiapan RB1 (v1) — 2026-12-28

Tujuan: merangkum bukti yang dapat diulang di `origin/main` sebelum owner memutuskan status tahap
RB1. Dokumen ini **bukan klaim clear**; keputusan clear tetap milik owner.

## Basis yang diuji

- `origin/main` = `521868c` (merge PR #22). Pekerjaan RB1 terakhir yang ter-merge: PR #20 (C01/C02
  `RB1W2` + 11 expert), PR #21 (C03 templat), PR #23 (benchmark v0.5).
- Mesin: Instabox `tesoci` (g++ 14.2.0, CMake 3.31.6).

## Bukti yang lolos ulang (run ini)

- `bash scripts/verify.sh` → `100% tests passed, 0 tests failed out of 1`; `LULUS T07 T08 T11 T12
  T13 T14 T15 T17 T19 T20`; `VERIFIKASI LULUS`.
- `bash scripts/benchmark_v05.sh` → latih konvergen 2 epoch; hold-out 1.320/1.320 benar,
  `UNKNOWN=0`; paritas model `RB1W2` 1.320/1.320; templat 11/11; instruksi tak dikenal → `UNKNOWN`
  5/5; ukuran teks 350 B → biner 100 B.
- Artefak deterministik: `train` dua kali byte-identik (verify), `pack`/`unpack` byte-identik
  (T19), `pack` ulang byte-identik (T19).
- Kompatibilitas format: `RbnReader` membaca `RB1W1` (6 expert) dan `RB1W2` (11 expert, 4 bit/sisi).

## Cakupan yang sudah ada

- 11 expert deterministik: SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT, MEAN, MEDIAN, GCD, LCM.
- CLI: `train`, `eval`, `ask` (termasuk `--sentence`), `pack`, `unpack`, `rbn`, `inspect`, `upgrade`,
  `image`, `stream`, `serve` (OpenAI-compatible + SSE + legacy completions), `bench`, `lut`.
- Tes penerimaan T07–T20 dan laporan benchmark v0.2–v0.5 + benchmark serve.

## Kesenjangan yang belum ditutup

- Semua angka akurasi berasal dari dataset sintetis kecil (11 instruksi kanonik + varian sintetis);
  belum ada benchmark AA/Epoch-style atau data nyata pihak ketiga.
- `MEAN`/`MEDIAN` memakai pembagian integer (pemotongan ke nol).
- Templat C03 hanya di CLI, belum di `rb1 serve`.
- Fitur kata bersama antar instruksi (mis. `jumlah kuadrat` vs `jumlahkan`) membuat training 11
  kelas gagal konvergen; saat ini dihindari lewat alias (`energi`).
- Klaim ukuran 33 MB dan "bahasa umum" tetap **tidak** didukung bukti.

## Rekomendasi

Lanjutkan RB1 dengan satu paket uji generalisasi bahasa berbasis parafrase/dataset nyata sebelum
menyatakan tahap clear; RB2 belum disentuh.

## Pembaruan 2026-12-28 (setelah PR #21–#31)

- Ditutup: templat C03 kini tersedia di CLI, HTTP non-stream, dan SSE (T20/T21); benchmark v0.6
  (parafrase) dan v0.7 (frasa bebas) masing-masing 6/5 kategori 1.320/1.320; benchmark data nyata
  v1 7/7 agregat cocok; C05 backoff trigram diuji dan ditolak berbasis bukti (GAGAL T15).
- Verifikasi ulang di Instabox `tesoci`: `verify.sh` → `LULUS T07 T08 T11 T12 T13 T14 T15 T17 T19
  T20 T21`, `VERIFIKASI LULUS` (1/1 ctest); v0.5 1.320/1.320; v0.6 1.320/1.320 per kategori;
  v0.7 1.320/1.320 per kategori; data repo 7/7; World Bank 10 negara 7/7.
- Benchmark tugas data nyata: 70/70 agregat per negara (10 negara x 7 agregat, World Bank
  2019–2023) — `scripts/benchmark_worldbank_tasks.sh`.
- Batas nilai dinaikkan ke 10^12 dengan guard overflow (`SQUARE_SUM`), teruji T22.
- Kesenjangan tersisa: kosakata instruksi tertutup (kata baru ditolak `UNKNOWN`), belum ada
  benchmark AA/Epoch-style/data pihak ketiga, MEAN/MEDIAN truncation integer.
- Rekomendasi tetap: keputusan clear tahap RB1 oleh owner; pekerjaan lanjutan butuh arahan baru.

## Pembaruan 2026-12-28 (lanjutan, atas arahan owner)

- Expert v3: `MODE`, `DIFF`, `PERCENT`, `RANK` ditambahkan (total 15 expert, batas 4-bit
  `RB1W2`); pembaca `RB1W2` menerima 6–15 expert sehingga model 11 expert tetap terbaca.
  Bukti: T23 OK, validasi 19/19, teks 471 B → `RB1W2` 135 B, `VERIFIKASI LULUS`.
- Format keluaran desimal `--decimals N` (0–6) ditambahkan untuk CLI/HTTP/SSE; default integer
  tidak berubah. Bukti: T24 OK, `reports/DECIMALS_V1.md`.
- Benchmark World Bank v2: 110/110 tugas (10 negara × 11 tugas, termasuk DIFF/PERCENT/MODE/RANK)
  — `scripts/benchmark_worldbank_tasks_v2.sh`, `reports/BENCHMARK_WORLDBANK_TASKS_V2.md`.
- Rilis v0.2.0 diterbitkan: model 15 expert teks (471 B) + `RB1W2` (135 B), model card,
  laporan, checksum, GitHub Release `v0.2.0`.
- Benchmark serve v2 dengan model 15 expert v0.2.0: health 149,66 req/s, models 136,28 req/s,
  chat 159,15 req/s (p50 0,26–0,31 ms; 300 req/endpoint) — `reports/SERVE_BENCH_V2.md`.
- Benchmark PDB per kapita World Bank: 110/110 tugas (10 negara × 11 tugas, indikator
  `NY.GDP.PCAP.CD`, dibulatkan ke dolar AS terdekat) — `reports/BENCHMARK_WORLDBANK_GDP_TASKS_V1.md`.
- Parsing masukan desimal fixed-point ditambahkan (`--decimals N`, 1–6; T25 OK,
  `reports/DECIMAL_INPUT_V1.md`); benchmark PDB per kapita 2 desimal 110/110 tugas
  (`reports/BENCHMARK_WORLDBANK_GDP_DECIMAL_V1.md`).
- Rilis v0.3.0 diterbitkan: model 15 expert (471 B / 135 B), masukan desimal fixed-point,
  benchmark PDB per kapita integer & 2 desimal (110/110), serve bench v2, OpenAPI 3.0.
- Rilis v0.4.0 diterbitkan: pencocokan fuzzy opt-in `--fuzzy` (T26), default tetap kosakata
  tertutup, biner 280.520 B.
- Rilis v0.5.0 diterbitkan: sinonim terkurasi opt-in `--synonyms` (T27), benchmark fuzzy v1,
  default tetap kosakata tertutup, biner 289.304 B.
- Rilis v0.6.0 diterbitkan: perintah `rb1 explain` (T28), benchmark fuzzy v1 & sinonim v1,
  default tetap kosakata tertutup, biner 293.784 B.
- Rilis v0.7.0 diterbitkan: mode batch JSONL `rb1 batch` (T29), `rb1 explain` (T28),
  benchmark fuzzy v1 & sinonim v1, default tetap kosakata tertutup, biner 297.880 B.
- Rilis v0.8.0 diterbitkan: endpoint `POST /v1/explain` (T30), opsi `--fuzzy`/`--synonyms`
  pada `rb1 image` (T31), default tetap kosakata tertutup, biner 302.416 B.
- Rilis v0.9.0 diterbitkan: opsi `--fuzzy`/`--synonyms` pada `rb1 eval` (T32), default tetap
  kosakata tertutup, biner 302.128 B.
- Rilis v0.10.0 diterbitkan: opsi `--json` pada `rb1 eval` (T33), default tetap kosakata
  tertutup, biner 306.304 B.
- Rilis v0.11.0 diterbitkan: opsi `--json` pada `rb1 explain` (T34), default tetap kosakata
  tertutup, biner 306.472 B.
- Rilis v0.12.0 diterbitkan: opsi `--json` pada `rb1 ask` (T35), default tetap kosakata
  tertutup, biner 306.752 B.
- Rilis v0.13.0 diterbitkan: opsi `--json` pada `rb1 image` (T36), default tetap kosakata
  tertutup, biner 306.752 B.
- Pencocokan fuzzy opt-in (`--fuzzy`) menangani typo kata instruksi tanpa mengubah default
  kosakata tertutup (T26 OK, `reports/FUZZY_V1.md`).
- Sinonim terkurasi opt-in (`--synonyms`) memetakan sinonim eksplisit tanpa mengubah default
  kosakata tertutup (T27 OK, `reports/SYNONYMS_V1.md`).
- Perintah diagnostik `rb1 explain` menampilkan token/fitur/skor/keputusan tanpa mengubah router
  (T28 OK, `reports/EXPLAIN_V1.md`).
- Mode batch JSONL `rb1 batch` menambah antarmuka pipa untuk otomasi (T29 OK, `reports/BATCH_V1.md`).
- Endpoint HTTP `POST /v1/explain` mengekspos jejak keputusan router via API (T30 OK,
  `reports/EXPLAIN_HTTP_V1.md`).
- Opsi `--fuzzy`/`--synonyms` pada `rb1 image` memperluas opt-in ke instruksi gambar PBM
  (T31 OK, `reports/IMAGE_OPT_IN_V1.md`).
- Opsi `--fuzzy`/`--synonyms` pada `rb1 eval` memungkinkan evaluasi dataset opt-in
  (T32 OK, `reports/EVAL_OPT_IN_V1.md`).
- Kesenjangan yang masih terbuka: sinonim/kosakata terbuka secara semantik (default tetap tertutup),
  belum ada benchmark AA/Epoch-style.

## Pembaruan 2026-12-28 (menuju v0.14.0)

- Kapasitas: **15 expert** (SUM..RANK), input desimal fixed-point (`--decimals`), opt-in `--fuzzy`
  (Levenshtein ≥ 0,75) dan `--synonyms` (`data/synonyms.txt`); default tetap kosakata tertutup.
- Antarmuka: `--json` pada ask/explain/image/eval/inspect/rbn/stream/batch; `stream --sentence`;
  HTTP `/health`, `/v1/models`, `/v1/chat/completions`, `/v1/completions`, `/v1/explain`,
  `/v1/version`, `/v1/experts`; OpenAPI 0.14.0.
- Verifikasi ulang di Instabox `tesoci`: `verify.sh` → `LULUS T07–T40`, `VERIFIKASI LULUS`,
  ctest 1/1; benchmark v0.5 hold-out 1.320/1.320, templat 11/11; v0.6 parafrase 1.320/1.320 per
  kategori, kata tak dikenal 11/11 `UNKNOWN`; data repo 7/7; World Bank per negara 70/70.
- Kesenjangan yang masih terbuka: kosakata instruksi tertutup (generalisasi semantik belum ada),
  belum ada benchmark AA/Epoch-style atau dataset pihak ketiga non-agregat.
- Bukan klaim clear tahap; keputusan tetap di owner.

## Pembaruan 2026-12-28 (setelah v0.16.0, T41–T49)

- Basis: `origin/main` = `e8df3ca` (rilis v0.16.0 + T41–T49). Mesin: Instabox `tesoci`, g++ 14.2.0.
- `bash scripts/verify.sh` → `LULUS T07–T49`, `VERIFIKASI LULUS`, ctest 1/1; `scripts/report.sh`
  mencatat biner **321.008 B** dengan 0 peringatan kompilasi.
- Antarmuka `serve` bertambah: keep-alive HTTP/1.1 (T42), batas `--idle-timeout` (default 30 dtk)
  dan `--max-requests` (default 100) (T44), header `X-Request-Id` + `Keep-Alive: timeout=…, max=…`
  (T45), log request stderr (T46), `--quiet` (T48), `--log-file PATH` (T49).
- `rb1 version --json` (T41) sejajar dengan `GET /v1/version`.
- Benchmark terukur: keep-alive 104.926,92 vs koneksi baru 40.362,36 req/s (2,60x) sebelum
  observability (T43); 60.673,11 vs 21.742,22 req/s (2,79x) dengan log aktif (T47). Keduanya
  loopback satu mesin, 2.000 request `GET /v1/version`, best of 3.
- Akurasi tidak berubah di rilis ini: bobot byte-identik v0.2.0–v0.15.0 (471 B teks / 135 B `RB1W2`),
  dataset dan hasil benchmark v0.5–v0.7, data repo 7/7, World Bank 70/70 dan 110/110 tetap berlaku.
- Kesenjangan yang masih terbuka (tidak berubah): kosakata instruksi tertutup secara default,
  generalisasi semantik belum ada (C05 diuji dan ditolak), MEAN/MEDIAN memakai pembagian integer,
  belum ada benchmark AA/Epoch-style atau data pihak ketiga non-agregat, klaim 33 MB tetap tidak
  didukung bukti.
- Bukan klaim clear tahap; keputusan tetap di owner.

## Pembaruan 2026-12-28 (v0.18.0, T41–T54)

- Basis: `origin/main` = `a5885aa` (rilis v0.18.0 + T41–T54). Mesin: Instabox `tesoci`, g++ 14.2.0.
- `bash scripts/verify.sh` → `LULUS T07–T53`, `VERIFIKASI LULUS`, ctest 1/1; `scripts/report.sh`
  mencatat biner **330.712 B** dengan 0 peringatan kompilasi.
- Antarmuka `serve`: keep-alive HTTP/1.1 (T42), `--idle-timeout`/`--max-requests` (T44),
  `X-Request-Id` + `Keep-Alive: timeout=…, max=…` (T45), log request stderr (T46), `--quiet` (T48),
  `--log-file PATH` (T49), `--log-format text|json` (T51), rotasi `--log-max-bytes`/`--log-keep`
  (T52), endpoint `GET /v1/stats` (T53).
- Benchmark terukur (loopback satu mesin, `GET /v1/version`, 2.000 request, best of 3):
  keep-alive 104.926,92 vs 40.362,36 req/s (2,60x, T43); dengan log aktif 60.673,11 vs 21.742,22
  req/s (2,79x, T47); biaya logging <1% (T50); `GET /v1/stats` 60.415,02 vs 59.105,56 req/s (1,02x, T54).
- Akurasi tidak berubah: bobot byte-identik v0.2.0–v0.17.0 (471 B teks / 135 B `RB1W2`);
  benchmark v0.5–v0.7, data repo 7/7, World Bank 70/70 dan 110/110 tetap berlaku.
- Kesenjangan yang masih terbuka (tidak berubah): kosakata instruksi tertutup secara default,
  generalisasi semantik belum ada (C05 diuji dan ditolak), MEAN/MEDIAN memakai pembagian integer,
  belum ada benchmark AA/Epoch-style atau data pihak ketiga non-agregat, klaim 33 MB tetap tidak
  didukung bukti.
- Bukan klaim clear tahap; keputusan tetap di owner.

## Pembaruan 2026-12-28 (v0.19.0, T55–T60)

- Basis: `origin/main` = `6071d55` (rilis v0.19.0). Mesin: Instabox `tesoci`, g++ 14.2.0.
- `bash scripts/verify.sh` → `LULUS T07–T60`, `VERIFIKASI LULUS`, ctest 1/1; `scripts/report.sh`
  mencatat biner **339.320 B** dengan 0 peringatan kompilasi.
- Keluaran JSON baru untuk antarmuka CLI: `lut` (T55), `bench` (T56), `fuzz` (T57), `parse` (T58),
  `core` (T59), `pack`/`unpack` (T60). Semua mode teks lama dan penolakan opsi asing tidak berubah.
- Tidak ada perubahan pada router, bobot, akurasi, atau protokol HTTP; bobot tetap byte-identik
  v0.2.0–v0.18.0 (471 B teks / 135 B `RB1W2`) dan seluruh benchmark v0.5–v0.7, data repo 7/7,
  World Bank 70/70 dan 110/110 tetap berlaku.
- Kesenjangan yang masih terbuka (tidak berubah): kosakata instruksi tertutup secara default,
  generalisasi semantik belum ada (C05 diuji dan ditolak), MEAN/MEDIAN memakai pembagian integer,
  belum ada benchmark AA/Epoch-style atau data pihak ketiga non-agregat, klaim 33 MB tetap tidak
  didukung bukti.
- Bukan klaim clear tahap; keputusan tetap di owner.

## Pembaruan 2026-12-28 (v0.21.0, T61–T65)

- Basis: `origin/main` = `08627f3` (rilis v0.21.0). Mesin: Instabox `tesoci`, g++ 14.2.0.
- `bash scripts/verify.sh` → `LULUS T07–T64`, `VERIFIKASI LULUS`, ctest 1/1; `scripts/report.sh`
  mencatat biner **348.736 B** dengan 0 peringatan kompilasi.
- Antarmuka HTTP bertambah: `GET /v1/lut` (T61), `POST /v1/stats/reset` (T62), `POST /v1/ask`
  (T64) — semuanya memakai builder JSON bersama dengan CLI; `RB1_OPENAPI.yaml` kini memuat 11 path.
- CLI: `rb1 train`/`rb1 upgrade` menerima `--json` (T63), sehingga semua perintah diagnostik
  punya pasangan JSON (T55–T60, T63).
- Benchmark terukur (loopback satu mesin): `POST /v1/ask` 60.994,87 req/s, 0,0164 ms/request
  (T65, 2.000 request best of 3); angka lama `GET /v1/version` 59.105,56 req/s dan `/v1/stats`
  60.415,02 req/s (T54) tetap berlaku.
- Rekonfirmasi data nyata pada v0.19.0 (T111) tetap berlaku: data repo 7/7, World Bank tasks v2
  110/110, PDB per kapita 110/110 dan 2-desimal 110/110; bobot tidak berubah (471 B / 135 B).
- Kesenjangan yang masih terbuka (tidak berubah): kosakata instruksi tertutup secara default,
  generalisasi semantik belum ada (C05 diuji dan ditolak), MEAN/MEDIAN memakai pembagian integer,
  belum ada benchmark AA/Epoch-style atau data pihak ketiga non-agregat, klaim 33 MB tetap tidak
  didukung bukti.
- Bukan klaim clear tahap; keputusan tetap di owner.

