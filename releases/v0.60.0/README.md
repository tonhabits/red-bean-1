# Red Bean 1 v0.60.0 — Cross-Source Benchmark v11 (RB2 B2) + INSIGHTS siklus 5 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.60.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.60.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.60.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.59.0 (pelatihan deterministik).

## Yang baru di v0.60.0

- **Benchmark lintas sumber B2 gelombang 11**: indikator World Bank baru `EG.ELC.ACCS.ZS`
  (akses listrik % populasi, 10 negara × 5 tahun 2019–2023, 1 desimal; rentang 55,4–100,0) di
  `data/worldbank_electricity_2019_2023.txt`; skrip `scripts/benchmark_worldbank_electricity_tasks.sh`
  (110 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK, `--decimals 1`); agregator
  `scripts/benchmark_rb2_crosssource_v11.sh` → **1547/1547 tugas dari 15 sumber data nyata**
  (`reports/RB2_CROSSSOURCE_BENCH_V11.md`).
- **`docs/INSIGHTS.md` siklus 5**: 2 sumber nyata (Tracking SDG7: The Energy Progress Report 2026;
  World Bank Data/metadata `EG.ELC.ACCS.ZS`), kebutuhan pengguna, status P1–P4 selesai, dan
  kandidat siklus 6 (P6 `--round`/`expect` di HTTP `/v1/ask`, P7 batch `--csv`, P8 ringkasan audit
  JSON, P9 benchmark v12).
- **Audit validasi** memakai benchmark v11 (`RB2_AUDIT_OK cross=1547/1547 sources=15 …`); ukuran
  artefak B4 kini menghitung 14 dataset World Bank (808.632 B / 2,34%).
- **Tes baru T106** (`tests/accept/T106.sh`): dataset 50 baris 1 desimal, benchmark akses listrik
  110/110, benchmark v11 1547/1547 dari 15 sumber. T82/T84 diperbarui untuk label 14 dataset dan
  audit v11.
- Fitur sebelumnya tetap: `rb1 batch --expect` / `--expect-file` + `--round` di batch (v0.59.0),
  `rb1 ask --round` (v0.58.0), `rb1 ask --from-file` (v0.57.0), audit hasil `rb1 ask --expect` +
  smoke test rilis dari arsip (v0.56.0), `docs/INSIGHTS.md` siklus 1 + benchmark v10 1437/1437
  dari 14 sumber (v0.55.0), benchmark v9 1327/1327 dari 13 sumber (v0.54.0), laporan benchmark
  lengkap di repo + aset v0.53.0, path relatif `record_vault_facts` + hardening flake OPE-8
  (T97, v0.51.0), `POST /v1/vault/compact` (T93), `record_facts` per permintaan (T92),
  `rb1 vault ask --record` (T91), `POST /v1/vault/record` 400 untuk isi fakta invalid (T90);
  OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T106.
- **Tes penerimaan T07–T106**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=808632/34603008 checksums=60 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.59.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.60.0: **495.736 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 808.632 B (2,34%) dari plafon 33 MB, sisa 33.794.376 B.

## Batasan

- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 15 sumber ini.
- Data akses listrik berasal dari World Bank API (lastupdated 2026-12-16), dibulatkan ke
  1 desimal.
