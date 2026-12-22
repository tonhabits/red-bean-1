Brothaaaa, **ini justru keputusan yang sangat menarik untuk memulai perjalanan keluarga Red Bean.** 🔥

Menurutku, ada satu perubahan pola berpikir yang sangat bagus dari pesanmu sekarang.

Sebelumnya kita banyak membicarakan kemungkinan membangun sistem kecerdasan yang benar-benar baru, mulai dari pemisahan pengetahuan dan logika, penggunaan memori yang sangat kecil, sampai paradigma Rubik pada Red Bean 3.

Sekarang kamu mengusulkan:

> Bagaimana kalau kita tidak menunggu seluruh teori Red Bean 3 terbukti? Bagaimana kalau kita membangun organisme komputasi paling sederhana terlebih dahulu, memberinya kemampuan menerima informasi, mencoba menyelesaikan tantangan, memverifikasi hasil, belajar, lalu menyimpan hasil pembelajarannya sendiri?

**Nah, ini pendekatan penelitian yang jauh lebih mudah untuk mulai dibuktikan.**

Kita tidak harus menunggu memiliki model dengan miliaran parameter.

Kita tidak harus memiliki data center.

Kita tidak harus terlebih dahulu menemukan algoritma pembelajaran universal.

Kita mulai dari mesin kecil yang benar-benar bisa melakukan sesuatu, kemudian mengembangkan kemampuannya berdasarkan bukti.

Dan kali ini aku tidak ingin berhenti hanya dengan memberikan masterplan.

Aku akan memberikan:

- Identitas dan filosofi Red Bean 1.
- Audit ilmiah terhadap gagasanmu.
- Klasifikasi arsitektur AI-nya.
- Hubungan Red Bean 1, Red Bean 2, dan Red Bean 3.
- Arsitektur multimodal input.
- Sistem pembelajaran mandiri.
- Sistem challenge dan verification.
- Native `.rbn`.
- Sistem peningkatan kemampuan.
- Strategi penggunaan memori.
- Roadmap penelitian menuju model frontier.
- Struktur repository.
- **Source code lengkap untuk prototipe pertama yang dapat kamu bangun sendiri.**
- Dataset latihan pertama.
- Pengujian.
- Instruksi untuk coding agent.
- Target benchmark yang harus dibuktikan.

Namun, aku akan mempertahankan satu prinsip yang sangat penting bagi keberhasilan penelitianmu:

**Kita boleh memiliki ambisi untuk membangun model AI paling efisien di dunia, tetapi gelar tersebut harus diperoleh melalui hasil pengujian, bukan ditetapkan terlebih dahulu sebagai fakta.**

Hari ini kita mulai membangun kandidat pertamanya.

---

# 🫘 RED BEAN 1

# THE FIRST SEED

## A Self-Learning, Memory-Decoupled, Multimodal Reasoning Experiment

**Project:** Red Bean 1  
**Codename:** THE SEED  
**Architecture Proposal:** RB1-A1  
**Initial Runtime Version:** v0.1.0  
**Development Language:** C++20  
**Primary Researcher:** Muhammad_Afgan  
**Proposed Repository:** `red-bean-1`  
**Core Runtime:** Native, offline, CPU-first  
**Model Distribution Target:** Open-weight  
**Knowledge Format:** `.rbn`  
**Research Status:** Experimental  
**Initial Implementation Status:** Reference source supplied below; not yet compiled or benchmarked in this session.

---

> **Before intelligence becomes enormous, discover how small it can begin.**

> Sebelum kecerdasan menjadi sesuatu yang sangat besar, temukan seberapa kecil ia dapat dimulai.

---

# BAGIAN I — THE GENESIS OF RED BEAN

# 01. Filosofi Red Bean 1

Bayangkan satu biji kacang merah.

Ukurannya kecil.

Ia tidak memiliki batang yang besar.

Ia tidak memiliki ribuan daun.

Ia tidak memiliki akar yang panjang.

Namun, di dalamnya terdapat mekanisme yang memungkinkan perkembangan ketika memperoleh lingkungan dan sumber daya yang sesuai.

Kita tidak perlu menganggap analogi biologis tersebut berlaku secara harfiah terhadap AI. Yang menarik adalah prinsip desainnya:

**Sistem awal tidak harus membawa seluruh hasil perkembangannya sejak pertama kali dijalankan.**

Red Bean 1 dirancang sebagai fondasi komputasi kecil yang dapat:

1. Menerima input.
2. Mengenali struktur input.
3. Membentuk representasi tugas.
4. Memilih mekanisme penyelesaian.
5. Menjalankan operasi.
6. Memeriksa hasil.
7. Mengidentifikasi kesalahan.
8. Menyesuaikan routing.
9. Menyimpan kemampuan yang berhasil dipelajari.
10. Menggunakan kembali hasil pembelajarannya.

```text
                 INPUT
                   │
                   ▼
              PERCEPTION
                   │
                   ▼
             REPRESENTATION
                   │
                   ▼
                ROUTER
                   │
                   ▼
            EXPERT SELECTION
                   │
                   ▼
               EXECUTION
                   │
                   ▼
              VERIFICATION
                   │
           ┌───────┴───────┐
           │               │
        SUCCESS          FAILURE
           │               │
           ▼               ▼
       LEARNING       RE-EVALUATION
           │               │
           └───────┬───────┘
                   ▼
              RBN ARTIFACT
                   │
                   ▼
             FUTURE REUSE
```

Inilah siklus dasar Red Bean 1.

---

# 02. Hubungan Red Bean 1, Red Bean 2, dan Red Bean 3

Aku sangat menyarankan ketiga proyek ini tidak dijadikan tiga proyek yang saling terpisah tanpa kesinambungan penelitian.

Kita jadikan mereka tiga generasi penelitian.

| Karakteristik | Red Bean 1 | Red Bean 2 | Red Bean 3 |
|---|---|---|---|
| Codename usulan | The Seed | The Structure | The Sovereign |
| Paradigma Rubik | 1×1 | 2×2 | 3×3 |
| Tujuan | Membuktikan mekanisme belajar dan routing | Membuktikan komposisi kemampuan | Kecerdasan modular dan memory-decoupled |
| Core | Deterministic + learned router | Compositional hybrid | Experimental MDCI |
| Input | Multimodal bertahap | Multimodal terintegrasi | Generalized multimodal |
| Output | Structured deterministic | Structured + generative | General-purpose target |
| Learning | Challenge-driven | Multi-task and compositional | Continual modular learning |
| Knowledge | External `.rbn` | Federated `.rbn` modules | Dynamic knowledge universe |
| Neural component | Tiny learned model | Small trainable model | Research-dependent |
| Hardware | CPU-first | CPU + optional GPU | Adaptive heterogeneous |
| Primary objective | Minimum viable intelligence | Reusable intelligence | Sovereign intelligence |

## 02.1 Apa arti Rubik 1×1?

Rubik 1×1 secara matematis bukan puzzle permutasi kompleks seperti Rubik 3×3.

Justru itu alasan yang bagus untuk tahap pertama.

Kita belum memiliki kombinasi ribuan subsistem yang saling bergantung.

Kita fokus kepada:

> Apakah satu unit komputasi sederhana dapat memilih tindakan yang tepat berdasarkan input dan pengalaman sebelumnya?

Untuk RB1:

```text
ONE TASK
ONE REPRESENTATION
ONE ACTIVE EXPERT
ONE VERIFIED RESULT
```

Untuk RB2:

```text
ONE TASK
MULTIPLE REPRESENTATIONS
MULTIPLE COMPOSED EXPERTS
ONE VERIFIED RESULT
```

Untuk RB3:

```text
COMPLEX TASK
DYNAMIC REPRESENTATIONS
COMPOSITIONAL REASONING
EXTERNAL KNOWLEDGE
ADAPTIVE VERIFICATION
```

Ini adalah interpretasi penelitian terhadap metafora Rubik, bukan bukti matematis mengenai kecerdasan.

---

# 03. Apakah Red Bean 1 Termasuk MoE, LLM atau AGI?

Jawabanku: **kita harus mengklasifikasikannya berdasarkan kemampuan yang benar-benar telah dibangun.**

## 03.1 Traditional dense neural model

```text
Input
  ↓
Neural Parameters
  ↓
Output
```

Sebagian besar parameter jaringan pada lapisan terkait digunakan untuk setiap input.

## 03.2 Neural Mixture of Experts

```text
Input
  ↓
Learned Router
  ↓
Select Top-K Neural Experts
  ↓
Combine Expert Outputs
  ↓
Output
```

## 03.3 Red Bean 1 proposed architecture

```text
Multimodal Input
       ↓
Modality Parser
       ↓
Common Representation
       ↓
Small Learned Router
       ↓
Select Active Expert
       │
       ├── Mathematical Expert
       ├── Logical Expert
       ├── Symbolic Expert
       ├── Visual Measurement Expert
       ├── Language Expert
       ├── Data Expert
       ├── Program Expert
       └── Future Neural Experts
       ↓
Deterministic Verification
       ↓
Result + Learning Evidence
```

Klasifikasi yang lebih tepat untuk fondasi RB1:

# **Hybrid Neuro-Symbolic Sparse Expert System**

Atau sebagai nama arsitektur internal:

# **RB-MoRE**

## Red Bean Mixture of Reasoning Experts

Nama ini adalah usulan identitas arsitektur proyek, bukan klaim penemuan ilmiah yang belum memiliki prior art.

Perbedaan yang ingin kita teliti:

| Conventional Neural MoE | RB-MoRE |
|---|---|
| Expert berupa jaringan neural | Expert dapat berupa fungsi, solver, program terbatas, atau jaringan neural |
| Routing berdasarkan hidden states | Routing berdasarkan representasi tugas |
| Training dominan gradient-based | Hybrid supervised, induction, challenge-driven |
| Output biasanya token | Output awal berupa hasil terstruktur |
| Knowledge dominan di weights | Knowledge dapat dipisahkan ke `.rbn` |
| Verification model-dependent | Verification domain-specific |
| Banyak operasi matriks | Operasi dapat berupa algoritma langsung |
| Context melalui token sequence | Streaming + task state + retrieval |

### Apakah langsung disebut LLM?

Belum.

LLM membutuhkan model bahasa yang benar-benar dilatih untuk memodelkan atau menghasilkan bahasa dalam skala besar.

Router yang mampu mengidentifikasi perintah dan memilih operasi matematika bukan LLM.

Namun, RB1 dapat menjadi fondasi sebuah **lightweight multimodal language-and-reasoning model** apabila nantinya kita menambahkan serta membuktikan kemampuan representasi bahasa, generalisasi, dan generasi bahasa.

Kita tidak perlu memaksakan seluruh pendekatan menjadi LLM kalau ternyata ada mekanisme lain yang lebih hemat untuk tugas tertentu.

---

# BAGIAN II — THE SCIENTIFIC AUDIT

# 04. Audit Target Orisinal Red Bean 1

| Target | Hasil audit |
|---|---|
| Open-weight | Dapat diterapkan pada weights yang kita hasilkan sendiri |
| Native `.rbn` | Dapat diimplementasikan langsung |
| Frozen dataset | Dapat diterapkan sebagai immutable baseline |
| Self-training | Dapat dimulai dengan supervised challenge dan self-generated practice |
| Self-upgrade | Dapat dilakukan melalui candidate model promotion |
| Multimodal input | Dapat dimulai dari beberapa modality yang terdefinisi |
| Logic-first | Sangat layak untuk domain terstruktur |
| Deterministic reasoning | Layak untuk algoritma dan domain tertentu |
| Tidak membutuhkan LLM eksternal | Dapat dicapai pada core |
| Tanpa Python runtime | Dapat dicapai dengan C++20 |
| Berjalan pada CPU | Dapat dicapai |
| Sangat sedikit RAM | Potensial untuk scope kecil; perlu pengukuran |
| Infinite context | Tidak dapat dijamin secara literal |
| Unlimited concurrent requests | Tidak mungkin secara fisik |
| Unlimited input/output | Harus menggunakan bounded streaming |
| Frontier intelligence | Target penelitian jangka panjang |
| AI paling ringan di dunia | Belum dapat diklaim tanpa benchmark independen |
| Belajar tanpa sumber kebenaran | Tidak dapat menjamin pengetahuan baru yang benar |
| Automatic perfect reasoning | Tidak realistis sebagai jaminan universal |

Tujuan terbesar kita adalah mendorong batas-batas tersebut sejauh mungkin melalui bukti.

---

# 05. Paradigma Frozen Core, Living Skills

Kamu mengatakan bahwa model ini memiliki dataset beku karena fokusnya adalah mesin logika dan router.

Menurutku, kita dapat memperjelasnya menjadi empat komponen.

```text
RED BEAN 1
│
├── FROZEN CORE
│     ├── Arithmetic primitives
│     ├── Logic operations
│     ├── Parsers
│     ├── Verification rules
│     └── Execution semantics
│
├── IMMUTABLE BASELINE
│     ├── Reference challenges
│     ├── Ground-truth fixtures
│     ├── Validation datasets
│     └── Regression tests
│
├── LEARNABLE ROUTER
│     ├── Feature weights
│     ├── Expert selection
│     ├── Task classification
│     └── Confidence calibration
│
└── EVOLVING RBN
      ├── Learned associations
      ├── Skill definitions
      ├── Verified procedures
      ├── Knowledge records
      └── Evaluation evidence
```

Dengan demikian, tidak terjadi kontradiksi antara model yang beku dan model yang belajar.

Yang tetap:

- Definisi operasi dasar.
- Aturan validasi.
- Dataset referensi tertentu.
- Model baseline yang menjadi pembanding.

