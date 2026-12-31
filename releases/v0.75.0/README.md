# Red Bean 1 v0.75.0 — Benchmark lintas sumber v15 (INSIGHTS P20: pertumbuhan PDB World Bank) + INSIGHTS siklus 19 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

**Status proprietary (pilot):** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean
(red-bean-1, red-bean-3, red-bean-2..5) menjadi proprietary (pilot mulai sekarang, proprietary
penuh awal Februari 2027); repo tetap publik selama pembangunan. Standar Local Trusted Core
(LTC) wajib; freepi dilarang permanen. Lihat `docs/LTC_REDBEAN.md` di repo.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.75.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.75.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.75.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.74.0 (pelatihan deterministik).

## Yang baru di v0.75.0

- **INSIGHTS P20 diwujudkan — benchmark lintas sumber v15 (19 sumber, 1987/1987)**:
  dataset World Bank baru `data/worldbank_gdp_growth_2019_2023.txt` (indikator
  `NY.GDP.MKTP.KD.ZG` GDP growth annual %, 10 negara × 5 tahun = 50 baris, 1 desimal,
  11 nilai negatif, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_gdp_growth_tasks.sh`
  (110 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK, ekspektasi awk terpisah dengan pembulatan
  negatif simetris → 110/110) + `scripts/benchmark_rb2_crosssource_v15.sh` →
  `RB2_CROSSSOURCE_BENCH_V15_OK total=1987/1987 sources=19`; laporan
  `reports/BENCHMARK_WORLDBANK_GDP_GROWTH_V1.md` dan `reports/RB2_CROSSSOURCE_BENCH_V15.md`.
- **`docs/INSIGHTS.md` siklus 19**: 2 sumber nyata — World Bank API `NY.GDP.MKTP.KD.ZG`
  (metadata resmi, sumber National Statistical Organizations/Central Banks, OECD, World Bank)
  dan halaman WDI Economy; status P20 selesai; kandidat siklus 20 (P21 OPE-9 + validasi
  berkala, P22 B2 gelombang 16).
- **Tes baru T120** (`tests/accept/T120.sh`): dataset 50 baris 1 desimal (≥5 negatif,
  Indonesia 2020 negatif), benchmark pertumbuhan PDB 110/110 termasuk cek PERCENT negatif
  Germany -91.0 / Japan -233.0, benchmark lintas sumber v15 1987/1987 dari 19 sumber.
- Audit validasi memakai v15 (`RB2_AUDIT_OK cross=1987/1987 sources=19`); artefak B4
  851.492 B (2,46%) dengan 18 dataset World Bank; `tests/accept/T82.sh` dan `T84.sh`
  diperbarui.
- Fitur sebelumnya tetap: dossier kesiapan RB1/RB2 v3 + INSIGHTS siklus 18 (v0.74.0),
  benchmark lintas sumber v14 18 sumber 1877/1877 + dataset belanja kesehatan World Bank
  `SH.XPD.CHEX.GD.ZS` + INSIGHTS siklus 17 (v0.73.0), `rb1 vault record --from-file <path>`
  + INSIGHTS siklus 16 (v0.72.0), benchmark lintas sumber v13 1767/1767 dari 17 sumber +
  dataset inflasi World Bank `FP.CPI.TOTL.ZG` + INSIGHTS siklus 15 (v0.71.0), `rb1 batch
  --from-file <path>` + INSIGHTS siklus 14 (v0.70.0); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T120.
- **Tes penerimaan T07–T120**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1987/1987 sources=19 artifact=851492/34603008 checksums=75 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.74.0.
