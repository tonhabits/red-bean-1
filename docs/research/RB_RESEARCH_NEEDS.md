# Kebutuhan Riset Red Bean

Disusun: **2026-12-23/24 (UTC)** · Basis: [`MOE_LLM_LANDSCAPE_2026.md`](MOE_LLM_LANDSCAPE_2026.md),
[`BENCHMARK_ANALYSIS.md`](BENCHMARK_ANALYSIS.md), [`RB_RESEARCH_PROGRESS.md`](RB_RESEARCH_PROGRESS.md).

Dokumen ini memetakan kebutuhan riset "base ultra" agar Red Bean bergerak dari router 6 expert
menuju kapabilitas yang diukur benchmark kelas LLM MoE (termasuk Artificial Analysis).

---

## 1. Posisi saat ini vs apa yang diukur Artificial Analysis

| Kapabilitas yang diukur AA (v5.1 + tambahan) | Status Red Bean (Des 2026) | Jarak |
|---|---|---|
| Knowledge work agentic (AA-Briefcase, AutomationBench, GDP.pdf) | Tidak ada agent loop, tidak ada tool calling | Sangat jauh |
| Coding (FrontierCode, Terminal-Bench) | Tidak ada generasi kode | Sangat jauh |
| Science (Terminal-Bench-Science, FrontierPhysics) | Tidak ada | Sangat jauh |
| Pengetahuan umum & non-halusinasi (AA-Omniscience, HLE-Diamond) | Tidak ada basis pengetahuan terhubung (RB3 vault baru fondasi) | Sangat jauh |
| Multilingual (Global-MMLU-Lite, termasuk Indonesia) | Hanya 12 token instruksi Indonesia/Inggris | Sangat jauh |
| Visual reasoning (MMMU-Pro, VIALS-AA) | Hanya PBM row-count (lossy) | Jauh |
| Speech-to-Speech (Big Bench Audio, Full Duplex, τ-Voice) | Tidak ada audio | Sangat jauh |
| Agentic enterprise MCP (EnterpriseOps-Gym-AA) | Tidak ada MCP/tool | Sangat jauh |
| Efisiensi (biaya/task, output token, kecepatan) | **Unggul**: biner 111–115 KB, model 248–383 B, ~39.000 req/s, peak WS ~3,5 MB | Keunggulan nyata di kelas sempit |
| Reproducibility & determinisme | **Unggul**: deterministik, lintas platform byte-identik | Keunggulan nyata |

Kesimpulan: RB1 adalah **bukti mekanisme**, bukan pesaing skor AA. Untuk menyentuh evaluasi AA
diperlukan generasi bahasa, tool calling, konteks panjang, dan multimodal — semuanya belum ada.

---

## 2. Kebutuhan riset "base ultra" (peta jalan kapabilitas)

### A. Bobot sistematis paling minimalis (weights)

- **Yang dipakai LLM MoE terkini:** sparse MoE fine-grained + shared expert (rasio aktif 3–7%),
  kuantisasi QAT (MXFP4/MXFP8/FP8), KV cache terkompresi (FP4, cross-layer reuse), MTP/drafter.
- **Kebutuhan Red Bean:**
  1. Registry expert yang dapat diperluas (10+ keluarga) dengan kontrak input/output/verifikasi.
  2. Packed weights & dense feature IDs (menggantikan `std::map`), format `.rbn` berversi + checksum.
  3. Kuantisasi bobot router (int8/int4) dan pengukuran dampak akurasi.
  4. Kalibrasi confidence (margin → probabilitas) dan ambang abstain.
  5. Model management: kandidat, promosi, rollback, regression bank.
- **Riset yang belum dijawab:** apakah router learned benar-benar lebih baik dari tabel/dictionary
  ketika fitur tumpang tindih dan data lebih besar? (Saat ini setara 100%.)

### B. Kapasitas intelijen tinggi

- **Yang diukur AA:** knowledge work, coding, science, general knowledge, agentic, efisiensi.
- **Kebutuhan Red Bean:** benchmark internal RB-BENCH (B01–B20) yang lengkap, hidden test,
  selective accuracy, forgetting, verifikasi independen, biaya per task, output token.
- **Target realistis:** unggul di tugas deterministik terverifikasi (aritmetika, logika, tabel,
  validasi), bukan di pengetahuan umum terbuka.

### C. Generasi bahasa tinggi