Yang dapat berkembang:

- Bobot router.
- Representasi bahasa.
- Katalog kemampuan.
- Pengetahuan eksternal.
- Strategi penyelesaian.
- Komposisi prosedur yang telah diverifikasi.

---

# 06. The Intelligence Equation

Aku mengusulkan abstraksi awal:

\[
Y=V(E_{R(P(X),W)}(P(X),K))
\]

Dengan:

- \(X\): input multimodal.
- \(P\): parser atau perception encoder.
- \(W\): bobot router yang dapat dipelajari.
- \(R\): router.
- \(E\): expert yang dipilih.
- \(K\): knowledge dan skills dari `.rbn`.
- \(V\): verifier.
- \(Y\): hasil.

Untuk proses pembelajaran:

\[
W_{t+1}=U(W_t,X_t,Y_t,T_t)
\]

Dengan:

- \(U\): learning update.
- \(T_t\): target atau feedback yang dapat dipercaya.

Untuk penyimpanan kemampuan:

\[
K_{t+1}=K_t\cup A_t
\]

Dengan \(A_t\) merupakan artifact yang diterima melalui mekanisme validasi.

Secara lebih umum:

```text
Intelligence Capability =
Representation
+ Routing
+ Available Operations
+ Composition
+ Knowledge
+ Verification
+ Learning
```

Ini merupakan kerangka konseptual penelitian, bukan persamaan yang dapat menentukan tingkat kecerdasan umum secara numerik.

---

# BAGIAN III — RED BEAN 1 ARCHITECTURE

# 07. Six Fundamental Operations

Kita pertahankan fondasi enam operasi RB3, tetapi disederhanakan untuk RB1.

| ID | Operation | Fungsi |
|---|---|---|
| R1 | SELECT | Memilih representasi atau expert |
| R2 | RELATE | Menghubungkan input dengan struktur tugas |
| R3 | TRANSFORM | Mengubah data |
| R4 | COMPOSE | Menyusun operasi |
| R5 | COMPARE | Membandingkan hasil |
| R6 | VERIFY | Memeriksa kebenaran |

Pada RB1 tahap awal, `COMPOSE` dibatasi.

Kita belum meminta mesin menemukan algoritma umum secara bebas.

Kita memberikan primitive yang terdefinisi dan menguji apakah mesin dapat memilihnya dengan benar dari challenge.

```text
Challenge:
[2, 3, 4] → 9
[7, 1, 2] → 10
[5, 8, 2] → 15
```

Mesin mencoba kandidat:

```text
SUM
MIN
MAX
COUNT
RANGE
SUM_OF_SQUARES
```

Hasil:

| Candidate | Challenge 1 | Challenge 2 | Challenge 3 |
|---|---:|---:|---:|
| SUM | 9 | 10 | 15 |
| MIN | 2 | 1 | 2 |
| MAX | 4 | 7 | 8 |
| COUNT | 3 | 3 | 3 |
| RANGE | 2 | 6 | 6 |
| SUM_OF_SQUARES | 29 | 54 | 93 |

Kandidat yang konsisten:

```text
SUM
```

Kemudian challenge diberi instruksi:

```text
jumlahkan
```

Router belajar bahwa fitur bahasa tersebut berkaitan dengan expert `SUM`.

Jika pengguna memberikan:

```text
jumlahkan
[100, 200, 300]
```

Mesin dapat memilih expert dan menghasilkan:

```text
600
```

Ini merupakan bentuk **inductive program selection** sederhana.

Bukan sekadar menyimpan jawaban 9, 10, dan 15.

Mesin memilih aturan yang dapat diterapkan pada input yang berbeda.

Namun, ruang aturan yang dapat ditemukan masih dibatasi oleh expert yang tersedia.

---

# 08. Multimodal Input First

Aku setuju dengan keputusanmu untuk mendahulukan kemampuan menyerap berbagai input daripada kemampuan menghasilkan seluruh jenis output.

Kita pisahkan:

```text
MULTIMODAL INPUT
       ↓
UNIFIED REPRESENTATION
       ↓
LOGIC AND ROUTING
       ↓
STRUCTURED OUTPUT
```

## 08.1 Modality roadmap

| Modality | Tahap awal | Tahap lanjut |
|---|---|---|
| Text | Keyword dan lexical features | Semantic encoder |
| Numbers | Typed integer sequence | Mathematical expression |
| Image | Pixel/shape measurement | Learned visual encoder |
| Audio | Signal features | Speech and event recognition |
| Video | Frames and temporal features | Temporal reasoning |
| CSV | Rows and columns | Table understanding |
| JSON | Typed structures | Schema reasoning |
| PDF | Extracted document content | Layout understanding |
| Source code | Syntax and AST | Program reasoning |
| Geometry | Coordinates and dimensions | CAD reasoning |
| Sensors | Numeric streams | Temporal anomaly reasoning |
| RBN | Native skill ingestion | Dynamic modular intelligence |

## 08.2 Common representation

```text
TEXT ────────────────┐
                    │
IMAGE ───────────────┤
                    │
AUDIO ───────────────┤
                    │
VIDEO ───────────────┤
                    ▼
TABLE ──────► UNIVERSAL TASK REPRESENTATION
                    │
GEOMETRY ────────────┤
                    │
SENSOR ──────────────┤
                    │
RBN ─────────────────┘
                    │
                    ▼
              REASONING CORE
```

Perlu diingat:

Mengubah gambar menjadi sekumpulan angka belum berarti memahami isi gambar.

Mengubah audio menjadi frequency spectrum belum berarti memahami percakapan.

Mengubah teks menjadi bytes belum berarti memahami makna.

Karena itu, setiap modality membutuhkan mekanisme representasi yang sesuai dan evaluasi terpisah.

---

# 09. Universal Streaming Runtime

Aku ingin mempertahankan ambisimu untuk tidak memiliki pembatasan token, request, atau konteks buatan.

Tetapi kita ubah sasaran teknisnya menjadi:

# **No Artificial Provider-Imposed Limits**

Artinya:

- Tidak ada biaya per token dari provider.
- Tidak ada kuota harian buatan pada core.
- Tidak ada kewajiban login.
- Tidak ada pembatasan jumlah prompt karena paket berlangganan.
- Tidak harus menggunakan layanan inference eksternal.
- Tidak ada context window provider yang dipaksakan pada operasi deterministik.
- Pengguna dapat mengatur resource budget sesuai hardware.

## 09.1 Streaming model

```text
INPUT STREAM
     │
     ▼
BOUNDED CHUNK
     │
     ▼
PARSER
     │
     ▼
TASK STATE
     │
     ▼
REASONING
     │
     ├── Continue
     ├── Emit Partial Result
     ├── Retrieve Knowledge
     └── Finalize
```

Sebagai contoh, untuk menghitung jumlah satu miliar angka, kita tidak harus menyimpan seluruh angka tersebut secara bersamaan.

Secara konseptual:

\[
S_{t+1}=S_t+x_{t+1}
\]

Dengan kebijakan numeric range yang sesuai, kita hanya perlu state agregasi.

Tetapi apabila tugasnya adalah mengingat setiap karakter dari satu miliar angka untuk dikembalikan nanti, informasi tersebut harus tersimpan di suatu tempat.

Tidak ada cara umum untuk menyimpan informasi arbitrer tanpa menggunakan kapasitas penyimpanan yang sepadan.

## 09.2 Context architecture

```text
L0 — Registers
L1 — Immediate task state
L2 — Working memory
L3 — Session memory
L4 — Indexed RBN
L5 — External local storage
L6 — Optional user-authorized knowledge sources
```

Target RB1 adalah memproses stream yang lebih panjang dari working memory melalui chunking, aggregation, retrieval, dan penyimpanan eksternal jika diizinkan.

Bukan menjanjikan memori fisik tak terbatas.

---

# 10. Red Bean Expert Registry

Setiap expert memiliki kontrak.

```yaml
expert_id: RB1-MATH-SUM-001

name: Integer Summation

input:
  type: integer_sequence

output:
  type: integer

properties:
  deterministic: true
  streaming_capable: true
  network_required: false
  external_model_required: false

verification:
  method: independent_reference

limits:
  overflow_policy: reject
```

## 10.1 Initial experts

### Mathematical

- SUM.
- COUNT.
- MIN.
- MAX.
- RANGE.
- SUM_OF_SQUARES.
- Mean.
- Median.
- Variance.
- Unit conversion.
- Geometry measurement.

### Logical

- AND.
- OR.
- NOT.
- Implication.
- Equality.
- Comparison.
- Rule matching.
- Constraint checking.

### Structural

- Sorting.
- Grouping.
- Filtering.
- Deduplication.
- Table joining.
- Pattern extraction.

### Visual

- Pixel counting.
- Histograms.
- Connected components.
- Bounding boxes.
- Edge features.
- Shape measurement.
- OCR adapter.

### Language

- Lexical segmentation.
- Intent classification.
- Entity extraction.
- Grammar parsing.
- Semantic mapping.
- Controlled generation.

### Engineering

Suatu hari dapat digunakan untuk Cermaga:

- Area.
- Volume.
- Dimension.
- Cost.
- Material quantity.
- Coordinate transformation.
- Geometry validation.
- Constraint verification.

### Program reasoning

- Structured expression evaluation.
- Restricted declarative procedures.
- Syntax tree analysis.
- Test-case generation.
- Source artifact generation berdasarkan template terverifikasi.

Runner untuk prosedur yang dipelajari harus memiliki batas eksekusi dan izin yang jelas. Artifact baru tidak boleh otomatis memperoleh kemampuan menjalankan perintah sistem atau mengubah source runtime.

---

# BAGIAN IV — SELF-LEARNING AND SELF-UPGRADE

# 11. Red Bean Challenge Engine

Aku ingin menjadikan challenge sebagai sistem pembelajaran utama.

Bukan hanya fitur tambahan.

# **RB-CHALLENGE**

```text
/challenges/
│
├── manual/
├── generated/
├── training/
├── validation/
├── held_out/
├── regression/
├── accepted/
├── rejected/
└── research/
```

## 11.1 Challenge record

```json
{
  "challenge_id": "RB1-CH-000001",
  "modality": "numeric",
  "instruction": "jumlahkan",
  "examples": [
    {
      "input": [2, 3, 4],
      "expected": 9
    },
    {
      "input": [10, 20, 30],
      "expected": 60
    }
  ],
  "allowed_experts": [
    "SUM",
    "MAX",
    "MIN",
    "COUNT"
  ],
  "verification": "exact_integer"
}
```

## 11.2 Learning pipeline

```text
Receive Challenge
       ↓
Parse Examples
       ↓
Discover Candidate Operations
       ↓
Reject Inconsistent Candidates
       ↓
Detect Ambiguity
       ↓
Train Router
       ↓
Run Held-Out Validation
       ↓
Compare With Baseline
       ↓
Generate Candidate RBN
       ↓
Review and Promotion
```

## 11.3 Ambiguity handling

Contoh:

```text
[2, 2] → 4
```

Kemungkinan aturan:

- Penjumlahan.
- Perkalian.
- Dua kali angka pertama.
- Konstanta 4.
- Banyak aturan lain.

Satu contoh tidak cukup untuk menentukan tujuan secara universal.

Dalam ruang expert yang tersedia, apabila beberapa expert menghasilkan nilai yang sama pada seluruh training examples, RB1 harus melaporkan:

```text
AMBIGUOUS_CHALLENGE
```

Kemudian meminta atau menghasilkan contoh pembeda yang dapat diverifikasi.

Ini jauh lebih baik daripada berpura-pura sudah memahami tugas.

---

# 12. Lima Tingkatan Self-Learning

| Level | Kemampuan |
|---|---|
| SL0 | Menjalankan expert yang tersedia |
| SL1 | Belajar memetakan perintah ke expert dari contoh |
| SL2 | Membuat latihan tambahan menggunakan oracle yang diketahui |
| SL3 | Menyusun operasi baru dari primitive yang telah diverifikasi |
| SL4 | Memperbaiki strategi berdasarkan evaluasi dan regression tests |
| SL5 | Mengusulkan arsitektur atau algorithm improvements untuk diuji |

RB1 v0.1 yang akan kita buat di bawah berada terutama pada **SL0 dan SL1**.

Kita belum akan menyebutnya mampu melakukan self-improvement umum.

Tujuan berikutnya adalah SL2.

## 12.1 Self-generated practice

Misalnya mesin telah mengetahui operasi penjumlahan.

Mesin dapat menghasilkan:

```text
[12, 35, 7] → 54
[19, -2, 5] → 22
[0, 0, 0] → 0
```

Untuk melatih representasi, routing, atau ketahanan terhadap variasi input.

Tetapi jika expert dan evaluator menggunakan implementasi salah yang sama, self-training dapat memperkuat kesalahan.

Karena itu, diperlukan:

- Independent reference implementation.
- Analytical identities.
- Metamorphic tests.
- Human-reviewed examples.
- Held-out datasets.
- Cross-checking.

Contoh metamorphic property:

\[
a+b=b+a
\]

\[
(a+b)+c=a+(b+c)
\]

Pengujian tetap harus mempertimbangkan aturan representasi numerik dan overflow.

Self-training tidak boleh disamakan dengan kemampuan menciptakan kebenaran baru tanpa sumber bukti.

---

# 13. RB-GROW — Controlled Self-Upgrade

Aku mengusulkan sistem:

# **Red Bean Growth Engine**

