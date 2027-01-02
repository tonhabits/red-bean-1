# Red Bean 1: Fifteen Experts (v0.90.0)

<p align="center"><img src="docs/assets/logo.png" alt="Logo Red Bean 1" width="140"></p>

> **Status proprietary (pilot):** arahan owner 30 Des 2026 — klaster red-bean menjadi
> proprietary (pilot mulai sekarang, proprietary penuh awal Februari 2027); standar Local
> Trusted Core (LTC) wajib dan freepi dilarang permanen. Lihat [docs/LTC_REDBEAN.md](docs/LTC_REDBEAN.md).


Prototipe riset C++20: router perceptron kecil yang belajar memetakan instruksi ke
lima belas expert deterministik. Ini bukan LLM dan bukan AI umum.

## Version manager & launcher (`rb1-manager`)

`scripts/rb1-manager.sh` (ikut di arsip rilis sebagai `rb1-manager`) memasang, memilih,
berpindah, dan memasang ulang versi `rb1` dari GitHub Release dengan verifikasi SHA256 +
smoke test; data pengguna di `~/.local/share/rb1/data` tidak pernah disentuh.

```bash
./rb1-manager install 0.81.0     # unduh + verifikasi sha256 + ekstrak + smoke test
./rb1-manager list               # versi terpasang (* = aktif)
./rb1-manager use 0.81.0         # pindah versi aktif (switch)
./rb1-manager reinstall 0.81.0   # pasang ulang; data aman
./rb1-manager run -- ask model.rbn jumlahkan "2 3 4"
./rb1-manager doctor             # versi aktif, jumlah data + checksum data
```

Launcher desktop: `packaging/rb1.desktop` + ikon `docs/assets/logo.png` / `logo.ico`
(disalin ke `share/applications` dan `share/icons` di arsip rilis). Detail:
[docs/VERSION_MANAGER.md](docs/VERSION_MANAGER.md).

## Mode interaktif (`rb1 repl`)

Coba cepat tanpa mengetik argumen panjang: `rb1 repl <model.rbn>` membaca baris
`instruksi | angka` dari stdin (satu jawaban per baris, deterministik, tanpa LLM).
Komentar `#` dan baris kosong diabaikan; `keluar`/`exit`/`quit` mengakhiri sesi; galat
per baris dicetak `ERROR: ...` tanpa menghentikan sesi; ringkasan `REPL_DONE lines=… answered=…
unknown=… errors=…` dicetak ke stderr. Opsi: `--decimals N`, `--round half-up|half-even|trunc`,
`--fuzzy`, `--synonyms`, `--sentence`, `--json`.

```text
$ printf 'jumlahkan | 2 3 4\nterbesar | 8 9 4\nrata-rata | 4 6 8\nkeluar\n' | rb1 repl model.rbn
EXPERT=SUM RESULT=9 ROUTER_MARGIN=1
EXPERT=MAX RESULT=9 ROUTER_MARGIN=1
UNKNOWN
REPL_DONE lines=3 answered=2 unknown=1 errors=0
```

## Demo visual

Aset di bawah dibuat dari keluaran nyata biner `rb1` v0.81.0 oleh `scripts/make_visual_assets.sh`
(bukan mockup; logo + screenshot CLI + screenshot HTTP + animasi router 15 expert + klip WebM).

<p align="center"><img src="docs/assets/flow-15-experts.gif" alt="Animasi alur router perceptron dan 15 expert deterministik" width="760"></p>

| CLI (`rb1 ask` / `explain` / `inspect`) | HTTP lokal (`rb1 serve`) |
| --- | --- |
| ![Screenshot CLI](docs/assets/screenshot-cli.png) | ![Screenshot HTTP](docs/assets/screenshot-http.png) |

Klip audiovisual singkat (8 dtk, VP9 + Opus, audio nada prosedural ffmpeg — simulasi, bukan rekaman):
[docs/assets/demo.webm](docs/assets/demo.webm) · ikon projek: [docs/assets/logo.png](docs/assets/logo.png) ·
[docs/assets/logo.ico](docs/assets/logo.ico)

Rincian pengalaman inti dan standar kualitas: [docs/QUALITY.md](docs/QUALITY.md).

## Riset & Benchmark (lihat langsung)

