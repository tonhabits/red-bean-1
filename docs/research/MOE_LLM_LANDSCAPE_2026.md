# Catatan Pasti Model Kelas LLM MoE Terkini (Des 2026)

Disusun: **2026-12-23/24 (UTC)** · Status: ringkasan sumber langsung (vendor blog, model card Hugging Face,
arXiv, Artificial Analysis) — bukan systematic literature review. Semua angka adalah klaim vendor atau
hasil pengukuran Artificial Analysis; verifikasi ulang sebelum dikutip formal.

Tujuan dokumen: mencatat **apa yang benar-benar dipakai model kelas LLM MoE terkini** (arsitektur,
pelatihan, inferensi, lisensi) dan **apa yang diukur Artificial Analysis**, sebagai dasar kebutuhan
riset Red Bean (lihat [`RB_RESEARCH_NEEDS.md`](RB_RESEARCH_NEEDS.md)).

---

## 1. Snapshot model MoE terkini

| Model (lab) | Total / aktif | Expert | Attention & konteks | Modalitas | Lisensi | Catatan kunci | Sumber |
|---|---|---|---|---|---|---|---|
| **DeepSeek-V4.1-Flash 1214** (DeepSeek) | 552B backbone; **8B aktif saat prefill, 16B saat decode** | MoE (CED: Causal Encoder–Decoder) | CSA2 (cross-layer KV reuse) + FP4 KV cache; 1M token; KV global 890 B/token (~1/4 HBM, ~1/8 SSD vs V4-Flash) | native visual (multimodal) | open weights (HF) | 45T token korpus multimodal; RL skala besar; Engram memory; checkpoint 14 Des 2026 | [deepseek.com](https://www.deepseek.com/en/news/deepseek-v4-1-flash/), [arXiv:2609.19969](https://arxiv.org/abs/2609.19969), [Raschka](https://sebastianraschka.com/llm-architecture-gallery/models/deepseek-v4-1-flash-1214/) |
| **Kimi K3.1 Pro** (Moonshot AI) | 2.8T / **104B aktif** | 896 expert, **16 dipilih + 2 shared**; latent MoE dim 3584 | 93 layer: **69 KDA + 24 Gated DSA**; 1M token | teks + gambar (MoonViT-V2 401M) | open weights, **commercial use restricted** (AA) | MXFP4 weights / MXFP8 activations (QAT); post-training dari K3 dengan joint RL ratusan domain; 3T-class pertama yang open | [HF](https://huggingface.co/moonshotai/Kimi-K3.1-Pro), [kimi.com/blog/kimi-k3](https://www.kimi.com/blog/kimi-k3) |
| **Qwen4-35B-A3B** (Alibaba) | ~35B utama + ~20.5B PLE (~56B total) / **~3.8B aktif** | 256 routed expert, **8 dipilih + 1 shared** | Hybrid: 3× Gated DeltaNet + 1× QSA (sparse attention, hingga 512 grup / 2.048 token); 1M token | native teks + gambar + video → teks | **Apache-2.0** | 4 residual streams; PLE (per-layer n-gram embedding) 20.5B; MTP drafter; reasoning_effort low/high/xhigh/off; day-0 di llama.cpp/vLLM/SGLang | [HF blog](https://huggingface.co/blog/qwen4) |
| **GLM-5** (Z.ai) | 744B / **40B aktif** | 256 expert, 80 layer | DeepSeek Sparse Attention (DSA); 200K token | teks | **MIT** | 28.5T token pretraining (dari 23T); RL async infra `slime`; fokus coding & long-horizon agentic; dilatih di Huawei Ascend | [z.ai/blog/glm-5](https://z.ai/blog/glm-5), [arXiv:2602.15763](https://arxiv.org/abs/2602.15763) |
| **Mistral 5 Flash** (Mistral + NVIDIA Nemotron Coalition) | 422.1B / **24.1B aktif** | MoE | Hybrid: 40 Gated DeltaProduct + 12 sparse MQA; 1M token | vision-language | open weights | Pretrained bersama NVIDIA; post-trained Mistral; fokus agentic & coding | [docs.mistral.ai](https://docs.mistral.ai/models/model-cards/mistral-5-flash), [Raschka](https://sebastianraschka.com/blog/2026/mistral-5-architecture-notes.html) |
| **MiniMax M3** (MiniMax) | 428B / **~23B aktif** | MoE | **MSA** (MiniMax Sparse Attention); 1M token; per-token compute 1/20 vs generasi lalu | native gambar + video; bisa operasikan desktop | open weights | SWE-Bench Pro 59.0%, Terminal-Bench 2.1 66.0%, MCP Atlas 74.2% (klaim vendor) | [minimax.io/blog/minimax-m3](https://www.minimax.io/blog/minimax-m3) |
| **gpt-oss-120b / 20b** (OpenAI) | 117B / **5.1B aktif**; 21B / **3.6B aktif** | 128 expert / 32 expert, **4 aktif** | GQA 64 head / 8 KV; 131K token | teks | **Apache-2.0** (+ usage policy) | MXFP4 pada bobot MoE; 36 / 24 layer; reasoning effort; tool use; chain-of-thought penuh | [arXiv:2508.10925](https://arxiv.org/abs/2508.10925), [openai.com](https://openai.com/index/introducing-gpt-oss/) |
| **Llama 4 Scout / Maverick** (Meta) | 17B aktif | Scout 16 expert; Maverick 128 expert (MoE/dense berselang) | iRoPE; Scout 10M token, Maverick 1M token | native multimodal (early fusion) | Llama license | MoE pertama Meta; distilasi dari Behemoth (288B aktif) | [ai.meta.com](https://ai.meta.com/blog/llama-4-Multimodal-intelligence/) |
| **Qwen3-235B-A22B / 30B-A3B** (Alibaba, 2025) | 235B / 22B aktif; 30.5B / 3.3B aktif | 128 expert / 8 aktif | 94 / 48 layer; 128K token | teks | Apache-2.0 | Generasi sebelum Qwen4; baseline penting | [arXiv:2505.09388](https://arxiv.org/abs/2505.09388) |
| **DeepSeek-V3** (DeepSeek, 2024) | 671B / 37B aktif | DeepSeekMoE + shared expert | **MLA**; 128K token | teks | open weights (MIT) | **auxiliary-loss-free load balancing**, FP8, MTP; 14.8T token | [arXiv:2412.19437](https://arxiv.org/abs/2412.19437) |
| **Kimi K2** (Moonshot, 2025) | 1.026T / 32B aktif | 384 expert, 8 dipilih + 1 shared | MLA; 128K token | teks | modified MIT | **MuonClip**; 15.5T token tanpa loss spike | [arXiv:2507.20534](https://arxiv.org/abs/2507.20534) |

---

## 2. "Catatan pasti" — pola yang dipakai hampir semua LLM MoE terkini

1. **Sparse MoE fine-grained + shared expert.** Rasio parameter aktif rendah: DeepSeek-V4.1-Flash 16B/552B
   (~2,9% saat decode), Kimi K3.1 Pro 104B/2,8T (~3,7%), GLM-5 40B/744B (~5,4%), Mistral 5 Flash 24B/422B
   (~5,7%), MiniMax M3 ~23B/428B (~5,4%), Qwen4 3,8B/56B (~6,8% termasuk PLE). Hampir semua memakai
   **shared expert** di samping routed expert.
2. **Attention hemat konteks adalah pembeda utama.** MLA (DeepSeek V3/Kimi K2) → DSA (GLM-5, Kimi K3.1
   Gated DSA) → sparse attention (MiniMax MSA, Qwen QSA, DeepSeek CSA2) → hybrid linear attention
   (Qwen4 Gated DeltaNet, Mistral 5 Gated DeltaProduct, Kimi K3 KDA). **Konteks 1M token** kini standar
   di frontier; KV cache dikompresi (FP4 KV, cross-layer reuse) sampai ~890 B/token (DeepSeek V4.1).
3. **Multimodalitas native, bukan tempelan.** Vision encoder terintegrasi (MoonViT-V2, ViT patch 16×16
   untuk gambar/video), input gambar/video (Qwen4, MiniMax M3, Kimi K3.1, DeepSeek V4.1, Mistral 5,
   Llama 4). Audio asli ditangani lini terpisah — lihat Speech-to-Speech Index AA.
4. **Kuantisasi low-bit sejak pelatihan (QAT).** MXFP4 weights / MXFP8 activations (Kimi K3.1), MXFP4
   (gpt-oss), FP8 (DeepSeek V3), FP4 KV cache (DeepSeek V4.1). Bobot 1.58-bit (BitNet) masih riset,
   belum jadi standar industri.
5. **Multi-Token Prediction (MTP) / drafter.** MTP di DeepSeek V3, drafter MTP di Qwen4, head MTP di
   Mistral 5 — dipakai untuk speculative decoding dan throughput.
6. **Post-training RL skala besar + reasoning effort.** Kimi K3.1: joint RL lintas ratusan domain;
   GLM-5: infrastruktur RL async `slime`; DeepSeek V4.1: RL skala lebih besar. Level effort
   (`low`/`medium`/`high`/`xhigh`/`max`) kini fitur standar API.
7. **Agentic & tool use adalah target produk utama.** Model dilatih untuk long-horizon coding, terminal,
   MCP/tool calling, computer use (MiniMax M3 bisa operasikan desktop), dengan harness agen (Stirrup AA).
8. **Skala data pretraining terus naik.** 14,8T (DeepSeek V3) → 15,5T (Kimi K2) → 28,5T (GLM-5) →
   45T multimodal (DeepSeek V4.1-Flash).
9. **Lisensi open-weight bervariasi.** MIT (GLM-5), Apache-2.0 (Qwen4-35B-A3B, gpt-oss), modified MIT
   (Kimi K2), Llama license, dan **commercial use restricted** (Kimi K3.1 Pro menurut AA). "Open weights"
   ≠ otomatis bebas komersial.
10. **Serving:** API OpenAI-compatible, prompt caching, batch, MCP, dan biaya per task yang sangat
    bervariasi (>13× antar model teratas menurut AA v5).

---

## 3. Artificial Analysis — apa yang diukur (Des 2026)

### 3.1 Artificial Analysis Intelligence Index v5.1 (rilis 18 Des 2026)

Komposit 9 evaluasi, 4 kategori masing-masing 25% ([metodologi](https://artificialanalysis.ai/methodology/intelligence-benchmarking), [halaman index](https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index), [artikel v5.1](https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5-1)):

| Kategori (25%) | Evaluasi | Bobot | Isi |
|---|---|---:|---|
| Knowledge Work | AA-Briefcase v1.1 | 15% | 91 tugas agentic dengan output file, dinilai Elo rubrik |
| | AutomationBench-AA v1.5 | 5% | 100 tugas otomasi SaaS via REST API (private, 3 run) |
| | GDP.pdf v1.1 | 5% | 100 tugas PDF panjang, agentic rubric judge, all-pass |
| Coding | FrontierCode-AA 2.0 | 15% | 132 tugas perubahan kode di repo open-source (private) |
| | Terminal-Bench 4.1 | 10% | 66 tugas eksekusi terminal, pass@1 |
| Science | Terminal-Bench-Science 0.1 | 15% | 70 tugas riset ilmiah di terminal |
| | FrontierPhysics | 10% | 54 tugas riset fisika agentic (private) |
| General | AA-Omniscience v1.1 | 15% | 3.000 soal; 10% akurasi + 5% non-halusinasi |
| | HLE-Diamond | 10% | 1.000 soal (500 reasoning + 500 knowledge) |

- **Pemimpin v5.1:** Claude Fable 5.2 (max) 62, GPT-6.3 Astra (max) 61, Gemini 4 Neon (xhigh) 59,
  Claude Opus 5.5 (max) 55, Gemini 4 Carbon (high) 55, GPT-6.2 Sol (max) 54.
- **Open weights:** Kimi K3.1 Pro 43 (commercial use restricted), **DeepSeek V4.1 Flash 1214 (max) 38**
  (tertinggi berlisensi permisif), Mistral 5 Flash (max) 37, Amazon Ergo 35. Gap ke pemimpin 19 poin.
- **v5 (27 Okt 2026):** 60% index berbasis private/held-out; gap open weights melebar dari 3 → 12 poin;
  biaya per task bervariasi >13× di antara 10 model teratas.
- **Progress Index v1:** estimasi IRT lintas waktu (bukan skor benchmark mentah).

### 3.2 Evaluasi tambahan (di luar Intelligence Index)

| Index / evaluasi | Isi | Sumber |
|---|---|---|
| Multilingual Index | Global-MMLU-Lite, 16 bahasa termasuk **Indonesia** | [metodologi](https://artificialanalysis.ai/methodology/intelligence-benchmarking) |
| Speech-to-Speech Index (Jun 2026) | Big Bench Audio (1.000 soal), Full Duplex Bench, τ-Voice; pemimpin GPT-Realtime-2 (High) 77,2% | [artikel](https://artificialanalysis.ai/articles/announcing-the-artificial-analysis-speech-to-speech-index) |
| Visual reasoning | MMMU-Pro (30 disiplin), VIALS-AA v2 (gambar ilmiah) | [MMMU-Pro](https://artificialanalysis.ai/evaluations/mmmu-pro), [VIALS-AA](https://artificialanalysis.ai/evaluations/vials-aa) |
| Agentic enterprise | EnterpriseOps-Gym-AA: 1.117 tugas oracle, 8 domain, MCP live (512 tool, 164 tabel), 3 run | [artikel](https://artificialanalysis.ai/articles/announcing-enterpriseops-gym-aa) |
| Agentic profesional lain | GDPval-AA v2.1, Harvey LAB-AA v1.1, APEX-Agents-AA, AA-AnalystAgent, MKA, AA-CalendarBench | [metodologi](https://artificialanalysis.ai/methodology/intelligence-benchmarking) |
| Openness Index | Skala 0–100 keterbukaan model | [open source](https://artificialanalysis.ai/models/open-source) |
| Efisiensi | biaya per task, output token, kecepatan, TTFA | [halaman index](https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index) |

### 3.3 Artinya untuk Red Bean

- Intelligence Index v5.1 **tidak mengukur** aritmetika deterministik atau routing 6 expert — ia mengukur
  tugas bahasa/agentic/pengetahuan berskala besar. RB1 v0.1.0 belum bisa "masuk papan skor" AA sama sekali.
- Untuk masuk ke evaluasi AA (bahkan yang paling ringan), Red Bean butuh: **generasi bahasa**,
  **tool calling / agent loop**, **konteks panjang**, **input multimodal**, dan **verifikasi output**.
- Jalur realistis: jangan mengejar skor AA frontier; bangun **benchmark internal yang sepadan** (RB-BENCH)
  lalu naik bertahap: RB1 (routing/aritmetika) → RB2 (komposisi) → RB3 (pengetahuan + planner) →
  RB4/RB5 (strategi + ekosistem). Lihat [`RB_RESEARCH_NEEDS.md`](RB_RESEARCH_NEEDS.md).

---

## 4. Daftar sumber langsung

- Artificial Analysis: [Intelligence Index v5.1](https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index) · [artikel v5.1](https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5-1) · [artikel v5](https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5) · [metodologi](https://artificialanalysis.ai/methodology/intelligence-benchmarking) · [Speech-to-Speech](https://artificialanalysis.ai/articles/announcing-the-artificial-analysis-speech-to-speech-index) · [EnterpriseOps-Gym-AA](https://artificialanalysis.ai/articles/announcing-enterpriseops-gym-aa) · [Open Source](https://artificialanalysis.ai/models/open-source)
- DeepSeek: [V4.1-Flash](https://www.deepseek.com/en/news/deepseek-v4-1-flash/) · [arXiv:2609.19969](https://arxiv.org/abs/2609.19969) · [V3 arXiv:2412.19437](https://arxiv.org/abs/2412.19437)
- Moonshot AI: [Kimi K3](https://www.kimi.com/blog/kimi-k3) · [Kimi K3.1 Pro HF](https://huggingface.co/moonshotai/Kimi-K3.1-Pro) · [Kimi K2 arXiv:2507.20534](https://arxiv.org/abs/2507.20534)
- Alibaba Qwen: [Qwen4 blog](https://huggingface.co/blog/qwen4) · [Qwen3 arXiv:2505.09388](https://arxiv.org/abs/2505.09388)
- Z.ai: [GLM-5 blog](https://z.ai/blog/glm-5) · [arXiv:2602.15763](https://arxiv.org/abs/2602.15763)
- Mistral: [Mistral 5 Flash model card](https://docs.mistral.ai/models/model-cards/mistral-5-flash) · [Raschka notes](https://sebastianraschka.com/blog/2026/mistral-5-architecture-notes.html)
- MiniMax: [MiniMax M3](https://www.minimax.io/blog/minimax-m3)
- OpenAI: [gpt-oss](https://openai.com/index/introducing-gpt-oss/) · [arXiv:2508.10925](https://arxiv.org/abs/2508.10925)
- Meta: [Llama 4](https://ai.meta.com/blog/llama-4-Multimodal-intelligence/)