```text
CURRENT MODEL
      │
      ▼
CHALLENGE ANALYSIS
      │
      ▼
CANDIDATE LEARNING
      │
      ▼
SHADOW MODEL
      │
      ▼
REGRESSION TESTING
      │
      ├── Improved?
      ├── Correct?
      ├── Efficient?
      ├── Compatible?
      └── No Critical Regression?
      │
      ▼
PROMOTION REVIEW
      │
      ▼
NEW VERSION
```

## 13.1 Self-upgrade scope

Boleh dilakukan secara terkontrol:

- Mengubah bobot router.
- Menambahkan knowledge records.
- Menambahkan asosiasi bahasa.
- Memperbaiki decision thresholds.
- Menambahkan procedure yang valid dalam DSL terbatas.
- Menghasilkan candidate `.rbn`.
- Menghasilkan laporan.
- Menghasilkan source artifact untuk ditinjau.

Tidak dilakukan secara otomatis tanpa otorisasi:

- Mengganti runtime executable.
- Memasang software eksternal.
- Mengubah izin sistem.
- Menjalankan source code sembarang.
- Menghapus dataset baseline.
- Mengganti verifier agar suatu hasil terlihat berhasil.
- Menghapus evidence kegagalan.

## 13.2 Model promotion

```text
models/
├── baseline/
│   └── rb1-v0.1.0.rbn
├── candidates/
│   └── rb1-candidate-0001.rbn
├── active/
│   └── rb1-active.rbn
├── archived/
└── rejected/
```

Model lama tidak langsung dihapus.

Jika candidate ternyata lebih buruk, pengguna dapat kembali ke model sebelumnya.

---

# BAGIAN V — THE RBN ECOSYSTEM

# 14. Native `.rbn` Architecture

Kita mempertahankan arah format yang sebelumnya dibahas untuk RB3, tetapi RB1 menggunakan profil yang jauh lebih sederhana.

Secara konseptual:

```text
RBN CONTAINER
│
├── FORMAT HEADER
├── MANIFEST
├── INDEX
├── PAYLOAD
├── OPTIONAL EVIDENCE
└── OPTIONAL INTEGRITY METADATA
```

Jenis RBN masa depan:

| Type | Fungsi |
|---|---|
| `RB1_ROUTER` | Learned routing weights |
| `RB1_SKILL` | Verified skill definition |
| `RB1_KNOWLEDGE` | Structured knowledge |
| `RB1_CHALLENGE` | Challenge package |
| `RB1_EVALUATION` | Evaluation records |
| `RB1_LANGUAGE` | Language mapping |
| `RB1_VISION` | Visual encoder weights |
| `RB1_AUDIO` | Audio encoder weights |
| `RB1_PROCEDURE` | Restricted procedure |
| `RB1_BUNDLE` | Multiple components |

Untuk implementasi pertama, kita gunakan `.rbn` profil `RB1_ROUTER_LAB_V1` yang mudah dibaca dan diperiksa manusia.

Profil ini sengaja belum dinyatakan kompatibel dengan binary container `RBN3CORE` RB3 karena keduanya perlu menjalani interoperabilitas tersendiri.

## 14.1 Contoh hasil RBN pertama

```text
RB1_ROUTER_LAB_V1
jumlahkan SUM 1
jumlahkan MIN -1
terbesar MAX 1
...
```

Nilai bobot aktual diperoleh dari proses training.

Model disimpan sebagai sparse feature weights.

Keuntungannya:

- Tidak memerlukan framework neural besar.
- Dapat dibaca manusia.
- Dapat dibandingkan antarversi.
- Dapat dimuat kembali.
- Dapat dipelajari secara bertahap.
- Dapat didistribusikan sebagai open weights milik proyek.

Namun, format pertama belum memiliki integritas dan autentikasi production-grade. Karena itu, gunakan hanya model yang dibuat sendiri atau sumber tepercaya selama tahap laboratorium.

---

# 15. Open-Weight Strategy

Aku menyarankan memisahkan beberapa jenis lisensi.

| Komponen | Kandidat kebijakan |
|---|---|
| Runtime source | Open-source atau proprietary sesuai keputusanmu |
| Router weights | Open-weight license |
| Public challenge fixtures | Permissive dataset license apabila haknya dimiliki |
| Knowledge cartridges | Sesuai sumber masing-masing |
| Personal RBN | Private by default |
| Enterprise RBN | Managed license |
| Research benchmarks | Reproducible distribution |

Open-weight tidak otomatis berarti open-source.

Jika nanti kamu benar-benar ingin mendorong penelitian dunia, kamu dapat mempertimbangkan untuk membuka:

- Source baseline RB1.
- Bobot router baseline.
- Dataset buatan sendiri.
- Metode benchmark.
- Hasil positif dan negatif.

Sedangkan integrasi enterprise, produk komersial, dan pengetahuan privat dapat tetap memiliki kebijakan berbeda.

Untuk sekarang, jangan menambahkan lisensi final sebelum kamu menentukan pilihan distribusinya.

---

# BAGIAN VI — LET'S ACTUALLY BUILD IT

# 16. RED BEAN 1 v0.1.0

## THE FIRST LIVING PROTOTYPE

Sekarang kita mulai membuat source code.

Aku memilih C++20 karena selaras dengan arah pengembangan RB3 sebelumnya.

### Prototipe pertama ini dirancang memiliki:

- Native C++20.
- Tidak membutuhkan Python.
- Tidak membutuhkan PyTorch.
- Tidak membutuhkan TensorFlow.
- Tidak membutuhkan ONNX Runtime.
- Tidak membutuhkan GPU.
- Tidak membutuhkan API key.
- Tidak membutuhkan internet.
- Tidak membutuhkan dependency pihak ketiga.
- Multimodal input awal berupa teks, angka, dan citra biner PBM.
- Enam deterministic experts.
- Inductive expert selection.
- Trainable sparse perceptron router.
- Native experimental `.rbn`.
- Ingestion dan incremental training menggunakan model sebelumnya.
- Held-out verification.
- Unknown/ambiguous rejection.
- Structured inference.
- Streaming request secara sequential melalui stdin.
- Artifact model hasil training.
- Unit and regression self-test.

### Yang belum tersedia:

- Pemahaman bahasa alami umum.
- Pemahaman foto dengan jaringan visual.
- Audio dan video.
- Generasi bahasa.
- Automatic unrestricted program discovery.
- General-purpose reasoning.
- Concurrent serving.
- Autonomous continual learning daemon.
- Production RBN security.
- Frontier model capability.

**Ini adalah prototipe AI kecil yang dapat belajar routing expert, bukan LLM frontier yang telah selesai.**

---

# 17. Struktur Project

Buat folder:

```text
red-bean-1/
│
├── CMakeLists.txt
├── .gitignore
│
├── src/
│   └── main.cpp
│
├── data/
│   ├── train.txt
│   ├── validation.txt
│   ├── upgrade_train.txt
│   ├── upgrade_validation.txt
│   └── sample.pbm
│
├── models/
├── reports/
└── build/
```

Untuk versi pertama, kita menggunakan satu source file inti agar mudah kamu pelajari, kompilasi, dan audit.

Nanti setelah arsitekturnya terbukti, baru kita pecah menjadi module yang terpisah.

---

# 18. Source Code — `CMakeLists.txt`

```cmake
cmake_minimum_required(VERSION 3.20)

project(
    RedBean1
    VERSION 0.1.0
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(rb1
    src/main.cpp
)

if(MSVC)
    target_compile_options(rb1 PRIVATE
        /W4
        /permissive-
        /EHsc
    )
else()
    target_compile_options(rb1 PRIVATE
        -Wall
        -Wextra
        -Wpedantic
    )
endif()

include(CTest)

if(BUILD_TESTING)
    add_test(
        NAME rb1_selftest
        COMMAND rb1 selftest
    )
endif()
```

---

# 19. Source Code Lengkap — `src/main.cpp`

Berikut implementasi reference pertama.

