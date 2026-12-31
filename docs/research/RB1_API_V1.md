# Kontrak API RB1 v1 (2026-12-28)

Ringkasan antarmuka yang stabil di `red-bean-1` setelah PR #20–#78 (rilis v0.13.0 + HTTP version). Semua angka
batas diambil dari `src/main.cpp`. Spesifikasi OpenAPI 3.0 untuk HTTP ada di
[`RB1_OPENAPI.yaml`](RB1_OPENAPI.yaml).

## 1. Format model

- **Teks** `RB1_ROUTER_LAB_V1`: baris pertama profil, lalu `fitur EXPERT bobot`, diakhiri `END_RB1`.
- **Biner** `RB1W2`: `magic 5B` + `count u16 LE` + `experts u8` + per fitur `len u8`, token, `code u8`
  (4 bit indeks positif | 4 bit indeks negatif, sentinel 15). `RB1W1` (3 bit/sisi, 6 expert) tetap
  didukung saat dibaca (`VERSION=1`); `RB1W2` dilaporkan `VERSION=2`. Penulis `pack` memakai
  15 expert; pembaca menerima `RB1W2` dengan 6–15 expert sehingga model 11 expert tetap terbaca.
- **Vault RB3** `RBN3CORE`: hanya bisa diinspeksi/diverifikasi (`inspect`, `rbn`), bukan dieksekusi.

## 2. Expert (15)

`SUM`, `MIN`, `MAX`, `COUNT`, `RANGE`, `SQUARE_SUM`, `PRODUCT`, `MEAN`, `MEDIAN`, `GCD`, `LCM`,
`MODE`, `DIFF`, `PERCENT`, `RANK`.

- Nilai integer, `|v| <= 10^12`, jumlah nilai per perintah `<= 65536`. Dengan `--decimals N`
  (1–6), masukan boleh berupa angka desimal fixed-point (titik desimal) dengan `|v| <= 10^12 / 10^N`.
- `PRODUCT`/`LCM`/`SQUARE_SUM` melempar error overflow; `MEAN`/`MEDIAN` memotong ke bawah
  (truncation ke nol).
- `MODE`: nilai paling sering; 0 bila tidak ada modus tunggal.
- `DIFF`: nilai pertama − nilai kedua (butuh ≥ 2 nilai).
- `PERCENT`: nilai pertama × 100 / nilai kedua, dibulatkan ke integer terdekat (setengah menjauhi
  nol); pembagi 0 ditolak.
- `RANK`: peringkat 0-based nilai pertama secara menaik (banyaknya nilai yang lebih kecil).

## 3. Perintah CLI

