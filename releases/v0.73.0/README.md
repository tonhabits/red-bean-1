# Red Bean 1 v0.73.0 — Benchmark lintas sumber v14 (P18: belanja kesehatan World Bank) + INSIGHTS siklus 17 (Research Artifact)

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
| `rb1-v0.73.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.73.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.73.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.72.0 (pelatihan deterministik).

## Yang baru di v0.73.0

- **INSIGHTS P18 diwujudkan — benchmark lintas sumber v14 (18 sumber, 1877/1877)**:
  dataset World Bank baru `data/worldbank_health_2019_2023.txt` (indikator
  `SH.XPD.CHEX.GD.ZS` current health expenditure % of GDP, 10 negara × 5 tahun = 50 baris,
  1 desimal 2.7–18.5, lastupdated 2026-12-16) + `scripts/benchmark_worldbank_health_tasks.sh`
  (110 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK, ekspektasi awk terpisah → 110/110) +
  `scripts/benchmark_rb2_crosssource_v14.sh` → `RB2_CROSSSOURCE_BENCH_V14_OK total=1877/1877
  sources=18`; laporan `reports/BENCHMARK_WORLDBANK_HEALTH_V1.md` dan
  `reports/RB2_CROSSSOURCE_BENCH_V14.md`.
- **`docs/INSIGHTS.md` siklus 17**: 2 sumber nyata — World Bank API `SH.XPD.CHEX.GD.ZS`
  (metadata resmi, sumber WHO Global Health Expenditure Database) dan halaman WHO Global
  Health Expenditure Database; status P18 selesai; kandidat siklus 18 (P19 validasi akhir
  bulan + dossier kesiapan RB1/RB2, P20 B2 gelombang 15).
- **Tes baru T119** (`tests/accept/T119.sh`): dataset 50 baris 1 desimal + indikator di
  header, benchmark kesehatan 110/110, benchmark lintas sumber v14 1877/1877 dari 18 sumber.
- Audit validasi memakai v14 (`RB2_AUDIT_OK cross=1877/1877 sources=18`); artefak B4
  850.026 B (2,46%) dengan 17 dataset World Bank; `tests/accept/T82.sh` dan `T84.sh`
  diperbarui.
- Fitur sebelumnya tetap: `rb1 vault record --from-file <path>` + INSIGHTS siklus 16
  (v0.72.0), benchmark lintas sumber v13 1767/1767 dari 17 sumber + dataset inflasi World
  Bank `FP.CPI.TOTL.ZG` + INSIGHTS siklus 15 (v0.71.0), `rb1 batch --from-file <path>` +
  INSIGHTS siklus 14 (v0.70.0), `rb1 batch --allow-beda N` + INSIGHTS siklus 13 (v0.69.0),
  `rb1 vault ask --from-file <path>` + INSIGHTS siklus 12 (v0.68.0), benchmark lintas
  sumber v12 1657/1657 dari 16 sumber + INSIGHTS siklus 11 (v0.67.0); OpenAPI 16 path;
  model card `Benchmark Version` = `verify.sh` T07–T119.
- **Tes penerimaan T07–T119**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1877/1877 sources=18 artifact=850026/34603008 checksums=73 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.72.0.