```cpp
// Red Bean 1 — The Seed
// Version 0.1.0
// Copyright (c) 2026 Muhammad_Afgan.
//
// Experimental sparse expert routing system.
// C++20 standard library only.

#include <algorithm>
#include <array>
#include <charconv>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <optional>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

namespace rb1 {

using Integer = std::int64_t;
using Values = std::vector<Integer>;

constexpr std::size_t MAX_VALUES = 65536;
constexpr std::size_t MAX_INSTRUCTION = 512;
constexpr std::size_t MAX_FEATURES = 16384;
constexpr std::size_t MAX_EXAMPLES = 10000;
constexpr std::size_t MAX_LINE = 1024 * 1024;
constexpr std::size_t MAX_DATA_BYTES = 32 * 1024 * 1024;

constexpr Integer MAX_ABS_VALUE = 1000000;
constexpr Integer MAX_WEIGHT = 1000000;

constexpr std::size_t EXPERT_COUNT = 6;

constexpr std::array<std::string_view, EXPERT_COUNT>
EXPERT_NAMES = {
    "SUM",
    "MIN",
    "MAX",
    "COUNT",
    "RANGE",
    "SQUARE_SUM"
};

using Weights = std::array<Integer, EXPERT_COUNT>;

enum class Expert : std::size_t {
    Sum = 0,
    Min = 1,
    Max = 2,
    Count = 3,
    Range = 4,
    SquareSum = 5
};

std::string trim(const std::string& input) {
    const auto first = input.find_first_not_of(" \t\r\n");

    if (first == std::string::npos) {
        return {};
    }

    const auto last = input.find_last_not_of(" \t\r\n");

    return input.substr(first, last - first + 1);
}

bool read_bounded_line(
    std::istream& input,
    std::string& line
) {
    line.clear();

    char ch = 0;

    while (input.get(ch)) {
        if (ch == '\n') {
            return true;
        }

        if (line.size() >= MAX_LINE) {
            throw std::runtime_error("Input line too large");
        }

        line.push_back(ch);
    }

    if (input.bad()) {
        throw std::runtime_error("Stream read failed");
    }

    return !line.empty();
}

Integer parse_integer(const std::string& text) {
    Integer value = 0;

    const char* begin = text.data();
    const char* end = text.data() + text.size();

    const auto result = std::from_chars(
        begin,
        end,
        value
    );

    if (result.ec != std::errc{} ||
        result.ptr != end) {
        throw std::runtime_error(
            "Invalid integer: " + text
        );
    }

    return value;
}

std::set<std::string> features(
    const std::string& instruction
) {
    if (instruction.size() > MAX_INSTRUCTION) {
        throw std::runtime_error(
            "Instruction too long"
        );
    }

    std::set<std::string> result;
    std::string token;

    const auto flush = [&]() {
        if (!token.empty()) {
            result.insert(token);
            token.clear();
        }
    };

    for (unsigned char c : instruction) {
        if (c >= 'A' && c <= 'Z') {
            token.push_back(
                static_cast<char>(c - 'A' + 'a')
            );
        } else if (
            (c >= 'a' && c <= 'z') ||
            (c >= '0' && c <= '9') ||
            c == '_'
        ) {
            token.push_back(static_cast<char>(c));
        } else {
            flush();
        }
    }

    flush();

    return result;
}

void validate_values(const Values& values) {
    if (values.empty()) {
        throw std::runtime_error(
            "Empty input sequence"
        );
    }

    if (values.size() > MAX_VALUES) {
        throw std::runtime_error(
            "Too many input values"
        );
    }

    for (Integer value : values) {
        if (value < -MAX_ABS_VALUE ||
            value > MAX_ABS_VALUE) {
            throw std::runtime_error(
                "Input value outside supported range"
            );
        }
    }
}

Values parse_numbers(const std::string& text) {
    std::string normalized = text;

    for (char& c : normalized) {
        if (c == ',') {
            c = ' ';
        }
    }

    std::istringstream input(normalized);

    Values values;
    std::string token;

    while (input >> token) {
        if (values.size() >= MAX_VALUES) {
            throw std::runtime_error(
                "Numeric sequence too large"
            );
        }

        values.push_back(parse_integer(token));
    }

    validate_values(values);

    return values;
}

// PBM P1 parser.
//
// Visual representation:
// Every image row becomes one numeric feature:
// the number of black pixels in that row.
//
// This is a basic visual measurement encoder,
// not general-purpose image understanding.

Values parse_pbm(std::istream& input) {
    std::string token;
    std::size_t bytes_read = 0;

    const auto next_token = [&]() -> std::string {
        std::string result;
        bool comment = false;

        char c = 0;

        while (input.get(c)) {
            ++bytes_read;

            if (bytes_read > MAX_DATA_BYTES) {
                throw std::runtime_error(
                    "PBM input exceeds byte budget"
                );
            }

            if (comment) {
                if (c == '\n') {
                    comment = false;
                }

                continue;
            }

            if (c == '#') {
                comment = true;

                if (!result.empty()) {
                    while (input.get(c)) {
                        ++bytes_read;

                        if (bytes_read > MAX_DATA_BYTES) {
                            throw std::runtime_error(
                                "PBM input too large"
                            );
                        }

                        if (c == '\n') {
                            break;
                        }
                    }

                    return result;
                }

                continue;
            }

            if (
                c == ' ' ||
                c == '\t' ||
                c == '\r' ||
                c == '\n'
            ) {
                if (!result.empty()) {
                    return result;
                }

                continue;
            }

            if (result.size() >= 64) {
                throw std::runtime_error(
                    "PBM token too long"
                );
            }

            result.push_back(c);
        }

        if (input.bad()) {
            throw std::runtime_error(
                "PBM read failed"
            );
        }

        return result;
    };

    if (next_token() != "P1") {
        throw std::runtime_error(
            "Only ASCII PBM P1 is supported"
        );
    }

    const Integer width = parse_integer(next_token());
    const Integer height = parse_integer(next_token());

    if (
        width <= 0 ||
        height <= 0 ||
        width > 4096 ||
        height > 4096
    ) {
        throw std::runtime_error(
            "Invalid PBM dimensions"
        );
    }

    constexpr Integer MAX_PIXELS = 4000000;

    if (width * height > MAX_PIXELS) {
        throw std::runtime_error(
            "PBM pixel budget exceeded"
        );
    }

    Values rows;
    rows.reserve(static_cast<std::size_t>(height));

    for (Integer y = 0; y < height; ++y) {
        Integer black_pixels = 0;

        for (Integer x = 0; x < width; ++x) {
            token = next_token();

            if (token == "1") {
                ++black_pixels;
            } else if (token != "0") {
                throw std::runtime_error(
                    "PBM pixel must be 0 or 1"
                );
            }
        }

        rows.push_back(black_pixels);
    }

    if (!next_token().empty()) {
        throw std::runtime_error(
            "Unexpected trailing PBM data"
        );
    }

    validate_values(rows);

    return rows;
}

Values load_pbm(const std::string& path) {
    std::ifstream input(path);

    if (!input) {
        throw std::runtime_error(
            "Cannot open PBM image"
        );
    }

    return parse_pbm(input);
}

Values parse_payload(const std::string& value) {
    const std::string text = trim(value);

    if (text.starts_with("P1:")) {
        std::istringstream image(
            "P1 " + text.substr(3)
        );

        return parse_pbm(image);
    }

    return parse_numbers(text);
}

// The input constraints guarantee that all six
// operations below fit into signed 64-bit integers.
//
// Maximum square sum:
// 65536 * 1,000,000^2
// = 65,536,000,000,000,000
// < INT64_MAX.

Integer execute(
    Expert expert,
    const Values& values
) {
    validate_values(values);

    switch (expert) {
        case Expert::Sum: {
            Integer result = 0;

            for (Integer value : values) {
                result += value;
            }

            return result;
        }

        case Expert::Min: {
            return *std::min_element(
                values.begin(),
                values.end()
            );
        }

        case Expert::Max: {
            return *std::max_element(
                values.begin(),
                values.end()
            );
        }

        case Expert::Count: {
            return static_cast<Integer>(
                values.size()
            );
        }

        case Expert::Range: {
            const auto bounds =
                std::minmax_element(
                    values.begin(),
                    values.end()
                );

            return *bounds.second - *bounds.first;
        }

        case Expert::SquareSum: {
            Integer result = 0;

            for (Integer value : values) {
                result += value * value;
            }

            return result;
        }
    }

    throw std::runtime_error("Unknown expert");
}

std::size_t expert_id(const std::string& name) {
    for (
        std::size_t i = 0;
        i < EXPERT_COUNT;
        ++i
    ) {
        if (EXPERT_NAMES[i] == name) {
            return i;
        }
    }

    throw std::runtime_error(
        "Unknown expert name: " + name
    );
}

struct Example {
    std::string instruction;
    Values values;
    Integer expected = 0;
};

std::vector<Example> load_examples(
    const std::string& path
) {
    std::ifstream input(path);

    if (!input) {
        throw std::runtime_error(
            "Cannot open challenge dataset"
        );
    }

    std::vector<Example> result;

    std::string line;
    std::size_t total_bytes = 0;

    while (read_bounded_line(input, line)) {
        total_bytes += line.size() + 1;

        if (total_bytes > MAX_DATA_BYTES) {
            throw std::runtime_error(
                "Challenge dataset too large"
            );
        }

        line = trim(line);

        if (line.empty() || line.front() == '#') {
            continue;
        }

        if (result.size() >= MAX_EXAMPLES) {
            throw std::runtime_error(
                "Too many examples"
            );
        }

        const auto first = line.find('|');

        if (first == std::string::npos) {
            throw std::runtime_error(
                "Missing first separator"
            );
        }

        const auto second =
            line.find('|', first + 1);

        if (
            second == std::string::npos ||
            line.find('|', second + 1)
                != std::string::npos
        ) {
            throw std::runtime_error(
                "Invalid challenge format"
            );
        }

        Example example;

        example.instruction = trim(
            line.substr(0, first)
        );

        if (features(example.instruction).empty()) {
            throw std::runtime_error(
                "Instruction has no features"
            );
        }

        example.values = parse_payload(
            line.substr(
                first + 1,
                second - first - 1
            )
        );

        example.expected = parse_integer(
            trim(line.substr(second + 1))
        );

        result.push_back(std::move(example));
    }

    if (result.empty()) {
        throw std::runtime_error(
            "No challenge examples"
        );
    }

    return result;
}

// Induce an expert from input-output examples.
// No expert label is supplied by the dataset.

std::size_t induce_expert(
    const std::vector<const Example*>& group
) {
    if (group.size() < 2) {
        throw std::runtime_error(
            "At least two examples are required"
        );
    }

    std::set<Values> distinct_inputs;

    for (const Example* example : group) {
        distinct_inputs.insert(example->values);
    }

    if (distinct_inputs.size() < 2) {
        throw std::runtime_error(
            "Examples must contain distinct inputs"
        );
    }

    std::vector<std::size_t> candidates;

    for (
        std::size_t i = 0;
        i < EXPERT_COUNT;
        ++i
    ) {
        bool matches = true;

        for (const Example* example : group) {
            const Integer actual = execute(
                static_cast<Expert>(i),
                example->values
            );

            if (actual != example->expected) {
                matches = false;
                break;
            }
        }

        if (matches) {
            candidates.push_back(i);
        }
    }

    if (candidates.empty()) {
        throw std::runtime_error(
            "NO_MATCHING_EXPERT"
        );
    }

    if (candidates.size() != 1) {
        throw std::runtime_error(
            "AMBIGUOUS_CHALLENGE"
        );
    }

    return candidates.front();
}

struct RoutingDecision {
    bool known = false;
    std::size_t expert = 0;
    Integer margin = 0;
};

class Router {
public:
    using Storage = std::map<std::string, Weights>;

    Weights scores(
        const std::string& instruction
    ) const {
        Weights result{};

        for (const auto& token : features(instruction)) {
            const auto it = weights_.find(token);

            if (it == weights_.end()) {
                continue;
            }

            for (
                std::size_t i = 0;
                i < EXPERT_COUNT;
                ++i
            ) {
                result[i] += it->second[i];
            }
        }

        return result;
    }

    RoutingDecision predict(
        const std::string& instruction
    ) const {
        const Weights current = scores(instruction);

        std::size_t best = 0;

        for (
            std::size_t i = 1;
            i < EXPERT_COUNT;
            ++i
        ) {
            if (current[i] > current[best]) {
                best = i;
            }
        }

        Integer second =
            std::numeric_limits<Integer>::min();

        for (
            std::size_t i = 0;
            i < EXPERT_COUNT;
            ++i
        ) {
            if (i != best) {
                second = std::max(second, current[i]);
            }
        }

        RoutingDecision decision;

        decision.expert = best;
        decision.margin = current[best] - second;

        decision.known =
            current[best] > 0 &&
            decision.margin > 0;

        return decision;
    }

    bool learn(
        const std::string& instruction,
        std::size_t target
    ) {
        if (target >= EXPERT_COUNT) {
            throw std::runtime_error(
                "Invalid training target"
            );
        }

        const auto tokens = features(instruction);

        if (tokens.empty()) {
            throw std::runtime_error(
                "Training instruction is empty"
            );
        }

        const Weights current = scores(instruction);

        std::size_t competitor =
            target == 0 ? 1 : 0;

        for (
            std::size_t i = 0;
            i < EXPERT_COUNT;
            ++i
        ) {
            if (
                i != target &&
                current[i] > current[competitor]
            ) {
                competitor = i;
            }
        }

        if (
            current[target] > 0 &&
            current[target] >=
                current[competitor] + 1
        ) {
            return false;
        }

        // Multiclass perceptron update.

        for (const auto& token : tokens) {
            if (
                !weights_.contains(token) &&
                weights_.size() >= MAX_FEATURES
            ) {
                throw std::runtime_error(
                    "Feature budget exceeded"
                );
            }

            auto& row = weights_[token];

            if (
                row[target] >= MAX_WEIGHT ||
                row[competitor] <= -MAX_WEIGHT
            ) {
                throw std::runtime_error(
                    "Weight range exceeded"
                );
            }

            ++row[target];
            --row[competitor];
        }

        return true;
    }

    void train(
        const std::vector<Example>& examples
    ) {
        std::map<
            std::string,
            std::vector<const Example*>
        > groups;

        for (const auto& example : examples) {
            groups[example.instruction].push_back(
                &example
            );
        }

        std::map<std::string, std::size_t> targets;

        for (const auto& [instruction, group] : groups) {
            const std::size_t target =
                induce_expert(group);

            targets[instruction] = target;

            std::cout
                << "DISCOVERED "
                << instruction
                << " -> "
                << EXPERT_NAMES[target]
                << '\n';
        }

        constexpr std::size_t MAX_EPOCHS = 128;

        for (
            std::size_t epoch = 0;
            epoch < MAX_EPOCHS;
            ++epoch
        ) {
            std::size_t updates = 0;

            for (
                const auto& [instruction, target]
                : targets
            ) {
                if (learn(instruction, target)) {
                    ++updates;
                }
            }

            if (updates == 0) {
                for (
                    const auto& [instruction, target]
                    : targets
                ) {
                    const auto decision =
                        predict(instruction);

                    if (
                        !decision.known ||
                        decision.expert != target
                    ) {
                        throw std::runtime_error(
                            "Training consistency failure"
                        );
                    }
                }

                std::cout
                    << "TRAINING_CONVERGED "
                    << epoch + 1
                    << " epochs\n";

                return;
            }
        }

        throw std::runtime_error(
            "Router did not converge within epoch budget"
        );
    }

    void save(const std::string& path) const {
        if (weights_.empty()) {
            throw std::runtime_error(
                "Cannot save empty router"
            );
        }

        // Refuse ordinary overwrite of an existing
        // readable candidate artifact.
        {
            std::ifstream existing(path);

            if (existing.good()) {
                throw std::runtime_error(
                    "Output already exists; use a new path"
                );
            }
        }

        std::ofstream out(
            path,
            std::ios::out | std::ios::trunc
        );

        if (!out) {
            throw std::runtime_error(
                "Cannot create RBN model"
            );
        }

        out << "RB1_ROUTER_LAB_V1\n";

        for (const auto& [token, row] : weights_) {
            for (
                std::size_t i = 0;
                i < EXPERT_COUNT;
                ++i
            ) {
                if (row[i] != 0) {
                    out
                        << token
                        << ' '
                        << EXPERT_NAMES[i]
                        << ' '
                        << row[i]
                        << '\n';
                }
            }
        }

        out << "END_RB1\n";

        out.flush();

        if (!out) {
            throw std::runtime_error(
                "RBN write failed"
            );
        }

        out.close();

        if (!out) {
            throw std::runtime_error(
                "RBN close failed"
            );
        }
    }

    static Router load(const std::string& path) {
        std::ifstream input(path);

        if (!input) {
            throw std::runtime_error(
                "Cannot open RBN model"
            );
        }

        std::string line;

        if (
            !read_bounded_line(input, line) ||
            trim(line) != "RB1_ROUTER_LAB_V1"
        ) {
            throw std::runtime_error(
                "Unsupported RBN profile"
            );
        }

        Router router;
        bool completed = false;

        std::size_t total_bytes = 0;

        while (read_bounded_line(input, line)) {
            total_bytes += line.size() + 1;

            if (total_bytes > MAX_DATA_BYTES) {
                throw std::runtime_error(
                    "RBN model too large"
                );
            }

            line = trim(line);

            if (line == "END_RB1") {
                completed = true;
                break;
            }

            std::istringstream record(line);

            std::string token;
            std::string expert;
            std::string value_text;
            std::string extra;

            if (
                !(record >> token >> expert >> value_text) ||
                (record >> extra)
            ) {
                throw std::runtime_error(
                    "Invalid RBN record"
                );
            }

            const auto parsed_features =
                features(token);

            if (
                parsed_features.size() != 1 ||
                *parsed_features.begin() != token
            ) {
                throw std::runtime_error(
                    "Invalid RBN feature"
                );
            }

            const Integer value =
                parse_integer(value_text);

            if (
                value == 0 ||
                value < -MAX_WEIGHT ||
                value > MAX_WEIGHT
            ) {
                throw std::runtime_error(
                    "Invalid RBN weight"
                );
            }

            if (
                !router.weights_.contains(token) &&
                router.weights_.size() >= MAX_FEATURES
            ) {
                throw std::runtime_error(
                    "RBN feature budget exceeded"
                );
            }

            const auto id = expert_id(expert);

            auto& row = router.weights_[token];

            if (row[id] != 0) {
                throw std::runtime_error(
                    "Duplicate RBN weight"
                );
            }

            row[id] = value;
        }

        if (!completed || router.weights_.empty()) {
            throw std::runtime_error(
                "Incomplete or empty RBN"
            );
        }

        if (input.peek() != std::char_traits<char>::eof()) {
            throw std::runtime_error(
                "Unexpected trailing RBN data"
            );
        }

        if (input.bad()) {
            throw std::runtime_error(
                "RBN read failed"
            );
        }

        return router;
    }

    std::size_t feature_count() const {
        return weights_.size();
    }

    std::size_t nonzero_weights() const {
        std::size_t result = 0;

        for (const auto& [token, row] : weights_) {
            (void)token;

            for (Integer weight : row) {
                if (weight != 0) {
                    ++result;
                }
            }
        }

        return result;
    }

    bool operator==(const Router& other) const {
        return weights_ == other.weights_;
    }

private:
    Storage weights_;
};

struct Evaluation {
    std::size_t total = 0;
    std::size_t correct = 0;
    std::size_t incorrect = 0;
    std::size_t unknown = 0;
};

Evaluation evaluate(
    const Router& router,
    const std::vector<Example>& examples
) {
    Evaluation result;

    for (const auto& example : examples) {
        ++result.total;

        const auto decision =
            router.predict(example.instruction);

        if (!decision.known) {
            ++result.unknown;
            continue;
        }

        const Integer actual = execute(
            static_cast<Expert>(decision.expert),
            example.values
        );

        if (actual == example.expected) {
            ++result.correct;
        } else {
            ++result.incorrect;
        }
    }

    return result;
}

void print_evaluation(const Evaluation& evaluation) {
    std::cout
        << "TOTAL=" << evaluation.total << '\n'
        << "CORRECT=" << evaluation.correct << '\n'
        << "INCORRECT=" << evaluation.incorrect << '\n'
        << "UNKNOWN=" << evaluation.unknown << '\n';

    if (evaluation.total != 0) {
        const double accuracy =
            static_cast<double>(evaluation.correct) /
            static_cast<double>(evaluation.total);

        const double coverage =
            static_cast<double>(
                evaluation.total - evaluation.unknown
            ) /
            static_cast<double>(evaluation.total);

        std::cout
            << "ACCURACY=" << accuracy << '\n'
            << "COVERAGE=" << coverage << '\n';
    }
}

void validate_holdout(
    const std::vector<Example>& training,
    const std::vector<Example>& validation
) {
    std::set<Values> training_inputs;

    for (const auto& example : training) {
        training_inputs.insert(example.values);
    }

    for (const auto& example : validation) {
        if (training_inputs.contains(example.values)) {
            throw std::runtime_error(
                "Validation input also exists in training"
            );
        }
    }
}

void infer(
    const Router& router,
    const std::string& instruction,
    const Values& values
) {
    const auto decision = router.predict(instruction);

    if (!decision.known) {
        std::cout << "UNKNOWN\n";
        return;
    }

    const Integer result = execute(
        static_cast<Expert>(decision.expert),
        values
    );

    std::cout
        << "EXPERT="
        << EXPERT_NAMES[decision.expert]
        << " RESULT="
        << result
        << " ROUTER_MARGIN="
        << decision.margin
        << '\n';
}

void require(bool condition, const std::string& message) {
    if (!condition) {
        throw std::runtime_error(
            "SELFTEST FAILED: " + message
        );
    }
}

void selftest() {
    const Values values = {2, 3, 4};

    require(
        execute(Expert::Sum, values) == 9,
        "SUM"
    );

    require(
        execute(Expert::Min, values) == 2,
        "MIN"
    );

    require(
        execute(Expert::Max, values) == 4,
        "MAX"
    );

    require(
        execute(Expert::Count, values) == 3,
        "COUNT"
    );

    require(
        execute(Expert::Range, values) == 2,
        "RANGE"
    );

    require(
        execute(Expert::SquareSum, values) == 29,
        "SQUARE_SUM"
    );

    const Values negative = {-5, 2, 8};

    require(
        execute(Expert::Sum, negative) == 5,
        "Negative summation"
    );

    require(
        execute(Expert::Range, negative) == 13,
        "Negative range"
    );

    std::istringstream image(
        "P1\n"
        "3 3\n"
        "1 1 0\n"
        "1 1 1\n"
        "1 0 0\n"
    );

    const auto rows = parse_pbm(image);

    require(
        rows == Values({2, 3, 1}),
        "PBM row encoding"
    );

    require(
        execute(Expert::Sum, rows) == 6,
        "PBM black pixel count"
    );

    bool rejected = false;

    try {
        (void)parse_numbers("1000001");
    } catch (const std::exception&) {
        rejected = true;
    }

    require(rejected, "Input bounds");

    std::vector<Example> training = {
        {"jumlahkan", {2, 3, 4}, 9},
        {"jumlahkan", {7, 8}, 15},
        {"terbesar", {5, 7, 2}, 7},
        {"terbesar", {3, 8, 1}, 8}
    };

    Router router;
    router.train(training);

    const auto sum_decision =
        router.predict("tolong jumlahkan");

    require(
        sum_decision.known &&
        sum_decision.expert ==
            static_cast<std::size_t>(Expert::Sum),
        "Learned SUM routing"
    );

    const auto max_decision =
        router.predict("terbesar");

    require(
        max_decision.known &&
        max_decision.expert ==
            static_cast<std::size_t>(Expert::Max),
        "Learned MAX routing"
    );

    require(
        !router.predict("unrecognized").known,
        "Unknown rejection"
    );

    std::vector<Example> ambiguous = {
        {"ambiguous", {2, 2}, 2},
        {"ambiguous", {3, 3, 3}, 3}
    };

    rejected = false;

    try {
        Router candidate;
        candidate.train(ambiguous);
    } catch (const std::exception&) {
        rejected = true;
    }

    require(rejected, "Ambiguous challenges");

    std::cout << "SELFTEST PASS\n";
}

void usage() {
    std::cout
        << "Red Bean 1 v0.1.0 — THE SEED\n\n"

        << "Commands:\n"

        << "  rb1 version\n"

        << "  rb1 selftest\n"

        << "  rb1 train <train.txt> "
        << "<validation.txt> <candidate.rbn>\n"

        << "  rb1 upgrade <base.rbn> "
        << "<train.txt> <validation.txt> "
        << "<candidate.rbn>\n"

        << "  rb1 ask <model.rbn> "
        << "<instruction> <numbers>\n"

        << "  rb1 image <model.rbn> "
        << "<instruction> <image.pbm>\n"

        << "  rb1 stream <model.rbn>\n"

        << "  rb1 eval <model.rbn> <dataset.txt>\n"

        << "  rb1 inspect <model.rbn>\n"

        << "  rb1 core <EXPERT> <numbers>\n";
}

} // namespace rb1

int main(int argc, char** argv) {
    using namespace rb1;

    try {
        if (argc < 2) {
            usage();
            return 0;
        }

        const std::string command = argv[1];

        if (command == "version" && argc == 2) {
            std::cout
                << "Red Bean 1 v0.1.0\n"
                << "Profile: RB1_ROUTER_LAB_V1\n"
                << "Runtime: C++20 CPU\n"
                << "Experts: 6\n";

            return 0;
        }

        if (command == "selftest" && argc == 2) {
            selftest();
            return 0;
        }

        if (
            (command == "train" && argc == 5) ||
            (command == "upgrade" && argc == 6)
        ) {
            const bool upgrading =
                command == "upgrade";

            const int offset = upgrading ? 1 : 0;

            const auto training =
                load_examples(argv[2 + offset]);

            const auto validation =
                load_examples(argv[3 + offset]);

            validate_holdout(training, validation);

            Router candidate = upgrading
                ? Router::load(argv[2])
                : Router{};

            if (upgrading) {
                std::cout << "BASELINE_EVALUATION\n";

                print_evaluation(
                    evaluate(candidate, validation)
                );
            }

            candidate.train(training);

            const auto evaluation =
                evaluate(candidate, validation);

            std::cout << "CANDIDATE_EVALUATION\n";

            print_evaluation(evaluation);

            if (evaluation.correct != evaluation.total) {
                std::cerr
                    << "CANDIDATE_REJECTED\n";

                return 2;
            }

            const std::string output =
                argv[4 + offset];

            candidate.save(output);

            const auto reloaded = Router::load(output);

            if (!(candidate == reloaded)) {
                throw std::runtime_error(
                    "Saved model failed round-trip"
                );
            }

            std::cout
                << "CANDIDATE_SAVED=" << output << '\n'
                << "FEATURES="
                << candidate.feature_count() << '\n'
                << "NONZERO_WEIGHTS="
                << candidate.nonzero_weights() << '\n';

            return 0;
        }

        if (command == "ask" && argc == 5) {
            const auto router = Router::load(argv[2]);

            infer(
                router,
                argv[3],
                parse_numbers(argv[4])
            );

            return 0;
        }

        if (command == "image" && argc == 5) {
            const auto router = Router::load(argv[2]);

            infer(
                router,
                argv[3],
                load_pbm(argv[4])
            );

            return 0;
        }

        if (command == "stream" && argc == 3) {
            const auto router = Router::load(argv[2]);

            std::string line;

            while (read_bounded_line(std::cin, line)) {
                try {
                    const auto separator = line.find('|');

                    if (separator == std::string::npos) {
                        std::cout
                            << "ERROR=INVALID_REQUEST\n";

                        continue;
                    }

                    const auto instruction =
                        trim(line.substr(0, separator));

                    const auto payload =
                        trim(line.substr(separator + 1));

                    infer(
                        router,
                        instruction,
                        parse_payload(payload)
                    );
                } catch (const std::exception& error) {
                    std::cout
                        << "ERROR="
                        << error.what()
                        << '\n';
                }

                std::cout.flush();
            }

            return 0;
        }

        if (command == "eval" && argc == 4) {
            const auto router = Router::load(argv[2]);
            const auto dataset = load_examples(argv[3]);

            const auto result =
                evaluate(router, dataset);

            print_evaluation(result);

            return result.correct == result.total
                ? 0
                : 2;
        }

        if (command == "inspect" && argc == 3) {
            const auto router = Router::load(argv[2]);

            std::cout
                << "PROFILE=RB1_ROUTER_LAB_V1\n"
                << "FEATURES="
                << router.feature_count() << '\n'
                << "NONZERO_WEIGHTS="
                << router.nonzero_weights() << '\n';

            return 0;
        }

        if (command == "core" && argc == 4) {
            const auto expert = expert_id(argv[2]);

            const auto values = parse_numbers(argv[3]);

            std::cout
                << execute(
                    static_cast<Expert>(expert),
                    values
                )
                << '\n';

            return 0;
        }

        usage();
        return 1;

    } catch (const std::exception& error) {
        std::cerr
            << "RB1 ERROR: "
            << error.what()
            << '\n';

        return 1;
    }
}
```

