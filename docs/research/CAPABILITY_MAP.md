# Pemetaan Engine ↔ Substrat ↔ Kemampuan ↔ Benchmark (2026-12-26)

Dokumen hidup untuk menjaga fokus visi: mesin logika ultra-ringkas + substrat RBN yang bisa
mengambil, mengolah, dan membuat dari data nyata (agentic skilled model).

**Kejujuran angka:** biner Linux saat ini `rb1` 230.000 B, model 248–383 B (`RB1W1` 75–113 B).
Target ~33 MB engine dan klaim benchmark frontier (AA Intelligence Index v5.1.1, Epoch ECI)
belum diuji pada proyek ini — semua sel benchmark eksternal berstatus `NOT_TESTED`.

| Komponen engine | Substrat | Kemampuan terukur hari ini | Bukti/test | Benchmark eksternal (status) |
|---|---|---|---|---|
| Router perceptron ±1 (`Router`) | `RB1_ROUTER_LAB_V1`, `RB1W1` | routing 12 instruksi → 6 expert aritmetika | T01–T12; `BENCHMARK_V04.md` (12.000 dikenal benar, 0 false acceptance, alias 4.400 benar) | AA-Briefcase, AutomationBench, Terminal-Bench: `NOT_TESTED` (domain belum sebanding) |
| 6 expert deterministik | `data/*.txt`, PBM | hiTung SUM/MIN/MAX/COUNT/RANGE/SQUARE_SUM; PBM row-count | `RB1_REPORT.md` | GDP.pdf / FrontierCode / Science: `NOT_TESTED` |
| Normalisasi imbuhan/alias | `data/aliases.txt` | imbuhan Indonesia + 8 alias | T15; v0.4 alias 4.400/4.400 | Multilingual/Global-MMLU-Lite: `NOT_TESTED` |
| `RbnReader` (3 profil) | `.rbn` RB1 teks, `.rbn1` RB1W1, `RBN3CORE` | baca/validasi manifest 3 profil; fuzz 13.079 mutasi | T11; `RBN_PARSER_V1.md` | — |
| `rb1 serve` | HTTP/JSON lokal | `/health`, `/v1/models`, chat JSON/SSE, `/v1/completions`, `--api-key`, 413, SIGTERM | T13, T14, T17; `SERVE_BENCH_V1.md` (55–116 req/s berurutan di vCPU bersama) | Agentic enterprise MCP / tool calling: `NOT_TESTED` (belum ada tool loop) |
| `RetrievalIndex` (RB3) | vault `RBN3CORE` (fakta `RBFACT1`, aturan `RBRULE1`) | retrieval leksikal deterministik; CLI `redbean retrieve` | C04 / red-bean-3 PR #3; 60 blok, 60/60 hit, avg 2,278 ms/CLI | AA-Omniscience: `NOT_TESTED` (basis pengetahuan masih kecil) |
| Horn `LogicEngine` + `GroundedReasoner` (RB3) | `RBRULE1` | forward chaining + provenance blok | RB3 ctest (8/8) | HLE-Diamond / FrontierPhysics: `NOT_TESTED` |
| Planner / komposisi | — | belum ada | — | AA-Briefcase/EnterpriseOps: `NOT_TESTED` |

## Benchmark rujukan yang relevan (status proyek: belum dijalankan)

- **Artificial Analysis Intelligence Index v5.1.1** — 9 evaluasi: AA-Briefcase v1.1,
  AutomationBench-AA v1.5, GDP.pdf v1.1, FrontierCode-AA 2.0, Terminal-Bench 4.1,
  Terminal-Bench-Science 0.1, FrontierPhysics, AA-Omniscience v1.1 (akurasi + 1 − hallucination
  rate), HLE-Diamond. Semua `NOT_TESTED` di Red Bean.
- **Epoch AI Capabilities Index / benchmarks** — 107 benchmark, 452 model; ECI top (rujukan
  owner): GPT-Ada 177, Claude Opus 5.6 175, GPT-6.3 Astra 175. `NOT_TESTED`.
- **Open-weight AA (rujukan owner):** Kimi K3.1 Pro (Max) 43, DeepSeek V4.1 Flash 1214 (Max) 40,
  GLM-5.4 (Max) 37. `NOT_TESTED`.

## Prinsip loop berikutnya

1. Setiap tugas harus memetakan ke satu baris "Kemampuan terukur hari ini" dengan bukti nyata
   (latensi/akurasi pada data nyata), bukan hanya jumlah tes lulus.
2. Klaim besar (33 MB, rubik, agentic, self-learning) baru boleh setelah ada benchmark yang
   bisa diulang; sebelum itu tetap `NOT_TESTED`.
3. Prioritas C04 berikutnya: retrieval in-process, skala ribuan blok, lalu rencana planner.
