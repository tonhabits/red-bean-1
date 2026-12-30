# Red Bean 1 v0.47.0 — Cross-Source Benchmark v4 (RB2 B2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.47.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.47.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.47.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.46.0 (pelatihan deterministik).

## Yang baru di v0.47.0

- **Benchmark lintas sumber B2 gelombang 4**: indikator World Bank baru
  `SL.UEM.TOTL.ZS` (tingkat pengangguran total, 10 negara × 5 tahun 2019–2023, dibulatkan ke
  2 desimal) di `data/worldbank_unemployment_2019_2023.txt`; skrip
  `scripts/benchmark_worldbank_unemployment_tasks.sh` (110 tugas: 7 agregat + DIFF/PERCENT/MODE/RANK,
  `--decimals 2`); agregator `scripts/benchmark_rb2_crosssource_v4.sh` →
  **777/777 tugas dari 8 sumber data nyata** (`reports/RB2_CROSSSOURCE_BENCH_V4.md`).
- **Audit validasi** memakai benchmark v4 (`RB2_AUDIT_OK cross=777/777 sources=8 …`); ukuran
  artefak B4 kini menghitung 7 dataset World Bank (772.326 B / 2,23%).
- **Tes baru T94** (`tests/accept/T94.sh`): dataset 50 baris 2 desimal, benchmark pengangguran
  110/110, benchmark v4 777/777 dari 8 sumber. T82/T84 diperbarui untuk label 7 dataset dan audit v4.
- Fitur v0.46.0 tetap: `POST /v1/vault/compact` (T93), `record_facts` per permintaan di
  `POST /v1/vault/ask` (T92), `rb1 vault ask … --record` (T91), `POST /v1/vault/record` 400 untuk
  isi fakta invalid (T90); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T94.
- Fitur sebelumnya tetap: `vault compact --out`/`--check`/`compact`, `vault facts` + HTTP,
  `vault record`/`--batch`/HTTP, `serve --record-facts`, checksum rilis, dan seluruh fitur RB1/RB2.
- **Tes penerimaan T07–T94**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=777/777 sources=8 artifact=772326/34603008 checksums=47 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.46.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.47.0: **482.064 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 772.326 B (2,23%) dari plafon 33 MB, sisa 33.830.682 B.

## Batasan

- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 8 sumber ini.
- Data pengangguran berasal dari World Bank API (lastupdated 2026-12-16), dibulatkan ke 2 desimal.