| Perintah | Argumen | Keluaran |
|---|---|---|
| `train` | `<data_latih> <validasi> <model.rbn>` | `DISCOVERED ...`, `TRAINING_CONVERGED n epochs`, `CANDIDATE_SAVED=...` |
| `upgrade` | `<model> <data_latih> <validasi> <keluaran>` | model baru tanpa menimpa model lama; menolak konflik (exit 2) |
| `eval` | `<model> <dataset> [--fuzzy] [--synonyms] [--json]` | `TOTAL`, `CORRECT`, `INCORRECT`, `UNKNOWN`, `ACCURACY`, `COVERAGE`; opt-in fuzzy/sinonim; `--json` mengeluarkan satu objek JSON (`total`, `correct`, `incorrect`, `unknown`, `accuracy`, `coverage`, `fuzzy`, `synonyms`) |
| `ask` | `<model> <instruksi> <nilai> [--json]` | `EXPERT=... RESULT=... ROUTER_MARGIN=...` atau `UNKNOWN`; `--json` mengeluarkan objek JSON yang sama dengan baris `batch` |
| `ask` | `... --sentence` | baris yang sama + `SENTENCE=<kalimat templat>` |
| `ask` | `... --decimals N` | hasil diformat dengan N digit desimal (0–6); bisa digabung dengan `--sentence` |
| `ask` | `... --fuzzy` | koreksi typo token instruksi (opt-in; default tetap kosakata tertutup) |
| `ask` | `... --synonyms` | petakan sinonim terkurasi `data/synonyms.txt` (opt-in; bisa digabung `--fuzzy`) |
| `explain` | `<model> <instruksi> [--fuzzy] [--synonyms] [--json]` | `TOKEN`, `NORMALIZED`, `FEATURE`, `FEATURES`, `SCORES`, `EXPERT`/`MARGIN`/`KNOWN`; `--json` mengeluarkan objek JSON yang sama dengan `POST /v1/explain` |
| `stream` | `<model> [--decimals N] [--fuzzy] [--synonyms]` (stdin baris `instruksi \| nilai`) | satu baris jawaban per input, `ERROR=` bila gagal |
| `batch` | `<model> [--decimals N] [--round half-up\|half-even\|trunc] [--fuzzy] [--synonyms] [--expect] [--expect-file <path>] [--csv] [--out <path>]` (stdin baris `instruksi \| nilai` atau `instruksi \| nilai \| harapan`) | JSONL per baris (`answer`, `sentence`, `expert`, `result`, `margin`, `known`, plus `expect`/`match` bila audit; `{"error":"..."}` bila gagal) atau CSV RFC 4180 berheader `instruksi,angka,harapan,hasil,status` dengan `--csv` |
| `image` | `<model> <instruksi> <pbm> [--fuzzy] [--synonyms] [--json]` | agregat atas nilai piksel PBM; opt-in fuzzy/sinonim untuk instruksi; `--json` mengeluarkan objek JSON yang sama dengan `ask --json` |
| `pack` / `unpack` | `<model.rbn> <keluaran>` | `RB1W2` (pack) atau teks (unpack); tidak menimpa berkas yang ada |
| `inspect` / `rbn` | `<berkas>` | `PROFILE`, `VERSION`, `SECTIONS`, `FEATURES`, `NONZERO_WEIGHTS`, `VALID` |
| `parse` | `<dataset>` | token per baris untuk inspeksi |
| `bench` | `<model> [n]` | ringkasan benchmark skor/LUT |
| `lut` | `<model>` | ringkasan eksplisit state LUT6 |
| `fuzz` | `<model>` | uji korupsi terbatas (`<= 4096` byte) |
| `core` | `<EXPERT> <nilai...> [--decimals N]` | eksekusi expert langsung tanpa router |
| `serve` | `<model> [--port N] [--api-key K] [--decimals N] [--fuzzy] [--synonyms]` | server HTTP OpenAI-compatible |
| `version [--json]` / `selftest` | `--json` | informasi versi (teks atau JSON: `version`, `profiles`, `runtime`, `experts`) / tes internal (ctest) |

## 4. HTTP (`rb1 serve`)

- `GET /health` → `{"status":"ok"}`.
- `GET /v1/version` → `{"version":"<versi>","profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"],"experts":15,"runtime":"C++20 CPU"}`; mengikuti aturan `--api-key`.
- `POST /v1/chat/completions` dan `POST /v1/completions`: body JSON, prompt berbentuk
  `"<instruksi> | <angka...>"`; `stream: true` memakai SSE.
- `POST /v1/explain`: body `{"prompt":"<instruksi> | <angka...>","fuzzy":bool,"synonyms":bool}`;
  mengembalikan `tokens`, `features`, `scores` 15 expert, `expert`, `margin`, `known`.
- Respons memuat `content`/`text` (`EXPERT=... RESULT=...`) **dan** field `sentence` berisi kalimat
  templat C03 (atau `UNKNOWN`); chunk SSE terakhir juga memuat `sentence`.
- Field JSON opsional `"decimals": N` (0–6) menimpa default `--decimals` server; nilai tidak valid
  dijawab `400`. Field opsional `"fuzzy": true|false` menimpa default `--fuzzy` server; field
  opsional `"synonyms": true|false` menimpa default `--synonyms` server.
- Batas body 1 MiB (`413`), `--api-key` opsional (`Authorization: Bearer`), shutdown graceful pada
  SIGTERM.

## 5. Jaminan yang diuji

- Determinisme: `train` dua kali identik, `pack`/`unpack` round-trip identik (T11, T19).
- Negasi (`jangan`, `bukan`, `tidak`, `not`) dan instruksi campuran ditolak `UNKNOWN` (T07, T15).
- 15 expert + `RB1W2` 15 expert + kompatibilitas model 11 expert diuji T23.
- Format desimal `--decimals N` / field `decimals` diuji T24; default 0 tidak mengubah keluaran lama.
- Parsing masukan desimal (`1.5 2.5` dengan `--decimals N`, 1–6) diuji T25; tanpa titik desimal
  perilaku integer lama tidak berubah.
