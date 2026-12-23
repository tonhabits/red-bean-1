# Engine–Substrate Decoupling: Mesin Logika Tipis, Substrat RBN Tebal

Disusun: **2026-12-24 (UTC)** · Status: catatan desain & hipotesis riset (belum diuji empiris).

Dokumen ini menjawab pertanyaan: *apakah Red Bean dirancang sebagai mesin logika murni tanpa bobot
pengetahuan, sementara kemampuan (bahasa, agentic, multimodal, multitasking) tumbuh dari substrat RBN
yang terpisah — sehingga perbedaan RB1 → RB5 terutama ada di substrat, bukan di mesin?*

---

## 1. Hipotesis: Engine–Substrate Decoupling (ESD)

**Rumusan:** mesin logika (engine) dijaga setipis dan sesederhana mungkin serta relatif stabil antar
generasi; pertumbuhan kemampuan berasal dari **substrat pengetahuan RBN** (dataset modular pusat) dan
antarmuka yang membacanya. Perbedaan RB1 → RB5 bukan terutama "mesin yang lebih besar", melainkan
"substrat yang lebih kaya + cara mesin mengolahnya".

Nama yang sudah ada di dokumen sumber: **MDCI — Memory-Decoupled Computational Intelligence**
(`source/comparement.md` §13, RB3 *The Sovereign*). Nama kerja untuk hipotesis ini:
**Engine–Substrate Decoupling (ESD)** / *Thin Engine, Thick Substrate*.

**Garis keturunan konsep (bukan hal baru 100%, tapi kombinasinya khas):**

