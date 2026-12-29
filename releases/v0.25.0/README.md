# Red Bean 1 v0.25.0 — Vault Add (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.25.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.25.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.25.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.24.0 (pelatihan deterministik);
peningkatan v0.25.0 adalah slice B3 RB2: jalur tulis vault relatif.

## Yang baru di v0.25.0

- **`rb1 vault add <vault.idx> <model> <EXPERT> [--json]`** (T71): menambah satu `LINK` ke vault
  relatif — model wajib di dalam direktori vault (disimpan relatif), expert dikenal, lolos
  `Router::load`, ukuran dari berkas nyata, `BASE`/duplikat ditolak, indeks ditulis atomik
  (`vault.idx.tmp` → `rename`); keluaran identik dengan `rb1 vault --json`.
- Fitur v0.24.0 tetap: `rb1 vault` (T69), `serve --vault` + `GET /v1/vault` (T70), `--force` pada
  `pack`/`unpack` (T67), pemeriksa drift OpenAPI (T68).
- **Tes penerimaan T07–T71**; `verify.sh` → `VERIFIKASI LULUS`.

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

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.24.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.25.0: **367.280 B** (dari `scripts/report.sh` v0.25.0), 0 peringatan kompilasi.

## Batasan

- Vault slice B1–B3 baru validasi, pelaporan, dan penambahan LINK eksplisit; belum ada penulisan
  otomatis fakta turunan maupun benchmark yang menunjukkan vault memperbaiki akurasi/ukuran.
- Server tetap single-threaded; validasi vault dijalankan per request.