- 📊 **[Analisis Benchmark Terkini](docs/research/BENCHMARK_ANALYSIS.md)** — hasil RB1 v0.1.0, baseline dictionary, efisiensi, status RB3, celah target
- 🧭 **[Tabel Progres Riset RB1 → RB6+](docs/research/RB_RESEARCH_PROGRESS.md)** — status tiap generasi, temuan `RB-FIND-*`, kontrak handover
- 📚 **[Referensi & Daftar Pustaka](docs/research/REFERENCES.md)** — prior art, paper, standar
- 🧠 **[Catatan Pasti LLM MoE Terkini (Des 2026)](docs/research/MOE_LLM_LANDSCAPE_2026.md)** — arsitektur, pelatihan, lisensi, Artificial Analysis Intelligence Index v5.1
- 🎯 **[Kebutuhan Riset Red Bean](docs/research/RB_RESEARCH_NEEDS.md)** — peta arah kapabilitas, perkiraan tahap multitasking/multimodal
- 🧩 **[Engine–Substrate Decoupling](docs/research/ENGINE_SUBSTRATE_DECOUPLING.md)** — hipotesis mesin logika tipis vs substrat RBN tebal, terminologi & referensi
- 🦾 **[GPT-Ada Covering & Peta Arah RB1–RB5](docs/research/GPT_ADA_COVERING_AND_RB_ROADMAP.md)** — Hullian/Ataris/Ofcomosin, benchmark baku, 3 fase transisi, JEPA
- ⚡ **[Bobot Sub-Ternary & Parser RBN](docs/research/ULTRALIGHT_WEIGHTS_AND_RBN_PARSER.md)** — packing 1-bit (`RB1W1`), logic gate, bare-metal ASM
- 📚 **[Referensi Induksi Bobot Sub-Ternary](docs/research/SUB_TERNARY_WEIGHT_INDUCTION.md)** — BITCOS, BTC-LLM, NanoQuant, Boolean threshold, DLGN, LUT6, Tsetlin
- 📈 **[Substrate Scaling v0](reports/SUBSTRATE_SCALING_V0.md)** · **[Ultralight Weights v0](reports/ULTRALIGHT_WEIGHTS_V0.md)** · **[Ultralight Weights v1](reports/ULTRALIGHT_WEIGHTS_V1.md)** · **[Popcount Bench v0](reports/POPCOUNT_BENCH_V0.md)** — hasil eksperimen 2026-12-25
- 🧾 **[Ledger Lengkap Task & Uji](docs/research/TEST_LEDGER.md)** · **[Status Klaim](docs/research/CLAIM_STATUS.md)** · **[Kontrak API v1](docs/research/RB1_API_V1.md)** · **[OpenAPI 3.0](docs/research/RB1_OPENAPI.yaml)**
- 🧪 **[Laporan Empiris RB1](reports/RB1_REPORT.md)** — keluaran nyata CI (`scripts/report.sh`)
- 🧮 **[Benchmark Sintetis v0.2](reports/BENCHMARK_V02.md)** · **[v0.3](reports/BENCHMARK_V03.md)** — 16.400 / 28.800 tugas sintetis (`scripts/benchmark.sh`, `scripts/benchmark_v03.sh`)
- ⚡ **[Popcount & LUT6 v1](reports/POPCOUNT_LUT6_V1.md)** — skor popcount native + sintesis LUT6 (`rb1 bench`, `rb1 lut`)
- 🧩 **[Expert v3 — MODE/DIFF/PERCENT/RANK + RB1W2 15 expert](reports/EXPERTS_V3_RB1W2_V1.md)** — expert non-agregat, batas 4-bit, kompatibilitas model 11 expert
- 🔢 **[Format Keluaran Desimal v1](reports/DECIMALS_V1.md)** — `--decimals N` (0–6) untuk MEAN/MEDIAN dan semua expert di CLI/HTTP/SSE
- 🧮 **[Parsing Masukan Desimal v1](reports/DECIMAL_INPUT_V1.md)** — masukan seperti `1.5 2.5` dengan `--decimals N` (1–6) di CLI/HTTP/SSE
- 🔤 **[Pencocokan Fuzzy Opt-in v1](reports/FUZZY_V1.md)** — `--fuzzy` / field JSON `fuzzy` untuk koreksi typo kata instruksi tanpa mengubah default tertutup
- 🧪 **[Benchmark Fuzzy Opt-in v1](reports/BENCHMARK_FUZZY_V1.md)** — 15/15 typo dikoreksi, 15/15 ditolak default, 10/10 negatif ditolak, 15/15 kanonik tetap benar
- 📖 **[Sinonim Terkurasi Opt-in v1](reports/SYNONYMS_V1.md)** — `--synonyms` / field JSON `synonyms` untuk sinonim eksplisit tanpa mengubah default tertutup
- 🧪 **[Benchmark Sinonim Opt-in v1](reports/BENCHMARK_SYNONYMS_V1.md)** — 15/15 sinonim dipetakan, 15/15 ditolak default, 12/12 imbuhan, 7/7 negatif ditolak, 15/15 kanonik tetap benar
- 🔍 **[Perintah Explain v1](reports/EXPLAIN_V1.md)** — `rb1 explain` menampilkan token, normalisasi, fitur, skor 15 expert, dan keputusan router
- 🧾 **[Keluaran JSON Explain v1](reports/EXPLAIN_JSON_V1.md)** — `rb1 explain --json` mengeluarkan objek JSON yang sama dengan `POST /v1/explain`
- 🧾 **[Keluaran JSON Ask v1](reports/ASK_JSON_V1.md)** — `rb1 ask --json` mengeluarkan satu objek JSON yang sama dengan baris `rb1 batch`
- 📦 **[Mode Batch JSONL v1](reports/BATCH_V1.md)** — `rb1 batch` membaca `instruksi | nilai` dari stdin dan menulis JSONL (`answer`, `sentence`, `expert`, `result`, `margin`, `known`)
- 🌐 **[Endpoint HTTP Explain v1](reports/EXPLAIN_HTTP_V1.md)** — `POST /v1/explain` mengembalikan token, fitur, skor 15 expert, dan keputusan router
- 🏷️ **[Endpoint HTTP Version v1](reports/VERSION_HTTP_V1.md)** — `GET /v1/version` mengembalikan versi, profil, jumlah expert, dan runtime
- 🏷️ **[Keluaran JSON Version v1](reports/VERSION_JSON_V1.md)** — `rb1 version --json` mengeluarkan versi, profil, runtime, dan jumlah expert yang sejajar dengan `GET /v1/version`
- 🖼️ **[Opsi Opt-in Image v1](reports/IMAGE_OPT_IN_V1.md)** — `rb1 image` menerima `--fuzzy` dan `--synonyms` untuk instruksi pada gambar PBM
- 🧾 **[Keluaran JSON Image v1](reports/IMAGE_JSON_V1.md)** — `rb1 image --json` mengeluarkan satu objek JSON yang sama dengan `rb1 ask --json`
- 🤖 **[Autoloop Instabox v1](reports/INSTABOX_AUTOLOOP_V1.md)** — loop perawatan otonom self-hosted di Instabox: verify + benchmark + status tiap 15 menit
- 📊 **[Opsi Opt-in Eval v1](reports/EVAL_OPT_IN_V1.md)** — `rb1 eval` menerima `--fuzzy` dan `--synonyms` untuk mengevaluasi dataset dengan mode opt-in
- 🧾 **[Keluaran JSON Eval v1](reports/EVAL_JSON_V1.md)** — `rb1 eval --json` mengeluarkan satu objek JSON berisi hitungan dan akurasi untuk otomasi
- 🌍 **[Benchmark Tugas World Bank v2](reports/BENCHMARK_WORLDBANK_TASKS_V2.md)** — 110/110 tugas (10 negara × 11 tugas, termasuk DIFF/PERCENT/MODE/RANK)
- ⏱️ **[Benchmark Serve v2](reports/SERVE_BENCH_V2.md)** — latensi/throughput `rb1 serve` dengan model 15 expert v0.2.0
- 💵 **[Benchmark PDB per Kapita World Bank](reports/BENCHMARK_WORLDBANK_GDP_TASKS_V1.md)** — 110/110 tugas (10 negara × 11 tugas, indikator `NY.GDP.PCAP.CD`)
- 💵 **[Benchmark PDB per Kapita 2 Desimal](reports/BENCHMARK_WORLDBANK_GDP_DECIMAL_V1.md)** — 110/110 tugas dengan masukan desimal fixed-point `--decimals 2`
- 📋 **[Dossier keputusan clear RB1](reports/RB1_CLEAR_DOSSIER_V1.md)** — ringkasan bukti per komponen, hal yang belum proven, dan perintah reproduksi sebelum owner memutuskan clear tahap RB1
- 🧭 **[INSIGHTS — riset trend & kebutuhan nyata](docs/INSIGHTS.md)** — siklus 1 (30 Des 2026): 7 sumber nyata, kebutuhan pengguna, 5 usulan fitur (P1 `--expect` direncanakan untuk v0.56.0)
- 🧠 **[INSIGHTS-AI — riset GPT/Claude, frontier efisiensi & rencana red-bean tiny model](docs/INSIGHTS-AI.md)** — siklus 29 (2 Jan 2027): fakta vs estimasi GPT-5/Claude/DeepSeek-V3/Llama 3, TinyStories/Phi-1/Cramming/BitNet/BitDistill/R1-Distill/Artifact Distillation, metrik efisiensi, rencana eksperimen ≤1 MB / <30 hari
- 🧭 **[Arsitektur RB1 v1](docs/research/RB1_ARCHITECTURE_V1.md)** — peta komponen: router + 15 expert, format model, 21 perintah CLI, 11 path HTTP, dan tabel bukti per komponen
- 📋 **[Dossier kesiapan RB1/RB2 v3](reports/RB1_READINESS_V3.md)** — ringkasan bukti terverifikasi v0.73.0 (T07–T119, 1877/1877 dari 18 sumber, artefak 850.026 B / 2,46%, 73 rilis terchecksum) sebagai bahan keputusan owner clear RB1/RB2 dan membuka Red Bean 2
- 📦 **[Rilis v0.81.0](releases/v0.81.0/README.md)** — RB2 B2 gelombang 19: benchmark lintas sumber v19 2427/2427 dari 23 sumber (dataset broadband tetap World Bank `IT.NET.BBND.P2` 2 desimal) + `docs/INSIGHTS.md` siklus 25 + OPE-13 (T124)
- 📦 **[Rilis v0.80.0](releases/v0.80.0/README.md)** — RB2 B2 gelombang 18: benchmark lintas sumber v18 2317/2317 dari 22 sumber (dataset tingkat fertilitas World Bank `SP.DYN.TFRT.IN`) + `docs/INSIGHTS.md` siklus 24 + OPE-12 (T123)
- 📦 **[Rilis v0.79.0](releases/v0.79.0/README.md)** — P25: hardening `verify.sh` (TMPDIR otomatis ke disk kerja bila `/tmp` bebas < 1 GiB) + `docs/INSIGHTS.md` siklus 23 (GNU mktemp, Linux tmpfs, Python tempfile, POSIX TMPDIR)
- 📦 **[Rilis v0.78.0](releases/v0.78.0/README.md)** — RB2 B2 gelombang 17: benchmark lintas sumber v17 2207/2207 dari 21 sumber (dataset penggunaan energi World Bank `EG.USE.PCAP.KG.OE`) + `docs/INSIGHTS.md` siklus 22 (T122)
- 📦 **[Rilis v0.77.0](releases/v0.77.0/README.md)** — RB2 B2 gelombang 16: benchmark lintas sumber v16 2097/2097 dari 20 sumber (dataset langganan seluler World Bank `IT.CEL.SETS.P2`) + `docs/INSIGHTS.md` siklus 21 (T121)
- 📦 **[Rilis v0.76.0](releases/v0.76.0/README.md)** — perbaikan OPE-10 (here-string di 47 berkas tes) + OPE-9 (aset v0.1.0 selaras tag) + laporan validasi berkala + `docs/INSIGHTS.md` siklus 20
- 📦 **[Rilis v0.75.0](releases/v0.75.0/README.md)** — RB2 B2 gelombang 15: benchmark lintas sumber v15 1987/1987 dari 19 sumber (dataset pertumbuhan PDB World Bank `NY.GDP.MKTP.KD.ZG`) + `docs/INSIGHTS.md` siklus 19 (T120)
- 📦 **[Rilis v0.74.0](releases/v0.74.0/README.md)** — dossier kesiapan RB1/RB2 v3 `reports/RB1_READINESS_V3.md` (INSIGHTS P19) + `docs/INSIGHTS.md` siklus 18
- 📦 **[Rilis v0.73.0](releases/v0.73.0/README.md)** — RB2 B2 gelombang 14: benchmark lintas sumber v14 1877/1877 dari 18 sumber (dataset belanja kesehatan World Bank `SH.XPD.CHEX.GD.ZS`) + `docs/INSIGHTS.md` siklus 17 (T119)
- 📦 **[Rilis v0.72.0](releases/v0.72.0/README.md)** — `rb1 vault record --from-file <path>` (INSIGHTS P17: fakta batch dari berkas) + `docs/INSIGHTS.md` siklus 16 (T118)
- 📦 **[Rilis v0.71.0](releases/v0.71.0/README.md)** — RB2 B2 gelombang 13: benchmark lintas sumber v13 1767/1767 dari 17 sumber (dataset inflasi World Bank `FP.CPI.TOTL.ZG`) + `docs/INSIGHTS.md` siklus 15 (T117)
- 📦 **[Rilis v0.70.0](releases/v0.70.0/README.md)** — `rb1 batch --from-file <path>` (INSIGHTS P15: baris input batch dari berkas) + `docs/INSIGHTS.md` siklus 14 (T116)
- 📦 **[Rilis v0.69.0](releases/v0.69.0/README.md)** — `rb1 batch --allow-beda N` (INSIGHTS P14: toleransi beda untuk CI) + `docs/INSIGHTS.md` siklus 13 (T115)
- 📦 **[Rilis v0.68.0](releases/v0.68.0/README.md)** — `rb1 vault ask --from-file <path>` (INSIGHTS P13: angka dari berkas untuk jawaban vault) + `docs/INSIGHTS.md` siklus 12 (T114)
- 📦 **[Rilis v0.67.0](releases/v0.67.0/README.md)** — RB2 B2 gelombang 12: benchmark lintas sumber v12 1657/1657 dari 16 sumber (dataset luas hutan World Bank `AG.LND.FRST.K2`) + `docs/INSIGHTS.md` siklus 11 (T113)
- 📦 **[Rilis v0.66.0](releases/v0.66.0/README.md)** — ringkasan audit JSON `BATCH_AUDIT_JSON` (P8) + `rb1 batch --csv --out` (P11) + `docs/INSIGHTS.md` siklus 10 (T112)
- 📦 **[Rilis v0.65.0](releases/v0.65.0/README.md)** — `rb1 vault ask --round/--expect` (INSIGHTS P12: paritas penuh CLI ↔ HTTP vault) + `docs/INSIGHTS.md` siklus 9 (T111)
- 📦 **[Rilis v0.64.0](releases/v0.64.0/README.md)** — Audit HTTP `POST /v1/vault/ask` (`round` + `expect`) + `docs/INSIGHTS.md` siklus 8 (T110)
- 📦 **[Rilis v0.63.0](releases/v0.63.0/README.md)** — gate & CI LTC untuk klaster red-bean (profil `red-bean`, freepi dilarang permanen) + status proprietary (T109)
- 📦 **[Rilis v0.62.0](releases/v0.62.0/README.md)** — `rb1 batch --csv` (INSIGHTS P7: keluaran CSV audit RFC 4180) + `docs/INSIGHTS.md` siklus 7 (T108)
- 📦 **[Rilis v0.61.0](releases/v0.61.0/README.md)** — Audit HTTP `POST /v1/ask` (`round` + `expect`) + `docs/INSIGHTS.md` siklus 6 (T107)
- 📦 **[Rilis v0.60.0](releases/v0.60.0/README.md)** — RB2 B2 gelombang 11: benchmark lintas sumber v11 1547/1547 dari 15 sumber + `docs/INSIGHTS.md` siklus 5 (T106)
- 📦 **[Rilis v0.59.0](releases/v0.59.0/README.md)** — `rb1 batch --expect` / `--expect-file` (INSIGHTS P4: audit batch) + `--round` di batch (T105)
- 📦 **[Rilis v0.58.0](releases/v0.58.0/README.md)** — `rb1 ask --round half-up|half-even|trunc` (INSIGHTS P3: mode pembulatan desimal) (T104)
- 📦 **[Rilis v0.57.0](releases/v0.57.0/README.md)** — `rb1 ask --from-file` (INSIGHTS P2: angka dari berkas teks/CSV) (T103)
- 📦 **[Rilis v0.56.0](releases/v0.56.0/README.md)** — Audit hasil `rb1 ask --expect` (INSIGHTS P1) + smoke test rilis dari arsip (T102)
- 📦 **[Rilis v0.55.0](releases/v0.55.0/README.md)** — RB2 B2 gelombang 10: benchmark lintas sumber v10 1437/1437 dari 14 sumber + `docs/INSIGHTS.md` siklus 1 (T101)
- 📦 **[Rilis v0.54.0](releases/v0.54.0/README.md)** — RB2 B2 gelombang 9: benchmark lintas sumber v9 1327/1327 dari 13 sumber (T100)
- 📦 **[Rilis v0.53.0](releases/v0.53.0/README.md)** — RB2 B2 gelombang 8: benchmark lintas sumber v8 1217/1217 dari 12 sumber (T99)
- 📦 **[Rilis v0.52.0](releases/v0.52.0/README.md)** — RB2 B2 gelombang 7: benchmark lintas sumber v7 1107/1107 dari 11 sumber (T98)
- 📦 **[Rilis v0.51.0](releases/v0.51.0/README.md)** — RB2 slice B3: path relatif berkas fakta vault + hardening flake tes server OPE-8 (T97)
- 📦 **[Rilis v0.50.0](releases/v0.50.0/README.md)** — RB2 B2 gelombang 6: benchmark lintas sumber v6 997/997 dari 10 sumber (T96)
- 📦 **[Rilis v0.49.0](releases/v0.49.0/README.md)** — RB2 B2 gelombang 5: benchmark lintas sumber v5 887/887 dari 9 sumber (T95)
- 📦 **[Rilis v0.48.0](releases/v0.48.0/README.md)** — laporan kesiapan RB1/RB2 v2 (`RB1_READINESS_V2.md`)
- 📦 **[Rilis v0.47.0](releases/v0.47.0/README.md)** — RB2 B2 gelombang 4: benchmark lintas sumber v4 777/777 dari 8 sumber (T94)
- 📦 **[Rilis v0.46.0](releases/v0.46.0/README.md)** — RB2 slice B3: `POST /v1/vault/compact` (T93)
- 📦 **[Rilis v0.45.0](releases/v0.45.0/README.md)** — RB2 slice B3: `record_facts` per permintaan di `POST /v1/vault/ask` (T92)
- 📦 **[Rilis v0.44.0](releases/v0.44.0/README.md)** — RB2 slice B3: `rb1 vault ask --record` (T91)
- 📦 **[Rilis v0.43.0](releases/v0.43.0/README.md)** — RB2 slice B3: `POST /v1/vault/record` isi fakta invalid → 400 (T90)
- 📦 **[Rilis v0.42.0](releases/v0.42.0/README.md)** — checkpoint validasi akhir bulan RB2 (`RB2_MONTHLY_CHECKPOINT_2026_12_30.md`)
- 📦 **[Rilis v0.41.0](releases/v0.41.0/README.md)** — RB2 slice B3: `rb1 vault compact --out` + laporan T88/T89 (T89)
- 📦 **[Rilis v0.40.0](releases/v0.40.0/README.md)** — RB2 slice B3: `rb1 vault compact --check` (mode periksa tanpa menulis) (T88)
- 📦 **[Rilis v0.39.0](releases/v0.39.0/README.md)** — RB2 slice B3: `rb1 vault compact` untuk deduplikasi dataset fakta (T87)
- 📦 **[Rilis v0.38.0](releases/v0.38.0/README.md)** — RB2 slice B3: `GET /v1/vault/facts` + laporan validasi fakta (T86)
- 📦 **[Rilis v0.37.0](releases/v0.37.0/README.md)** — RB2 slice B3: `rb1 vault facts` untuk validasi dataset fakta (T85)
- 📦 **[Rilis v0.36.0](releases/v0.36.0/README.md)** — audit validasi menyeluruh RB2 (`audit_validation.sh`, `RB2_AUDIT_V1.md`) + kebersihan proses tes (T84)
- 📦 **[Rilis v0.35.0](releases/v0.35.0/README.md)** — RB2 slice B2: dataset harapan hidup 1 desimal + benchmark lintas sumber v3 667/667 (T83)
- 📦 **[Rilis v0.34.0](releases/v0.34.0/README.md)** — perbaikan checksum rilis + `check_release_checksums.sh` (OPE-7/T82)
- 📦 **[Rilis v0.33.0](releases/v0.33.0/README.md)** — RB2 slice B4: evaluasi ukuran artefak terhadap plafon 33 MB (T82)
- 📦 **[Rilis v0.32.0](releases/v0.32.0/README.md)** — RB2 slice B2: dataset World Bank `SP.RUR.TOTL` + benchmark lintas sumber v2 557/557 (T81)
- 📦 **[Rilis v0.31.0](releases/v0.31.0/README.md)** — RB2 slice B3: `serve --record-facts` untuk perekaman otomatis jawaban vault (T80)
- 📦 **[Rilis v0.30.0](releases/v0.30.0/README.md)** — RB2 slice B3: `POST /v1/vault/record` + hardening jendela tunggu server di tes penerimaan (T79)
- 📦 **[Rilis v0.29.0](releases/v0.29.0/README.md)** — RB2 slice B3: `rb1 vault record --batch` untuk perekaman fakta atomik dari stdin (T78)
- 📦 **[Rilis v0.28.0](releases/v0.28.0/README.md)** — RB2 slice B2: benchmark lintas sumber 447/447 tugas dari 5 sumber data nyata (T77)
- 📦 **[Rilis v0.27.0](releases/v0.27.0/README.md)** — RB2 slice B3: `rb1 vault record` untuk merekam fakta turunan ke dataset vault (T76)
- 📦 **[Rilis v0.26.0](releases/v0.26.0/README.md)** — RB2 slice B3: `rb1 vault derive`, `rb1 vault ask`, `POST /v1/vault/ask`, benchmark vault (T72–T75)
- 📦 **[Rilis v0.25.0](releases/v0.25.0/README.md)** — RB2 slice B3: `rb1 vault add` untuk menulis `LINK` ke vault relatif (T71)
- 📦 **[Rilis v0.24.0](releases/v0.24.0/README.md)** — RB2 slice B1: `rb1 vault`, `serve --vault` + `GET /v1/vault` (T69–T70)
- 📦 **[Rilis v0.23.0](releases/v0.23.0/README.md)** — `--force` pada `pack`/`unpack`, pemeriksa drift OpenAPI, dossier clear RB1 (T67–T68)
- 📦 **[Rilis v0.22.0](releases/v0.22.0/README.md)** — alias CLI `--version`/`--help`, dokumen arsitektur RB1 v1 (T66)
- 📦 **[Rilis v0.21.0](releases/v0.21.0/README.md)** — `POST /v1/ask` + benchmark 60.994,87 req/s, OpenAPI 11 path (T64–T65)
- 📦 **[Rilis v0.20.0](releases/v0.20.0/README.md)** — `GET /v1/lut`, `POST /v1/stats/reset`, `train`/`upgrade --json` (T61–T63)
- 📦 **[Rilis v0.19.0](releases/v0.19.0/README.md)** — keluaran JSON untuk `lut`, `bench`, `fuzz`, `parse`, `core`, `pack`/`unpack` (T55–T60)
- 📦 **[Rilis v0.18.0](releases/v0.18.0/README.md)** — rotasi log `--log-max-bytes`/`--log-keep`, endpoint `GET /v1/stats`, benchmark stats 1,02x
- 📦 **[Rilis v0.17.0](releases/v0.17.0/README.md)** — log request terstruktur + `--log-format json`, `--quiet`, `--log-file`, biaya logging <1%, keep-alive + batas koneksi, header `X-Request-Id`
- 📦 **[Rilis v0.16.0](releases/v0.16.0/README.md)** — keep-alive HTTP/1.1 + `--idle-timeout`/`--max-requests`, benchmark keep-alive 2,60x, `version --json`, `/v1/experts`, `inspect --json`
- 📦 **[Rilis v0.15.0](releases/v0.15.0/README.md)** — `/v1/experts`, `inspect --json`, stream JSON/sentence, HTTP `/v1/version`, image/ask/explain/eval JSON, opt-in fuzzy/synonyms, desimal
- 📦 **[Rilis v0.14.0](releases/v0.14.0/README.md)** — model 15 expert `.rbn`/`.rbn1`, stream JSON/sentence, HTTP `/v1/version`, image JSON, ask JSON, explain JSON, eval JSON, eval opt-in, HTTP explain, image opt-in, batch JSONL, model card, laporan
- 📦 **[Rilis v0.12.0](releases/v0.12.0/README.md)** — arsip Ask JSON
- 📦 **[Rilis v0.11.0](releases/v0.11.0/README.md)** — arsip Explain JSON
- 📦 **[Rilis v0.10.0](releases/v0.10.0/README.md)** — arsip Eval JSON
- 📦 **[Rilis v0.9.0](releases/v0.9.0/README.md)** — arsip Eval Opt-in
- 📦 **[Rilis v0.8.0](releases/v0.8.0/README.md)** — arsip HTTP Explain + Image Opt-in
- 📦 **[Rilis v0.7.0](releases/v0.7.0/README.md)** — arsip Batch JSONL + Explain
- 📦 **[Rilis v0.6.0](releases/v0.6.0/README.md)** — arsip Explain + Benchmarks
- 📦 **[Rilis v0.5.0](releases/v0.5.0/README.md)** — arsip Fuzzy + Synonyms Opt-in
- 📦 **[Rilis v0.4.0](releases/v0.4.0/README.md)** — arsip Fuzzy Opt-in (koreksi typo)
- 📦 **[Rilis v0.3.0](releases/v0.3.0/README.md)** — arsip Decimal Input & Real Data (masukan desimal, benchmark PDB)
- 📦 **[Rilis v0.2.0](releases/v0.2.0/README.md)** — arsip Fifteen Experts (15 expert, RB1W2, server)
- 📦 **[Rilis v0.1.0](releases/v0.1.0/README.md)** — arsip The Seed (6 expert)