| Tradisi | Prinsip | Sumber |
|---|---|---|
| Expert systems (MYCIN/EMYCIN, 1970–80-an) | **Pemisahan knowledge base dari inference engine** adalah prinsip pengorganisasian utama | [Stanford CS-TR-82-926](http://i.stanford.edu/pub/cstr/reports/cs/tr/82/926/CS-TR-82-926.pdf), [EMYCIN manual](https://bitsavers.org/pdf/stanford/Stanford_CS_TR_Collection_2025-12-12/PDF/1981/CS-TR-81-885_The_Emycin_Manual_198110.pdf) |
| MRKL Systems (2022) | Arsitektur modular neuro-simbolik: **router** mengarahkan input ke **expert** diskret | [arXiv:2205.00445](https://arxiv.org/abs/2205.00445) |
| Non-parametric memory / retrieval | Pengetahuan di luar parameter: kNN-LM, RETRO, RAG | [kNN-LM arXiv:1911.00172](https://arxiv.org/abs/1911.00172), [RETRO](https://proceedings.mlr.press/v162/borgeaud22a/borgeaud22a.pdf), [RAG arXiv:2005.11401](https://arxiv.org/abs/2005.11401) |
| Datastore scaling | Memperbesar datastore retrieval meningkatkan kemampuan secara monoton | [NeurIPS 2024](https://proceedings.neurips.cc/paper_files/paper/2024/file/a5d8aba27dfef4e849e8cb03fb87a954-Paper-Conference.pdf), [arXiv:2604.00715](https://arxiv.org/abs/2604.00715) |
| Memory-reasoning decoupling (2024–2026) | Memisahkan memori/pengetahuan dari penalaran/generasi untuk mengurangi halusinasi & forgetting | [SR-CIS arXiv:2408.01970](https://arxiv.org/abs/2408.01970), [IMRDF](https://dl.acm.org/doi/10.1007/978-981-92-3426-4_25), [Decoupling Memory and Generation](https://zenodo.org/records/20594610) |

**Yang khas pada Red Bean:** mesinnya deterministik (C++20, tanpa neural generation di inti), substratnya
adalah format `.rbn` yang dapat diperiksa dan dibawa, dan setiap generasi menambah *cara mengolah*
substrat (komposisi, retrieval, planner, multimodal, agentic) — bukan menambah bobot parameter.

---

## 2. Apa yang sudah benar di repo vs yang masih visi

| Klaim | Status aktual | Bukti |
|---|---|---|
| RB1 bukan LLM; tidak ada basis pengetahuan di bobot | **Benar** — 6 expert deterministik + router perceptron 248 B / 383 B (14/24 bobot nonzero); tidak ada bobot bahasa | `src/main.cpp`, `reports/RB1_REPORT.md` |
| Bobot router minimal dan bukan "pengetahuan kotor" | **Benar** — baseline dictionary 12 entri setara 100% pada dataset sekarang; router bisa diganti tabel | `docs/research/BENCHMARK_ANALYSIS.md` §3.2 |
| Pemisahan engine vs pengetahuan di RB3 | **Ada di fondasi** — `core/logic_engine` + `core/grounded_reasoner` vs `vault/merkle_vault` + `vault/knowledge_codec` | `red-bean-3` README/blueprint, 7/7 test lulus |
| Data latih/tes tidak masuk ke mesin | **Benar** — `data/`, `tests/accept/`, `reports/` adalah artefak repo untuk reproduksi | `scripts/verify.sh` |
| Marketplace RBN built-in (Red Bean Hub, federasi, P2P, BAPC/DRM) | **Belum** — masih visi di blueprint/comparement | `red-bean-3/docs/blueprint.md` |
| Format `.rbn` lintas generasi sudah menyatu | **Belum** — RB1 teks `RB1_ROUTER_LAB_V1`, RB3 biner `RBN3CORE`, belum interoperabel | `reports/RB1_REPORT.md` handover |
| "Paling ringan di dunia" | **Belum diverifikasi** — terukur sangat ringan (248–383 B model, 111–115 KB biner), tetapi belum diuji terhadap semua sistem lain | `docs/research/BENCHMARK_ANALYSIS.md` §3.3 |

---

## 3. Rancangan berikutnya (design additions)

### 3.1 Satu kontrak substrat: RBN berversi dengan profil

`.rbn` bukan sekadar ekstensi file, melainkan **kontrak substrat** dengan manifest:

```text
RBN_MANIFEST
  profile: RB1_ROUTER_LAB_V1 | RBN3CORE | ...
  version: ...
  sections: [router_weights, facts, rules, procedures, skills, language_packs, encoders, eval_records, policies]
  merkle_root: ...
  provenance: ...
```

- RB1 `RB1_ROUTER_LAB_V1` menjadi salah satu profil (bagian `router_weights`).
- RB3 `RBN3CORE` menjadi profil lain (bagian `facts`/`rules` + blok modalitas).
- Engine memeriksa manifest saat load: profil apa yang didukung, bagian mana yang bisa dieksekusi.
- Tujuan: cartridge RBN dapat dipindahkan antar generasi tanpa mengubah mesin.

### 3.2 Engine capability manifest

Setiap biner engine mendeklarasikan kemampuan yang didukung (profil RBN, operasi, batas resource).
Substrat mendeklarasikan isinya. Kompatibilitas diperiksa di awal — bukan diasumsikan.

### 3.3 Substrate Scaling Benchmark (inti hipotesis ESD)

Eksperimen: **engine dibekukan** (biner yang sama), **substrat RBN diperbesar** (fakta/aturan/alias/
expert), ukur kurva kemampuan:

- sumbu-x: ukuran/isi substrat (jumlah entri RBN, KB);
- sumbu-y: capability (akurasi, coverage, tugas terselesaikan, selective accuracy);
- metrik turunan: **Capability per KB**, **Engine–Substrate Ratio** (byte engine : byte substrat),
  **Knowledge Scaling Curve** — bandingkan dengan *scaling laws* parametrik (Kaplan/Hoffmann) dan
  *datastore scaling* (NeurIPS 2024; arXiv:2604.00715).
- Pertanyaan riset: *dengan engine tetap, berapa banyak kemampuan yang bisa ditumbuhkan dari substrat
  sebelum dibutuhkan perubahan mesin?* Ini yang belum banyak diukur secara sistematis untuk sistem
  deterministik + RBN.

### 3.4 Thin-engine invariant

- Anggaran ukuran biner inti (mis. <1 MB) dan larangan pengetahuan di dalam biner engine.
- CI check: ukuran biner tidak tumbuh seiring ukuran substrat; engine tidak membaca data latih saat runtime.
- Marketplace hanya mendistribusikan cartridge RBN (content-addressed via Merkle root, nanti bertanda
  tangan), bukan biner engine yang berbeda per domain.

### 3.5 Peta RB1 → RB5: delta mesin vs delta substrat

| Generasi | Delta mesin (tipis) | Delta substrat RBN (tebal) | Kemampuan baru |
|---|---|---|---|
| RB1 | Router perceptron + 6 expert deterministik | Bobot router 248–383 B; data latih/val | Routing aritmetika, upgrade, penolakan negasi/konflik |
| RB2 | Komposisi operasi (RPL/CoRE) | Prosedur & skill tersusun | Multitasking pertama (komposisi) |
| RB3 | RB6 ops, semantic interpreter, planner, retrieval | Vault fakta/relasi/prosedur/skill/language pack/encoder/eval record/policy | Pengetahuan eksternal, multimodal, agentic awal |
| RB4 | Strategy discovery / evolver | Rekaman eksperimen & bukti riset | Self-improvement terukur |
| RB5 | Governance & interoperabilitas ekosistem | Marketplace/federasi RBN | Ekosistem modular |

---

## 4. Apakah bisa diterapkan segera?

**Bisa, bertahap — jangan diklaim sudah jadi.**

- **Besok (dalam sprint 5 jam):** tambahkan **Substrate Scaling v0** (30–45 menit):
  - RB1: engine tetap, tambah alias/instruksi di substrat (mis. 10 → 100 → 1.000 → 10.000 alias) dan
    ukur akurasi/coverage vs ukuran `.rbn`; atau
  - RB3: engine `redbean` tetap, tambah fakta/aturan Horn di vault (10 → 100 → 1.000 → 10.000) dan ukur
    inferensi/coverage.
  - Deliverable: `scripts/substrate_scaling.sh` + `reports/SUBSTRATE_SCALING_V0.md`.
- **Setelahnya (v0.2–v0.3):** RBN manifest + engine capability manifest; CI thin-engine invariant.
- **RB3+:** retrieval/planner di atas substrat; marketplace/federasi.
- **Catatan kejujuran:** prinsip "inference engine terpisah dari knowledge base" adalah klasik (expert
  systems); kebaruan Red Bean harus dibuktikan lewat **kombinasi** deterministik + RBN + benchmark
  substrate scaling, bukan diklaim sebagai yang pertama di dunia tanpa tinjauan literatur.

---

## 5. Referensi

Lihat [`REFERENCES.md`](REFERENCES.md) §10 (Engine–Substrate Decoupling).