- Pencocokan fuzzy opt-in (`--fuzzy` / field `fuzzy`) diuji T26; default tetap menolak kata di
  luar kosakata (T15).
- Sinonim terkurasi opt-in (`--synonyms` / field `synonyms`) diuji T27; default tetap menolak
  sinonim di luar kosakata (T15).
- Perintah diagnostik `explain` diuji T28; tidak mengubah keputusan router.
- Mode batch JSONL `batch` diuji T29; mendukung `--decimals`, `--fuzzy`, `--synonyms`.
- Endpoint `POST /v1/explain` diuji T30; default server dan override `fuzzy`/`synonyms` per request.
- Opsi `--fuzzy`/`--synonyms` pada `image` diuji T31; default tetap menolak kata di luar kosakata.
- Opsi `--fuzzy`/`--synonyms` pada `eval` diuji T32; dataset kanonik tetap 19/19.
- Opsi `--json` pada `eval` diuji T33; keluaran tetap satu baris JSON valid dan exit code lama.
- Opsi `--json` pada `explain` diuji T34; paritas byte-per-byte dengan body HTTP `/v1/explain`.
- Opsi `--json` pada `ask` diuji T35; paritas dengan baris `batch` untuk input yang sama.
- Opsi `--json` pada `image` diuji T36; paritas dengan `ask --json` untuk nilai baris PBM.
- Endpoint `GET /v1/version` diuji T37; versi dari definisi compile `RB1_VERSION` (CMake `PROJECT_VERSION`).
- `serve` mendukung keep-alive HTTP/1.1: bila request memakai `Connection: keep-alive` (atau HTTP/1.1 tanpa header `Connection`), socket dipakai ulang untuk request berikutnya; respons SSE selalu `Connection: close` (T42).
- Kosakata instruksi tertutup: kata baru ditolak `UNKNOWN`; backoff trigram diuji dan ditolak karena
  false acceptance (C05, ledger §29).
