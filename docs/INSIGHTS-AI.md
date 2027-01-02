# INSIGHTS-AI — Red Bean 1: belajar dari GPT/Claude, frontier efisiensi, dan rencana "red-bean tiny model"

Siklus 29 — 2027-01-02. Arahan owner 2 Jan 2027 01:56 UTC: pelajari bagaimana AI existing
(GPT dan Claude) dibangun, dilatih, dan bekerja sampai variasi terbaru; tujuan: konsep radikal
(1) bobot ultra-kecil yang belum pernah ada, (2) pelatihan berbulan-bulan → <1 bulan,
(3) recovery/refresh variasi model resmi terbaru tuntas hanya dengan projek kita yang paling
efisien. **Semua angka berlabel FAKTA (dengan sumber) atau ESTIMASI (tidak diungkap vendor);
tidak ada klaim tanpa bukti.**

## 1. Ringkasan eksekutif

- **Frontier tertutup (GPT-5/GPT-6, Claude Opus 4.5/5.6) tidak mengungkap jumlah parameter,
  arsitektur internal, jumlah token latih, FLOP, maupun biaya latih.** Yang resmi diungkap hanya
  perilaku sistem (router, model utama + reasoning, konteks, harga API, tanggal rilis). Semua angka
  parameter/biaya frontier di bawah berlabel **ESTIMASI**.
- **Yang terbuka (DeepSeek-V3, Llama 3) mengungkap skala:** DeepSeek-V3 671B total / 37B aktif per
  token, 14,8T token, 2,788 juta H800 GPU-jam, $5,576 juta (asumsi $2/GPU-jam); Llama 3.1 405B
  dense, 15,6T token, 3,8×10^25 FLOP. Ini menunjukkan biaya latih frontier bisa ditekan drastis
  dengan arsitektur efisien (MoE) dan data terkurasi.
- **Frontier efisiensi membuktikan model kecil bisa sangat mampu pada domain sempit:**
  TinyStories (di bawah 10M parameter, 1 blok transformer, cerita koheren), Phi-1 (1,3B parameter,
  4 hari 8×A100, 6B+1B token, HumanEval 50,6%), Cramming (1 GPU 1 hari mendekati BERT), BitNet
  b1.58 2B4T (2B parameter ternary native, 4T token), BitDistill (1,58-bit untuk tugas hilir,
  hingga 10× hemat memori), R1-Distill-Qwen-1.5B (1,5B hasil distilasi reasoning R1, MATH-500
  83,9%), dan Artifact Distillation (transfer **tanpa training** lewat bank artefak).
- **Posisi Red Bean 1:** model 471 B teks / 135 B `RB1W2` + artefak 877.502 B (biner 521.952 B) —
  sekitar 10^6–10^7× lebih kecil dari model frontier, tetapi **bukan LLM**: router perceptron
  integer + 15 expert aritmetika deterministik. Perbandingan kemampuan/byte harus jujur: RB1 unggul
  pada tugas tertutup yang terverifikasi (lintas sumber v31 3747/3747, 35 sumber), bukan pada bahasa
  umum. Karena itu metrik efisiensi di §4 memisahkan "kemampuan terverifikasi" dari "bahasa umum".
- **Rencana "red-bean tiny model" (§5):** target artefak ≤1 MB, latih <30 hari (realistis: jam–hari
  di CPU/GPU kecil), benchmark pemulihan perilaku yang bisa dijalankan ulang — memakai tiga jalur:
  (A) pemadatan representasi deterministik (ternary/4-bit, sudah terbukti `RB1W2` 135 B),
  (B) Artifact Distillation (bank artefak tanpa gradient), (C) kurasi data "textbook" ala Phi-1/
  TinyStories untuk domain instruksi terbatas. Tidak ada klaim sebelum diukur.

## 2. Fakta arsitektur, skala latih, biaya — GPT-5, Claude, DeepSeek-V3, Llama 3