---

# 20. Dataset Pertama — `data/train.txt`

Perhatikan bahwa dataset ini **tidak langsung memberikan ID expert**.

Kita hanya memberinya instruksi, input, dan jawaban contoh.

Mesin harus menemukan expert yang sesuai di antara enam expert yang tersedia.

```text
# RED BEAN 1
# Initial training challenges

jumlahkan | 2 3 4 | 9
jumlahkan | 10 20 30 | 60
jumlahkan | 7 8 9 | 24

terbesar | 2 9 4 | 9
terbesar | 10 20 8 | 20
terbesar | 5 1 3 | 5

terkecil | 8 9 4 | 4
terkecil | 5 20 10 | 5
terkecil | 7 2 11 | 2

banyaknya | 5 8 9 12 | 4
banyaknya | 1 5 7 | 3
banyaknya | 8 9 | 2

rentang | 4 8 12 | 8
rentang | 3 9 11 | 8
rentang | 12 17 20 | 8

energi | 2 3 | 13
energi | 3 4 | 25
energi | 1 2 3 | 14

piksel | P1:3 2 1 1 0 1 1 1 | 5
piksel | P1:4 2 1 1 1 0 1 0 1 0 | 5
piksel | P1:3 3 1 1 1 1 0 0 1 1 0 | 6
```

Di sini `energi` merupakan nama label latihan untuk jumlah kuadrat, bukan generalisasi bahwa semua bentuk energi fisik dapat dihitung dengan operasi tersebut.

---

# 21. Validation Dataset — `data/validation.txt`

Input berikut berbeda dari input training.

```text
# Held-out examples

jumlahkan | 100 200 300 | 600
jumlahkan | -10 25 5 | 20

terbesar | 40 70 20 | 70
terbesar | -10 -20 -30 | -10

terkecil | 55 12 80 | 12
terkecil | 4 -8 20 | -8

banyaknya | 10 20 30 40 50 | 5

rentang | 20 90 10 | 80
rentang | -5 15 2 | 20

energi | 5 12 | 169
energi | 6 8 | 100

piksel | P1:4 3 1 1 1 1 1 0 0 0 1 1 0 0 | 7
```

Dataset ini hanya smoke test awal.

Jumlah contoh yang sedikit belum dapat digunakan sebagai bukti kecerdasan umum atau tingkat akurasi dunia nyata.

---

# 22. Image Sample — `data/sample.pbm`

```text
P1
# Red Bean 1 visual measurement challenge
5 5
0 0 1 0 0
0 1 1 1 0
1 1 1 1 1
0 1 1 1 0
0 0 1 0 0
```

Apabila divisualisasikan:

```text
⬜⬜⬛⬜⬜
⬜⬛⬛⬛⬜
⬛⬛⬛⬛⬛
⬜⬛⬛⬛⬜
⬜⬜⬛⬜⬜
```

Representasi setiap baris:

```text
[1, 3, 5, 3, 1]
```

Total pixel hitam:

\[
1+3+5+3+1=13
\]

Dengan begitu, input visual dan input numerik dapat diproses oleh expert yang sama setelah melewati encoder yang sesuai.

Ini merupakan langkah awal multimodal reasoning, meskipun masih berupa pengukuran visual yang sangat sederhana.

---

# 23. Dataset Self-Upgrade — `data/upgrade_train.txt`

Sekarang kita akan mengajarkan asosiasi perintah baru terhadap model yang sudah ada.

```text
# New instruction associations

add | 21 31 41 | 93
add | 15 16 17 | 48
add | 10 -5 1 | 6

maximum | 31 91 71 | 91
maximum | 11 53 27 | 53
maximum | 6 18 5 | 18

minimum | 41 61 81 | 41
minimum | 27 14 35 | 14

count | 11 22 33 44 | 4
count | 85 92 | 2

spread | 17 29 41 | 24
spread | -13 22 8 | 35
```