- Promosi tahap tetap keputusan owner (`reports/RB1_READINESS_V1.md`).
- `serve` menerima `--idle-timeout N` (1–3600 detik, default 30) dan `--max-requests N` (default 100) untuk membatasi koneksi keep-alive (T44).
- Setiap respons `serve` memuat `X-Request-Id` (client valid diteruskan, selain itu `rb1-<counter>`); respons pada koneksi yang dipakai ulang juga memuat `Keep-Alive: timeout=<idle>, max=<max>` (T45).
- `serve` menulis satu baris log per request ke stderr: `REQUEST id=<X-Request-Id> method=<M> path=<P> status=<kode> duration_ms=<n.nn>`; stdout tetap hanya `LISTENING port=…` (T46).
- `serve --quiet` mematikan log `REQUEST ...` di stderr; header respons dan stdout `LISTENING port=…` tidak berubah (T48).
- `serve --log-file PATH` menulis baris `REQUEST ...` ke berkas mode append (dibuat bila belum ada); `--quiet` mematikannya; path tak terbuka ditolak sebelum bind (T49).
- `serve --log-format text|json`: `json` menulis satu objek per baris (`id`, `method`, `path`, `status`, `duration_ms`); default `text` sama seperti T46; nilai lain ditolak sebelum bind (T51).
- `serve --log-max-bytes N` (0..1073741824, default 0) memutar berkas `--log-file` menjadi `PATH.1..PATH.N` saat mencapai batas; `--log-keep N` (1..100, default 3) mengatur jumlah arsip (T52).
- `GET /v1/stats` mengembalikan `uptime_seconds`, `requests_total`, `requests_by_status`, `bytes_sent_total`, `keep_alive_connections`; snapshot dihitung dari request yang sudah selesai sebelum respons `/v1/stats` itu sendiri (T53).
- `rb1 lut <model.rbn> --json` mengeluarkan `features`, `states`, `known`, `unknown`, `per_expert`, `table_bytes`, `lut6_table`, `equivalent` (boolean); tanpa `--json` format `LUT_*` baris tetap (T55).
- `rb1 bench <model.rbn> [iterations] [--json]` mengeluarkan objek dengan `uses_popcount`, `queries`, `iterations`, `instr_loop_ns`, `instr_popcount_ns`, `instr_speedup`, `core_loop_ns`, `core_popcount_ns`, `core_speedup`, `scores_identical`, `predictions_identical` (T56).
- `rb1 fuzz <file.rbn> --json` mengeluarkan `{"ok":true,"mutations":N,"accepted":N,"rejected":N}`; tanpa `--json` baris `FUZZ_OK` tetap (T57).
- `rb1 parse <dataset.txt> --json` menulis satu objek JSON per record (`record`, `tokens`, `image`, `values`, `rows`, `expected`, `label`); tanpa `--json` format `RECORD=…` tetap (T58).
- `rb1 core <EXPERT> <numbers> [--decimals N] [--json]` mengeluarkan `expert`, `result` (string), `decimals` (T59).
- `rb1 pack <in.rbn> <out.rbn1> --json` → `packed`, `profile`, `bytes`; `rb1 unpack <in.rbn1> <out.rbn> --json` → `unpacked`, `profile`, `bytes` (T60).
- `GET /v1/lut` mengembalikan `features`, `states`, `known`, `unknown`, `per_expert`, `table_bytes`, `lut6_table`, `equivalent` — sama dengan `rb1 lut --json` (T61).
- `POST /v1/stats/reset` mengosongkan counter `GET /v1/stats` dan mengulang `uptime_seconds`, respons `{"reset":true}` (T62).
- `rb1 train … [--json]` / `rb1 upgrade … [--json]` mengeluarkan `upgrading`, `epochs`, `discovered`, `evaluation`, `output`, `features`, `nonzero_weights` (ditambah `baseline` untuk upgrade) (T63).
- `POST /v1/ask` (`{"prompt":"<instruksi> | <angka>", "fuzzy", "synonyms", "decimals"}`) mengembalikan objek yang sama dengan `rb1 ask --json` (T64); field opsional `round` (`half-up|half-even|trunc`, default `half-up`) dan `expect` (angka) — respons menambah `expect` (string) dan `match` (boolean), `UNKNOWN` + `expect` → `known:false`/`match:false`, nilai invalid → 400 (T107).
- Alias CLI: `rb1 --version`/`-v` (baris versi) dan `rb1 --help`/`-h` (usage) untuk pemanggilan tanpa argumen tambahan (T66).
- `rb1 pack`/`unpack` menerima `--force` untuk menimpa berkas keluaran yang sudah ada; tanpa `--force` perilaku lama (menolak menimpa) berlaku (T67).
- `rb1 vault <vault.idx> [--json]` (RB2 slice B1) memvalidasi indeks vault relatif dan melaporkan `base`, `links`, `total_bytes` (T69).
- `serve --vault <vault.idx>` menambah `GET /v1/vault` yang mengembalikan ringkasan vault sama dengan `rb1 vault --json`; tanpa opsi itu rute mengembalikan 404 (T70).
- `rb1 vault add <vault.idx> <model> <EXPERT> [--json]` (RB2 slice B3) menambahkan satu `LINK` ke indeks vault: model harus di dalam direktori vault (disimpan relatif), expert dikenal, lolos `Router::load`, ukuran dari berkas nyata, BASE/duplikat ditolak, indeks ditulis atomik; keluaran sama dengan `rb1 vault --json` (T71).
- `rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]` (RB2 slice B3) menguatkan model BASE dengan dataset fakta turunan (`load_examples` + `validate_holdout`), mewajibkan evaluasi validasi 100% benar, menyimpan model turunan ke dalam direktori vault (round-trip), lalu menambahkannya sebagai `LINK`; keluaran sama dengan `rb1 vault --json` (T72).
- `rb1 vault ask <vault.idx> <instruction> [<numbers> | --from-file <path>] [--json] [--decimals N] [--round half-up|half-even|trunc] [--fuzzy] [--synonyms] [--expect <nilai>]` (RB2 slice B3; `--from-file` T114 — angka dari berkas teks/CSV, pemisah spasi/tab/koma/titik koma, komentar `#`, bermakna sama dengan `<numbers>`; kompatibel `--record`/`--decimals`/`--round`/`--expect`/`--json`; galat `Missing from-file path`, `Cannot combine numbers argument with --from-file`, `Cannot open numbers file: <path>`, `Empty numbers file: <path>`, `Missing numbers (or --from-file)`; `--round`/`--expect` T111 — teks `AUDIT=COCOK`/`AUDIT=BEDA` + exit 0/1, JSON `expect`/`match`, `UNKNOWN` + `--expect` → exit 1) menjawab lintas `BASE` + semua `LINK` (margin tertinggi; seri ke berkas lebih awal), teks `EXPERT=… RESULT=… ROUTER_MARGIN=… SOURCE=<path>` atau `UNKNOWN`, JSON `answer`/`sentence`/`expert`/`result`/`margin`/`known`/`source` (T74); `--record <facts.txt>` (T91) merekam otomatis jawaban `known` ke berkas fakta di dalam direktori vault dengan validasi + tulis atomik yang sama seperti `vault record`; `UNKNOWN` tidak merekam; `--record`+`--decimals` ditolak.
- `POST /v1/vault/ask` (`{"prompt":"<instruksi> | <angka>", "fuzzy", "synonyms", "decimals"}`) mengembalikan objek yang sama dengan `rb1 vault ask --json`; tanpa `--vault` 404, vault tidak valid 500, body invalid 400, mengikuti aturan `--api-key` (T75); field opsional `round` (`half-up|half-even|trunc`, default `half-up`) dan `expect` (angka) — respons menambah `expect` (string) dan `match` (boolean), `UNKNOWN` + `expect` → `known:false`/`match:false`, nilai invalid → 400 (T110); field opsional `record_facts` per permintaan (T92) merekam jawaban `known` ke berkas fakta di dalam direktori vault (menimpa `--record-facts` global untuk permintaan itu; kegagalan rekam tidak mengubah jawaban).
- `rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]` (RB2 slice B3) merekam fakta turunan hasil `vault_ask` ke dataset `instruksi | angka | hasil` di dalam direktori vault; idempoten (`appended=false` bila sama), tolak instruksi asing/angka desimal/konflik hasil, tulis atomik; keluaran `RECORD_*` atau JSON `instruction`/`numbers`/`expert`/`result`/`source`/`file`/`appended` (T76).
- `rb1 vault record <vault.idx> <facts.txt> --from-file <path> [--json]` (T118): membaca fakta batch `instruksi | angka` dari berkas (komentar `#`, baris kosong, CRLF), validasi atomik tetap, keluaran teks/JSONL sama dengan `--batch`; berkas kosong → exit 0; galat `Missing from-file path`, `Cannot open from-file: <path>`, `Cannot combine --batch with --from-file`.
- `rb1 vault record <vault.idx> <facts.txt> --batch [--json]` (RB2 slice B3) membaca baris `instruksi | angka` dari stdin dan merekam semua fakta sekaligus: validasi semua baris dulu (satu gagal → seluruh batch ditolak), duplikat → `appended=false`, tulis sekali secara atomik; keluaran JSONL per fakta atau `RECORDED … EXPERT=… SOURCE=… APPENDED=0/1` (T78).
- `POST /v1/vault/record` (`{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"}]}`) (RB2 slice B3) merekam fakta batch lewat HTTP dengan validasi atomik yang sama dengan CLI `--batch`; `facts_file` relatif terhadap direktori vault; respons 200 `{"file","count","facts":[{instruction,numbers,expert,result,source,file,appended}]}`; tanpa `--vault` 404, body invalid/instruksi asing/konflik/di luar vault/isi fakta invalid (angka bukan bilangan, desimal tanpa `--decimals`, di luar rentang) 400, vault rusak 500 (T79, T90).
- `POST /v1/vault/compact` (`{"file":"facts.txt","check":false,"out":"keluaran.txt"}`) (RB2 slice B3) menjalankan deduplikasi yang sama dengan `rb1 vault compact` (T87–T89): `check:true` hanya melapor, `out` menulis ke berkas lain di dalam direktori vault, `check`+`out` ditolak; respons 200 JSON `{file,before,after,removed[,source][,check]}`; tanpa `--vault` 404, tanpa `file`/path di luar vault/dataset invalid/instruksi asing/konflik 400, berkas tidak ada 404, kegagalan tulis 500 (T93).
- `rb1 serve <model.rbn> --vault <vault.idx> --record-facts <facts.txt>` (RB2 slice B3) merekam otomatis setiap jawaban `POST /v1/vault/ask` yang `known=true` ke berkas fakta (relatif terhadap direktori vault) dengan validasi + tulis atomik yang sama; `UNKNOWN` dan fakta non-integer tidak terekam; kegagalan rekam tidak mengubah jawaban; `--record-facts` tanpa `--vault` ditolak saat start (T80).
- `rb1 vault facts <vault.idx> <facts.txt> [--json]` (RB2 slice B3) memvalidasi dataset `instruksi | angka | hasil` terhadap jawaban vault: tiap baris diberi status `OK`/`CONFLICT`/`UNKNOWN`/`INVALID`; teks `FACT … RESULT=… EXPERT=… STATUS=…` + `FACTS total=… valid=… invalid=…`, atau JSON `{"file","total","valid","invalid","facts":[{instruction,numbers,expected,result,expert,status}]}`; exit 1 bila ada baris tidak valid; path relatif diresolusi terhadap direktori vault dan wajib di dalamnya (T85).
- `GET /v1/vault/facts?file=<facts.txt>` (RB2 slice B3) mengembalikan JSON yang sama dengan `rb1 vault facts --json`; tanpa `--vault` 404, tanpa parameter `file` 400, berkas tidak ada 404, berkas di luar direktori vault 400, vault rusak 500; konflik/UNKNOWN/INVALID tetap 200 dengan status per baris (T86).
- `rb1 vault compact <vault.idx> <facts.txt> [--json]` (RB2 slice B3) memvalidasi dataset fakta lalu menghapus duplikat `instruksi | angka | hasil` (kemunculan pertama dipertahankan, komentar dipertahankan, baris kosong dibuang, tulis atomik hanya bila ada duplikat terhapus); dataset tidak valid ditolak tanpa mengubah berkas; keluaran `COMPACT file=… before=… after=… removed=…` atau JSON `{"file","before","after","removed"}` (T87).
- `rb1 vault compact <vault.idx> <facts.txt> --check [--json]` (RB2 slice B3) melaporkan jumlah duplikat tanpa menulis berkas: teks `CHECK file=… before=… after=… removed=…` atau JSON `{"file","before","after","removed","check":true}`; validasi tetap dijalankan dan dataset tidak valid ditolak (T88).
- `rb1 vault compact <vault.idx> <facts.txt> --out <keluaran.txt> [--json]` (RB2 slice B3) menulis hasil deduplikasi ke berkas lain di dalam direktori vault tanpa mengubah berkas sumber (selalu ditulis bila dataset valid, termasuk `removed=0`); `--check` dan `--out` tidak bisa digabung; keluaran `COMPACT file=… source=… before=… after=… removed=…` atau JSON `{"file","before","after","removed","source"}` (T89).
- `rb1 batch <model> --csv --out <path>` menulis CSV ke berkas (stdout kosong; `--out` tanpa `--csv` ditolak); setiap audit `batch` mencetak `BATCH_AUDIT_JSON {"total":N,"cocok":X,"beda":Y}` di stderr bersama `BATCH_AUDIT total=… cocok=… beda=…` (T112).
- `rb1 batch <model> … --from-file <path>` (T116): membaca baris input batch (`instruksi | angka`, atau `instruksi | angka | harapan` dengan `--expect`) dari berkas, bukan stdin; stdin tidak dibaca; kompatibel `--expect`, `--allow-beda`, `--csv`, `--out`, `--decimals`, `--round`, `--fuzzy`, `--synonyms`; berkas kosong → exit 0; galat `Missing from-file path`, `Cannot open from-file: <path>`, `Cannot combine --from-file with --expect-file`.
- `rb1 batch <model> … --allow-beda N` (T115): toleransi jumlah baris beda untuk CI — exit 0 bila `beda <= N`, exit 1 bila `beda > N` (default 0); ringkasan `BATCH_AUDIT`/`BATCH_AUDIT_JSON` tidak berubah; berlaku untuk JSONL, `--csv`, `--csv --out`, stdin; `--allow-beda` tanpa `--expect`/`--expect-file` ditolak (`--allow-beda requires --expect or --expect-file`); galat `Missing allow-beda value`, `Invalid allow-beda (0..1000000)`.
- `rb1 batch <model> --csv` mengeluarkan CSV RFC 4180 berheader `instruksi,angka,harapan,hasil,status` (status `OK`/`UNKNOWN`, atau `COCOK`/`BEDA` dengan `--expect`/`--expect-file`, `ERROR: <pesan>` untuk baris invalid); field dengan koma/kutip/baris baru dikutip; `BATCH_AUDIT` di stderr dan exit 0/1 tetap sama (T108).
