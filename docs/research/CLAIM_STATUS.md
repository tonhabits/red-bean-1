# Status Klaim Red Bean — Apa yang Terbukti, Apa yang Belum

Disusun: **2026-12-25 (UTC)** · Diperbarui: **2026-12-28** · Prinsip: hanya klaim yang didukung bukti yang dapat diulang yang
diberi status `TERBUKTI`; sisanya `PARSIAL`, `VISI`, atau `BELUM`.

| Klaim | Status | Bukti / catatan |
|---|---|---|
| RB1 bukan LLM; tidak ada bobot bahasa/pengetahuan di dalam model | **TERBUKTI** | 15 expert deterministik + router perceptron; model 248/383 B (6 expert), 350 B (11 expert, `RB1W2` 100 B), 471 B (15 expert, `RB1W2` 135 B); tidak ada generasi token bebas — templat C03 hanya kalimat tetap (`reports/TEMPLATE_GENERATOR_V1.md`) |
| Ultralight size | **TERBUKTI (terukur)** | Model 248 B (base) / 383 B (upgraded); `RB1W2` 75 B / 113 B (4 bit/sisi, 1 byte/fitur); model 15 expert 471 B teks / 135 B `RB1W2`; `RB1W1` legacy tetap terbaca; biner 111.104 B (Windows, v0.1.0) / 115.040 B (Linux, T10) / 163.104 B (Linux, T11) / 181.728 B (Linux, T12) / 210.136 B (Linux, T13) / 211.088 B (Linux, T14) / 225.360 B (Linux, T15) / 230.000 B (Linux, T17 2026-12-26) / 307.040 B (Linux, v0.14.0 2026-12-28) / 311.384 B (Linux, v0.15.0 2026-12-28) / 315.640 B (Linux, v0.16.0 2026-12-28) / 321.008 B (Linux, main e8df3ca 2026-12-28) / 324.960 B (Linux, v0.17.0 2026-12-28) / 330.712 B (Linux, v0.18.0 2026-12-28) / 339.320 B (Linux, v0.19.0 2026-12-28) / 344.400 B (Linux, v0.20.0 2026-12-28) / 348.736 B (Linux, v0.21.0 2026-12-28) / 265.848 B (Linux, v0.2.0 2026-12-28) / 275.568 B (Linux, v0.3.0 2026-12-28) / 280.520 B (Linux, v0.4.0 2026-12-28) / 289.304 B (Linux, v0.5.0 2026-12-28) / 293.784 B (Linux, v0.6.0 2026-12-28) / 297.880 B (Linux, v0.7.0 2026-12-28) / 302.416 B (Linux, v0.8.0 2026-12-28) / 302.128 B (Linux, v0.9.0 2026-12-28) / 306.304 B (Linux, v0.10.0 2026-12-28) / 306.472 B (Linux, v0.11.0 2026-12-28) / 306.752 B (Linux, v0.12.0 2026-12-28) / 306.752 B (Linux, v0.13.0 2026-12-28) / 362.104 B (Linux, v0.24.0 2026-12-29) / 367.280 B (Linux, v0.25.0 2026-12-29) / 392.976 B (Linux, v0.26.0 2026-12-29) / 414.808 B (Linux, v0.27.0 2026-12-29) / 414.808 B (Linux, v0.28.0 2026-12-29) / 425.408 B (Linux, v0.29.0 2026-12-29) / 442.360 B (Linux, v0.30.0 2026-12-30) / 446.544 B (Linux, v0.31.0 2026-12-30) / 446.544 B (Linux, v0.32.0 2026-12-30) / 446.544 B (Linux, v0.33.0 2026-12-30) / 446.544 B (Linux, v0.34.0 2026-12-30) / 446.544 B (Linux, v0.35.0 2026-12-30) / 446.544 B (Linux, v0.36.0 2026-12-30) / 459.808 B (Linux, v0.37.0 2026-12-30) |
| "Ultracode" | **VISI / istilah** | Belum ada definisi terukur; kode saat ini C++20 stdlib ~2.400 baris; tidak ada benchmark "ultracode" |
| Fastest computing | **PARSIAL** | Stream ~39.087 req/s (12.000 request/307 ms, Windows x64); `rb1 serve` v2 (Linux x86_64, curl koneksi baru): health 149,66 req/s, models 136,28 req/s, chat 159,15 req/s (p50 0,26–0,31 ms); popcount vs loop 2,07× (8,81 vs 18,28 ns/query) di Windows MSVC, tetapi 0,45× (14,88 vs 6,72 ns/query) di Linux g++ 14.2.0 (T12); belum ada benchmark head-to-head dengan sistem lain |
| Pemisahan mesin logika dan database | **TERBUKTI di fondasi RB3** | `core/logic_engine` + `core/grounded_reasoner` vs `vault/merkle_vault` + `vault/knowledge_codec`; RB1 tidak punya DB pengetahuan; format `.rbn` RB1 vs RB3 belum interoperabel |
| Kepintaran mutlak | **BELUM TERBUKTI** | 15 expert aritmetika/agregat (termasuk MODE, DIFF, PERCENT, RANK); kosakata instruksi tertutup secara default (kata baru ditolak `UNKNOWN`, C05), dengan koreksi typo opt-in `--fuzzy` (T26) dan sinonim terkurasi opt-in `--synonyms` (T27); templat kalimat C03 tetap; keluaran dan masukan desimal fixed-point opsional `--decimals 0..6` (T24/T25); tanpa pengetahuan umum atau penalaran terbuka |
| 0% halusinasi | **TERBUKTI terbatas (scoped)** | Pada tugas deterministik bersertifikat: 12.000/12.000 benar, 0 false acceptance (4.400 tantangan), 0 false rejection (1.200 parafrase); bukan klaim umum untuk input di luar domain |
| Recovery persistensi setingkat GPT-Ada | **BELUM** | Belum ada persistent mode, agent loop panjang, atau uji 10.000+ langkah; target RB4 (lihat `GPT_ADA_COVERING_AND_RB_ROADMAP.md` §3) |
| Pekerja kelas tinggi otonom untuk infrastruktur/organisasi besar | **VISI** | RB1 masih prototipe riset (README: "Prototipe riset"); belum ada tool calling, MCP, sandbox, atau operasi otonom |
| Benchmark sangat tinggi dengan database variatif | **PARSIAL** | Tinggi pada suite sempit: v0.5–v0.7 (1.320/1.320 per kategori sintetis), data repo 7/7, World Bank populasi 10 negara 7/7 dan 110/110 tugas v2, World Bank PDB per kapita 110/110 tugas v3 dan 110/110 tugas 2 desimal v4 (termasuk DIFF/PERCENT/MODE/RANK); belum sebanding dengan benchmark AA/Epoch; database belum variatif |
| Bukan lagi kelas eksperimental/standar | **BELUM** | `README.md` menyebut "Prototipe riset"; comparement menempatkan RB1 di Level 1; rilis v0.1.0 berlabel "Research Artifact" |
| Butuh filtering pengguna khusus | **KEPUTUSAN POSISI** | Bukan klaim teknis; dapat diputuskan kemudian (mis. mode akses/izin) |

## Data yang masih perlu dilengkapi untuk klaim

1. **Head-to-head benchmark** vs sistem lain (dictionary, rule engine, BNN kecil) untuk klaim "fastest".
2. **Benchmark pengetahuan & bahasa** (RB3 retrieval/planner) untuk klaim "kepintaran" di luar aritmetika.
3. **Uji persistent reasoning 10.000+ langkah** untuk klaim persistensi.
4. **Definisi formal "ultracode"** dan metriknya.
5. **Benchmark multimodal & agentic** (MMMU-Pro/VIALS-AA/EnterpriseOps-Gym-AA sebagai referensi desain).
6. **Uji keamanan/penyalahgunaan** dan kebijakan akses sebelum klaim "pekerja kelas tinggi".