| Benchmark RB1 (smoke) | Hasil |
|---|---|
| Hold-out dasar (`validation.txt`) | 12/12 — akurasi 1,0; coverage 1,0 |
| Validasi upgrade (`upgrade_validation.txt`) | 11/11 — akurasi 1,0; coverage 1,0 |
| Retensi setelah upgrade (`validation.txt`) | 12/12 — akurasi 1,0; coverage 1,0 |
| Negasi & instruksi campuran (T07/T08) | ditolak → `UNKNOWN` |
| Benchmark sintetis v0.2 | 12.000/12.000 benar; 4.400 tantangan (unknown/negasi/campuran/parafrase) → 0 false acceptance, 0 false rejection |
| Benchmark sintetis v0.3 | 12.000/12.000 dikenal benar; 10.000 unknown + 2.400 negasi + 2.000 campuran → 0 diterima; 2.400/2.400 parafrase benar; kalibrasi margin 1/2 accuracy 1,0 |
| Baseline dictionary (12 entri) | setara 100% pada semua set di atas |
| Expert v3 (15 expert) | validasi 19/19; `RB1W2` 15 expert round-trip byte-identik; teks 471 B → biner 135 B (T23) |
| Keluaran desimal | `--decimals N` (0–6) di ask/stream/core/serve + field JSON `decimals`; default integer tidak berubah (T24) |
| Masukan desimal | `1.5 2.5` dengan `--decimals N` (1–6); fixed-point skala `10^N`, batas `10^12/10^N` (T25) |
| Fuzzy opt-in | `--fuzzy` / `"fuzzy": true` mengoreksi typo (Levenshtein ≥ 0,75, tunggal); default tetap tertutup (T26) |
| Benchmark fuzzy v1 | 15/15 typo dikoreksi; 15/15 ditolak default; 10/10 negatif/konflik/sinonim/asing ditolak; 15/15 kanonik tetap benar |
| Sinonim opt-in | `--synonyms` / `"synonyms": true` memetakan 15 sinonim terkurasi + imbuhan; default tetap tertutup (T27) |
| Benchmark sinonim v1 | 15/15 sinonim dipetakan; 15/15 ditolak default; 12/12 imbuhan; 7/7 negatif ditolak; 15/15 kanonik tetap benar |
| Explain | `rb1 explain` menampilkan TOKEN/NORMALIZED/FEATURE, FEATURES, SCORES 15 expert, EXPERT/MARGIN/KNOWN (T28) |
| Explain JSON | `rb1 explain ... --json` mengeluarkan satu objek JSON: `tokens`, `features`, `scores`, `expert`, `margin`, `known`; identik dengan body HTTP `/v1/explain` (T34) |
| Ask JSON | `rb1 ask ... --json` mengeluarkan satu objek JSON: `answer`, `sentence`, `expert`, `result`, `margin`, `known`; identik dengan baris `rb1 batch` (T35) |
| Audit hasil (INSIGHTS P1) | `rb1 ask <model> <instruksi> <angka> --expect <nilai>` — baris biasa + `AUDIT=COCOK`/`AUDIT=BEDA`, exit 0/1; JSON menambah `expect` + `match`; normalisasi numerik (`15` = `15.0` = `+015`), desimal & negatif; `UNKNOWN` → BEDA exit 1 (T102) |
| Angka dari berkas (INSIGHTS P2) | `rb1 ask <model> <instruksi> --from-file <path>` — baca deretan angka dari berkas teks/CSV (pemisah spasi/koma/titik koma/baris, komentar `#`, baris kosong diabaikan); kompatibel `--decimals`, `--expect`, `--json`; galat jelas untuk berkas hilang/kosong/token invalid (T103) |
| Audit batch (INSIGHTS P4) | `rb1 batch <model> --expect` (baris `instruksi \| angka \| harapan`) atau `--expect-file <path>` — JSONL per baris + field `expect`/`match`, ringkasan stderr `BATCH_AUDIT total=N cocok=X beda=Y`, exit 0/1; mendukung `--decimals`, `--round`, `--fuzzy`, `--synonyms`; baris error dihitung beda (T105) |
| Fakta vault dari berkas (INSIGHTS P17) | `rb1 vault record <vault.idx> <facts.txt> --from-file <path> [--json]` membaca fakta batch `instruksi \| angka` dari berkas (komentar `#` dan baris kosong dilewati, CRLF didukung); validasi atomik tetap; keluaran teks/JSONL sama dengan `--batch`; berkas kosong → exit 0; galat `Missing from-file path`, `Cannot open from-file: <path>`, `Cannot combine --batch with --from-file` (T118) |
| Input batch dari berkas (INSIGHTS P15) | `rb1 batch <model> [--from-file <path>] …` membaca baris input (`instruksi \| angka`, atau `instruksi \| angka \| harapan` dengan `--expect`) dari berkas; stdin tidak dibaca; kompatibel `--allow-beda`, `--csv`, `--csv --out`, `--decimals`, `--round`, `--fuzzy`, `--synonyms`; berkas kosong → exit 0; galat `Missing from-file path`, `Cannot open from-file: <path>`, `Cannot combine --from-file with --expect-file` (T116) |
| Toleransi beda batch (INSIGHTS P14) | `rb1 batch … --allow-beda N` (dengan `--expect`/`--expect-file`) — exit 0 bila `beda <= N`, exit 1 bila `beda > N` (default 0); ringkasan `BATCH_AUDIT`/`BATCH_AUDIT_JSON` tidak berubah; tanpa audit ditolak `--allow-beda requires --expect or --expect-file`; galat `Missing allow-beda value`, `Invalid allow-beda (0..1000000)` (T115) |
| Mode pembulatan (INSIGHTS P3) | `rb1 ask … --round half-up\|half-even\|trunc` — `half-up` default (perilaku lama), `half-even` (banker's), `trunc` (ke nol); berlaku di MEAN/MEDIAN, PRODUCT/SQUARE_SUM (desimal), PERCENT; konsisten di `--expect`, `--json`, `--sentence`, `--from-file` (T104) |
| Batch JSONL | `rb1 batch` membaca `instruksi \| nilai` dari stdin dan menulis JSONL; mendukung `--decimals`, `--fuzzy`, `--synonyms` (T29) |
| HTTP explain | `POST /v1/explain` mengembalikan `tokens`, `features`, `scores` 15 expert, `expert`, `margin`, `known`; mendukung `fuzzy`/`synonyms` per request (T30) |
| HTTP version | `GET /v1/version` mengembalikan `version`, `profiles`, `experts`, `runtime`; mengikuti aturan `--api-key` (T37) |
| Version JSON | `rb1 version --json` mengeluarkan objek yang sama dengan `GET /v1/version`; opsi tak dikenal ditolak (T41) |
| HTTP keep-alive | `rb1 serve` mempertahankan koneksi HTTP/1.1 bila `Connection: keep-alive`; HTTP/1.0 dan SSE tetap `close` (T42) |
| Benchmark keep-alive | keep-alive 104.926,92 req/s vs koneksi baru 40.362,36 req/s (2,60x) untuk `GET /v1/version`, 2000 request best of 3 (T43) |
| Batas keep-alive | `serve --idle-timeout N` (1–3600 dtk, default 30) dan `--max-requests N` (default 100) membatasi koneksi persistent; nilai di luar rentang ditolak (T44) |
| Header observability | `X-Request-Id` diteruskan dari client bila valid (≤64 karakter) atau dibuat `rb1-<n>`; `Keep-Alive: timeout=…, max=…` dikirim saat koneksi dipakai ulang (T45) |
| Log request | `serve` menulis `REQUEST id=… method=… path=… status=… duration_ms=…` ke stderr untuk setiap request yang selesai (T46) |
| Opsi `--quiet` | `serve --quiet` mematikan baris log `REQUEST …`; header `X-Request-Id`/`Keep-Alive` dan stdout `LISTENING` tidak berubah (T48) |
| Opsi `--log-file` | `serve --log-file PATH` menulis baris `REQUEST …` ke berkas (append); `--quiet` tetap mematikan log; path tak terbuka ditolak (T49) |
| Biaya logging | `--quiet` 67.372,48 req/s vs `--log-file` 66.767,98 (-0,9%) vs stderr default 67.004,73 (-0,5%), 2.000 request best of 3 (T50) |
| Format log | `serve --log-format text|json` — `json` menulis `{"id","method","path","status","duration_ms"}` per baris; nilai lain ditolak (T51) |
| Benchmark stats | `/v1/stats` 60.415,02 req/s vs `/v1/version` 59.105,56 req/s (1,02x), 2.000 request best of 3 pada biner yang sama (T54) |
| Vault HTTP | `serve --vault vault.idx` + `GET /v1/vault` mengembalikan objek yang sama dengan `rb1 vault --json`; tanpa `--vault` 404 (T70) |
| Vault relatif (RB2) | `rb1 vault <vault.idx> [--json]` memvalidasi indeks vault (`VERSION 1`, `BASE`, `LINK`) dan melaporkan `VAULT_BASE`/`VAULT_LINKS`/`VAULT_TOTAL_BYTES` (T69) |
| Vault add (RB2 B3) | `rb1 vault add <vault.idx> <model> <EXPERT> [--json]` menambah `LINK` (path relatif di dalam vault, ukuran nyata, validasi `Router::load`, tulis atomik); BASE/duplikat/berkas luar vault ditolak (T71) |
| Vault derive (RB2 B3) | `rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]` menguatkan model BASE dengan fakta turunan, menyimpan model turunan ke vault sebagai LINK (deterministik, round-trip, evaluasi wajib 100%) (T72) |
| Benchmark vault RB2 | `scripts/benchmark_rb2_vault.sh` — penguatan data 6/11 → 11/11 pada fakta turunan, retensi 12/12, vault 631 B + indeks 49 B, derivasi deterministik (T73) |
| Benchmark lintas sumber RB2 | `scripts/benchmark_rb2_crosssource.sh` — 447/447 tugas dari 5 sumber data nyata (agregat repo + World Bank `SP.POP.TOTL`, `NY.GDP.PCAP.CD` integer/2 desimal, `SP.URB.TOTL`) (T77) |
| Vault ask (RB2 B3) | `rb1 vault ask <vault.idx> <instruction> <numbers> [--json] [--decimals N] [--fuzzy] [--synonyms]` menjawab lintas `BASE` + `LINK` (margin tertinggi, seri ke berkas lebih awal), melaporkan `SOURCE=<path>` (T74) |
| Vault ask --from-file (INSIGHTS P13) | `rb1 vault ask <vault.idx> <instruction> [<numbers> \| --from-file <path>]` membaca angka dari berkas teks/CSV (pemisah spasi/tab/koma/titik koma, komentar `#`), kompatibel `--decimals`/`--round`/`--expect`/`--json`/`--record`; galat `Missing from-file path`, `Cannot combine numbers argument with --from-file`, `Cannot open numbers file: <path>`, `Empty numbers file: <path>` (T114) |
| Vault ask HTTP (RB2 B3) | `POST /v1/vault/ask` (`{"prompt":"instruksi | angka"}`) mengembalikan objek sama dengan `rb1 vault ask --json`; tanpa `--vault` 404, vault rusak 500, body invalid 400; OpenAPI 13 path (T75) |
| Vault record (RB2 B3) | `rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]` merekam fakta turunan (`instruksi | angka | hasil`) ke dataset di dalam vault; idempoten, tolak instruksi asing/konflik, tulis atomik; bisa dipakai `vault derive` (T76) |
| Vault record batch (RB2 B3) | `rb1 vault record <vault.idx> <facts.txt> --batch [--json]` membaca `instruksi | angka` dari stdin; semua baris divalidasi dulu (satu gagal → seluruh batch ditolak), JSONL per fakta, tulis sekali secara atomik (T78) |
| Vault record HTTP (RB2 B3) | `POST /v1/vault/record` (`{"facts_file":"facts.txt","facts":[{"instruction":…,"numbers":…}]}`) merekam fakta batch lewat HTTP dengan validasi atomik yang sama; 404 tanpa `--vault`, 400 invalid/konflik/di luar vault, 500 vault rusak; OpenAPI 14 path (T79) |
| Vault serve record (RB2 B3) | `rb1 serve … --vault <vault.idx> --record-facts <facts.txt>` merekam otomatis setiap jawaban `POST /v1/vault/ask` yang `known=true` ke berkas fakta (validasi + tulis atomik sama); UNKNOWN/desimal tidak terekam; `--record-facts` tanpa `--vault` ditolak (T80) |
| Benchmark lintas sumber v2 (RB2 B2) | Dataset baru World Bank `SP.RUR.TOTL` (`data/worldbank_rural_population_2019_2023.txt`, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_rural_tasks.sh` (110 tugas) + `scripts/benchmark_rb2_crosssource_v2.sh` → **557/557** tugas dari 6 sumber data nyata (T81) |
| Benchmark harapan hidup & lintas sumber v3 (RB2 B2) | Dataset World Bank `SP.DYN.LE00.IN` 1 desimal (`data/worldbank_life_expectancy_2019_2023.txt`, 10 negara × 5 tahun) + `scripts/benchmark_worldbank_life_decimal_tasks.sh` (110 tugas, `--decimals 1`) + `scripts/benchmark_rb2_crosssource_v3.sh` → **667/667** tugas dari 7 sumber data nyata (T83) |
| Audit validasi RB2 | `scripts/audit_validation.sh` menjalankan ctest + benchmark lintas sumber v17 + ukuran artefak B4 + checksum rilis + drift OpenAPI → `RB2_AUDIT_OK` dan laporan `reports/RB2_AUDIT_V1.md`; T79/T80 membersihkan proses server di trap (T84) |
| Benchmark lintas sumber v21 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v21.sh` — 25 sumber data nyata (repo + 24 indikator World Bank termasuk `SH.DYN.MORT` kematian balita 1 desimal), **2647/2647 tugas**; audit validasi memakai v21 (T127) |
| Benchmark lintas sumber v22 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v22.sh` — 26 sumber data nyata (repo + 25 indikator World Bank termasuk `SP.POP.65UP.TO.ZS` populasi usia 65+ 1 desimal), **2757/2757 tugas**; audit validasi memakai v22 (T129) |
| Benchmark lintas sumber v23 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v23.sh` — 27 sumber data nyata (repo + 26 indikator World Bank termasuk `EN.ATM.PM25.MC.M3` PM2.5 1 desimal), **2867/2867 tugas**; audit validasi memakai v23 (T130) |
| Benchmark lintas sumber v24 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v24.sh` — 28 sumber data nyata (repo + 27 indikator World Bank termasuk `SP.DYN.IMRT.IN` kematian bayi 1 desimal), **2977/2977 tugas**; audit validasi memakai v24 (T135) |
| Benchmark lintas sumber v25 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v25.sh` — 29 sumber data nyata (repo + 28 indikator World Bank termasuk `SP.DYN.CBRT.IN` tingkat kelahiran kasar 1 desimal), **3087/3087 tugas**; audit validasi memakai v25 (T136) |
| Benchmark lintas sumber v26 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v26.sh` — 30 sumber data nyata (repo + 29 indikator World Bank termasuk `SP.POP.0014.TO.ZS` populasi usia 0-14 tahun 2 desimal), **3197/3197 tugas**; audit validasi memakai v26 (T138) |
| Benchmark lintas sumber v27 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v27.sh` — 31 sumber data nyata (repo + 30 indikator World Bank termasuk `SH.XPD.OOPC.CH.ZS` pengeluaran kesehatan out-of-pocket 2 desimal), **3307/3307 tugas**; audit validasi memakai v27 (T139) |
| Benchmark lintas sumber v28 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v28.sh` — 32 sumber data nyata (repo + 31 indikator World Bank termasuk `SP.DYN.LE00.FE.IN` harapan hidup perempuan 2 desimal), **3417/3417 tugas**; audit validasi memakai v28 (T141) |
| Benchmark lintas sumber v29 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v29.sh` — 33 sumber data nyata (repo + 32 indikator World Bank termasuk `SP.DYN.LE00.MA.IN` harapan hidup laki-laki 2 desimal), **3527/3527 tugas**; audit validasi memakai v29 (T142) |
| Benchmark lintas sumber v30 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v30.sh` — 34 sumber data nyata (repo + 33 indikator World Bank termasuk `AG.LND.FRST.ZS` tutupan hutan 2 desimal), **3637/3637 tugas**; audit validasi memakai v30 (T143) |
| Benchmark lintas sumber v31 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v31.sh` — 35 sumber data nyata (repo + 34 indikator World Bank termasuk `SP.DYN.CDRT.IN` tingkat kematian kasar 1 desimal), **3747/3747 tugas**; audit validasi memakai v31 (T144) |
| Baseline efisiensi (T0 red-bean tiny model) | `scripts/benchmark_efficiency_baseline.sh` → `reports/EFFICIENCY_BASELINE_V1.md`: artefak 823.489 B (biner build lokal GCC 14.2.0), model 606 B, latih 2 epoch CPU, lintas sumber v23 2867/2867 → 121,43 poin/MB artefak; metrik kemampuan/byte, /FLOP (ESTIMASI), /dolar (T131); dengan biner arsip CI v0.86.0 588.256 B → total 945.417 B (2,73% plafon 33 MB) — lihat `reports/TINY_MODEL_BUDGET_V1.md`; rencana di `docs/INSIGHTS-AI.md` |
| Anggaran artefak ≤1 MB (T1) | `scripts/benchmark_tiny_model_budget.sh` → `reports/TINY_MODEL_BUDGET_V1.md`: build lokal GCC 14.2.0 biner Linux 466.328 B (strip `-s`, -10,7% dari 521.952 B) → total 836.166 B (34 dataset, headroom 163.834 B); biner arsip v0.90.0 588.256 B → total 958.094 B (95,81% anggaran, 2,77% plafon 33 MB, headroom 41.906 B, tetap LULUS); mode `ARCHIVE_RB1` membandingkan keduanya; gagal bila melewati anggaran (T132) |
| Prototipe Distilasi Output Reasoning (T4) | `scripts/benchmark_reasoning_distillation.sh` → `reports/REASONING_DISTILLATION_V1.md`: guru SIMULASI (bank T3) menghasilkan output reasoning untuk 14 tugas token-disjoint; siswa RB1 dilatih ringan 2 epoch CPU (28 baris latih + 14 validasi): base 4/14 → siswa 14/14 = bank 14/14 (recovery 1,00; model siswa 565 B vs bank 863 B); hold-out 15 parafrase: base 1/15, siswa 1/15, bank 0/15; catatan batas siswa dilatih dari nol (T137) |
| Benchmark pemulihan perilaku & refresh (T5) | `scripts/benchmark_behavior_recovery.sh` → `reports/BEHAVIOR_RECOVERY_V1.md`: tiga prototipe (T3/T2/T4) pada biner yang sama; rata-rata rasio pemulihan (siswa/target) **1,00**; total waktu refresh (latih/refresh + evaluasi, wall-clock) ≈8 dtk, target <1 hari LULUS; biaya ASUMSI $0 (CPU lokal, tanpa API); catatan hold-out T4 (base 1/15, siswa 1/15, bank 0/15) (T140) |
| Prototipe kurasi data textbook (T2) | `scripts/benchmark_textbook_curation.sh` → `reports/TEXTBOOK_CURATION_V1.md`: guru RB1 kanonik melabeli 90 baris latih (15 expert × 3 varian × 2 set angka) + 19 validasi; hold-out 15 parafrase baru: base 1/15 (6,7%) → siswa terkurasi 15/15 (100,0%), gain +93,3 poin persen, latih 2 epoch CPU (T134) |
| Prototipe Artifact Distillation (T3) | `scripts/artifact_bank_v1.txt` (22 entri frasa → instruksi kanonik → expert, SIMULASI guru) + `scripts/benchmark_artifact_distillation.sh` → `reports/ARTIFACT_DISTILLATION_V1.md`: base 4/20 (20,0%) → dengan bank 20/20 (100,0%), recovery 1,00, gradient update 0 (T133) |
| Dataset PM2.5 polusi udara World Bank (RB2 B2) | `data/worldbank_pm25_air_pollution_2019_2023.txt` — indikator `EN.ATM.PM25.MC.M3` (PM2.5 air pollution, mean annual exposure, µg/m³) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16, 7,0–70,6) + `scripts/benchmark_worldbank_pm25_tasks.sh` 110/110 tugas (P34 gelombang 23) |
| Dataset kematian bayi World Bank (RB2 B2) | `data/worldbank_infant_mortality_2019_2023.txt` — indikator `SP.DYN.IMRT.IN` (Mortality rate, infant per 1,000 live births) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16, 1,8–70,2) + `scripts/benchmark_worldbank_infant_mortality_tasks.sh` 110/110 tugas (P35 gelombang 24) |
| Dataset tingkat kelahiran kasar World Bank (RB2 B2) | `data/worldbank_crude_birth_rate_2019_2023.txt` — indikator `SP.DYN.CBRT.IN` (Birth rate, crude per 1,000 people) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16, 6,0–34,7) + `scripts/benchmark_worldbank_crude_birth_rate_tasks.sh` 110/110 tugas (P36 gelombang 25) |
| Dataset populasi usia 0-14 tahun World Bank (RB2 B2) | `data/worldbank_population_0_14_2019_2023_2dp.txt` — indikator `SP.POP.0014.TO.ZS` (Population ages 0-14, % of total population) 10 negara × 5 tahun (50 baris, 2 desimal, lastupdated 2026-12-16, 11,65–43,23) + `scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh` 110/110 tugas (P43 gelombang 26) |
| Dataset pengeluaran kesehatan out-of-pocket World Bank (RB2 B2) | `data/worldbank_oop_health_2019_2023_2dp.txt` — indikator `SH.XPD.OOPC.CH.ZS` (Out-of-pocket expenditure, % of current health expenditure) 10 negara × 5 tahun (50 baris, 2 desimal, lastupdated 2026-12-16, 9,17–76,24) + `scripts/benchmark_worldbank_oop_health_decimal_tasks.sh` 110/110 tugas (P44 gelombang 27) |
| Dataset harapan hidup perempuan World Bank (RB2 B2) | `data/worldbank_life_expectancy_female_2019_2023_2dp.txt` — indikator `SP.DYN.LE00.FE.IN` (Life expectancy at birth, female, years) 10 negara × 5 tahun (50 baris, 2 desimal, lastupdated 2026-12-16, 53,24–87,71) + `scripts/benchmark_worldbank_life_female_decimal_tasks.sh` 110/110 tugas (P47 gelombang 28) |
| Dataset harapan hidup laki-laki World Bank (RB2 B2) | `data/worldbank_life_expectancy_male_2019_2023_2dp.txt` — indikator `SP.DYN.LE00.MA.IN` (Life expectancy at birth, male, years) 10 negara × 5 tahun (50 baris, 2 desimal, lastupdated 2026-12-16, 52,71–81,56) + `scripts/benchmark_worldbank_life_male_decimal_tasks.sh` 110/110 tugas (P48 gelombang 29) |
| Dataset tutupan hutan World Bank (RB2 B2) | `data/worldbank_forest_cover_2019_2023_2dp.txt` — indikator `AG.LND.FRST.ZS` (Forest area, % of land area) 10 negara × 5 tahun (50 baris, 2 desimal, lastupdated 2026-12-16, 13,24–68,38) + `scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh` 110/110 tugas (P50 gelombang 30) |
| Dataset populasi usia 65+ World Bank (RB2 B2) | `data/worldbank_population_65plus_2019_2023.txt` — indikator `SP.POP.65UP.TO.ZS` (population ages 65 and above, % of total population) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16, 3,0–29,6) + `scripts/benchmark_worldbank_pop65_tasks.sh` 110/110 tugas (P32 gelombang 22) |
| Dataset kematian balita World Bank (RB2 B2) | `data/worldbank_under5_mortality_2019_2023.txt` — indikator `SH.DYN.MORT` (mortality rate under-5 per 1,000 live births) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16, 2,4–117,6) + `scripts/benchmark_worldbank_under5_mortality_tasks.sh` 110/110 tugas (P31 gelombang 21) |
| Benchmark lintas sumber v20 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v20.sh` — 24 sumber data nyata (repo + 23 indikator World Bank termasuk `AG.LND.AGRI.ZS` lahan pertanian 2 desimal), **2537/2537 tugas**; audit validasi memakai v20 (T126) |
| Dataset lahan pertanian World Bank 2 desimal (RB2 B2) | `data/worldbank_agri_land_2019_2023_2dp.txt` — indikator `AG.LND.AGRI.ZS` (agricultural land % of land area) 10 negara × 5 tahun (50 baris, 2 desimal, lastupdated 2026-12-16, 12,64–77,08) + `scripts/benchmark_worldbank_agri_land_decimal_tasks.sh` 110/110 tugas (P30 gelombang 20) |
| Benchmark lintas sumber v19 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v19.sh` — 23 sumber data nyata (repo + 22 indikator World Bank termasuk `IT.NET.BBND.P2` broadband tetap 2 desimal), **2427/2427 tugas**; audit validasi memakai v19 (T124) |
| Benchmark lintas sumber v18 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v18.sh` — 22 sumber data nyata (repo + 21 indikator World Bank termasuk `SP.DYN.TFRT.IN` tingkat fertilitas 1 desimal), **2317/2317 tugas**; audit validasi memakai v18 (T123) |
| Benchmark lintas sumber v17 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v17.sh` — 21 sumber data nyata (repo + 20 indikator World Bank termasuk `EG.USE.PCAP.KG.OE` penggunaan energi 1 desimal), **2207/2207 tugas**; audit validasi memakai v17 (T122) |
| Benchmark lintas sumber v16 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v16.sh` — 20 sumber data nyata (repo + 19 indikator World Bank termasuk `IT.CEL.SETS.P2` langganan seluler 1 desimal), **2097/2097 tugas**; audit validasi memakai v16 (T121) |
| Benchmark lintas sumber v15 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v15.sh` — 19 sumber data nyata (repo + 18 indikator World Bank termasuk `NY.GDP.MKTP.KD.ZG` pertumbuhan PDB 1 desimal), **1987/1987 tugas**; audit validasi memakai v15 (T120) |
| Dataset pertumbuhan PDB World Bank (RB2 B2) | `data/worldbank_gdp_growth_2019_2023.txt` — indikator `NY.GDP.MKTP.KD.ZG` (GDP growth annual %) 10 negara × 5 tahun (50 baris, 1 desimal, 11 negatif, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_gdp_growth_tasks.sh` 110/110 tugas (T120) |
| Benchmark lintas sumber v14 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v14.sh` — 18 sumber data nyata (repo + 17 indikator World Bank termasuk `SH.XPD.CHEX.GD.ZS` belanja kesehatan 1 desimal), **1877/1877 tugas** (T119) |
| Dataset broadband tetap World Bank 2 desimal (RB2 B2) | `data/worldbank_broadband_2019_2023_2dp.txt` — indikator `IT.NET.BBND.P2` (fixed broadband subscriptions per 100 people) 10 negara × 5 tahun (50 baris, 2 desimal, lastupdated 2026-12-16, 0,03–48,67) + `scripts/benchmark_worldbank_broadband_decimal_tasks.sh` 110/110 tugas (P29 gelombang 19) |
| Dataset tingkat fertilitas World Bank (RB2 B2) | `data/worldbank_fertility_2019_2023.txt` — indikator `SP.DYN.TFRT.IN` (fertility rate, births per woman) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_fertility_tasks.sh` 110/110 tugas (P26 gelombang 18) |
| Dataset penggunaan energi World Bank (RB2 B2) | `data/worldbank_energy_use_2019_2023.txt` — indikator `EG.USE.PCAP.KG.OE` (energy use kg of oil equivalent per capita) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_energy_use_tasks.sh` 110/110 tugas (T122) |
| Dataset langganan seluler World Bank (RB2 B2) | `data/worldbank_mobile_2019_2023.txt` — indikator `IT.CEL.SETS.P2` (mobile cellular subscriptions per 100 people) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_mobile_tasks.sh` 110/110 tugas (T121) |
| Dataset belanja kesehatan World Bank (RB2 B2) | `data/worldbank_health_2019_2023.txt` — indikator `SH.XPD.CHEX.GD.ZS` (current health expenditure % of GDP) 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_health_tasks.sh` 110/110 tugas (T119) |
| Benchmark lintas sumber v13 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v13.sh` — 17 sumber data nyata (repo + 16 indikator World Bank termasuk `FP.CPI.TOTL.ZG` inflasi 1 desimal), **1767/1767 tugas** (T117) |
| Dataset inflasi World Bank (RB2 B2) | `data/worldbank_inflation_2019_2023.txt` — indikator `FP.CPI.TOTL.ZG` 10 negara × 5 tahun (50 baris, 1 desimal termasuk nilai negatif, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_inflation_tasks.sh` 110/110 tugas (T117) |
| Benchmark lintas sumber v12 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v12.sh` — 16 sumber data nyata (repo + 15 indikator World Bank termasuk `AG.LND.FRST.K2` luas hutan 1 desimal), **1657/1657 tugas**; audit validasi memakai v12 (T113) |
| Dataset luas hutan World Bank (RB2 B2) | `data/worldbank_forest_2019_2023.txt` — indikator `AG.LND.FRST.K2` 10 negara × 5 tahun (50 baris, 1 desimal, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_forest_tasks.sh` 110/110 tugas (T113) |
| Benchmark lintas sumber v11 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v11.sh` — 15 sumber data nyata (repo + 14 indikator World Bank termasuk `EG.ELC.ACCS.ZS` 1 desimal), **1547/1547 tugas**; audit validasi memakai v11 (T106) |
| Benchmark lintas sumber v10 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v10.sh` — 14 sumber data nyata (repo + 13 indikator World Bank termasuk `EN.GHG.CO2.PC.CE.AR5` 1 desimal), **1437/1437 tugas**; audit validasi memakai v10 (T101) |
| Benchmark lintas sumber v9 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v9.sh` — 13 sumber data nyata (repo + 12 indikator World Bank termasuk `IT.NET.USER.ZS` 1 desimal), **1327/1327 tugas**; audit validasi memakai v9 (T100) |
| Benchmark lintas sumber v8 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v8.sh` — 12 sumber data nyata (repo + 11 indikator World Bank termasuk `SL.TLF.CACT.MA.ZS` 1 desimal), **1217/1217 tugas**; audit validasi memakai v8 (T99) |
| Benchmark lintas sumber v7 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v7.sh` — 11 sumber data nyata (repo + 10 indikator World Bank termasuk `SL.UEM.1524.ZS` 2 desimal), **1107/1107 tugas**; audit validasi memakai v7 (T98) |
| Path relatif berkas fakta vault (RB2 B3) | `record_vault_facts` menormalkan path relatif terhadap direktori vault — `rb1 vault ask … --record rekam.txt` dan `rb1 vault record … rekam.txt …` bekerja dengan cwd = direktori vault; path luar vault tetap ditolak; `start_server()` semua tes server truncate `server.out` + cek `kill -0` (OPE-8) (T97) |
| Benchmark lintas sumber v6 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v6.sh` — 10 sumber data nyata (repo + 9 indikator World Bank termasuk `SL.TLF.CACT.FE.ZS` 1 desimal), **997/997 tugas**; audit validasi memakai v6 (T96) |
| Benchmark lintas sumber v5 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v5.sh` — 9 sumber data nyata (repo + 8 indikator World Bank termasuk `SL.TLF.CACT.ZS` 1 desimal), **887/887 tugas**; audit validasi memakai v5 (T95) |
| Kesiapan RB1/RB2 v2 | `reports/RB1_READINESS_V2.md` — bukti terkini (T07–T94, 777/777 dari 8 sumber, artefak 772.326 B / 2,23%, 48 rilis terchecksum, OpenAPI 16 path) + klaim vs bukti + rekomendasi menutup RB1/RB2 dan membuka Red Bean 2 |
| Benchmark lintas sumber v4 (RB2 B2) | `scripts/benchmark_rb2_crosssource_v4.sh` — 8 sumber data nyata (repo + 7 indikator World Bank termasuk `SL.UEM.TOTL.ZS` 2 desimal), **777/777 tugas**; audit validasi memakai v4 (T94) |
| Vault compact HTTP (RB2 B3) | `POST /v1/vault/compact` (`file`, `check`, `out`) menjalankan deduplikasi yang sama dengan `rb1 vault compact`; respons JSON `{file,before,after,removed[,source][,check]}`; berkas tidak ada 404, dataset invalid/path luar 400 (T93) |
| Vault ask record HTTP (RB2 B3) | `POST /v1/vault/ask` menerima field opsional `record_facts` per permintaan untuk merekam jawaban `known` ke berkas fakta di dalam vault (menimpa `--record-facts` global; kegagalan rekam tidak mengubah jawaban); `UNKNOWN` tidak merekam (T92) |
| Vault ask --record (RB2 B3) | `rb1 vault ask … --record <facts.txt> [--json]` merekam otomatis jawaban `known` ke berkas fakta di dalam vault (validasi + tulis atomik sama dengan `vault record`); `UNKNOWN` tidak merekam; `--record`+`--decimals` ditolak (T91) |
| Vault record HTTP client errors (RB2 B3) | `POST /v1/vault/record` menjawab **400** untuk isi fakta invalid dari klien (angka bukan bilangan, desimal tanpa `--decimals`, di luar rentang, batch campuran) secara atomik tanpa menulis berkas; vault rusak tetap 500 (T90) |
| Checkpoint bulanan RB2 | `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md` — validasi akhir bulan: T07–T89 LULUS, ctest 1/1, 667/667, artefak 761.397 B (2,20%), checksum 42 rilis, 0 warning, biner 477.232 B |
| Vault facts (RB2 B3) | `rb1 vault facts <vault.idx> <facts.txt> [--json]` memvalidasi dataset fakta terhadap jawaban vault: status `OK`/`CONFLICT`/`UNKNOWN`/`INVALID` per baris, ringkasan `FACTS total=… valid=… invalid=…`, exit 1 bila ada yang tidak valid (T85) |
| Vault facts HTTP (RB2 B3) | `GET /v1/vault/facts?file=<facts.txt>` mengembalikan JSON yang sama dengan `rb1 vault facts --json`; tanpa `--vault` 404, tanpa `file` 400, berkas hilang 404, di luar vault 400, vault rusak 500; OpenAPI 15 path (T86) |
| Vault compact (RB2 B3) | `rb1 vault compact <vault.idx> <facts.txt> [--json]` memvalidasi lalu menghapus duplikat fakta (komentar dipertahankan, tulis atomik bila ada yang dihapus); `COMPACT … before=… after=… removed=…`; tolak dataset tidak valid tanpa mengubah berkas (T87) |
| Vault compact --check (RB2 B3) | `rb1 vault compact … --check [--json]` melaporkan duplikat tanpa menulis berkas (`CHECK file=… before=… after=… removed=…` / JSON `"check":true`); dataset tidak valid tetap ditolak (T88) |
| Vault compact --out (RB2 B3) | `rb1 vault compact … --out <keluaran.txt> [--json]` menulis hasil deduplikasi ke berkas lain di dalam vault tanpa mengubah sumber (selalu ditulis bila valid, termasuk `removed=0`); `--check`+`--out` ditolak; `COMPACT file=… source=… before=… after=… removed=…` (T89) |
| Ukuran artefak B4 (RB2) | `scripts/benchmark_artifact_size.sh` mengukur total paket (biner + model + data + source + vault contoh) terhadap plafon 33 MB → **836.166 B (2,42%)** dengan biner lokal GCC 14.2.0, 34 dataset World Bank; dengan biner arsip v0.90.0 588.256 B → 958.094 B (2,77%); gagal bila melewati plafon (T82); anggaran ≤1 MB (T132) |
| Cek checksum rilis | `scripts/check_release_checksums.sh` memverifikasi `SHA256SUMS` di semua `releases/v*/` (36 direktori) dan dipanggil T82; rilis v0.1.0 diperbaiki (T82) |
| Pemeriksa OpenAPI | `scripts/check_openapi.py` memastikan daftar path OpenAPI sama dengan rute di `src/main.cpp` dan versinya sinkron dengan `CMakeLists.txt` (T68) |
| Alias CLI | `rb1 --version`/`-v` mencetak baris versi, `rb1 --help`/`-h` mencetak usage; alias hanya untuk tanpa argumen tambahan (T66) |
| Train JSON | `rb1 train … --json` dan `rb1 upgrade … --json` mengeluarkan `upgrading`, `epochs`, `discovered`, `evaluation` (plus `baseline`), `output`, `features`, `nonzero_weights` (T63) |
| Pack force | `rb1 pack`/`unpack` menerima `--force` untuk menimpa berkas keluaran; tanpa itu tetap menolak menimpa (T67) |
| Pack JSON | `rb1 pack <in.rbn> <out.rbn1> --json` dan `rb1 unpack <in.rbn1> <out.rbn> --json` mengeluarkan `packed`/`unpacked`, `profile`, `bytes`; opsi lain ditolak (T60) |
| Core JSON | `rb1 core <EXPERT> <numbers> --json` mengeluarkan `expert`, `result` (string), `decimals`; opsi lain ditolak (T59) |
| Parse JSON | `rb1 parse <dataset.txt> --json` menulis JSONL per record: `record`, `tokens`, `image`, `values`, `rows`, `expected`, `label`; opsi lain ditolak (T58) |
| Fuzz JSON | `rb1 fuzz <file.rbn> --json` mengeluarkan `ok`, `mutations`, `accepted`, `rejected`; opsi lain ditolak (T57) |
| Bench JSON | `rb1 bench <model.rbn> [iterations] [--json]` mengeluarkan `uses_popcount`, `queries`, `iterations`, `instr_*_ns`, `instr_speedup`, `core_*_ns`, `core_speedup`, `scores_identical`, `predictions_identical` (T56) |
| LUT JSON | `rb1 lut <model.rbn> --json` mengeluarkan `features`, `states`, `known`, `unknown`, `per_expert`, `table_bytes`, `lut6_table`, `equivalent`; opsi lain ditolak (T55) |
| Endpoint stats reset | `POST /v1/stats/reset` mengosongkan counter `/v1/stats` dan mengulang `uptime_seconds`; mengembalikan `{"reset":true}` (T62) |
| Benchmark ask | `POST /v1/ask` 60.994,87 req/s (0,0164 ms/request), prompt tetap `jumlahkan | 2 3 9`, 2.000 request best of 3 (T65) |
| Endpoint ask | `POST /v1/ask` dengan `{"prompt":"instruksi | angka"}` mengembalikan objek yang sama dengan `rb1 ask --json`; `fuzzy`/`synonyms`/`decimals` bisa ditimpa per request (T64) |
| Audit ask HTTP (INSIGHTS P6) | `POST /v1/ask` menerima field opsional `round` (`half-up\|half-even\|trunc`, default `half-up`) dan `expect` (angka); respons menambah `expect` dan `match`; `UNKNOWN` + `expect` → `match:false`; nilai invalid → 400; OpenAPI `/v1/ask` diperbarui (T107) |
| Audit batch CSV (INSIGHTS P7) | `rb1 batch <model> --csv` — header `instruksi,angka,harapan,hasil,status`; `OK`/`UNKNOWN` tanpa audit, `COCOK`/`BEDA` dengan `--expect`/`--expect-file`, `ERROR: <pesan>` untuk baris invalid; quoting RFC 4180; `BATCH_AUDIT` + exit 0/1 tetap (T108) |
| Gate & CI LTC (klaster red-bean) | Salinan LTC v0.2.1 di `ltc/` + `.github/workflows/ltc-acceptance.yml` (`bash ltc/tests/ci_acceptance.sh`, standalone tanpa sudo) + gate pre-commit `scripts/ltc_gate.py` (`process(zone="B", profile="red-bean")`, K3 berpola ditolak, freepi selalu ditolak `REDBEAN_FREEPI_FORBIDDEN`); panduan `docs/LTC_REDBEAN.md` (T109) |
| Audit vault HTTP (INSIGHTS P10) | `POST /v1/vault/ask` menerima field opsional `round` (`half-up\|half-even\|trunc`, default `half-up`) dan `expect` (angka); respons menambah `expect` dan `match`; `UNKNOWN` + `expect` → `known:false`/`match:false`; nilai invalid → 400; `source` berkas vault tetap dikembalikan; OpenAPI `/v1/vault/ask` diperbarui (T110) |
| Audit vault CLI (INSIGHTS P12) | `rb1 vault ask … --round half-up\|half-even\|trunc --expect <nilai>` — teks `AUDIT=COCOK`/`AUDIT=BEDA` + exit 0/1, `--json` menambah `expect`/`match` dengan `source` tetap; `UNKNOWN` + `--expect` → `AUDIT=BEDA` exit 1; `--record` + `--expect` tetap merekam fakta (T111) |
| Ringkasan audit JSON + CSV ke berkas (INSIGHTS P8/P11) | `BATCH_AUDIT_JSON {"total":N,"cocok":X,"beda":Y}` di stderr setiap audit `rb1 batch`; `rb1 batch --csv --out <path>` menulis CSV RFC 4180 ke berkas (stdout kosong, overwrite, `--out` tanpa `--csv` ditolak, galat path jelas) (T112) |
| Endpoint LUT | `GET /v1/lut` mengembalikan objek yang sama dengan `rb1 lut --json`; mengikuti aturan `--api-key` (T61) |
| Endpoint stats | `GET /v1/stats` mengembalikan `uptime_seconds`, `requests_total`, `requests_by_status`, `bytes_sent_total`, `keep_alive_connections` (T53) |
| Rotasi log | `serve --log-max-bytes N` (default 0 = mati) memutar berkas log ke `PATH.1..PATH.N`; `--log-keep N` (default 3) mengatur jumlah arsip (T52) |
| Benchmark observability | keep-alive 60.673,11 req/s vs koneksi baru 21.742,22 req/s (2,79x) dengan log request aktif, 2.000 request best of 3; baseline pra-observability 104.926,92 vs 40.362,36 (T47) |
| Image opt-in | `rb1 image ... [--fuzzy] [--synonyms]` untuk instruksi pada gambar PBM; default tetap tertutup (T31) |
| Image JSON | `rb1 image ... --json` mengeluarkan satu objek JSON: `answer`, `sentence`, `expert`, `result`, `margin`, `known`; identik dengan `rb1 ask --json` untuk nilai baris PBM (T36) |
| Eval opt-in | `rb1 eval ... [--fuzzy] [--synonyms]` untuk mengevaluasi dataset dengan mode opt-in; default tetap tertutup (T32) |
| Eval JSON | `rb1 eval ... --json` mengeluarkan satu objek JSON: `total`, `correct`, `incorrect`, `unknown`, `accuracy`, `coverage`, `fuzzy`, `synonyms` (T33) |
| Benchmark World Bank v2 | 110/110 tugas (10 negara × 11 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK) |
| Benchmark serve v2 | 300 req/endpoint: health 149,66 req/s (p50 0,26 ms), models 136,28 req/s, chat 159,15 req/s (p50 0,31 ms) |
| Benchmark PDB per kapita World Bank | 110/110 tugas (10 negara × 11 tugas, 2019–2023) |
| Benchmark PDB per kapita 2 desimal | 110/110 tugas dengan `--decimals 2` (tanpa pembulatan ke integer) |
| Ukuran biner / model | 466.328 B (Linux build lokal GCC 14.2.0, v0.86.0 2027-01-02, strip `-s`; biner arsip rilis CI v0.86.0 588.256 B; v0.85.0 521.952 B) / 111 KB (Windows, v0.1.0); 248 B base, 383 B upgraded; 471 B teks / 135 B `RB1W2` (15 expert) |
| Determinisme lintas platform | Windows = Linux byte-identik |

## Build dan uji

    bash scripts/verify.sh

Profil model: `RB1_ROUTER_LAB_V1` (teks), `RB1W1` (biner 1-bit per bobot; `rb1 pack <in.rbn> <out.rbn1>`,
`rb1 unpack <in.rbn1> <out.rbn>`; semua perintah `ask`/`eval`/`stream`/`inspect` menerima `.rbn1`),
dan `RBN3CORE` (vault RB3; `rb1 rbn <file>` memvalidasi dan mencetak manifest). Parser blok
tantangan/prompt: `rb1 parse <dataset.txt>`; fuzz deterministik: `rb1 fuzz <file.rbn>`;
skor popcount native & sintesis LUT6: `rb1 bench <model.rbn>` dan `rb1 lut <model.rbn>`;
server HTTP OpenAI-compatible minimal: `rb1 serve <model.rbn> [--port N]`.

Butuh CMake 3.20+, compiler C++20, dan bash (Linux; di Windows pakai WSL).

## Verifikasi

`bash scripts/verify.sh` menjalankan build, `ctest`, determinisme, `RB1W1`, PBM, upgrade, dan semua
tes penerimaan `tests/accept/T*.sh`. CI `.github/workflows/verify.yml` menjalankan perintah yang sama
di setiap push dan pull request.
Bila `TMPDIR` kosong dan `/tmp` hanya punya bebas < 1 GiB (misalnya tmpfs sempit di device), `verify.sh`
otomatis memakai `.rb1-verify-tmp` di samping repo dan membersihkannya saat selesai.

## Autoloop Instabox

Program perawatan otonom di mesin Instabox (`scripts/instabox-autoloop.sh`, dipasang dengan
`scripts/install-instabox-autoloop.sh`): tiap 15 menit menarik `main` bila bersih, menjalankan
`verify.sh`, benchmark fuzzy/sinonim, dan menulis status ke `/data/home/.capy/autoloop/`.
Bukan Capy automation; berjalan sebagai systemd user timer di Instabox.

## Berkas

- `src/main.cpp`: implementasi referensi baseline
- `data/`: data latih dan validasi
- `tests/accept/`: tes penerimaan
- `scripts/`: gerbang verifikasi, laporan, benchmark, eksperimen
- `source/`: naskah asal konsep (`masterprompt.md`, `comparement.md`) — jangan disunting
- `releases/`: artefak rilis open-weight (model `.rbn`, model card, laporan)
- `docs/research/`: program riset hidup — progres lintas generasi, analisis benchmark, referensi & daftar pustaka

## Rilis

- **Unreleased (P52)** — B2 gelombang 31 (tingkat kematian kasar `SP.DYN.CDRT.IN` 1 desimal, lintas sumber v31 35 sumber 3747/3747, 34 dataset) + INSIGHTS siklus 37; T144.
- **v0.90.0 (P51)** — B2 gelombang 28 (harapan hidup perempuan `SP.DYN.LE00.FE.IN` 2 desimal, lintas sumber v28 32 sumber 3417/3417, 31 dataset) + B2 gelombang 29 (harapan hidup laki-laki `SP.DYN.LE00.MA.IN` 2 desimal, lintas sumber v29 33 sumber 3527/3527, 32 dataset) + B2 gelombang 30 (tutupan hutan `AG.LND.FRST.ZS` 2 desimal, lintas sumber v30 34 sumber 3637/3637, 33 dataset) + INSIGHTS siklus 34–36; T141–T143. Catatan rilis: [releases/v0.90.0/README.md](releases/v0.90.0/README.md).
- **v0.89.0 (P46)** — B2 gelombang 26 (populasi usia 0-14 tahun `SP.POP.0014.TO.ZS` 2 desimal, lintas sumber v26 30 sumber 3197/3197, 29 dataset) + B2 gelombang 27 (pengeluaran kesehatan out-of-pocket `SH.XPD.OOPC.CH.ZS` 2 desimal, lintas sumber v27 31 sumber 3307/3307, 30 dataset) + T5 benchmark pemulihan perilaku & refresh (T3/T2/T4, recovery 1,00, refresh ≈8 dtk, biaya ASUMSI $0) + INSIGHTS siklus 32–33; T138–T140. Catatan rilis: [releases/v0.89.0/README.md](releases/v0.89.0/README.md).
- **v0.88.0 (P42)** — B2 gelombang 25 (tingkat kelahiran kasar `SP.DYN.CBRT.IN` 1 desimal, lintas sumber v25 29 sumber 3087/3087, 28 dataset) + T4 prototipe distilasi output reasoning (base 4/14 → siswa 14/14 = bank T3, model siswa 565 B vs bank 863 B; hold-out 15: base 1/15, siswa 1/15, bank 0/15) + INSIGHTS siklus 31; T136–T137. Catatan rilis: [releases/v0.88.0/README.md](releases/v0.88.0/README.md).
- **v0.87.0 (P39/P40)** — B2 gelombang 24 (kematian bayi `SP.DYN.IMRT.IN` 1 desimal, lintas sumber v24 28 sumber 2977/2977, 27 dataset) + T2 prototipe kurasi data textbook (base 1/15 → siswa 15/15, +93,3 poin persen) + OPE-20 penyelarasan angka biner lokal vs arsip (mode `ARCHIVE_RB1`; artefak 825.015 B lokal / 946.943 B arsip, headroom 53.057 B ≤1 MB) + INSIGHTS siklus 30; T134–T135. Catatan rilis: [releases/v0.87.0/README.md](releases/v0.87.0/README.md).
- **v0.86.0 (P38)** — B2 gelombang 23 (PM2.5 `EN.ATM.PM25.MC.M3` 1 desimal, lintas sumber v23 27 sumber 2867/2867) + T0 baseline efisiensi + T1 artefak ≤1 MB (biner lokal GCC 14.2.0 466.328 B strip `-s`, artefak 823.489 B, 121,43 poin/MB; biner arsip CI 588.256 B → artefak 945.417 B / 2,73%, headroom 54.583 B, tetap LULUS) + T3 prototipe Artifact Distillation (bank 22 entri, 4/20 → 20/20 tanpa gradient) + INSIGHTS-AI; T130–T133. Catatan rilis: [releases/v0.86.0/README.md](releases/v0.86.0/README.md).
- **v0.85.0 (P33)** — B2 gelombang 22: dataset populasi usia 65+ World Bank `SP.POP.65UP.TO.ZS` 1 desimal (50 baris) + benchmark 110/110 + lintas sumber v22 (26 sumber, 2757/2757) + INSIGHTS siklus 28 + T129. Catatan rilis: [releases/v0.85.0/README.md](releases/v0.85.0/README.md).
- **v0.84.0 (P32)** — P33 `rb1 repl`: mode interaktif deterministik (`instruksi | angka`, `keluar`/`exit`/`quit`, `--decimals/--round/--fuzzy/--synonyms/--sentence/--json`, ringkasan `REPL_DONE`) + T128 (9 kelompok skenario); README bagian **Mode interaktif**; `docs/QUALITY.md` Q11; memuat gelombang 21 `SH.DYN.MORT` + lintas sumber v21 (25 sumber, 2647/2647). Catatan rilis: [releases/v0.84.0/README.md](releases/v0.84.0/README.md).
- **v0.83.0 (P31)** — B2 gelombang 21: dataset kematian balita World Bank `SH.DYN.MORT` 1 desimal (50 baris) + benchmark 110/110 + lintas sumber v21 (25 sumber, 2647/2647) + INSIGHTS siklus 27. Catatan rilis: [releases/v0.83.0/README.md](releases/v0.83.0/README.md).
- **v0.82.0 (P30)** — B2 gelombang 20: dataset lahan pertanian World Bank `AG.LND.AGRI.ZS` 2 desimal (50 baris) + benchmark 110/110 + lintas sumber v20 (24 sumber, 2537/2537) + INSIGHTS siklus 26; plus version manager/launcher `rb1-manager`, `.desktop`/ikon di arsip rilis, docs visual (`docs/assets/`), `docs/QUALITY.md`. Catatan rilis: [releases/v0.82.0/README.md](releases/v0.82.0/README.md).

- [v0.13.0](releases/v0.13.0/README.md) — Image JSON (research artifact): `rb1-v0.13.0-experts15.rbn`, `rb1-v0.13.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.14.0](releases/v0.14.0/README.md) — Stream JSON + HTTP Version (research artifact): `rb1-v0.14.0-experts15.rbn`, `rb1-v0.14.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.60.0](releases/v0.60.0/README.md) — Cross-Source Benchmark v11 (RB2 B2) + INSIGHTS siklus 5 (research artifact): `rb1-v0.60.0-experts15.rbn`, `rb1-v0.60.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.59.0](releases/v0.59.0/README.md) — `rb1 batch --expect` / `--expect-file` (INSIGHTS P4: audit batch) + `--round` di batch (research artifact): `rb1-v0.59.0-experts15.rbn`, `rb1-v0.59.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.58.0](releases/v0.58.0/README.md) — `rb1 ask --round half-up|half-even|trunc` (INSIGHTS P3: mode pembulatan desimal) (research artifact): `rb1-v0.58.0-experts15.rbn`, `rb1-v0.58.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.57.0](releases/v0.57.0/README.md) — `rb1 ask --from-file` (INSIGHTS P2: angka dari berkas teks/CSV) (research artifact): `rb1-v0.57.0-experts15.rbn`, `rb1-v0.57.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.56.0](releases/v0.56.0/README.md) — Audit hasil `rb1 ask --expect` (INSIGHTS P1) + smoke test rilis dari arsip (research artifact): `rb1-v0.56.0-experts15.rbn`, `rb1-v0.56.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.55.0](releases/v0.55.0/README.md) — Cross-Source Benchmark v10 (RB2 B2) + INSIGHTS siklus 1 (research artifact): `rb1-v0.55.0-experts15.rbn`, `rb1-v0.55.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.54.0](releases/v0.54.0/README.md) — Cross-Source Benchmark v9 (RB2 B2) (research artifact): `rb1-v0.54.0-experts15.rbn`, `rb1-v0.54.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.53.0](releases/v0.53.0/README.md) — Cross-Source Benchmark v8 (RB2 B2) (research artifact): `rb1-v0.53.0-experts15.rbn`, `rb1-v0.53.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.52.0](releases/v0.52.0/README.md) — Cross-Source Benchmark v7 (RB2 B2) (research artifact): `rb1-v0.52.0-experts15.rbn`, `rb1-v0.52.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.51.0](releases/v0.51.0/README.md) — Vault Record Relative Path + Test Race Fix (RB2 B3) (research artifact): `rb1-v0.51.0-experts15.rbn`, `rb1-v0.51.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.50.0](releases/v0.50.0/README.md) — Cross-Source Benchmark v6 (RB2 B2) (research artifact): `rb1-v0.50.0-experts15.rbn`, `rb1-v0.50.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.49.0](releases/v0.49.0/README.md) — Cross-Source Benchmark v5 (RB2 B2) (research artifact): `rb1-v0.49.0-experts15.rbn`, `rb1-v0.49.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.48.0](releases/v0.48.0/README.md) — RB1/RB2 Readiness v2 (research artifact): `rb1-v0.48.0-experts15.rbn`, `rb1-v0.48.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.47.0](releases/v0.47.0/README.md) — Cross-Source Benchmark v4 (RB2 B2) (research artifact): `rb1-v0.47.0-experts15.rbn`, `rb1-v0.47.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.46.0](releases/v0.46.0/README.md) — Vault Compact HTTP (RB2 B3) (research artifact): `rb1-v0.46.0-experts15.rbn`, `rb1-v0.46.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.45.0](releases/v0.45.0/README.md) — Vault Ask Record HTTP (RB2 B3) (research artifact): `rb1-v0.45.0-experts15.rbn`, `rb1-v0.45.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.44.0](releases/v0.44.0/README.md) — Vault Ask Record (RB2 B3) (research artifact): `rb1-v0.44.0-experts15.rbn`, `rb1-v0.44.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.43.0](releases/v0.43.0/README.md) — Vault Record HTTP Client Errors (RB2 B3) (research artifact): `rb1-v0.43.0-experts15.rbn`, `rb1-v0.43.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.42.0](releases/v0.42.0/README.md) — Monthly Validation Checkpoint (RB2) (research artifact): `rb1-v0.42.0-experts15.rbn`, `rb1-v0.42.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.41.0](releases/v0.41.0/README.md) — Vault Compact Out (RB2 B3) (research artifact): `rb1-v0.41.0-experts15.rbn`, `rb1-v0.41.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.40.0](releases/v0.40.0/README.md) — Vault Compact Check (RB2 B3) (research artifact): `rb1-v0.40.0-experts15.rbn`, `rb1-v0.40.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.39.0](releases/v0.39.0/README.md) — Vault Compact (RB2 B3) (research artifact): `rb1-v0.39.0-experts15.rbn`, `rb1-v0.39.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.38.0](releases/v0.38.0/README.md) — Vault Facts HTTP (RB2 B3) (research artifact): `rb1-v0.38.0-experts15.rbn`, `rb1-v0.38.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.37.0](releases/v0.37.0/README.md) — Vault Facts (RB2 B3) (research artifact): `rb1-v0.37.0-experts15.rbn`, `rb1-v0.37.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.36.0](releases/v0.36.0/README.md) — Validation Audit (RB2) (research artifact): `rb1-v0.36.0-experts15.rbn`, `rb1-v0.36.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.35.0](releases/v0.35.0/README.md) — Life Expectancy & Cross-Source Benchmark v3 (RB2 B2) (research artifact): `rb1-v0.35.0-experts15.rbn`, `rb1-v0.35.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.34.0](releases/v0.34.0/README.md) — Release Checksum Fix (research artifact): `rb1-v0.34.0-experts15.rbn`, `rb1-v0.34.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.33.0](releases/v0.33.0/README.md) — Artifact Size Evaluation (RB2 B4) (research artifact): `rb1-v0.33.0-experts15.rbn`, `rb1-v0.33.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.32.0](releases/v0.32.0/README.md) — Cross-Source Benchmark v2 (RB2 B2) (research artifact): `rb1-v0.32.0-experts15.rbn`, `rb1-v0.32.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.31.0](releases/v0.31.0/README.md) — Vault Serve Record (RB2 B3) (research artifact): `rb1-v0.31.0-experts15.rbn`, `rb1-v0.31.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.30.0](releases/v0.30.0/README.md) — Vault Record HTTP (RB2 B3) (research artifact): `rb1-v0.30.0-experts15.rbn`, `rb1-v0.30.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.29.0](releases/v0.29.0/README.md) — Vault Record Batch (RB2 B3) (research artifact): `rb1-v0.29.0-experts15.rbn`, `rb1-v0.29.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.28.0](releases/v0.28.0/README.md) — Cross-Source Benchmark (RB2 B2) (research artifact): `rb1-v0.28.0-experts15.rbn`, `rb1-v0.28.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.27.0](releases/v0.27.0/README.md) — Vault Record (RB2 B3) (research artifact): `rb1-v0.27.0-experts15.rbn`, `rb1-v0.27.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.26.0](releases/v0.26.0/README.md) — Vault Derive & Ask (RB2 B3) (research artifact): `rb1-v0.26.0-experts15.rbn`, `rb1-v0.26.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.25.0](releases/v0.25.0/README.md) — Vault Add (RB2 B3) (research artifact): `rb1-v0.25.0-experts15.rbn`, `rb1-v0.25.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.24.0](releases/v0.24.0/README.md) — Relative Vault (RB2 B1) (research artifact): `rb1-v0.24.0-experts15.rbn`, `rb1-v0.24.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.23.0](releases/v0.23.0/README.md) — Pack Force + OpenAPI Check (research artifact): `rb1-v0.23.0-experts15.rbn`, `rb1-v0.23.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.22.0](releases/v0.22.0/README.md) — CLI Aliases (research artifact): `rb1-v0.22.0-experts15.rbn`, `rb1-v0.22.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.21.0](releases/v0.21.0/README.md) — Ask Endpoint (research artifact): `rb1-v0.21.0-experts15.rbn`, `rb1-v0.21.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.20.0](releases/v0.20.0/README.md) — Serve LUT, Stats Reset, Train JSON (research artifact): `rb1-v0.20.0-experts15.rbn`, `rb1-v0.20.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.19.0](releases/v0.19.0/README.md) — JSON CLI Outputs (research artifact): `rb1-v0.19.0-experts15.rbn`, `rb1-v0.19.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.18.0](releases/v0.18.0/README.md) — Log Rotation + Stats (research artifact): `rb1-v0.18.0-experts15.rbn`, `rb1-v0.18.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.17.0](releases/v0.17.0/README.md) — Observability Serve (research artifact): `rb1-v0.17.0-experts15.rbn`, `rb1-v0.17.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.16.0](releases/v0.16.0/README.md) — Keep-Alive Serve (research artifact): `rb1-v0.16.0-experts15.rbn`, `rb1-v0.16.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.15.0](releases/v0.15.0/README.md) — Experts + Inspect JSON (research artifact): `rb1-v0.15.0-experts15.rbn`, `rb1-v0.15.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.12.0](releases/v0.12.0/README.md) — Ask JSON (research artifact): `rb1-v0.12.0-experts15.rbn`, `rb1-v0.12.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.11.0](releases/v0.11.0/README.md) — Explain JSON (research artifact): `rb1-v0.11.0-experts15.rbn`, `rb1-v0.11.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.10.0](releases/v0.10.0/README.md) — Eval JSON (research artifact): `rb1-v0.10.0-experts15.rbn`, `rb1-v0.10.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.9.0](releases/v0.9.0/README.md) — Eval Opt-in (research artifact): `rb1-v0.9.0-experts15.rbn`, `rb1-v0.9.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.8.0](releases/v0.8.0/README.md) — HTTP Explain + Image Opt-in (research artifact): `rb1-v0.8.0-experts15.rbn`, `rb1-v0.8.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.7.0](releases/v0.7.0/README.md) — Batch JSONL + Explain (research artifact): `rb1-v0.7.0-experts15.rbn`, `rb1-v0.7.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.6.0](releases/v0.6.0/README.md) — Explain + Benchmarks (research artifact): `rb1-v0.6.0-experts15.rbn`, `rb1-v0.6.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.5.0](releases/v0.5.0/README.md) — Fuzzy + Synonyms Opt-in (research artifact): `rb1-v0.5.0-experts15.rbn`, `rb1-v0.5.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.4.0](releases/v0.4.0/README.md) — Fuzzy Opt-in (research artifact): `rb1-v0.4.0-experts15.rbn`, `rb1-v0.4.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.3.0](releases/v0.3.0/README.md) — Decimal Input & Real Data (research artifact): `rb1-v0.3.0-experts15.rbn`, `rb1-v0.3.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.2.0](releases/v0.2.0/README.md) — Fifteen Experts (research artifact): `rb1-v0.2.0-experts15.rbn`, `rb1-v0.2.0-experts15.rbn1`, model card, laporan. Bukan aplikasi desktop.
- [v0.1.0](releases/v0.1.0/README.md) — The Seed (research artifact): `rb1-v0.1.0-base.rbn`, `rb1-v0.1.0-upgraded.rbn`, model card, laporan. Bukan aplikasi desktop.

## Riset

- [docs/research/README.md](docs/research/README.md) — indeks program riset
- [docs/research/RB_RESEARCH_PROGRESS.md](docs/research/RB_RESEARCH_PROGRESS.md) — tabel progres RB1 → RB6+
- [docs/research/BENCHMARK_ANALYSIS.md](docs/research/BENCHMARK_ANALYSIS.md) — analisis benchmark terkini
- [docs/research/REFERENCES.md](docs/research/REFERENCES.md) — referensi & daftar pustaka

## Lisensi

Apache-2.0 — lihat [`LICENSE`](LICENSE).