- **Status:** RB1 tidak punya generasi bahasa sama sekali (hanya label expert + angka).
- **Opsi riset:**
  1. **Generasi terstruktur/templat** dari hasil deterministik (cepat, deterministik, terbatas).
  2. **Generator neural kecil sebagai expert** (distilasi/kuantisasi, mis. <100M parameter) dengan
     verifier deterministik — perlu data, training infra, dan evaluasi jujur.
  3. **Retrieval + grammar-constrained decoding** dari vault RB3 (pengetahuan eksternal).
- **Pertanyaan riset:** seberapa jauh kombinasi inti deterministik + generator kecil + verifier
  mencapai kualitas bahasa yang berguna? Jangan mengklaim setara LLM frontier tanpa bukti AA-like.

### D. Multimodal dua sisi I/O

- **Input:** encoder gambar (ViT/patch), audio (speech-to-text), video (frame sampling), tabel.
  RB1 v0.7: image/signal/table perception; RB3: modality encoder + blok modalitas vault.
- **Output:** teks terstruktur, grafik/gambar, suara (TTS). AA mengukur speech-to-speech terpisah
  (Big Bench Audio, Full Duplex Bench, τ-Voice).
- **Kebutuhan:** encoder ringan yang bisa dijalankan CPU-first, format payload `.rbn` multimodal,
  benchmark visual (MMMU-Pro/VIALS-AA sebagai referensi, bukan target langsung).

### E. Agentic

- **Yang dipakai model terkini:** tool calling (MCP), long-horizon planning, computer use, harness agen.
- **Kebutuhan Red Bean:** RB2 komposisi operasi → planner RB3 → tool/MCP bridge (RB3/RB5) → sandbox,
  izin minimum, audit log, verifikasi hasil (lihat `docs/research-charter.md` RB3).
- **Evaluasi:** EnterpriseOps-Gym-AA (1.117 tugas, 8 domain, MCP live) sebagai referensi desain.

### F. Evaluasi & keterbukaan

- Petakan RB-BENCH ke evaluasi AA: B01 arithmetic ↔ (tidak ada di AA), B03 language routing ↔
  Multilingual, B06 multimodal ↔ MMMU-Pro/VIALS-AA, B07 retrieval ↔ AA-Omniscience, B05 composition ↔
  agentic tasks, B12 efisiensi ↔ cost per task/output token, B20 reproducibility ↔ Openness Index.
- Terapkan disiplin: private/held-out test, beberapa run, laporkan variasi, jangan menyetel ke test set.

---

## 3. Perkiraan tahap (berbasis gate bukti, bukan janji kalender)

| Tahap | Isi utama | Perkiraan usaha | Gate |
|---|---|---|---|
| **RB1 v0.2** | Server OpenAI-compatible, benchmark 10.000+ tantangan, 10+ expert, kalibrasi, normalisasi bahasa | hari–minggu | Semua tes + benchmark lulus; API teruji |
| **RB1 v0.3–v0.6** | Packed weights, self-practice generator, logical experts, fitur bahasa | minggu | Benchmark naik tanpa regresi |
| **RB1 v0.7–v1.0** | Persepsi image/signal/table, RBN terindeks, model management, rilis reproduktif | minggu–bulan | Target metrik §07.1 terpenuhi |
| **RB2** | Komposisi operasi (RPL/CoRE) → **multitasking pertama** | bulan | Handover RB1→RB2 + benchmark komposisi |
| **RB3** | Retrieval/indeks, planner, encoder multimodal, mode privasi | bulan | Hipotesis MDCI teruji empiris |
| **RB4–RB5** | Penemuan strategi, ekosistem modular | bulan–tahun | Bukti RB3 + evaluasi |
| **Skor AA frontier** | Generasi bahasa + agentic + multimodal + skala | Tidak realistis dalam lingkup saat ini | — |

**Jawaban singkat pertanyaan "kapan multitasking & multimodal":**
- **Multitasking** pertama realistis di **RB2** (komposisi beberapa operasi), meluas di **RB3** (planner + skill).
- **Multimodal** langkah pertama di **RB1 v0.7** (persepsi image/signal/table; saat ini baru PBM row count),
  multimodal penuh (encoder + output) di **RB3**.
- **I/O bebas vendor:** core offline C++20 stdlib sekarang; CLI + `stream`; server OpenAI-compatible
  direncanakan **v0.2**; MCP/tool I/O di **RB3/RB5**.

---

## 4. Sumber

Lihat [`MOE_LLM_LANDSCAPE_2026.md`](MOE_LLM_LANDSCAPE_2026.md) §4 dan [`REFERENCES.md`](REFERENCES.md).