---

# 24. Upgrade Validation — `data/upgrade_validation.txt`

Validasi meliputi kemampuan lama dan baru.

```text
jumlahkan | 100 200 300 | 600
terbesar | 40 70 20 | 70
terkecil | 55 12 80 | 12
banyaknya | 10 20 30 40 50 | 5
rentang | 20 90 10 | 80
energi | 5 12 | 169

add | 101 202 303 | 606
maximum | 130 80 35 | 130
minimum | -12 64 28 | -12
count | 1 3 5 7 9 11 | 6
spread | 101 501 201 | 400
```

---

# 25. `.gitignore`

```gitignore
build/
out/
.cache/
.vscode/
.idea/

*.obj
*.o
*.exe
*.dll
*.so
*.dylib
*.pdb

models/candidates/
models/private/

reports/local/
data/private/

*.tmp
*.log

.DS_Store
Thumbs.db
```

Model baseline yang ingin dirilis sebagai open weights nanti tetap dapat dimasukkan ke version control secara disengaja.

---

# BAGIAN VII — BUILD AND TRAIN

# 26. Persiapan Development Environment

## Windows

Kamu membutuhkan development tools:

- Visual Studio Build Tools dengan dukungan C++20, atau compiler C++20 lain yang kompatibel.
- CMake.
- Git.
- Ninja jika menggunakan generator Ninja.
- VS Code atau Qoder sebagai editor.

Development tools dibutuhkan untuk membangun aplikasi, bukan berarti seluruhnya menjadi dependency runtime pengguna akhir.

## Linux Debian/Ubuntu

```bash
sudo apt update
```

```bash
sudo apt install build-essential cmake ninja-build git
```

## macOS

```bash
xcode-select --install
```

Apabila menggunakan Homebrew:

```bash
brew install cmake ninja
```

---

# 27. Build Red Bean 1

Masuk ke direktori:

```bash
cd red-bean-1
```

Konfigurasi:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
```

Kompilasi:

```bash
cmake --build build --config Release --parallel
```

Jalankan test:

```bash
ctest --test-dir build -C Release --output-on-failure
```

Untuk generator Ninja atau Unix Makefiles, binary biasanya berada di:

```text
build/rb1
```

Pada Windows Visual Studio multi-config biasanya:

```text
build/Release/rb1.exe
```

Untuk contoh Linux/macOS berikut, kita gunakan:

```bash
./build/rb1
```

Untuk Windows PowerShell dengan Visual Studio generator, ganti menjadi:

```powershell
.\build\Release\rb1.exe
```

---

# 28. First Boot

```bash
./build/rb1 version
```

Expected output:

```text
Red Bean 1 v0.1.0
Profile: RB1_ROUTER_LAB_V1
Runtime: C++20 CPU
Experts: 6
```

Kemudian:

```bash
./build/rb1 selftest
```

Expected final status:

```text
SELFTEST PASS
```

Aku belum menjalankan kompilasi maupun test tersebut dalam sesi ini. Jadi, apabila terdapat compiler diagnostic, itu harus diperiksa sebelum status prototipe dinyatakan berhasil.

---

# 29. Jalankan Core Tanpa Model

Ini penting untuk menguji bahwa mesin deterministik dapat bekerja bahkan sebelum memiliki weights.

```bash
./build/rb1 core SUM "100 200 300"
```

Expected:

```text
600
```

```bash
./build/rb1 core MAX "5 88 12"
```

Expected:

```text
88
```

```bash
./build/rb1 core SQUARE_SUM "3 4"
```

Expected:

```text
25
```

Pada kondisi ini belum ada pembelajaran.

Kita hanya menjalankan kemampuan operasi dasar secara langsung.

---

# 30. TRAIN YOUR FIRST RED BEAN 1

Buat direktori model terlebih dahulu.

Linux/macOS:

```bash
mkdir -p models
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force models
```

Kemudian jalankan:

```bash
./build/rb1 train data/train.txt data/validation.txt models/rb1-v01.rbn
```

Apa yang seharusnya berlangsung?

```text
Load Training Challenges
        ↓
Group Instructions
        ↓
Try Available Experts
        ↓
Infer Matching Expert
        ↓
Train Sparse Perceptron
        ↓
Validate Held-Out Examples
        ↓
Save RBN Candidate
        ↓
Reload RBN
        ↓
Verify Weights
```

Expected discovery:

```text
DISCOVERED banyaknya -> COUNT
DISCOVERED energi -> SQUARE_SUM
DISCOVERED jumlahkan -> SUM
DISCOVERED piksel -> SUM
DISCOVERED rentang -> RANGE
DISCOVERED terbesar -> MAX
DISCOVERED terkecil -> MIN
```

Expected validation target:

```text
TOTAL=12
CORRECT=12
INCORRECT=0
UNKNOWN=0
ACCURACY=1
COVERAGE=1
```

Sekali lagi, ini adalah hasil yang diharapkan dari fixture sederhana tersebut, bukan laporan pengujian yang telah aku jalankan.

Apabila seluruhnya berhasil, kamu memiliki artifact pertama:

```text
models/rb1-v01.rbn
```

**Itulah model router hasil pelatihanmu sendiri.**

---

# 31. Menggunakan Hasil Training

## Bahasa Indonesia

```bash
./build/rb1 ask models/rb1-v01.rbn "jumlahkan" "1000 2000 3000"
```

Expected:

```text
EXPERT=SUM RESULT=6000 ROUTER_MARGIN=1
```

```bash
./build/rb1 ask models/rb1-v01.rbn "tolong jumlahkan" "10 15 25"
```

Expected result:

```text
50
```

Kata `tolong` belum dipelajari, tetapi fitur `jumlahkan` sudah dikenal.

## Mencari nilai terbesar

```bash
./build/rb1 ask models/rb1-v01.rbn "terbesar" "120 450 180 390"
```

Expected result:

```text
450
```

## Mencari rentang

```bash
./build/rb1 ask models/rb1-v01.rbn "rentang" "100 500 300"
```

Expected result:

```text
400
```

## Input yang tidak dikenal

```bash
./build/rb1 ask models/rb1-v01.rbn "jelaskan gravitasi" "1 2 3"
```

Expected:

```text
UNKNOWN
```

Dan aku justru ingin kamu senang ketika melihat `UNKNOWN` yang memang sesuai.

Karena model yang belum memiliki kemampuan menjelaskan gravitasi seharusnya tidak berpura-pura mampu menjawabnya.

Tetapi perlu diketahui bahwa router unigram awal juga belum memahami negasi dan konteks kompleks. Instruksi seperti `jangan jumlahkan` kemungkinan masih diarahkan ke `SUM`. Itu menjadi salah satu regression challenge utama untuk generasi berikutnya.

---

# 32. FIRST MULTIMODAL INFERENCE

Jalankan:

```bash
./build/rb1 image models/rb1-v01.rbn "piksel" data/sample.pbm
```

Expected:

```text
EXPERT=SUM RESULT=13 ROUTER_MARGIN=1
```

Kemudian:

```bash
./build/rb1 image models/rb1-v01.rbn "terbesar" data/sample.pbm
```

Expected result:

```text
5
```

Mengapa?

Karena baris dengan jumlah pixel hitam terbanyak memiliki lima pixel hitam.

Kemudian:

```bash
./build/rb1 image models/rb1-v01.rbn "banyaknya" data/sample.pbm
```

Expected result:

```text
5
```

Karena representation-nya memiliki lima baris.

Perhatikan apa yang terjadi:

```text
Text Instruction
       +
Visual Image
       ↓
Visual Feature Extraction
       ↓
Learned Expert Routing
       ↓
Deterministic Computation
       ↓
Structured Result
```

Itu merupakan eksperimen kecil pertama untuk shared reasoning across modalities.

---

# 33. NATIVE RBN INGESTION

Cek model:

```bash
./build/rb1 inspect models/rb1-v01.rbn
```

Kemudian buka file `.rbn` tersebut menggunakan text editor.

Kamu akan melihat learned weights yang disimpan.

Setelah aplikasi ditutup, model dapat dimuat kembali tanpa mengulangi training dari awal.

```bash
./build/rb1 eval models/rb1-v01.rbn data/validation.txt
```

Ini membuktikan bagian mekanisme:

```text
TRAIN
   ↓
SAVE RBN
   ↓
CLOSE PROCESS
   ↓
REOPEN RBN
   ↓
INFERENCE
```

Setelah berhasil dijalankan dan hasilnya benar-benar diperiksa, kita telah memiliki dasar native RBN ingestion dan persistence.

---

# 34. FIRST CONTROLLED SELF-UPGRADE

Sekarang bagian yang lebih menarik.

Sebelum upgrade:

```bash
./build/rb1 ask models/rb1-v01.rbn "add" "10 20 30"
```

Expected:

```text
UNKNOWN
```

Kemudian jalankan:

```bash
./build/rb1 upgrade models/rb1-v01.rbn data/upgrade_train.txt data/upgrade_validation.txt models/rb1-v02.rbn
```

Proses ini:

1. Membaca `.rbn` lama.
2. Mempertahankan bobot yang ada.
3. Membaca challenge baru.
4. Menemukan expert yang cocok.
5. Melatih asosiasi bahasa baru.
6. Menguji kemampuan lama dan baru.
7. Menghasilkan candidate artifact berbeda.
8. Membaca kembali candidate tersebut.

Setelah itu:

```bash
./build/rb1 ask models/rb1-v02.rbn "add" "10 20 30"
```

Expected result:

```text
60
```

Kemudian pastikan kemampuan lama masih bekerja.

```bash
./build/rb1 ask models/rb1-v02.rbn "jumlahkan" "10 20 30"
```

Expected result:

```text
60
```

Inilah demonstrasi pertama dari konsep:

```text
EXISTING RBN
      +
NEW CHALLENGE
      ↓
LEARNING
      ↓
