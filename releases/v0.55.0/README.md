# Red Bean 1 v0.55.0 — Cross-Source Benchmark v10 (RB2 B2) + INSIGHTS siklus 1 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.55.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.55.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.55.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.54.0 (pelatihan deterministik).

## Yang baru di v0.55.0

- **Benchmark lintas sumber B2 gelombang 10**: indikator World Bank baru `EN.GHG.CO2.PC.CE.AR5`
  (emisi CO2 per kapita ton metrik AR5, 10 negara × 5 tahun 2019–2023, 1 desimal) di
  `data/worldbank_co2_2019_2023.txt`; skrip `scripts/benchmark_worldbank_co2_tasks.sh`
  (110 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK, `--decimals 1`); agregator
  `scripts/benchmark_rb2_crosssource_v10.sh` → **1437/1437 tugas dari 14 sumber data nyata**
  (`reports/RB2_CROSSSOURCE_BENCH_V10.md`).
- **`docs/INSIGHTS.md` siklus 1** (arahan owner 30 Des 2026): riset trend & kebutuhan nyata —
  7 sumber nyata (World Bank WDR 2026 reproducibility, Indicators API, Sketchpad arXiv, Lilavati,
  deterministic clinical math solver, riset error spreadsheet Panko/Poon, Triolet-1.7B),
  kebutuhan pengguna, dan 5 usulan fitur; P1 (`--expect` untuk audit hasil klaim) direncanakan
  untuk gelombang berikutnya (v0.56.0).
- **Audit validasi** memakai benchmark v10 (`RB2_AUDIT_OK cross=1437/1437 sources=14 …`); ukuran
  artefak B4 kini menghitung 13 dataset World Bank (781.685 B / 2,25%).
- **Tes baru T101** (`tests/accept/T101.sh`): dataset 50 baris 1 desimal, benchmark emisi CO2
  per kapita 110/110, benchmark v10 1437/1437 dari 14 sumber. T82/T84 diperbarui untuk label 13
  dataset dan audit v10.
- Fitur sebelumnya tetap: laporan benchmark World Bank lengkap di repo + aset v0.53.0 (v0.54.0),
  path relatif `record_vault_facts` + hardening flake OPE-8 (T97, v0.51.0), benchmark v9
  1327/1327 dari 13 sumber (T100), benchmark v8 1217/1217 dari 12 sumber (T99), benchmark v7
  1107/1107 dari 11 sumber (T98), laporan kesiapan `reports/RB1_READINESS_V2.md` (v0.48.0),
  `POST /v1/vault/compact` (T93), `record_facts` per permintaan (T92), `rb1 vault ask --record`
  (T91), `POST /v1/vault/record` 400 untuk isi fakta invalid (T90); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T101.
- **Tes penerimaan T07–T101**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=781685/34603008 checksums=55 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.54.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.55.0: **482.064 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 781.685 B (2,25%) dari plafon 33 MB, sisa 33.821.323 B.

## Batasan

- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 14 sumber ini.
- Data emisi CO2 per kapita berasal dari World Bank API (lastupdated 2026-12-16), dibulatkan
  ke 1 desimal.
