# Red Bean 1 v0.35.0 — Life Expectancy & Cross-Source Benchmark v3 (RB2 B2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.35.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.35.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.35.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.34.0 (pelatihan deterministik);
peningkatan v0.35.0 adalah slice B2 RB2: indikator desimal baru + benchmark lintas sumber v3.

## Yang baru di v0.35.0

- **Dataset World Bank `SP.DYN.LE00.IN` 2019–2023 (1 desimal)** (T83):
  `data/worldbank_life_expectancy_2019_2023.txt` — 10 negara × 5 tahun = 50 nilai, dibulatkan ke
  1 angka desimal (half-up) dari API (lastupdated 2026-12-16), URL tercatat di header.
- **`scripts/benchmark_worldbank_life_decimal_tasks.sh`** (T83): 110 tugas harapan hidup dengan
  `--decimals 1` (10 negara × 11 tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT,
  MODE, RANK) → **110/110**; laporan `reports/BENCHMARK_WORLDBANK_LIFE_DECIMAL_V1.md`.
- **`scripts/benchmark_rb2_crosssource_v3.sh`** (T83): agregasi 7 sumber data nyata — repo 7 +
  populasi 110 + PDB integer 110 + PDB 2 desimal 110 + urban 110 + rural 110 + harapan hidup 110 →
  **667/667**; laporan `reports/RB2_CROSSSOURCE_BENCH_V3.md`. Skrip v1/v2 dan T77/T81 tetap utuh.
- **Ukuran artefak B4 diperbarui**: `scripts/benchmark_artifact_size.sh` kini menghitung 6 dataset
  World Bank → total **711.932 B (2,06%)** dari 33 MB, sisa **33.891.076 B** (T82).
- Fitur v0.34.0 tetap: `scripts/check_release_checksums.sh` + checksum semua rilis (OPE-7),
  evaluasi ukuran artefak B4 (T82), benchmark lintas sumber v2 557/557 (T81), `serve --record-facts`
  (T80), `POST /v1/vault/record` (T79), dan seluruh fitur sebelumnya.
- **Tes penerimaan T07–T83**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

RB1=build/rb1 bash scripts/benchmark_worldbank_life_decimal_tasks.sh
RB1=build/rb1 bash scripts/benchmark_rb2_crosssource_v3.sh
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.34.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Tidak ada perubahan kode C++; biner Linux v0.35.0 tetap **446.544 B** (0 peringatan kompilasi).

## Batasan

- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan; hasil hanya
  berlaku untuk dataset tersebut dan bukan klaim generalisasi di luar itu. Nilai harapan hidup
  dibulatkan ke 1 desimal sebelum dipakai.