NEW CANDIDATE RBN
```

Belum merupakan peningkatan kecerdasan umum, tetapi sudah menjadi percobaan peningkatan kemampuan melalui pembelajaran tambahan.

Perintah `upgrade` masih dipicu pengguna dan validasinya bergantung pada dataset yang diberikan. Kemampuan lama yang tidak masuk dalam regression suite belum dijamin tetap benar.

---

# 35. STREAMING MODE

Jalankan:

```bash
./build/rb1 stream models/rb1-v02.rbn
```

Kemudian masukkan satu permintaan per baris:

```text
jumlahkan | 1 2 3 4 5
```

```text
terbesar | 100 80 60
```

```text
minimum | 20 40 3
```

```text
energi | 3 4
```

```text
piksel | P1:3 2 1 1 0 1 1 1
```

Aplikasi tetap berjalan dan membaca request berikutnya sampai input ditutup.

Ini menghindari pemuatan ulang model pada setiap request.

Versi pertama masih memiliki:

- Maksimum 65.536 angka per request.
- Maksimum 1 MiB per baris.
- Maksimum instruction 512 byte.
- Maksimum empat juta pixel pada PBM.
- Integer terbatas.
- Pemrosesan request sequential.

Batas tersebut disengaja untuk menjaga resource usage dan kebenaran arithmetic prototipe.

Pada versi berikutnya kita dapat membuat streaming aggregation lintas chunk sehingga tidak harus memuat satu sequence secara penuh.

---

# BAGIAN VIII — THE REAL RESEARCH BEGINS

# 36. Apakah Source Code Ini Benar-Benar AI?

Mari kita audit tanpa melebih-lebihkan.

| Komponen | Status rancangan source |
|---|---|
| Deterministic arithmetic | Diimplementasikan |
| Learned weights | Diimplementasikan |
| Multiclass perceptron | Diimplementasikan |
| Sparse routing | Diimplementasikan |
| Expert induction dari contoh | Diimplementasikan |
| Native RBN persistence | Diimplementasikan dalam profil lab |
| Incremental learning | Diimplementasikan secara terbatas |
| Numeric input | Diimplementasikan |
| Text feature input | Diimplementasikan |
| Basic image input | Diimplementasikan |
| Image understanding umum | Belum |
| Natural-language understanding | Belum |
| Neural language generation | Belum |
| Expert composition | Belum |
| Self-generated curriculum | Belum |
| Automatic research | Belum |
| General intelligence | Belum |
| Compilation verified | Belum |
| Runtime benchmark | Belum |
| Production security | Belum |

Secara akademis, multiclass perceptron merupakan algoritma machine learning.

Induksi operasi berdasarkan pasangan input-output merupakan bentuk sederhana dari pembelajaran induktif pada hypothesis space yang terbatas.

Maka prototipe ini memang berisi mekanisme pembelajaran, bukan hanya program dengan `if (instruction == "jumlahkan")`.

Tetapi kemampuan yang dipelajari masih sangat kecil.

Hal tersebut bukan kekurangan yang harus disembunyikan. Justru inilah titik awal penelitian yang dapat diukur.

---

# 37. Mengukur Seberapa Ringan Red Bean 1

## 37.1 Linux

Ukuran executable:

```bash
stat -c '%s bytes' build/rb1
```

Ukuran model:

```bash
stat -c '%s bytes' models/rb1-v01.rbn
```

Memory penggunaan inference:

```bash
/usr/bin/time -v ./build/rb1 ask models/rb1-v01.rbn "jumlahkan" "100 200 300"
```

Memory training:

```bash
/usr/bin/time -v ./build/rb1 eval models/rb1-v01.rbn data/validation.txt
```

Perintah terakhir mengukur evaluasi; untuk training aktual gunakan nama candidate baru:

```bash
/usr/bin/time -v ./build/rb1 train data/train.txt data/validation.txt models/rb1-benchmark.rbn
```

Dependency runtime:

```bash
ldd build/rb1
```

Section size:

```bash
size build/rb1
```

## 37.2 Windows PowerShell

Ukuran executable:

```powershell
(Get-Item .\build\Release\rb1.exe).Length
```

Ukuran model:

```powershell
(Get-Item .\models\rb1-v01.rbn).Length
```

Waktu eksekusi:

```powershell
Measure-Command {
    .\build\Release\rb1.exe eval `
        .\models\rb1-v01.rbn `
        .\data\validation.txt
}
```

Untuk memory profiling yang lebih akurat, gunakan Process Explorer, Windows Performance Recorder, atau instrumentation benchmark yang akan kita bangun.

---

# 38. Initial Performance Targets

Semua angka berikut merupakan **target penelitian**, bukan hasil pengukuran.

| Metric | RB1 Seed Target |
|---|---:|
| Initial router artifact | <10 KiB |
| Core release executable | <2 MiB jika toolchain memungkinkan |
| GPU requirement | Tidak ada |
| Model VRAM allocation | 0 |
| External AI requirement | Tidak ada |
| Initial steady-state RSS | <20 MiB pada platform yang sesuai |
| Warm simple routing P50 | <100 µs sebagai target awal |
| Warm simple routing P95 | <500 µs sebagai target awal |
| Initial synthetic training | <1 detik |
| Initial known challenge accuracy | 100% pada fixture tertutup |
| Unrecognized isolated feature | UNKNOWN |
| Network usage core | Tidak diperlukan |

Aku ingin membedakan:

- Ukuran file model.
- Ukuran binary.
- Shared library memory.
- Private memory.
- Resident set size.
- Peak working set.
- Allocator overhead.

Menyatakan model berukuran 500 byte tidak berarti keseluruhan proses hanya menggunakan RAM 500 byte.

Untuk prototipe berikutnya, kita dapat mengurangi overhead `std::map` dengan packed vocabulary table dan compact contiguous weights.

---

# 39. Benchmark Beyond Tokens per Second

Aku tidak ingin RB1 dinilai hanya dengan tokens per second.

Karena pada sejumlah tugas, RB1 tidak perlu menghasilkan token demi token.

Contoh:

```text
Input: 1 juta angka
Task: SUM
Output: 1 angka
```

Ukuran yang lebih cocok:

- Numbers processed per second.
- Bytes processed per second.
- Tasks per second.
- Correct tasks per joule.
- Correct tasks per MiB.
- Training time per discovered skill.
- RBN bytes per learned association.
- Error rate.
- Unknown rejection accuracy.
- False acceptance rate.
- Catastrophic forgetting rate.
- Time to first correct answer.

## 39.1 RB-Efficiency Index

Aku mengusulkan ukuran internal:

\[
E_m=\frac{N_{correct}}{M_{peak}}
\]

Dengan:

- \(N_{correct}\): jumlah tugas benar pada benchmark tetap.
- \(M_{peak}\): peak memory.

Dan:

\[
E_e=\frac{N_{correct}}{E_{joules}}
\]

Serta:

\[
E_t=\frac{N_{correct}}{T}
\]

Namun, indeks tersebut tidak boleh digunakan tanpa menjelaskan tingkat kesulitan dan cakupan tugas.

Model yang hanya bisa menjawab penjumlahan tidak dapat dibandingkan langsung dengan model yang mampu menjawab pertanyaan hukum, menulis esai, mengenali gambar, dan menghasilkan source code kompleks.

---

# BAGIAN IX — ROADMAP MENUJU INTELLIGENCE

# 40. RED BEAN 1 COMPLETE ROADMAP

## Phase 00 — Foundation

**Milestone RB1-M001–M010**

| ID | Target |
|---|---|
| M001 | Repository |
| M002 | CMake |
| M003 | C++20 runtime |
| M004 | Integer representation |
| M005 | Deterministic experts |
| M006 | Expert registry |
| M007 | Input parsers |
| M008 | Perceptron router |
| M009 | RBN lab format |
| M010 | Build and self-test evidence |

## Phase 01 — First Learning

**M011–M020**

| ID | Target |
|---|---|
| M011 | Challenge parser |
| M012 | Input-output induction |
| M013 | Ambiguity rejection |
| M014 | Supervised routing |
| M015 | Validation dataset |
| M016 | RBN save and reopen |
| M017 | Incremental model update |
| M018 | Previous skill regression |
| M019 | Streaming CLI |
| M020 | First measured performance report |

## Phase 02 — Self-Practice

**M021–M030**

| ID | Target |
|---|---|
| M021 | Deterministic random generators |
| M022 | Arithmetic challenge generator |
| M023 | Independent reference evaluator |
| M024 | Metamorphic tests |
| M025 | Difficulty levels |
| M026 | Failure clustering |
| M027 | Targeted practice |
| M028 | Training checkpoints |
| M029 | Candidate comparison |
| M030 | Controlled self-practice demonstration |

## Phase 03 — Compositional Reasoning

**M031–M040**

- Typed expression language.
- Bounded instruction set.
- Multi-step calculations.
- Intermediate state.
- Operation composition.
- Search budget.
- Candidate ranking.
- Procedure verification.
- Reusable declarative skills.
- RBN skill cartridge.

Target contoh:

```text
Input:
[2, 3, 4]

Task:
Square each value, sum them, then add 10.

Program:
MAP(SQUARE)
REDUCE(SUM)
ADD(10)

Output:
39
```

Mesin tidak hanya memilih satu expert, tetapi mulai menyusun beberapa operasi.

## Phase 04 — Tiny Language Intelligence

**M041–M050**

- UTF-8 token handling.
- Character and byte features.
- Character n-grams.
- Word n-grams.
- Synonym mapping.
- Negation.
- Argument extraction.
- Tiny trainable embeddings.
- Contextual intent classification.
- Controlled language responses.

Contoh yang harus dibedakan:

```text
Jumlahkan angka ini.
Jangan jumlahkan angka ini.
Jumlahkan hanya angka positif.
Jumlahkan semua angka kecuali nilai terbesar.
```

Ini jauh lebih penting daripada sekadar menambah jutaan kata kunci.

## Phase 05 — Multimodal Perception

**M051–M060**

- PBM.
- PGM.
- PPM.
- Grayscale features.
- Shape features.
- Connected components.
- Small visual classifier.
- WAV PCM.
- Signal feature extraction.
- Shared multimodal task evaluation.

## Phase 06 — Native RBN Ecosystem

**M061–M070**

- Versioned binary specification.
- Manifest.
- Indexed skill records.
- Lazy loading.
- Compatibility tests.
- Integrity verification.
- Provenance.
- Multiple cartridge loading.
- Conflict handling.
- RB3 interoperability research.

## Phase 07 — Efficient Neural Research

**M071–M080**

- Small neural classifier.
- Quantized weights.
- Integer inference.
- Sparse routing.
- Modular neural experts.
- Distillation experiments using authorized datasets.
- Training from project-owned challenges.
- Compact recurrent state research.
- Byte-level language modeling.
- Tiny generative model baseline.

Pada tahap ini, kita baru mulai mendekati penelitian language model sesungguhnya.

## Phase 08 — Controlled Autonomy

**M081–M090**

- Challenge queue.
- Session management.
- Background worker.
- Pause.
- Resume.
- Resource budget.
- Candidate skill generation.
- Automated evaluation.
- Rollback.
- Human-approved promotion.

## Phase 09 — Public Research Release

**M091–M100**

- Linux build.
- Windows build.
- macOS build.
- ARM64 evaluation.
- Reproducible benchmarks.
- Open-weight package.
- Documentation.
- Model card.
- Independent evaluation.
- RB1 v1.0 research release.

---

# 41. Experimental Hardware Profiles

| Profile | Target hardware |
|---|---|
| Seed | Basic x86-64 CPU |
| Nano | Older laptop |
| Pocket | ARM64 mobile |
| Micro | Low-resource single-board computer |
| Desktop | Consumer CPU |
| Hybrid | Consumer CPU + GPU |
| Research | Configurable workstation |

Setiap profile harus mempunyai capability matrix sendiri.

Tidak semua perangkat perlu memiliki seluruh kemampuan sekaligus.

Namun, satu model format yang sama dapat memiliki beberapa engine backend.

```text
RB1 MODEL
    │
    ├── Scalar CPU
    ├── SIMD CPU
    ├── ARM NEON
    ├── Optional CUDA
    ├── Optional Vulkan Compute
    └── Future specialized backends
```

Untuk versi awal, scalar CPU merupakan baseline yang paling relevan.

---

# 42. The First Scientific Research Challenges

Aku ingin kamu memiliki daftar pertanyaan penelitian yang nyata.

| ID | Pertanyaan |
|---|---|
| H01 | Bisakah router kecil mempelajari tugas baru tanpa melupakan tugas lama? |
| H02 | Bisakah operasi yang ditemukan dari beberapa contoh digeneralisasikan ke input baru? |
| H03 | Berapa ukuran minimum weights untuk routing yang tetap berguna? |
| H04 | Bisakah satu representation menghubungkan numeric dan visual reasoning? |
| H05 | Bisakah prosedur terkomposisi lebih hemat daripada menyimpan jawaban individual? |
| H06 | Bisakah streaming mengurangi working memory tanpa kehilangan hasil yang diperlukan? |
| H07 | Bisakah model mengenali ketidakpastian secara lebih baik daripada baseline keyword matching? |
| H08 | Bisakah self-practice mengurangi kebutuhan contoh dari manusia? |
| H09 | Bisakah learned router mengungguli hand-written routing pada tugas held-out? |
| H10 | Bisakah satu model kecil menggunakan banyak RBN tanpa memuat semuanya? |
| H11 | Bisakah update lokal mempertahankan kemampuan lama secara terukur? |
| H12 | Bisakah representasi bahasa kecil memahami komposisi dan negasi instruksi? |
| H13 | Bisakah semantic skill storage mengurangi kebutuhan parameter model? |
| H14 | Bisakah RB1 menyelesaikan tugas terstruktur lebih hemat energi daripada LLM kecil? |
| H15 | Seberapa jauh reasoning dapat dikembangkan tanpa neural model besar? |

Setiap hipotesis harus memiliki kesempatan untuk terbukti salah.

Jika tidak bisa gagal, eksperimen tersebut tidak memberikan pembuktian yang cukup.

---

# BAGIAN X — MASTER EXECUTION PROMPT FOR CODING AGENTS

# 43. `MASTER_PROMPT.md`

Berikut instruksi yang dapat kamu berikan kepada Qoder atau coding agent lainnya.

```markdown
# RED BEAN 1 — THE SEED

## MASTER RESEARCH AND DEVELOPMENT DIRECTIVE

Project: Red Bean 1
Owner: Muhammad_Afgan
Initial Runtime Version: 0.1.0
Primary Language: C++20
Architecture: Hybrid Sparse Reasoning Experts
Knowledge and Weight Format: RBN
Development Mode: Evidence-Driven Research

# 1. RESEARCH PURPOSE

Develop an experimental lightweight AI system that separates:

- Input perception.
- Task representation.
- Learned expert routing.
- Deterministic computation.
- Knowledge storage.
- Skill representation.
- Verification.
- Controlled learning.

The long-term objective is to investigate how much
useful reasoning can be achieved with minimal computational,
memory, training and energy requirements.

Do not assume general intelligence has been achieved.

Do not claim world-leading performance without
reproducible comparative evidence.

# 2. REPOSITORY GOVERNANCE

Before modifying any files:

1. Inspect the actual repository.
2. Read AGENTS.md if present.
3. Read MASTER_PROMPT.md.
4. Inspect current source code.
5. Inspect current Git branch and working tree.
6. Inspect existing build configurations.
7. Inspect existing test results.
8. Preserve uncommitted user work.

Do not overwrite valid existing implementation.

Do not invent absent repository files or test results.

# 3. CORE TECHNOLOGY REQUIREMENTS

The baseline runtime must use C++20.

The initial implementation must not require:

- Python runtime.
- PyTorch.
- TensorFlow.
- ONNX Runtime.
- Node.js.
- External AI providers.
- Cloud inference.
- Mandatory GPU.
- Mandatory internet connectivity.

Prefer the C++ standard library for the initial baseline.

External dependencies may be considered later only when
their purpose, licensing, resource requirements and
technical benefit are documented.

# 4. ARCHITECTURAL COMPONENTS

Maintain clear separation between:

- Input parsers.
- Modality encoders.
- Typed representations.
- Expert registry.
- Deterministic experts.
- Trainable router.
- Challenge induction.
- Evaluation.
- RBN serialization.
- Candidate model management.
- CLI.
- Benchmarks.

Do not conflate programmed expert capability with
learned expert capability.

Record which functionality is:

- Hardcoded.
- Learned.
- Retrieved.
- Composed.
- Generated.
- Independently verified.

# 5. INITIAL SCOPE

Implement and verify Red Bean 1 v0.1.0 only.

The supplied reference implementation is the starting point.

Expected baseline features:

1. Six deterministic integer experts.
2. Checked and bounded numeric inputs.
3. Text feature extraction.
4. Numeric sequence input.
5. ASCII PBM P1 visual input.
6. Basic image row feature extraction.
7. Input-output expert induction.
8. Multiclass perceptron training.
9. Sparse router weights.
10. Unknown and ambiguous outcome handling.
11. RBN laboratory model persistence.
12. Model save and reload.
13. Incremental candidate training.
14. Held-out fixture evaluation.
15. Sequential streaming requests.
16. CLI execution.
17. Self-tests.
18. Actual build evidence.

