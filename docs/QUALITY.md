# QUALITY — Red Bean 1 (produk utama: mesin instruksi deterministik 15 expert)

Checklist pengalaman inti yang dirasakan user saat memakai Red Bean 1, plus standar pembanding.
Setiap siklus menutup ≥1 item material dengan bukti (tes/benchmark/screenshot/GIF). Status:
`[x]` selesai + bukti, `[ ]` belum.

## Pengalaman inti

| # | Item | Status | Bukti |
| --- | --- | --- | --- |
| Q1 | `rb1 ask` menjawab 15 expert deterministik dengan keluaran `EXPERT=… RESULT=… ROUTER_MARGIN=…` | [x] | `rb1 selftest` SELFTEST PASS; screenshot CLI `docs/assets/screenshot-cli.png` |
| Q2 | Instruksi tak dikenal ditolak jujur (`UNKNOWN`), bukan dikarang | [x] | `rb1 ask … "rata-rata" "4 6 8"` → `UNKNOWN`; T-tests fuzzy/synonim negatif |
| Q3 | Router dapat dijelaskan per keputusan (token, fitur, skor 15 expert, margin) | [x] | `rb1 explain`, `POST /v1/explain`; `reports/EXPLAIN_V1.md`, `EXPLAIN_JSON_V1.md` |
| Q4 | Antarmuka HTTP lokal (`rb1 serve`) setara CLI: `/health`, `/v1/version`, `/v1/experts`, `/v1/ask`, `/v1/explain` | [x] | screenshot HTTP `docs/assets/screenshot-http.png`; `reports/EXPLAIN_HTTP_V1.md`, `VERSION_HTTP_V1.md` |
| Q5 | Angka desimal akurat (ROUND_HALF_UP, `--decimals 0..6`) di CLI/HTTP/SSE | [x] | `reports/DECIMALS_V1.md`, `DECIMAL_INPUT_V1.md` |
| Q6 | Bekerja pada data nyata (World Bank 33 sumber, 3527/3527 tugas lintas sumber v29) | [x] | `reports/RB2_CROSSSOURCE_BENCH_V29.md`, `data/worldbank_life_expectancy_male_2019_2023_2dp.txt`, `data/worldbank_life_expectancy_female_2019_2023_2dp.txt` |
| Q7 | Dapat dipahami dalam sekali lihat: logo, screenshot, animasi alur router, klip singkat | [x] | `docs/assets/{logo.png,logo.ico,screenshot-cli.png,screenshot-http.png,flow-15-experts.gif,demo.webm}`, README **Demo visual** |
| Q8 | Memilih / berpindah / reinstall versi `rb1` tanpa kehilangan data & model | [x] | `scripts/rb1-manager.sh` + `tests/accept/T125.sh` T125 OK (data utuh setelah switch/reinstall/remove); `docs/VERSION_MANAGER.md`; install nyata v0.81.0 dari GitHub Release (sha256 `5c5b68eeb636…`) |
| Q9 | Model `.rbn` dapat divalidasi mandiri sebelum dipakai (`rb1 inspect`, `rb1 verify`) | [x] | `rb1 inspect` → `VALID=1 NONZERO_WEIGHTS=30`; `reports/` audit |
| Q10 | Kualitas hasil terukur terhadap pembanding (baseline dictionary, MoE LLM sebagai konteks riset) | [x] | `docs/research/BENCHMARK_ANALYSIS.md`, `MOE_LLM_LANDSCAPE_2026.md` |
| Q11 | Coba cepat tanpa argumen panjang: mode interaktif `rb1 repl` deterministik (opsi sama dengan `ask`) | [x] | `rb1 repl` + `tests/accept/T128.sh` T128 OK (9 kelompok skenario); README **Mode interaktif** |
| Q12 | Efisiensi terukur (kemampuan/byte, /FLOP, /dolar) + baseline "red-bean tiny model" ≤1 MB / <30 hari | [x] | `scripts/benchmark_efficiency_baseline.sh` + `reports/EFFICIENCY_BASELINE_V1.md` (artefak 823.489 B, model 606 B, latih 2 epoch CPU, lintas sumber v23 2867/2867, 121,43 poin/MB) + `tests/accept/T131.sh` T131 OK; anggaran ≤1 MB: `scripts/benchmark_tiny_model_budget.sh` + `reports/TINY_MODEL_BUDGET_V1.md` (build lokal 833.050 B ≤ 1.000.000 B dengan 32 dataset, biner 466.328 B strip `-s`; biner arsip v0.89.0 588.256 B → 954.978 B / 2,76%, headroom 45.022 B, mode `ARCHIVE_RB1`) + `tests/accept/T132.sh` T132 OK; `docs/INSIGHTS-AI.md` |
| Q13 | Recovery perilaku tanpa gradient: Artifact Distillation (bank artefak deterministik dikueri saat inferensi) | [x] | `scripts/artifact_bank_v1.txt` (22 entri, SIMULASI guru) + `scripts/benchmark_artifact_distillation.sh` → `reports/ARTIFACT_DISTILLATION_V1.md` (base 4/20 → dengan bank 20/20, recovery 1,00, gradient update 0) + `tests/accept/T133.sh` T133 OK; `docs/INSIGHTS-AI.md` |
| Q14 | Kurasi data "textbook" (T2): data sintetis terverifikasi + label guru menaikkan ketahanan parafrase router | [x] | `scripts/benchmark_textbook_curation.sh` → `reports/TEXTBOOK_CURATION_V1.md` (90 baris latih + 19 validasi, hold-out 15: base 1/15 → siswa 15/15, gain +93,3 poin persen, 2 epoch CPU) + `tests/accept/T134.sh` T134 OK; catatan negatif token generik terdokumentasi; `docs/INSIGHTS-AI.md` |
| Q15 | Distilasi output reasoning (T4): siswa kecil belajar dari output reasoning guru dan memulihkan tugas tertutup dengan model lebih kecil dari bank | [x] | `scripts/benchmark_reasoning_distillation.sh` → `reports/REASONING_DISTILLATION_V1.md` (14 tugas tertutup: base 4/14 → siswa 14/14 = bank 14/14, recovery 1,00, 2 epoch CPU, model siswa 565 B vs bank 863 B; hold-out 15: base 1/15, siswa 1/15, bank 0/15) + `tests/accept/T137.sh` T137 OK; catatan batas & SIMULASI guru; `docs/INSIGHTS-AI.md` |
| Q16 | Benchmark pemulihan perilaku & refresh (T5): rasio siswa/target, waktu refresh, biaya terukur dan bisa dijalankan ulang tiap siklus | [x] | `scripts/benchmark_behavior_recovery.sh` → `reports/BEHAVIOR_RECOVERY_V1.md` (3 prototipe T3/T2/T4: rata-rata recovery 1,00; total refresh ≈8 dtk wall-clock; biaya ASUMSI $0) + `tests/accept/T140.sh` T140 OK; catatan kejujuran hold-out & waktu; `docs/INSIGHTS-AI.md` |

## Standar pembanding (riset domain)

- **Determinisme & auditabilitas**: keluaran identik untuk masukan identik; setiap klaim punya
  bukti (FAKTA vs SIMULASI dilabeli jujur, mis. audio `demo.webm` = nada prosedural ffmpeg).
- **Transparansi keputusan**: setiap jawaban bisa dilacak ke skor router (seperti `explain`),
  setara standar "explainable routing" pada sistem MoE.
- **Kesederhanaan antarmuka**: satu biner, nol dependensi runtime eksternal, CLI + HTTP lokal.
- **Kejujuran batas**: penolakan eksplisit (`UNKNOWN`) lebih baik daripada jawaban karangan.

## Siklus berikut (kandidat item material)

1. T4 distilasi output reasoning (ala R1-Distill/BitDistill) atau B2 gelombang 24 (indikator World Bank #27) + siklus INSIGHTS 30.
2. Bank artefak T3 dari guru frontier terbaru + audit lisensi (produksi, bukan SIMULASI).
3. Kumpulkan 2–3 item material lalu rilis v0.87.0 (churn note).
