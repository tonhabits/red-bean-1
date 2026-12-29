# Red Bean 1 v0.32.0 — Cross-Source Benchmark v2 (RB2 B2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.32.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.32.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.32.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.31.0 (pelatihan deterministik);
peningkatan v0.32.0 adalah slice B2 RB2: sumber data nyata baru + benchmark lintas sumber v2.

## Yang baru di v0.32.0

- **Dataset World Bank `SP.RUR.TOTL` 2019–2023** (T81): `data/worldbank_rural_population_2019_2023.txt`
  — 10 negara × 5 tahun = 50 nilai integer, diambil apa adanya dari API World Bank
  (`lastupdated 2026-12-16`).
- **`scripts/benchmark_worldbank_rural_tasks.sh`** (T81): 110 tugas rural (10 negara × 11 tugas:
  SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK), ekspektasi dihitung
  terpisah dengan awk → **110/110**; laporan `reports/BENCHMARK_WORLDBANK_RURAL_V1.md`.
- **`scripts/benchmark_rb2_crosssource_v2.sh`** (T81): agregasi 6 sumber data nyata — repo 7 +
  populasi 110 + PDB per kapita integer 110 + PDB 2 desimal 110 + urban 110 + rural 110 →
  **557/557**; laporan `reports/RB2_CROSSSOURCE_BENCH_V2.md`.
- Fitur v0.31.0 tetap: `serve --record-facts` (T80), `POST /v1/vault/record` (T79),
  `rb1 vault record --batch` (T78), benchmark lintas sumber v1 447/447 (T77), `rb1 vault record`
  (T76), `POST /v1/vault/ask` (T75), `rb1 vault ask` (T74), benchmark vault (T73), `rb1 vault derive`
  (T72), `rb1 vault add` (T71), `rb1 vault` + `serve --vault` (T69–T70).
- **Tes penerimaan T07–T81**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

RB1=build/rb1 bash scripts/benchmark_worldbank_rural_tasks.sh
RB1=build/rb1 bash scripts/benchmark_rb2_crosssource_v2.sh
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.31.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Tidak ada perubahan kode C++; biner Linux v0.32.0 tetap **446.544 B** (0 peringatan kompilasi).

## Batasan

- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan; hasil hanya
  berlaku untuk dataset tersebut dan bukan klaim generalisasi di luar itu.
- Vault slice B1–B3 tetap validasi/pelaporan/penulisan LINK/fakta eksplisit; belum ada autentikasi
  khusus endpoint tulis selain `--api-key` global server.
