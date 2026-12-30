# Red Bean 1 v0.54.0 — Cross-Source Benchmark v9 (RB2 B2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.54.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.54.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.54.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.53.0 (pelatihan deterministik).

## Yang baru di v0.54.0

- **Benchmark lintas sumber B2 gelombang 9**: indikator World Bank baru `IT.NET.USER.ZS`
  (pengguna internet % populasi, 10 negara × 5 tahun 2019–2023, 1 desimal) di
  `data/worldbank_internet_2019_2023.txt`; skrip `scripts/benchmark_worldbank_internet_tasks.sh`
  (110 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK, `--decimals 1`); agregator
  `scripts/benchmark_rb2_crosssource_v9.sh` → **1327/1327 tugas dari 13 sumber data nyata**
  (`reports/RB2_CROSSSOURCE_BENCH_V9.md`).
- **Audit validasi** memakai benchmark v9 (`RB2_AUDIT_OK cross=1327/1327 sources=13 …`); ukuran
  artefak B4 kini menghitung 12 dataset World Bank (780.198 B / 2,25%).
- **Tes baru T100** (`tests/accept/T100.sh`): dataset 50 baris 1 desimal, benchmark pengguna
  internet 110/110, benchmark v9 1327/1327 dari 13 sumber. T82/T84 diperbarui untuk label 12
  dataset dan audit v9.
- **Perbaikan dokumentasi (temuan HOME-4)**: laporan `reports/BENCHMARK_WORLDBANK_FEMALE_LABOR_V1.md`,
  `reports/BENCHMARK_WORLDBANK_YOUTH_V1.md`, `reports/BENCHMARK_WORLDBANK_MALE_LABOR_V1.md`, dan
  `reports/BENCHMARK_WORLDBANK_URBAN_V1.md` kini ada di repo (dihasilkan ulang dari skripnya);
  tiga yang dirujuk CHANGELOG juga diunggah ke aset rilis v0.53.0.
- Fitur sebelumnya tetap: path relatif `record_vault_facts` + hardening flake OPE-8 (T97, v0.51.0),
  benchmark v8 1217/1217 dari 12 sumber (T99), benchmark v7 1107/1107 dari 11 sumber (T98),
  benchmark v6 997/997 dari 10 sumber (T96), laporan kesiapan `reports/RB1_READINESS_V2.md` (v0.48.0),
  `POST /v1/vault/compact` (T93), `record_facts` per permintaan (T92), `rb1 vault ask --record` (T91),
  `POST /v1/vault/record` 400 untuk isi fakta invalid (T90); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T100.
- **Tes penerimaan T07–T100**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1327/1327 sources=13 artifact=780198/34603008 checksums=54 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.53.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.54.0: **482.064 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 780.198 B (2,25%) dari plafon 33 MB, sisa 33.822.810 B.

## Batasan

- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 13 sumber ini.
- Data pengguna internet berasal dari World Bank API (lastupdated 2026-12-16), dibulatkan
  ke 1 desimal.
