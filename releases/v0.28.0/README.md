# Red Bean 1 v0.28.0 — Cross-Source Benchmark (RB2 B2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.28.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.28.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.28.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.27.0 (pelatihan deterministik);
peningkatan v0.28.0 adalah slice B2 RB2: benchmark lintas sumber data nyata.

## Yang baru di v0.28.0

- **Benchmark lintas sumber RB2** (T77): `scripts/benchmark_rb2_crosssource.sh` — **447/447** tugas
  dari 5 sumber data nyata: agregat repo (7), World Bank `SP.POP.TOTL` (110), `NY.GDP.PCAP.CD`
  integer (110), `NY.GDP.PCAP.CD` 2 desimal (110), dan indikator baru `SP.URB.TOTL` populasi urban
  (110, dataset `data/worldbank_urban_population_2019_2023.txt`).
- Fitur v0.27.0 tetap: `rb1 vault record` (T76), `rb1 vault derive` (T72), `rb1 vault ask` (T74),
  `POST /v1/vault/ask` (T75), benchmark vault (T73).
- **Tes penerimaan T07–T77**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM 135\n' > vault.idx
./build/rb1 vault vault.idx --json
./build/rb1 vault add vault.idx link.rbn1 SUM --json
./build/rb1 serve base.rbn --port 8080 --vault vault.idx &
curl -sS http://127.0.0.1:8080/v1/vault
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.27.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.28.0: **414.808 B** (dari `scripts/report.sh` v0.28.0), 0 peringatan kompilasi.

## Batasan

- Vault slice B1–B3 baru validasi, pelaporan, penambahan/derivasi LINK eksplisit, routing lintas
  berkas, dan perekaman fakta eksplisit (CLI); belum ada endpoint HTTP tulis maupun perekaman batch.
  Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
- Server tetap single-threaded; validasi vault dijalankan per request.