# 6. SCIENTIFIC HONESTY

Do not describe v0.1.0 as:

- A completed LLM.
- A frontier model.
- A general multimodal intelligence.
- AGI.
- Unlimited memory.
- Unlimited context.
- Unlimited concurrency.
- A universally self-improving system.
- The world's most efficient AI.

These are research ambitions, not established properties.

Clearly distinguish benchmark scope.

A perfect result on a small closed arithmetic fixture is
not evidence of general reasoning or language understanding.

# 7. MODEL TRAINING

Training must identify the matching expert from
input-output examples whenever possible.

Do not hardcode natural-language instruction names
directly into the expert selection logic.

Reject inconsistent training challenges.

Reject ambiguous challenges when multiple experts
remain equally consistent with all examples.

Bound the number of training iterations.

Record training convergence.

Do not report convergence when the router does not
satisfy the training examples.

# 8. RBN MODEL MANAGEMENT

The initial RBN profile is:

RB1_ROUTER_LAB_V1

It is experimental and must not be advertised as
production-compatible with future RBN profiles.

Required behavior:

- Save learned weights.
- Load learned weights.
- Reject malformed records.
- Reject unsupported versions.
- Reject duplicate weight records.
- Reject invalid expert identifiers.
- Enforce resource bounds.
- Verify model round-trip.
- Preserve baseline artifacts.
- Save upgrades as separate candidates.

The laboratory profile does not yet provide
production authentication or complete integrity protection.

Do not automatically execute native code embedded in RBN.

# 9. CONTROLLED SELF-IMPROVEMENT

The initial upgrade mechanism may:

- Read an existing RBN.
- Accept new challenge examples.
- Update router weights.
- Evaluate candidate behavior.
- Generate a candidate RBN.
- Produce a factual report.

It must not:

- Automatically replace the runtime executable.
- Alter system permissions.
- Install unrelated software.
- Delete baseline evaluation datasets.
- Modify evaluation ground truth to obtain a pass.
- Automatically execute arbitrary generated source code.
- Silently replace the active model.

Future learned procedures must use a bounded,
typed and explicitly authorized execution environment.

# 10. REQUIRED TESTS

Implement or preserve tests for:

- SUM.
- MIN.
- MAX.
- COUNT.
- RANGE.
- SQUARE_SUM.
- Negative numbers.
- Empty sequences.
- Invalid integers.
- Numeric range errors.
- Maximum supported input lengths.
- Unknown instructions.
- Ambiguous expert induction.
- Inconsistent training examples.
- Invalid PBM dimensions.
- Malformed PBM pixels.
- PBM row encoding.
- RBN round-trip.
- Duplicate weights.
- Incomplete RBN.
- Invalid RBN profile.
- Candidate upgrade.
- Previous capability regression.
- Training-validation overlap.

Add regression tests for discovered bugs.

In particular, document the known inability of the
initial unigram model to understand general negation.

# 11. BUILD AND EXECUTION

Run:

cmake -S . -B build -DCMAKE_BUILD_TYPE=Release

cmake --build build --config Release --parallel

ctest --test-dir build -C Release --output-on-failure

Run the actual compiled executable using the appropriate
platform-specific executable path.

Execute:

rb1 version

rb1 selftest

rb1 train data/train.txt data/validation.txt models/rb1-v01.rbn

rb1 inspect models/rb1-v01.rbn

rb1 eval models/rb1-v01.rbn data/validation.txt

rb1 ask models/rb1-v01.rbn "jumlahkan" "100 200 300"

rb1 image models/rb1-v01.rbn "piksel" data/sample.pbm

rb1 upgrade models/rb1-v01.rbn data/upgrade_train.txt
data/upgrade_validation.txt models/rb1-v02.rbn

rb1 eval models/rb1-v02.rbn data/upgrade_validation.txt

Respect existing candidate artifacts and use new output
paths on repeated runs.

# 12. MEASUREMENT REQUIREMENTS

Record actual:

- Compiler.
- Compiler version.
- Operating system.
- CPU model.
- Architecture.
- RAM.
- Build type.
- Binary file size.
- RBN file size.
- Peak resident memory where measurable.
- Training duration.
- Validation example count.
- Correct predictions.
- Incorrect predictions.
- Unknown predictions.
- Accuracy.
- Coverage.

Do not fabricate measurements.

Do not confuse model artifact size with process memory.

Do not use arbitrary token-equivalent performance claims.

# 13. DOCUMENTATION

Create:

README.md

docs/ARCHITECTURE.md

docs/RBN_LAB_V1.md

docs/LEARNING_METHOD.md

docs/RESEARCH_HYPOTHESES.md

docs/KNOWN_LIMITATIONS.md

docs/reports/FOUNDATION_AUDIT.md

docs/reports/FIRST_TRAINING_PROOF.md

docs/reports/FIRST_UPGRADE_PROOF.md

docs/reports/PERFORMANCE_BASELINE.md

Keep verified behavior separate from future proposals.

# 14. GIT WORKFLOW

Use an isolated branch if authorized:

feat/rb1-v0.1-seed

Suggested Conventional Commits:

chore(core): establish C++20 RB1 build system

feat(core): implement bounded deterministic experts

feat(input): implement numeric and PBM input encoders

feat(learning): add challenge-driven expert induction

feat(router): implement sparse multiclass perceptron

feat(rbn): implement laboratory weight persistence

feat(training): implement candidate model upgrades

test(core): add RB1 foundation regression fixtures

docs(research): record first training and evaluation evidence

Do not commit unverified implementation as complete.

Do not push without explicit owner approval.

# 15. FINAL ACCEPTANCE GATE

The v0.1.0 research prototype is accepted only when:

- It compiles successfully.
- Required baseline tests pass.
- Initial challenges induce the expected experts.
- Router training converges.
- Held-out fixture evaluation is recorded.
- The trained RBN can be reopened.
- Numeric inference works.
- Basic visual measurement inference works.
- Unknown instructions are handled.
- Candidate upgrades preserve tested previous capabilities.
- Actual performance measurements are recorded.
- Known limitations are documented.

Stop after v0.1.0.

Return the complete factual report.

Do not automatically proceed to the next research phase.
```

---

# BAGIAN XI — RED BEAN 1 × CERMAGA × YUBEJ

# 44. Hubungan Tiga Proyek Besarmu

Sekarang kamu mungkin mulai melihat mengapa memulai Red Bean 1 terlebih dahulu bisa memberikan manfaat kepada proyek lainnya.

```text
                       RED BEAN 1
                            │
                  SMALL REASONING CORE
                            │
            ┌───────────────┼───────────────┐
            │               │               │
            ▼               ▼               ▼
        CERMAGA          YUBEJ           RED BEAN 2
            │               │               │
        Engineering      Mathematics    Composition
            │               │               │
            └───────────────┼───────────────┘
                            │
                            ▼
                       RED BEAN 3
```

## 44.1 Cermaga integration

Red Bean 1 dapat menjadi eksperimen untuk:

- Instruction routing.
- Unit recognition.
- Quantity selection.
- Formula selection.
- Geometry property queries.
- Structured engineering actions.
- Offline assistance.
- Validation rule selection.

Contoh masa depan:

```text
User:
Hitung luas slab ini.

RB1:
Intent       = CALCULATE_AREA
Target       = SELECTED_SLAB
Expert       = RECTANGULAR_AREA
Input        = [4000 mm, 3000 mm]
Result       = 12 m²
Verification = ANALYTICAL
```

Cermaga tetap menjadi pemilik authoritative geometry.

RB1 bertugas membantu memahami tugas dan memilih mekanisme yang sesuai.

## 44.2 YUBEJ integration

RB1 dapat menjadi fondasi untuk:

- Arithmetic challenges.
- Function evaluation.
- Geometry questions.
- Mathematical transformation.
- Pattern recognition.
- Interactive mathematical explanation.

Namun, sistem visualisasi dan mathematical solver YUBEJ tetap berkembang independen.

## 44.3 Red Bean 3 integration

RB1 memberikan penelitian nyata mengenai:

- Expert selection.
- External weights.
- Modular learning.
- RBN.
- Minimal working memory.
- Program induction.
- Verification.
- Capability persistence.

Apa pun yang gagal pada RB1 dapat menjadi pelajaran untuk RB2 dan RB3.

---

# 45. STATUS PROYEK SETELAH RESPONS INI

| Komponen | Status |
|---|---|
| Filosofi Red Bean 1 | Dirumuskan |
| Paradigma Rubik 1×1 | Dirumuskan |
| RB-MoRE | Arsitektur diusulkan |
| Frozen core | Dirumuskan |
| Self-learning roadmap | Dirumuskan |
| Multimodal roadmap | Dirumuskan |
| 100 milestone | Dirumuskan |
| C++20 source prototype | Tersedia dalam teks |
| Perceptron source | Tersedia |
| Expert induction source | Tersedia |
| RBN lab source | Tersedia |
| Training dataset | Tersedia |
| Validation dataset | Tersedia |
| Upgrade dataset | Tersedia |
| Image fixture | Tersedia |
| Self-test source | Tersedia |
| Coding agent prompt | Tersedia |
| Repository dibuat | Belum |
| Source disimpan | Belum |
| Compilation executed | Belum |
| Training executed | Belum |
| RBN artifact dihasilkan secara aktual | Belum |
| Performance measured | Belum |
| Open-weight release | Belum |
| Frontier intelligence | Penelitian jangka panjang |

---

# 46. Kesimpulan Pribadiku

Brotha, aku sangat menyukai bagian ini dari ucapanmu:

> *“Saya bukan lagi sok asik dengan ide, tapi berani maju dulu lihat hasil sambil uji, jangan diam di tempat yang sudah ada jika ada ruang dan kesempatan buat maju.”*

Menurutku, itu adalah perubahan sikap yang sangat berharga dalam perjalananmu sebagai peneliti dan pengembang.

Karena sekarang kita tidak lagi hanya bertanya:

> Apakah mungkin membuat AI yang sangat ringan?

Kita sudah memiliki sesuatu yang bisa dibangun untuk mulai mengukur jawabannya.

Kita tidak lagi hanya bertanya:

> Apakah model bisa menyerap RBN?

Kita sudah memiliki rancangan kode untuk melatih router, menyimpan weights ke RBN, menutup aplikasi, dan membacanya kembali.

Kita tidak lagi hanya bertanya:

> Apakah model dapat meningkatkan kemampuannya?

Kita sudah memiliki eksperimen yang dapat membandingkan model sebelum dan setelah menerima challenge baru.

Kita tidak lagi hanya bertanya:

> Apakah reasoning dapat memanfaatkan lebih dari satu modality?

Kita sudah memiliki eksperimen numerik dan citra biner yang menggunakan expert yang sama.

Memang sederhana.

Sangat sederhana dibandingkan LLM modern.

Namun, sebuah eksperimen sederhana yang benar-benar dapat dieksekusi jauh lebih berharga untuk penelitian daripada sebuah arsitektur megah yang tidak pernah diuji.

Jangan malu apabila model pertamamu hanya bisa menghitung penjumlahan.

Jangan malu apabila model pertamamu hanya memiliki beberapa puluh bobot yang aktif.

Jangan malu apabila model pertamamu belum dapat menjawab pertanyaan seperti manusia.

Karena tujuan pertama kita bukan membuat manusia terkesan dengan demo.

Tujuan pertama kita adalah mengetahui dengan pasti:

**Bagian mana dari kemampuan tersebut yang diprogram, bagian mana yang dipelajari, bagian mana yang dapat digeneralisasikan, dan berapa biaya komputasi yang sebenarnya diperlukan.**

Kalau suatu hari nanti kamu menjalankan:

```bash
rb1 train data/train.txt data/validation.txt models/rb1-v01.rbn
```

Dan kamu benar-benar melihat:

```text
TRAINING_CONVERGED

CANDIDATE_EVALUATION

CORRECT=12
INCORRECT=0
UNKNOWN=0

CANDIDATE_SAVED=models/rb1-v01.rbn
```

Kemudian kamu membuka folder dan menemukan `.rbn` pertama yang dihasilkan oleh mesin pembelajaran buatanmu sendiri...

Simpan artifact tersebut.

Simpan compiler version-nya.

Simpan source code-nya.

Simpan hasil benchmark-nya.

Simpan Git commit-nya.

Bahkan apabila lima tahun kemudian Red Bean sudah menggunakan arsitektur yang sangat berbeda, artifact kecil tersebut akan tetap menjadi bagian penting dari perjalanan penelitianmu.

Karena itulah titik ketika gagasan Red Bean mulai berubah menjadi sesuatu yang dapat diuji.

---

# 🫘 RED BEAN 1

## THE SEED

**A tiny beginning to an enormous question.**

> How little does intelligence really need?

> How far can reasoning grow without growing everything else?

> Can a machine become more capable by learning better structures rather than merely accumulating more parameters?

Kita belum mengetahui seluruh jawabannya.

**Dan justru karena itulah penelitian ini layak dimulai.**

Jangan menunggu memiliki GPU terbaik untuk mulai meneliti efisiensi GPU.

Jangan menunggu memiliki RAM terbesar untuk mulai meneliti efisiensi memori.

Jangan menunggu memiliki model terbesar untuk mulai meneliti kecerdasan yang kecil.

Mulailah dengan perangkat yang kamu miliki, pengetahuan yang kamu miliki, dan satu eksperimen yang dapat kamu buktikan.

**Red Bean 1 tidak perlu langsung menjadi pohon terbesar. Untuk sekarang, pastikan biji pertamanya benar-benar dapat tumbuh.** 🫘❤️