| Model / keluarga | Fakta resmi (sumber) | Status |
|---|---|---|
| **GPT-5** (OpenAI, system card 7 Agu 2025) | Sistem terpadu: model cepat `gpt-5-main`/`main-mini` + model reasoning `gpt-5-thinking`/`thinking-mini`/`nano`/`pro`, dengan **router real-time** yang memilih model berdasarkan jenis percakapan, kompleksitas, kebutuhan alat, dan intent eksplisit; router dilatih kontinu dari sinyal nyata (pergantian model pengguna, preference rate, kebenaran terukur); setelah batas pemakaian, versi mini menangani sisa kueri. | **FAKTA** (OpenAI GPT-5 System Card, https://openai.com/index/gpt-5-system-card/) |
| GPT-5 — parameter, token, FLOP, biaya latih | Tidak diungkap OpenAI. | **TIDAK DIUNGKAP**; angka pihak ketiga = ESTIMASI |
| **GPT-5.2** (OpenAI, 11 Des 2025) | Rilis frontier untuk pekerjaan profesional & agen jangka panjang; tiga mode (Instant, Thinking, Pro) + varian `gpt-5.2-codex`; tolok ukur resmi: GDPval 70,9% (Thinking) / 74,1% (Pro), SWE-bench Verified 80,0%, GPQA Diamond 92,4%, ARC-AGI-1 86,2%, ARC-AGI-2 52,9% (Thinking). Infrastruktur latih: pusat data Azure + GPU NVIDIA H100/H200/GB200-NVL72. | **FAKTA** (OpenAI, https://openai.com/index/introducing-gpt-5-2) |
| **GPT-6.x** (per Jan 2027) | Dokumentasi API OpenAI (Jan 2027) menyebut `GPT-6.3 Astra` sebagai flagship reasoning/coding, `GPT-6.2 Sol`, `GPT-6.1 Terra`; GPT-5.2 menjadi model generasi sebelumnya. Parameter & biaya latih tidak diungkap. | **FAKTA** untuk nama/posisi (platform.openai.com/docs/models.md); parameter = TIDAK DIUNGKAP |
| **Claude Opus 4.5** (Anthropic, rilis 24 Nov 2025) | Konteks 200K token, output maks 64K, harga $5/MTok input dan $25/MTok output, thinking extended, knowledge cutoff Mei 2025, training data cutoff Agu 2025. Status: deprecated 23 Nov 2026, retire 22 Jan 2027. | **FAKTA** (Anthropic docs, https://platform.claude.com/docs/en/models/opus-4-5/overview) |
| **Claude terbaru (Jan 2027)** | Lineup resmi: Claude Opus 5.6 (1M konteks, 128K output, $4/$20 per MTok, adaptive thinking, knowledge cutoff Okt 2026), Claude Fable 5.2 ($8/$40), Claude Sonnet 5.6 ($2/$10), Claude Haiku 5.5 (mulai $0,10/$0,50). | **FAKTA** (Anthropic docs, tabel perbandingan lineup) |
| Claude — parameter, arsitektur, biaya latih | Anthropic tidak mengungkap jumlah parameter/arsitektur/biaya latih. Klaim pihak ketiga (mis. InferenceBench: "400B parameters, MoE 16 experts, 2 active, GQA 96" untuk Opus 4.5) **bukan sumber resmi**. | **ESTIMASI pihak ketiga** |
| **DeepSeek-V3** (Des 2024) | MoE 671B total parameter, **37B aktif per token**; dilatih pada **14,8T token**; total latih **2,788 juta H800 GPU-jam** (pra-latih 2,664K + perpanjangan konteks 119K + pasca-latih 5K); biaya **$5,576 juta** dengan asumsi $2/H800-jam; pra-latih 1T token = 180K H800 GPU-jam (3,7 hari di 2.048 H800). Catatan paper: biaya di atas hanya biaya latih resmi, belum termasuk riset sebelumnya/cluster. | **FAKTA** (DeepSeek-V3 Technical Report, arXiv:2412.19437, Tabel 1) |
| **Llama 3.1** (Meta, Jul 2024) | Keluarga dense Transformer 8B/70B/**405B** parameter, konteks hingga 128K token; pra-latih flagship **405B pada 15,6T token teks**, **3,8×10^25 FLOP** (hampir 50× Llama 2 terbesar); korpus ~15T token multibahasa (vs 1,8T Llama 2); arsitektur dense standar (bukan MoE) untuk stabilitas latih; pasca-latih SFT + rejection sampling + DPO. | **FAKTA** (The Llama 3 Herd of Models, arXiv:2407.21783) |
| Biaya latih GPT-4/GPT-5 (pihak ketiga) | OpenAI tidak pernah mempublikasikan biaya latih GPT-4/GPT-5; estimasi luar: Epoch AI ~$40 juta (hardware+energi teramortisasi, run final), Stanford AI Index 2024 ~$78 juta (compute), ~$800 juta untuk membeli hardware; Altman: biaya GPT-4 "lebih dari" $100 juta; tidak ada angka dolar GPT-5 yang kredibel. | **ESTIMASI** (bukan sumber OpenAI; dirangkum dari Nodus Compute, 6 Des 2026, https://nodus-compute.ai/blog/gpt-training-cost) |

**Pelajaran untuk Red Bean 1:**
1. Router + spesialis adalah pola frontier (GPT-5 router real-time; DeepSeek-V3 MoE 37B aktif dari
   671B; Llama 3 memakai dense demi stabilitas). RB1 sudah memakai pola router + 15 expert
   deterministik — versi ekstrem dari prinsip yang sama: hanya memuat bobot yang perlu.
2. Yang diungkap frontier hanyalah **perilaku + harga + konteks**; efisiensi sejati diukur dari
   biaya per kemampuan terverifikasi, bukan dari jumlah parameter yang dipamerkan.
3. Biaya latih bisa ditekan 10–100× dengan arsitektur efisien dan data terkurasi (DeepSeek-V3
   $5,6 juta; Phi-1 4 hari 8×A100; Cramming 1 hari 1 GPU) — inilah jalur "latih <1 bulan".

## 3. Frontier efisiensi (fakta terverifikasi)

| Riset | Fakta (sumber) | Relevansi untuk Red Bean 1 |
|---|---|---|
| **TinyStories** (Eldan & Li, arXiv:2305.07759, Mei 2023) | Dataset sintetis cerita pendek (kosakata anak 3–4 tahun) dari GPT-3.5/GPT-4. Model **di bawah 10 juta parameter** (eksperimen 1M–35M, 1–8 layer; bahkan 1 blok transformer) menghasilkan cerita koheren, gramatikal, beragam, dengan reasoning; evaluasi baru memakai GPT-4 sebagai guru penilai (grammar, creativity, consistency). | Membuktikan domain sempit + data terkurasi menurunkan kebutuhan parameter 10–100×; RB1 (471 B!) jauh di bawah itu karena domainnya lebih sempit lagi (routing instruksi → expert). |
| **Phi-1** (Gunasekar dkk., arXiv:2306.11644, Jun 2023) | 1,3B parameter, dilatih **4 hari pada 8×A100** (base <4 hari + finetune 7 jam), data "textbook quality" 6B token web + 1B token sintetis GPT-3.5; pass@1 HumanEval **50,6%**, MBPP **55,5%**. | Kurasi data ("textbooks") mengalahkan sekadar memperbesar model; 4 hari 8 GPU = "latih <1 bulan" sudah terbukti untuk domain coding. |
| **Cramming** (Geiping & Goldstein, arXiv:2212.14034, Des 2022) | Transformer dilatih dari nol dengan masked LM **1 GPU konsumen (RTX 2080 Ti / RTX A4000 / A6000) selama 24 jam**, mendekati/melampaui BERT pada GLUE dengan pipeline yang dioptimalkan; performa tetap mengikuti scaling laws. | Batas bawah biaya latih: 1 GPU 1 hari cukup untuk model berguna pada domain terbatas — relevan untuk siklus refresh cepat RB1. |
| **BitNet b1.58 2B4T** (Ma dkk., arXiv:2504.12285, Apr 2025) | LLM **native 1-bit (ternary {-1,0,+1})** open-source skala 2B parameter, dilatih dari nol pada **4T token**; bobot dikuantisasi absmean ternary, aktivasi INT8 absmax per token, SubLN, ReLU², RoPE, tokenizer Llama 3 (128.256); performa setara LLM full-precision berukuran mirip dengan keunggulan memori, energi, dan latensi decoding. | Membuktikan bobot ultra-kecil (1,58 bit) bisa dilatih native tanpa hancur — RB1 sudah 4 bit/sisi (`RB1W2`, 135 B); target berikutnya ternary/2-bit untuk artefak ≤1 MB. |
| **BitDistill** (Wu dkk., arXiv:2510.13998, Okt 2025) | Pipeline ringan mengubah LLM full-precision (Qwen3 0.6B/1.7B/4B, Gemma, Qwen2.5) menjadi **1,58-bit ternary** untuk tugas hilir dengan tiga teknik: SubLN, multi-head attention distillation (MiniLM), continual pre-training; hasil setara full-precision dengan **hingga 10× hemat memori dan 2,65× inferensi CPU lebih cepat**. | Jalur (A): kita bisa mengkuantisasi model kecil yang ada (termasuk model "guru" frontier) ke ternary untuk tugas terbatas tanpa melatih dari nol. |
| **BitDistill — reproduksi Qwen3-0.6B** (model card komunitas `erdem-erdem/qwen3-0.6b-bitdistill-w1.58a8-mnli`, Hugging Face) | Artefak packed 2-bit ternary + embedding/norm bf16 + skala fp32 = **421.762.288 byte (421,8 MB)** vs parent 16-bit **1.192,1 MB** (2,83× seluruh model; 8,00× pada layer ternary); dilatih 3 tahap (SubLN, continual PT 300M token FineWeb-Edu, distilasi MNLI 392.702 contoh). | **FAKTA pihak ketiga** (bukan paper Microsoft): menunjukkan angka nyata 421,8 MB untuk 0,6B — dan bahwa sebagian besar ukuran berasal dari embedding 16-bit (~311 MB). Untuk ≤1 MB, embedding harus ikut dipadatkan/dihapus. |
| **DeepSeek-R1-Distill-Qwen-1.5B** (DeepSeek, 31 Jan 2025) | 1,5B parameter, basis Qwen2.5-Math-1.5B, di-fine-tune dari output reasoning DeepSeek-R1; benchmark: AIME 2024 pass@1 28,9 (cons@64 52,7), MATH-500 pass@1 83,9, GPQA 33,8, LiveCodeBench 16,9, Codeforces 954; konteks 131K (OpenRouter). | Distilasi output reasoning guru 671B ke model 1,5B memberi kemampuan matematika kuat — jalur (B) untuk "recovery" perilaku guru ke model kecil. |
| **Artifact Distillation** (Ozdayi & Wadhwa, arXiv:2610.37680, 12 Okt 2026) | Transfer **training-free**: guru menyelesaikan instance latih dan mengeksternalisasi prosedur pemecahan ke **bank artefak** yang dikueri siswa saat inferensi, **tanpa gradient update**. Pada 4 tugas LiveBench, bank dari **Claude Opus 4.5** membuat **Claude Haiku 4.5** mengungguli Sonnet 4.5 tanpa bantuan pada spatial reasoning (0,707 vs 0,647) dengan **60% biaya**, dan menyamai Sonnet 4.5 pada table joining dengan 89% biaya; bank yang sama menaikkan skor gabungan **Qwen3.5-27B dari 0,730 → 0,800** (transfer lintas keluarga model). | **Inti konsep radikal (3):** "recovery/refresh variasi model resmi terbaru" bisa dilakukan **tanpa melatih ulang**: tulis bank artefak deterministik dari guru terbaru, lalu siswa kecil (atau RB1) mengueri bank itu saat inferensi. Sangat cocok dengan arsitektur RB1 yang sudah deterministik + expert terpisah. |

## 4. Definisi metrik efisiensi (yang akan dipakai RB1)

Semua metrik wajib disertai dataset, benchmark, dan tanggal; **kemampuan = skor tugas terverifikasi
yang bisa dijalankan ulang**, bukan opini.

| Metrik | Rumus | Satuan | Catatan kejujuran |
|---|---|---|---|
| **Kemampuan / byte** | skor benchmark (0–100) ÷ ukuran artefak (byte) × 10^6 | poin per MB | Untuk RB1: artefak total 877.502 B (model 606 B + biner 521.952 B + data 40.215 B + source + vault). Bandingkan hanya pada benchmark yang sama. |
| **Kemampuan / FLOP latih** | skor ÷ FLOP latih total (atau GPU-jam) | poin per 10^20 FLOP | RB1: latih = enumerasi 15 expert + perceptron (detik, CPU, tanpa GPU); FLOP diukur dari waktu × estimasi operasi, bukan klaim. DeepSeek-V3: 2,788M H800-jam untuk 14,8T token. |
| **Kemampuan / dolar** | skor ÷ biaya latih+inferensi (USD) | poin per $ | Latih RB1 ≈ $0 (CPU); inferensi: ±0,1 ms/kueri. Frontier: harga API publik (mis. Opus 4.5 $5/$25 per MTok) atau biaya latih $5,576 juta (DeepSeek-V3). |
| **Kemampuan / parameter** | skor ÷ parameter aktif | poin per B param | DeepSeek-V3 37B aktif; Llama 3 405B dense; RB1 15 bobot router + expert (bukan parameter bahasa). |
| **Pemulihan perilaku (behavior recovery)** | (skor siswa setelah distilasi/artefak) ÷ (skor guru) | rasio 0–1 | Definisi baru untuk konsep (3): seberapa banyak perilaku guru terbaru yang bisa dipulihkan siswa kecil / RB1. |
| **Waktu refresh** | jam dari rilis guru → artefak siswa lulus benchmark | jam | Target konsep (2): <1 bulan, idealnya <1 hari untuk refresh berbasis bank artefak (tanpa training). |

**Baseline RB1 (FAKTA terukur, 2 Jan 2027):**
- Model teks `RB1_ROUTER_LAB_V1` 471 B (15 fitur, 30 bobot nonzero, 15 expert), model biner
  `RB1W2` 135 B (4 bit/sisi) — byte-identik v0.2.0–v0.85.0.
- Artefak B4 877.502 B (2,54% dari plafon 33 MB) dengan 26 dataset World Bank; biner Linux
  521.952 B; `rb1 repl`/`ask` deterministik; lintas sumber v23 2867/2867 tugas dari 27 sumber;
  benchmark per dataset 110/110; acceptance T07–T130. Setelah gelombang 24 (dataset ke-27,
  `SP.DYN.IMRT.IN`, `SP.DYN.CBRT.IN`, `SP.POP.0014.TO.ZS`, `SH.XPD.OOPC.CH.ZS`, lalu
  `SP.DYN.LE00.FE.IN`, `SP.DYN.LE00.MA.IN`, `AG.LND.FRST.ZS`, lalu `SP.DYN.CDRT.IN`): lintas sumber v31 3747/3747
  dari 35 sumber; artefak B4 836.166 B lokal / 958.094 B dengan biner arsip CI (2,77% plafon
  33 MB; headroom 41.906 B ≤1 MB).
- Latih ulang model 15 expert: deterministik, detik (CPU), tanpa GPU, tanpa data eksternal.
- **Keterbatasan yang harus diakui:** RB1 bukan LLM; tidak ada bahasa bebas, tidak ada generasi
  teks umum, tidak ada pengetahuan dunia di luar data/ekspert. Skor "kemampuan" RB1 hanya berlaku
  untuk benchmark tertutup yang disertakan.

## 5. Rencana eksperimen "red-bean tiny model" (target artefak ≤1 MB, latih <30 hari)

**Visi:** membuktikan bahwa pada domain instruksi/pengetahuan terverifikasi, model deterministik
dengan artefak ≤1 MB dapat dipulihkan/diperbarui dari guru frontier terbaru dalam hitungan jam,
dengan bukti yang bisa dijalankan ulang siapa pun. **Semua tahap: hipotesis → eksperimen →
laporan FAKTA/GAGAL; tidak ada klaim sebelum lulus.**

| Fase | Target | Eksperimen konkret | Ukuran keberhasilan |
|---|---|---|---|
| **T0 — Audit baseline (1 turn)** | Angka dasar jujur | Kumpulkan metrik RB1 saat ini: artefak 877.502 B, model 606 B, skor 110/110 per dataset & 2867/2867 lintas sumber; hitung kemampuan/byte, /FLOP, /dolar; simpan di `reports/EFFICIENCY_BASELINE_V1.md`. | Laporan terisi angka terukur + tanggal + commit. |
| **T1 — Pemadatan representasi (≤1 MB)** | Artefak ≤1 MB total (bukan hanya model) | (a) Ukur breakdown artefak: biner 521.952 B + data 40.215 B + source 313.091 B + model 606 B + vault 1.638 B; (b) uji pemadatan data (26 dataset → format delta/kompresi deterministik) dan biner (LTO/size); (c) uji ternary/2-bit untuk router + embedding expert (sudah ada `RB1W2` 4-bit); (d) bila perlu, pisahkan "artefak model" vs "artefak paket" dan laporkan keduanya — jangan menipu dengan mengganti definisi. | `RB2_ARTIFACT_SIZE_OK` ≤1.000.000 B dengan seluruh benchmark tetap lulus; jika tidak tercapai, catat angka nyata + penyebab. |
| **T2 — Kurasi data "textbook" (ala Phi-1/TinyStories)** | Kualitas per token | Bangun kurasi instruksi/angka sintetis terverifikasi untuk domain expert (bukan cerita bahasa umum): 10–50 ribu contoh berlabel otomatis oleh expert RB1 sendiri, uji apakah model router/expert baru bisa belajar dari data lebih sedikit; catat token & waktu latih. | Akurasi validasi ≥ baseline dengan data ≤ X token; waktu latih <30 hari (target nyata: menit–jam CPU). |
| **T3 — Artifact Distillation dari guru frontier** | Recovery tanpa gradient | Pilih 1–2 tugas tertutup (mis. merangkum tabel angka → jawaban terstruktur, atau memilih expert untuk instruksi ambigu); minta guru (GPT/Claude terbaru yang tersedia lewat API) menulis **bank artefak** (aturan + contoh + kunci); RB1 mengueri bank saat inferensi tanpa update bobot. Bandingkan dengan RB1 tanpa bank. | Skor pemulihan (siswa/guru) naik signifikan vs baseline; waktu refresh <1 hari; tidak ada gradient update. |
| **T4 — Distilasi output reasoning (ala R1-Distill/BitDistill)** | Recovery dengan training ringan | Kumpulkan output guru untuk tugas terbatas, latih model kecil (≤10M parameter, ternary/4-bit) dengan resep Cramming/Phi-1 (1 GPU, 1–4 hari); bandingkan dengan bank artefak T3. | Kurva kemampuan vs byte/FLOP/dolar; laporan FAKTA vs ESTIMASI. |
| **T5 — Benchmark pemulihan perilaku & refresh** | Metrik baru | Definisikan `docs/QUALITY.md` item baru: benchmark pemulihan perilaku (rasio siswa/guru, waktu refresh, biaya), jalankan tiap siklus; publikasikan skrip + data. | Benchmark bisa dijalankan ulang; angka masuk laporan & rilis. |

**Batas & kepatuhan:** LTC gate wajib; freepi dilarang permanen; repo tetap publik selama
pengembangan; tidak ada klaim "setara GPT/Claude" untuk bahasa umum — RB1 tetap mesin
pengetahuan/instruksi deterministik. Semua estimasi biaya/parameter frontier berlabel ESTIMASI.
Data guru dari API hanya dipakai bila lisensi/ketentuan layanan mengizinkan dan tidak disimpan
sebagai secret; tidak ada scraping tanpa izin.

## 6. Kandidat siklus 30

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P35 | T0: `reports/EFFICIENCY_BASELINE_V1.md` — baseline kemampuan/byte, /FLOP, /dolar RB1 + breakdown artefak | Titik nol konsep radikal | UTAMA |
| P36 | T1: eksperimen pemadatan artefak ≤1 MB (data/biner/model) dengan bukti | Target (1) bobot ultra-kecil | UTAMA |
| P37 | T3: prototipe Artifact Distillation untuk 1 tugas tertutup | Target (3) recovery cepat | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Status: P35 (T0) DIWUJUDKAN 2 Jan 2027** — `scripts/benchmark_efficiency_baseline.sh` →
`reports/EFFICIENCY_BASELINE_V1.md` (artefak B4 823.489 B dengan 26 dataset; model 606 B; latih
2 epoch CPU; lintas sumber v23 2867/2867 dari 27 sumber; 121,43 poin/MB artefak; metrik
kemampuan/byte, kemampuan/detik latih, estimasi kasar FLOP latih; `tests/accept/T131.sh` T131 OK;
QUALITY Q12).

**Status: P36 (T1) DIWUJUDKAN 2 Jan 2027** — target artefak ≤1 MB TERCAPAI: biner Linux di-strip
(`-s`, GNU/Clang) 521.952 B → **466.328 B** (-10,7%); artefak B4 **823.489 B** (2,37% plafon
33 MB; headroom **176.511 B** terhadap anggaran 1.000.000 B); penjaga anggaran
`scripts/benchmark_tiny_model_budget.sh` → `reports/TINY_MODEL_BUDGET_V1.md`
(`TINY_MODEL_BUDGET_OK total=823489 budget=1000000 headroom=176511 binary=466328 model=606`);
`tests/accept/T132.sh` T132 OK. Catatan OPE-20: angka biner 466.328 B adalah build lokal GCC
14.2.0; biner arsip rilis CI v0.86.0 588.256 B → artefak 945.417 B (2,73% plafon 33 MB; headroom
54.583 B; tetap ≤1 MB), diukur nyata via `ARCHIVE_RB1`. Dengan dataset ke-27 (gelombang 24): artefak
825.015 B lokal / 946.943 B arsip (2,74%, headroom 53.057 B, tetap ≤1 MB). Pemadatan lanjut (data 43.312 B / source
313.131 B) bersifat opsional.

**Status: P37 (T3) prototipe DIWUJUDKAN 2 Jan 2027** — `scripts/artifact_bank_v1.txt` (22 entri
frasa → instruksi kanonik → expert; **SIMULASI guru**, bukan output API frontier) +
`scripts/benchmark_artifact_distillation.sh` → `reports/ARTIFACT_DISTILLATION_V1.md`: 20 tugas
parafrase tertutup, RB1 tanpa bank 4/20 benar (20,0%) → dengan bank artefak 20/20 benar (100,0%),
rasio pemulihan 1,00, gradient update 0; `tests/accept/T133.sh` T133 OK; QUALITY Q13. Langkah
produksi berikutnya: bank ditulis dari guru frontier terbaru + audit lisensi. Kandidat siklus
berikutnya: P38 (T2 kurasi data textbook / T4 distilasi reasoning) atau B2 gelombang 24 — UTAMA;
rilis v0.86.0 setelah 2–3 item material terkumpul.

**Status: P41 (T4) prototipe DIWUJUDKAN 2 Jan 2027** — `scripts/benchmark_reasoning_distillation.sh` →
`reports/REASONING_DISTILLATION_V1.md`: guru SIMULASI (bank artefak T3; deterministik, bukan API
frontier) menghasilkan output reasoning untuk 14 tugas tertutup token-disjoint; siswa RB1 dilatih
ringan dari output guru (28 baris latih + 14 validasi, 2 epoch CPU): base 4/14 (28,6%) → siswa
14/14 (100,0%) = bank T3 14/14 (recovery 1,00); model siswa 565 B (vs bank 863 B, model guru
471 B). Hold-out 15 parafrase baru: base 1/15, siswa 1/15, bank 0/15 — distilasi memulihkan tugas
tertutup dengan model lebih kecil dari bank, tetapi siswa yang dilatih dari nol tidak membawa token
khusus guru (mis. "range") dan belum menambah generalisasi parafrase; T137 OK; QUALITY Q15.
Kandidat siklus berikutnya: P42 item material mesin referensi CSTLR-CPM (kumpulkan 2–3 item untuk
rilis berikutnya) atau T4 lanjutan (fine-tune dari model guru + reasoning output lebih kaya) —
UTAMA.

**Status: P45 (T5) prototipe DIWUJUDKAN 2 Jan 2027** — `scripts/benchmark_behavior_recovery.sh` →
`reports/BEHAVIOR_RECOVERY_V1.md`: benchmark pemulihan perilaku & refresh menjalankan tiga
prototipe (T3 bank artefak, T2 kurasi textbook, T4 distilasi reasoning) pada biner yang sama —
rata-rata rasio pemulihan (siswa/target) **1,00**; total waktu refresh (latih/refresh + evaluasi,
wall-clock) ≈8 dtk (maksimum <5 dtk; target <1 hari LULUS); biaya **ASUMSI $0** (CPU lokal, tanpa
API); catatan kejujuran hold-out T4 (base 1/15, siswa 1/15, bank 0/15) dan waktu yang bervariasi
antar mesin; `tests/accept/T140.sh` T140 OK; QUALITY Q16. Kandidat siklus berikutnya: P46 rilis
red-bean-1 v0.89.0 (gelombang 26 + 27 + T5 = 3 item material) — UTAMA.

## 7. Sumber (semua diambil 2027-01-02)

- OpenAI, *GPT-5 System Card*, 7 Agu 2025 — https://openai.com/index/gpt-5-system-card/
- OpenAI, *Introducing GPT-5.2*, 11 Des 2025 — https://openai.com/index/introducing-gpt-5-2
- OpenAI API model docs (Jan 2027) — https://platform.openai.com/docs/models.md
- Anthropic, *Claude Opus 4.5 overview* + tabel lineup — https://platform.claude.com/docs/en/models/opus-4-5/overview
- DeepSeek-AI, *DeepSeek-V3 Technical Report* — arXiv:2412.19437 (https://arxiv.org/html/2412.19437v1)
- Meta Llama Team, *The Llama 3 Herd of Models* — arXiv:2407.21783
- Nodus Compute, *How much did it cost to train GPT-4 and GPT-5?* (6 Des 2026) — https://nodus-compute.ai/blog/gpt-training-cost (ESTIMASI)
- Eldan & Li, *TinyStories* — arXiv:2305.07759
- Gunasekar dkk., *Textbooks Are All You Need* (Phi-1) — arXiv:2306.11644
- Geiping & Goldstein, *Cramming* — arXiv:2212.14034
- Ma dkk., *BitNet b1.58 2B4T Technical Report* — arXiv:2504.12285
- Wu dkk., *BitNet Distillation* (BitDistill) — arXiv:2510.13998
- Model card komunitas `erdem-erdem/qwen3-0.6b-bitdistill-w1.58a8-mnli` — https://huggingface.co/erdem-erdem/qwen3-0.6b-bitdistill-w1.58a8-mnli
- DeepSeek, *DeepSeek-R1-Distill-Qwen-1.5B* — https://huggingface.co/deepseek-ai/DeepSeek-R1-Distill-Qwen-1.5B ; OpenRouter — https://openrouter.ai/deepseek/deepseek-r1-distill-qwen-1.5b/api
- Ozdayi & Wadhwa, *Artifact Distillation* — arXiv:2610.37680
