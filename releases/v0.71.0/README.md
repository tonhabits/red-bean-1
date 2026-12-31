# Red Bean 1 v0.71.0 — Benchmark lintas sumber v13 (P16: inflasi World Bank) + INSIGHTS siklus 15 (Research Artifact)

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
| `rb1-v0.71.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.71.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.71.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.70.0 (pelatihan deterministik).

## Yang baru di v0.71.0

- **B2 gelombang 13 / INSIGHTS P16 diwujudkan — dataset inflasi World Bank**:
  `data/worldbank_inflation_2019_2023.txt` memuat indikator `FP.CPI.TOTL.ZG` (inflasi harga
  konsumen, % tahunan) 10 negara × 5 tahun (2019–2023) = 50 baris, 1 angka desimal (termasuk
  deflasi Jepang 2021 = -0,2 dan nol), lastupdated API 2026-12-16;
  `scripts/benchmark_worldbank_inflation_tasks.sh` menjalankan 110 tugas (`--decimals 1`,
  7 agregat + DIFF/PERCENT/MODE/RANK, ekspektasi awk terpisah) → 110/110.
- **Benchmark lintas sumber v13**: `scripts/benchmark_rb2_crosssource_v13.sh` — **17 sumber
  data nyata** (agregat repo + 16 indikator World Bank) → **1767/1767 tugas**,
  `RB2_CROSSSOURCE_BENCH_V13_OK total=1767/1767 sources=17`; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V13.md` + `reports/BENCHMARK_WORLDBANK_INFLATION_V1.md`.
- **`docs/INSIGHTS.md` siklus 15**: 2 sumber nyata — World Bank `FP.CPI.TOTL.ZG` (sumber IMF
  International Financial Statistics, CC BY-4.0) dan World Bank Indicators API documentation;
  status P16 selesai; kandidat siklus 16 (P17 `rb1 vault record --from-file <path>`, P18 B2
  gelombang 14).
- **Tes baru T117** (`tests/accept/T117.sh`): dataset inflasi 50 baris 1 desimal (termasuk
  negatif) + header indikator, benchmark inflasi 110/110, benchmark lintas sumber v13
  1767/1767 dari 17 sumber.
- **Audit & ukuran**: `scripts/audit_validation.sh` memakai v13 (`RB2_AUDIT_OK
  cross=1767/1767 sources=17`); `scripts/benchmark_artifact_size.sh` menghitung 16 dataset
  World Bank → 846.240 B (2,44%).
- Fitur sebelumnya tetap: `rb1 batch --from-file <path>` + INSIGHTS siklus 14 (v0.70.0),
  `rb1 batch --allow-beda N` + INSIGHTS siklus 13 (v0.69.0), `rb1 vault ask --from-file
  <path>` + INSIGHTS siklus 12 (v0.68.0), benchmark lintas sumber v12 1657/1657 dari 16
  sumber + dataset luas hutan World Bank `AG.LND.FRST.K2` + INSIGHTS siklus 11 (v0.67.0),
  ringkasan audit JSON `BATCH_AUDIT_JSON` + `rb1 batch --csv --out` + INSIGHTS siklus 10
  (v0.66.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T117.
- **Tes penerimaan T07–T117**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1767/1767 sources=17 artifact=846240/34603008 checksums=71 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.70.0.
