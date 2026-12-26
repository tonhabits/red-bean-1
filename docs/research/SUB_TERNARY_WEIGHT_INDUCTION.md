# Induksi Bobot Sub-Ternary & Logic Gate — Referensi Langsung

Disusun: **2026-12-25 (UTC)** · Status: kajian referensi + rencana adopsi untuk RB1/RB3.
Terkait: [`ULTRALIGHT_WEIGHTS_AND_RBN_PARSER.md`](ULTRALIGHT_WEIGHTS_AND_RBN_PARSER.md),
[`reports/ULTRALIGHT_WEIGHTS_V0.md`](../../reports/ULTRALIGHT_WEIGHTS_V0.md).

---

## 1. Peta "di bawah ternary"

| Representasi | Bit/bobot | Cara kerja | Contoh |
|---|---:|---|---|
| FP16/BF16 | 16 | standar | — |
| INT8 | 8 | kuantisasi | — |
| Ternary (BitNet b1.58) | log₂3 ≈ **1,585** (packing 5 trit/byte = 1,625) | bobot {−1,0,+1}; hanya add/sub | [BitNet b1.58 arXiv:2402.17764](https://arxiv.org/abs/2402.17764) |
| **BITCOS** (distribusi-adaptif) | **2 − z** (hingga **1,485** pada model paling sparse) | presence bitmap + sign vector; z = densitas nol (hingga 51,5% pada 29 model ternary) | [arXiv:2609.16338](https://arxiv.org/abs/2609.16338) |
| **BTC-LLM** (sub-1-bit) | < 1 | binary codebook + learnable transformation; tanpa sparse mask | [arXiv:2506.12040](https://arxiv.org/abs/2506.12040), ACL 2026 |
| **NanoQuant** (sub-1-bit) | < 1 | low-rank binary factorization + ADMM, PTQ | [ICML 2026](https://icml.cc/virtual/2026/poster/61392) |
| **Boolean threshold / ±1** | 1 | nilai node ±1, bobot nonzero ±1; constraint projection (RRR) | [arXiv:2602.17493](https://arxiv.org/abs/2602.17493) |
| **RB1W1** (prototipe kita) | **1** (6 bit per fitur untuk 6 expert) | indeks expert +1 (3 bit) + indeks expert −1 (3 bit); lossless untuk bobot ±1 | `scripts/pack_weights.mjs` |

**Kunci:** "di bawah ternary" bisa dicapai lewat dua jalur — (a) **encoding distribusi-adaptif**
(BITCOS: 2−z bit; RB1W1: indeks sparse 1 bit/bobot), atau (b) **melatih/mengkuantisasi bobot ke
±1/binary** (Boolean threshold functions, BTC-LLM, NanoQuant, BNN). RB1 sudah berada di jalur (b)
karena seluruh bobot terlatihnya ±1, dan prototipe RB1W1 membuktikan jalur (a) lossless.

---

## 2. Referensi induksi bobot & arsitektur logic gate

### 2.1 Sub-ternary / binary weights

| Metode | Inti | Relevansi untuk Red Bean |
|---|---|---|
| **BITCOS** — Georganas, Heinecke, Dubey (2026), arXiv:2609.16338 | Layout presence bitmap + sign vector; 2−z bit/bobot; unpack AVX-512/AVX2/Xe2; decode +18% CPU, +27% GPU | RB1W1 adalah kasus khusus (sparse index); BITCOS bisa jadi format umum untuk RBN/RB3 yang padat nol |
| **BTC-LLM** — Gu et al. (2025/2026), arXiv:2506.12040 | Binary codebook + learnable transformation; sub-1-bit tanpa sparse mask | Kandidat untuk mengompresi tabel expert/router yang lebih besar (RB2+) |
| **NanoQuant** — Chong et al. (ICML 2026) | Low-rank binary factorization + ADMM; Llama-2-70B 24× di 1 H100 | Riset lanjut; belum relevan untuk model 248 B |
| **Learning with Boolean threshold functions** — Elser & Lal (2026), arXiv:2602.17493 | Node ±1, bobot nonzero ±1; divide-and-concur + RRR projection; exact solution untuk multiplier-circuit discovery, logic-network inference, cellular automata | **Sangat relevan**: metode pelatihan yang menghasilkan bobot ±1 secara eksplisit — cocok untuk induksi router/expert logic-gate RB1 |
| **Binary Neural Networks survey** — arXiv:2502.19008 | XNOR + popcount menggantikan MAC | Dasar skor popcount router RB1 (12 popcount untuk 6 expert) |
| **CBin-NN** — Sakr et al. (2024), MDPI Electronics 13(9):1624 | Inference engine BNN bare-metal | Referensi implementasi bare-metal untuk RB1W1 native |
| **Llm.asm** (2026) | Inferensi LLM bare-metal x86-64 assembly, bobot eksternal | Referensi pola "engine asm kecil + bobot eksternal" |
| **Atomic-1Bit** | Engine bare-metal 1.58-bit (add/sub) | Referensi engine tanpa floating-point |
| **MLX-QUANT** | Kernel ternary Metal/AArch64 NEON (`sdot`) | Referensi kernel bitwise/ternary di ARM |

### 2.2 Logic gate networks & LUT

| Metode | Inti | Relevansi |
|---|---|---|
| **Deep Differentiable Logic Gate Networks** — Petersen et al. (2022), arXiv:2210.08277 | Jaringan gerbang logika terdiferensiasi (AND/OR/XOR/NAND, dll.) | Kandidat sintesis router 6 expert menjadi rangkaian gerbang |
| **Convolutional DLGN** — NeurIPS 2024, arXiv:2411.04732 | DLGN konvolusional | — |
| **Light Differentiable Logic Gate Networks** — ICLR 2026 | Parametrisasi baru; model 4× lebih kecil, backward 1,86× lebih cepat, konvergen 8,5× lebih cepat | Kandidat pelatihan logic-gate router RB1 |
| **LILogicNet** — CVPRW 2026 | Logic gate network dengan learnable connectivity; 256.000 gate → 60,98% CIFAR-10 | Skala besar; referensi arsitektur |
| **BitLogic** — arXiv:2602.07400 | LUT-native neural networks (Boolean lookup) | Alternatif LUT6 untuk router |
| **TLG2LUT6** — GLSVLSI 2026 | Threshold logic → LUT6 FPGA; sub-nanosecond BNN inference | Jalur hardware FPGA untuk RB1W1 |
| **Tsetlin Machine** — Granmo (2018), arXiv:1804.01508 | Pembelajaran klausa proposisional (DNF) dengan Tsetlin automata | Alternatif pembelajaran logika yang interpretable |
| **Threshold logic training** — 1994 (DOI 10.1109/72.286926), ICCD 2019 | Pelatihan jaringan threshold/perceptron biner | Akar historis router perceptron ±1 RB1 |

### 2.3 Ternary logic gates (opsional, riset)

- *Polynomial Surrogate Training for Differentiable Ternary Logic Gate Networks* — arXiv:2603.00302
- *First Demonstration of Ternary Logic Circuits in Commercial 180-nm CMOS* — ISCAS 2026, DOI 10.1109/iscas66217.2026.11562696
- *FPGA Implementation and Evaluation of a Single-Trit Ternary ALU* — GCON 2026, DOI 10.1109/gcon69192.2026.11648393
- *Ankhdjet: compiler ternary compute-in-ROM (SKY130)* — arXiv:2608.26206
- *TernaryCore* — akselerator BitNet b1.58 di Artix-7

---

## 3. Rencana adopsi untuk Red Bean

1. **RB1W1 native (T10):** implementasi C++20 `load`/`save`/`inspect`/`ask` untuk `.rbn1`; skor
   router dengan bitmask + `popcount` (12 instruksi untuk 6 expert); tes round-trip + probe.
2. **Induksi bobot ±1 (T11):** pelajari *Boolean threshold functions* (arXiv:2602.17493) untuk
   melatih router/expert baru dengan bobot ±1 secara eksplisit; bandingkan dengan perceptron RB1.
3. **Logic-gate synthesis (T12):** coba sintesis router 6 expert ke LUT6/logic-gate network
   (Light DLGN / TLG2LUT6 / BitLogic); ukur gate count & latensi vs loop bobot.
4. **Format RBN padat-nol (RB3):** adopsi gagasan BITCOS (presence bitmap + sign vector) untuk
   aturan/fakta vault yang sparse; ukur bit/bobot efektif dan kecepatan unpack.
5. **Parser RBN terpadu (selesai 2026-12-26):** `RB1_ROUTER_LAB_V1` (teks), `RB1W1` (biner),
   `RBN3CORE` (vault) — satu antarmuka `RbnReader` + fuzz/round-trip test; lihat
   `reports/RBN_PARSER_V1.md`.

---

## 4. Catatan kejujuran

- RB1W1 adalah prototipe riset (Node.js), belum terintegrasi ke biner `rb1`.
- Klaim "1 bit/bobot" berlaku untuk model RB1 saat ini karena semua bobot ±1; model dengan bobot
  lebih besar (mis. >1 atau banyak expert per fitur) membutuhkan encoding lain (BITCOS/BTC-LLM).
- Referensi di atas adalah titik awal; verifikasi klaim masing-masing paper sebelum dikutip formal.
