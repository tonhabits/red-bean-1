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
| Q6 | Bekerja pada data nyata (World Bank 23 sumber, 2427/2427 tugas lintas sumber v19) | [x] | `reports/RB2_CROSSSOURCE_BENCH_V19.md`, `data/worldbank_broadband_2019_2023_2dp.txt` |
| Q7 | Dapat dipahami dalam sekali lihat: logo, screenshot, animasi alur router, klip singkat | [x] | `docs/assets/{logo.png,logo.ico,screenshot-cli.png,screenshot-http.png,flow-15-experts.gif,demo.webm}`, README **Demo visual** |
| Q8 | Memilih / berpindah / reinstall versi `rb1` tanpa kehilangan data & model | [ ] | rencana: launcher/version manager `rb1` (arahan owner 1 Jan 2027 15:38 UTC) |
| Q9 | Model `.rbn` dapat divalidasi mandiri sebelum dipakai (`rb1 inspect`, `rb1 verify`) | [x] | `rb1 inspect` → `VALID=1 NONZERO_WEIGHTS=30`; `reports/` audit |
| Q10 | Kualitas hasil terukur terhadap pembanding (baseline dictionary, MoE LLM sebagai konteks riset) | [x] | `docs/research/BENCHMARK_ANALYSIS.md`, `MOE_LLM_LANDSCAPE_2026.md` |

## Standar pembanding (riset domain)

- **Determinisme & auditabilitas**: keluaran identik untuk masukan identik; setiap klaim punya
  bukti (FAKTA vs SIMULASI dilabeli jujur, mis. audio `demo.webm` = nada prosedural ffmpeg).
- **Transparansi keputusan**: setiap jawaban bisa dilacak ke skor router (seperti `explain`),
  setara standar "explainable routing" pada sistem MoE.
- **Kesederhanaan antarmuka**: satu biner, nol dependensi runtime eksternal, CLI + HTTP lokal.
- **Kejujuran batas**: penolakan eksplisit (`UNKNOWN`) lebih baik daripada jawaban karangan.

## Siklus berikut (kandidat item material)

1. Q8 — launcher/version manager `rb1`: daftar versi terpasang, `use`/`switch`, `reinstall`
   dari GitHub Release + verifikasi SHA256, data & model di direktori pengguna aman.
2. Paket ikon/logo di aset rilis (`.png`/`.ico`) + entri desktop `.desktop` untuk launcher.
3. Benchmark data nyata berikutnya (World Bank indikator #23) dan siklus INSIGHTS 26.
