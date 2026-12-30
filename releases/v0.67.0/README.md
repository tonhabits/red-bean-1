# Red Bean 1 v0.67.0 — Benchmark lintas sumber v12 (P9: luas hutan World Bank) + INSIGHTS siklus 11 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

**Status proprietary (pilot):** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean
(red-bean-1, red-bean-3, red-bean-2..5) menjadi proprietary (pilot mulai sekarang, proprietary
penuh awal Februari 2027). Standar Local Trusted Core (LTC) wajib; freepi dilarang permanen.
Lihat `docs/LTC_REDBEAN.md` di repo.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.67.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.67.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.67.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.66.0 (pelatihan deterministik).

## Yang baru di v0.67.0

- **B2 gelombang 12 / INSIGHTS P9 diwujudkan — dataset luas hutan World Bank**:
  `data/worldbank_forest_2019_2023.txt` memuat indikator `AG.LND.FRST.K2` (luas hutan, km
  persegi) 10 negara × 5 tahun (2019–2023) = 50 baris, 1 angka desimal, lastupdated API
  2026-12-16; `scripts/benchmark_worldbank_forest_tasks.sh` menjalankan 110 tugas
  (`--decimals 1`, 7 agregat + DIFF/PERCENT/MODE/RANK, ekspektasi awk terpisah) → 110/110.
- **Benchmark lintas sumber v12**: `scripts/benchmark_rb2_crosssource_v12.sh` — **16 sumber
  data nyata** (agregat repo + 15 indikator World Bank) → **1657/1657 tugas**,
  `RB2_CROSSSOURCE_BENCH_V12_OK total=1657/1657 sources=16`; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V12.md` + `reports/BENCHMARK_WORLDBANK_FOREST_V1.md`.
- **`docs/INSIGHTS.md` siklus 11**: 2 sumber nyata — World Bank `AG.LND.FRST.K2` (FAOSTAT,
  CC BY-4.0, 1990–2025) dan FAO Global Forest Resources Assessment 2025 (data nasional resmi
  194 negara, SDG 15.1.1/15.2.1); status P9 selesai; kandidat siklus 12 (P13
  `rb1 vault ask --from-file`, P14 `rb1 batch --allow-beda N`).
- **Tes baru T113** (`tests/accept/T113.sh`): dataset luas hutan 50 baris 1 desimal + header
  indikator, benchmark luas hutan 110/110, benchmark lintas sumber v12 1657/1657 dari 16 sumber.
- **Audit & ukuran**: `scripts/audit_validation.sh` memakai v12 (`RB2_AUDIT_OK
  cross=1657/1657 sources=16`); `scripts/benchmark_artifact_size.sh` menghitung 15 dataset
  World Bank → 837.445 B (2,42%).
- Fitur sebelumnya tetap: ringkasan audit JSON `BATCH_AUDIT_JSON` + `rb1 batch --csv --out`
  + INSIGHTS siklus 10 (v0.66.0), `rb1 vault ask --round/--expect` + INSIGHTS siklus 9
  (v0.65.0), audit HTTP `POST /v1/vault/ask` `round` + `expect` + INSIGHTS siklus 8 (v0.64.0),
  gate & CI LTC profil `red-bean` + status proprietary (v0.63.0), `rb1 batch --csv` + INSIGHTS
  siklus 7 (v0.62.0), audit HTTP `POST /v1/ask` `round` + `expect` + INSIGHTS siklus 6
  (v0.61.0), benchmark lintas sumber v11 1547/1547 dari 15 sumber + INSIGHTS siklus 5
  (v0.60.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T113.
- **Tes penerimaan T07–T113**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=837445/34603008 checksums=67 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.66.0.
