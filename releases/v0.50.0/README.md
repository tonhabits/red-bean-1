# Red Bean 1 v0.50.0 — Cross-Source Benchmark v6 (RB2 B2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.50.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.50.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.50.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.49.0 (pelatihan deterministik).

## Yang baru di v0.50.0

- **Benchmark lintas sumber B2 gelombang 6**: indikator World Bank baru `SL.TLF.CACT.FE.ZS`
  (partisipasi angkatan kerja perempuan, 10 negara × 5 tahun 2019–2023, 1 desimal) di
  `data/worldbank_female_labor_2019_2023.txt`; skrip
  `scripts/benchmark_worldbank_female_labor_tasks.sh` (110 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK,
  `--decimals 1`); agregator `scripts/benchmark_rb2_crosssource_v6.sh` →
  **997/997 tugas dari 10 sumber data nyata** (`reports/RB2_CROSSSOURCE_BENCH_V6.md`).
- **Audit validasi** memakai benchmark v6 (`RB2_AUDIT_OK cross=997/997 sources=10 …`); ukuran
  artefak B4 kini menghitung 9 dataset World Bank (775.428 B / 2,24%).
- **Tes baru T96** (`tests/accept/T96.sh`): dataset 50 baris 1 desimal, benchmark angkatan kerja
  perempuan 110/110, benchmark v6 997/997 dari 10 sumber. T82/T84 diperbarui untuk label 9 dataset
  dan audit v6.
- Fitur sebelumnya tetap: laporan kesiapan `reports/RB1_READINESS_V2.md` (v0.48.0), benchmark v5
  (T95), benchmark v4 (T94), `POST /v1/vault/compact` (T93), `record_facts` per permintaan (T92),
  `rb1 vault ask --record` (T91), `POST /v1/vault/record` 400 untuk isi fakta invalid (T90);
  OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T96.
- **Tes penerimaan T07–T96**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=997/997 sources=10 artifact=775428/34603008 checksums=50 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.49.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.50.0: **482.064 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 775.428 B (2,24%) dari plafon 33 MB, sisa 33.827.580 B.

## Batasan

- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 10 sumber ini.
- Data angkatan kerja perempuan berasal dari World Bank API (lastupdated 2026-12-16), dibulatkan
  ke 1 desimal.
