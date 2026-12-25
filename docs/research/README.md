# Riset Red Bean — Indeks

Folder ini adalah **program riset hidup** untuk keluarga Red Bean. Dokumen sumber asli tetap
berada di `source/` dan **tidak boleh diubah atau dihapus**:

- `source/masterprompt.md` — spesifikasi asal RB1 (identik dengan `MASTER_PROMPT.md`)
- `source/comparement.md` — *RB-MASTER-RESEARCH-001*, laporan riset induk RB1 → RB5+

## Isi folder

| Berkas | Fungsi |
|---|---|
| [`RB_RESEARCH_PROGRESS.md`](RB_RESEARCH_PROGRESS.md) | Tabel progres riset lintas generasi (RB1 → RB6+) yang selalu diperbarui di repo ini |
| [`BENCHMARK_ANALYSIS.md`](BENCHMARK_ANALYSIS.md) | Analisis benchmark terkini: hasil RB1, baseline, efisiensi, status RB3, celah terhadap target comparement |
| [`REFERENCES.md`](REFERENCES.md) | Daftar pustaka dan referensi eksternal/independen yang relevan |
| [`RB1_ANALYSIS_AND_RB3_COMPARISON.md`](RB1_ANALYSIS_AND_RB3_COMPARISON.md) | Analisis lengkap RB1 v0.1.0 dan perbandingannya dengan kemajuan Red Bean 3 (2026-12-23) |
| [`MOE_LLM_LANDSCAPE_2026.md`](MOE_LLM_LANDSCAPE_2026.md) | Catatan pasti model kelas LLM MoE terkini (Des 2026): arsitektur, pelatihan, lisensi, dan Artificial Analysis Intelligence Index v5.1 |
| [`RB_RESEARCH_NEEDS.md`](RB_RESEARCH_NEEDS.md) | Kebutuhan riset "base ultra" Red Bean + rencana sprint 5 jam + perkiraan tahap multitasking/multimodal |
| [`ENGINE_SUBSTRATE_DECOUPLING.md`](ENGINE_SUBSTRATE_DECOUPLING.md) | Hipotesis *Engine–Substrate Decoupling*: mesin logika tipis vs substrat RBN tebal, terminologi, referensi, dan rancangan *Substrate Scaling Benchmark* |
| [`GPT_ADA_COVERING_AND_RB_ROADMAP.md`](GPT_ADA_COVERING_AND_RB_ROADMAP.md) | Pemulihan catatan GPT-Ada vs Red Bean, Asymmetric Edge-Cloud, 4 target benchmark, 3 fase transisi, JEPA, penamaan RB1–RB5 (Hullian/Ataris/Ofcomosin), tabel benchmark baku |
| [`ULTRALIGHT_WEIGHTS_AND_RBN_PARSER.md`](ULTRALIGHT_WEIGHTS_AND_RBN_PARSER.md) | Bobot sub-ternary (1-bit), logic gate, bare-metal ASM, parser RBN; hasil prototipe `RB1W1` |
| [`SUB_TERNARY_WEIGHT_INDUCTION.md`](SUB_TERNARY_WEIGHT_INDUCTION.md) | Referensi langsung induksi bobot sub-ternary & logic gate (BITCOS, BTC-LLM, NanoQuant, Boolean threshold, DLGN, LUT6, Tsetlin) |
| [`TEST_LEDGER.md`](TEST_LEDGER.md) | Ledger lengkap semua task, commit, run CI, perintah, dan angka uji tanpa diringkas |
| [`CLAIM_STATUS.md`](CLAIM_STATUS.md) | Audit status tiap klaim Red Bean: terbukti / parsial / visi / belum + data yang perlu dilengkapi |
| [`PERSISTENCE_RECOVERY_PROTOCOL.md`](PERSISTENCE_RECOVERY_PROTOCOL.md) | Protokol persistensi & recovery sesi (belajar dari persistent mode GPT-Ada) |

## Prinsip

1. **Bukti dulu, klaim kemudian.** Setiap angka harus berasal dari pengukuran yang dapat diulang
   (`scripts/report.sh`, CI, atau perintah yang dicantumkan).
2. **Pisahkan visi dari capaian.** Status `NOT_TESTED`, `PARTIAL`, `TESTED` harus jujur.
3. **Satu tempat untuk progres.** Tabel di `RB_RESEARCH_PROGRESS.md` diperbarui setiap kali
   generasi mana pun (RB1, RB2, RB3, …) bergerak.
4. **Sumber asli abadi.** `source/` adalah naskah asal konsep; jangan disunting.
