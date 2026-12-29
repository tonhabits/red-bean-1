# Red Bean 1 v0.26.0 — Vault Derive & Ask (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.26.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.26.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.26.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.25.0 (pelatihan deterministik);
peningkatan v0.26.0 adalah slice B3 RB2: derivasi fakta turunan + routing lintas vault.

## Yang baru di v0.26.0

- **`rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]`** (T72):
  menguatkan model `BASE` dengan dataset fakta turunan (evaluasi validasi wajib 100% benar),
  menyimpan model turunan ke vault (round-trip) lalu menambahkannya sebagai `LINK`.
- **`rb1 vault ask <vault.idx> <instruction> <numbers> [--json] [--decimals N] [--fuzzy] [--synonyms]`**
  (T74): menjawab lintas `BASE` + semua `LINK` (margin tertinggi, seri ke berkas lebih awal),
  melaporkan `SOURCE=<path>`.
- **`POST /v1/vault/ask`** (T75): objek JSON sama dengan `rb1 vault ask --json`; tanpa `--vault` 404,
  vault rusak 500, body invalid 400. `RB1_OPENAPI.yaml` kini 13 path.
- **Benchmark vault RB2** (T73): penguatan data 6/11 → 11/11, retensi 12/12, vault 631 B + indeks
  49 B, derivasi deterministik.
- Fitur v0.25.0 tetap: `rb1 vault add` (T71), `rb1 vault` (T69), `serve --vault` + `GET /v1/vault` (T70).
- **Tes penerimaan T07–T75**; `verify.sh` → `VERIFIKASI LULUS`.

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

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.25.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.26.0: **392.976 B** (dari `scripts/report.sh` v0.26.0), 0 peringatan kompilasi.

## Batasan

- Vault slice B1–B3 baru validasi, pelaporan, penambahan/derivasi LINK eksplisit, dan routing lintas
  berkas; belum ada penulisan otomatis dari jawaban `ask`/`serve`; benchmark masih dataset kecil.
- Server tetap single-threaded; validasi vault dijalankan per request.
