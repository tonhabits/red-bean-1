# Bobot Sub-Ternary, Logic Gate, Bare-Metal ASM & Parser RBN

Disusun: **2026-12-25 (UTC)** · Status: prototipe awal + rencana riset.
Terkait: [`ENGINE_SUBSTRATE_DECOUPLING.md`](ENGINE_SUBSTRATE_DECOUPLING.md),
[`GPT_ADA_COVERING_AND_RB_ROADMAP.md`](GPT_ADA_COVERING_AND_RB_ROADMAP.md).

---

## 1. Mengapa sub-ternary?

- **Ternary (BitNet b1.58):** 3 state per bobot ≈ **1,585 bit/bobot**; inferensi hanya
  tambah/kurang (tanpa perkalian). [arXiv:2402.17764](https://arxiv.org/abs/2402.17764)
- **Di bawah ternary:** 1 bit/bobot (2 state: +1/−1) atau encoding sparse (indeks + tanda).
- **Fakta RB1:** seluruh bobot router yang terlatih bernilai **±1** — 38 bobot nonzero pada
  `base.rbn` + `upgraded.rbn` (19 × +1, 19 × −1). Tidak ada bobot pecahan. Jadi representasi
  1-bit **lossless** untuk model RB1 saat ini.

---

## 2. Prototipe RB1W1 — packing 1 bit per bobot (hasil empiris)

Skrip: `scripts/pack_weights.mjs` · Laporan: [`reports/ULTRALIGHT_WEIGHTS_V0.md`](../../reports/ULTRALIGHT_WEIGHTS_V0.md)

**Format `RB1W1`:**
- Header: magic `RB1W1` (5 B) + jumlah fitur (uint16) + jumlah expert (uint8) = 8 B.
- Per fitur: panjang token (uint8) + token ASCII + 1 byte kode: bit 0–2 = indeks expert bobot +1,
  bit 3–5 = indeks expert bobot −1 (nilai 7 = tidak ada). **6 bit per fitur = 1 bit per bobot**
  (6 expert), di bawah ternary 1,585 bit/bobot.
- Packer memverifikasi invarian: tiap fitur maksimal satu +1 dan satu −1, semua bobot ±1.

**Hasil terukur (Windows x64, 2026-12-25):**

| Model | Teks `.rbn` | `RB1W1` penuh (dengan token) | Matriks bobot saja | Rasio | Round-trip | Probe `ask` |
|---|---:|---:|---:|---:|---|---|
| `base.rbn` (7 fitur, 42 bobot) | 248 B | **75 B** | **7 B** | 3,31× | byte-identik | — |
| `upgraded.rbn` (12 fitur, 72 bobot) | 383 B | **113 B** | **12 B** | 3,39× | byte-identik | 8/8 identik |

- Unpack → teks `.rbn` identik byte-per-byte dengan aslinya (`cmp` lulus).
- 8 probe (`jumlahkan`, `terbesar`, `jangan jumlahkan`, `jumlahkan terbesar`, `add`, `maximum`,
  `tolong terbesar`, `jumlah`) menghasilkan keluaran identik antara model asli dan hasil unpack.
- Artinya: bobot router RB1 dapat disimpan **1 bit/bobot** tanpa kehilangan apa pun; ukuran penuh
  didominasi string token, bukan bobot.

---

## 3. Metode & referensi untuk sub-ternary / logic gate / bare-metal

| Pendekatan | Ide | Referensi |
|---|---|---|
| Ternary BitNet b1.58 | Bobot {−1,0,+1}, hanya add/sub | [arXiv:2402.17764](https://arxiv.org/abs/2402.17764) |
| Bare-metal 1.58-bit | Engine inferensi tanpa floating-point (add/sub integer) | [Atomic-1Bit](https://github.com/guirguispierre/Atomic-1Bit) |
| Ternary GPU/ASM | Kernel ternary di Metal/AArch64 NEON (`sdot`) | [MLX-QUANT](https://github.com/8b-is/MLX-QUANT) |
| Ternary compute-in-ROM | Kompilasi checkpoint ternary ke via-mask ROM (SKY130) | [Ankhdjet arXiv:2608.26206](https://arxiv.org/abs/2608.26206) |
| Ternary FPGA | Akselerator BitNet b1.58 di Artix-7 | [TernaryCore DEVKIT](https://raw.githubusercontent.com/Ternarycore/ternarycore/refs/heads/main/DEVKIT.md) |
| Binary / 1-bit NN | XNOR + popcount; LUT6 mapping | [TLG2LUT6 (GLSVLSI 2026)](https://dl.acm.org/doi/full/10.1145/3787109.3815278) |
| Logic gate networks | Jaringan gerbang logika terdiferensiasi | [arXiv:2210.08277](https://arxiv.org/abs/2210.08277), [Light DLGN (ICLR 2026)](https://proceedings.iclr.cc/paper_files/paper/2026/file/6d8910336fe8a0eee83f2fa660347147-Paper-Conference.pdf), [LILogicNet (CVPRW 2026)](https://openaccess.thecvf.com/content/CVPR2026W/ECV/papers/Fojcik_LILogic_Net_Compact_Logic_Gate_Networks_with_Learnable_Connectivity_for_CVPRW_2026_paper.pdf) |
| LUT-native NN | Bobot Boolean + lookup table | [BitLogic arXiv:2602.07400](https://arxiv.org/html/2602.07400v2) |
| Ternary logic gates | Gerbang logika ternary terdiferensiasi / sirkuit ternary | [arXiv:2603.00302](https://arxiv.org/abs/2603.00302), [ISCAS 2026](https://doi.org/10.1109/iscas66217.2026.11562696), [GCON 2026](https://doi.org/10.1109/gcon69192.2026.11648393) |

**Jalur bare-metal untuk RB1:** karena bobot ±1, skor tiap expert = jumlah bobot token yang cocok.
Dengan bitmask 16-bit per expert (mask positif & mask negatif), skor = `popcount(tokens & pos_mask) −
popcount(tokens & neg_mask)` — **12 instruksi popcount** untuk 6 expert, tanpa perkalian dan tanpa
loop bobot. Ini kandidat kuat untuk implementasi C++20 native (`std::popcount` / `__builtin_popcountll`)
dan untuk sintesis gerbang logika/LUT6 di tahap riset berikutnya.

**Hasil microbenchmark awal** (`scripts/popcount_bench.cpp`, `reports/POPCOUNT_BENCH_V0.md`):
loop bobot 18,28 ns/query vs bitmask+popcount 8,81 ns/query → **2,07×** lebih cepat (Windows x64,
MSVC /O2, 50 juta iterasi, skor identik).

---

## 4. Parser RBN & blok tantangan

Yang dibutuhkan agar `.rbn` menjadi substrat mandiri (bukan sekadar file bobot):

1. **Parser blok tantangan/prompt:** mengubah input `instruksi | payload | expected` (dan `P1:...`
   untuk PBM) menjadi record bertipe: token instruksi, deret integer, baris gambar, label expert.
   Batas ketat (panjang baris, jumlah nilai, byte budget) seperti parser RB1 sekarang.
2. **Parser profil RBN:** `RB1_ROUTER_LAB_V1` (teks), `RB1W1` (biner 1-bit), `RBN3CORE` (vault
   biner berantai Merkle) — satu antarmuka `RbnReader` dengan manifest profil.
3. **Round-trip & fuzz test:** setiap profil wajib lolos pack→unpack→cmp dan uji input rusak
   (truncation, token asing, bobot di luar ±1, ukuran berlebih).
4. **Integritas:** checksum/CRC + Merkle root untuk `RB1W1` (mengikuti pola `RBN3CORE`).

Status: **T10 dan T11 selesai** — profil `RB1W1` native di engine C++20 (`rb1 pack`/`unpack`,
auto-load `.rbn1` di `ask`/`eval`/`stream`/`inspect`; lihat `reports/ULTRALIGHT_WEIGHTS_V1.md`).
T11 (2026-12-26): `RbnReader` terpadu untuk `RB1_ROUTER_LAB_V1`, `RB1W1`, dan `RBN3CORE`
(validasi rantai SHA-256 + CRC-64/XZ, manifest via `rb1 rbn`/`inspect`); parser blok
tantangan/prompt bertipe (`rb1 parse`, `rb1 stream`); fuzz deterministik (`rb1 fuzz`);
`tests/accept/T11.sh` lulus di Instabox `tesoci`; lihat `reports/RBN_PARSER_V1.md`.
T12 (2026-12-26): skor popcount native di `Router` (indeks bitmask + `std::popcount`) terpasang dan
identik dengan loop bobot; `scores_from_tokens` adaptif memakai popcount hanya untuk query padat;
`rb1 lut` menyintesis tabel kebenaran LUT6 (`upgraded.rbn`: 4096 state, 192 LUT6; `base.rbn`:
128 state, 6 LUT6); pengukuran Linux g++ 14.2.0 menunjukkan popcount **tidak lebih cepat** untuk
query jarang (0,45× pada kernel; core 27–43 ns vs loop 11–20 ns) — lihat
`reports/POPCOUNT_LUT6_V1.md`. Integritas checksum/Merkle untuk `RB1W1` belum diimplementasikan.

---

## 5. Rencana riset berikutnya (kandidat berikutnya)

1. **T10 — Profil `RB1W1` native di `rb1`:** `load`/`save`/`inspect`/`ask` untuk `.rbn1`, skor
   berbasis popcount, tes round-trip + probe; target: model 113 B terbaca tanpa konversi.
2. **T11 — Parser RBN terpadu (selesai 2026-12-26):** `RbnReader` untuk `RB1_ROUTER_LAB_V1`,
   `RB1W1`, `RBN3CORE`; parser blok tantangan/prompt; fuzz test. Bukti:
   `reports/RBN_PARSER_V1.md`, `tests/accept/T11.sh`.
3. **T12 — Benchmark bare-metal (selesai 2026-12-26):** bandingkan skor popcount vs loop bobot
   (latensi, instruksi); sintesis tabel kebenaran LUT6 untuk router 6 expert; hasil: popcount
   identik tetapi tidak lebih cepat pada query jarang (0,45× di Linux g++), LUT6-ROM 192/6 LUT.
   Bukti: `reports/POPCOUNT_LUT6_V1.md`.
4. **RB3:** encoding 1-bit/ternary untuk aturan/fakta di vault; ukur ukuran & kecepatan inferensi.

---

## 6. Referensi

Lihat [`REFERENCES.md`](REFERENCES.md) §11 (Bobot sub-ternary, logic gate, bare-metal).
