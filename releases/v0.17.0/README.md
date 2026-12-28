# Red Bean 1 v0.17.0 — Observability Serve (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.17.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.17.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.17.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.16.0 (pelatihan deterministik);
peningkatan v0.17.0 ada pada observability server HTTP dan buktinya.

## Yang baru di v0.17.0

- **Log request terstruktur** (T46): stderr menerima satu baris
  `REQUEST id=… method=… path=… status=… duration_ms=…` per request selesai.
- **`--log-format text|json`** (T51): format JSON menulis `{"id","method","path","status","duration_ms"}` per baris.
- **`--quiet`** (T48) dan **`--log-file PATH`** (T49): mematikan log atau mengalihkannya ke berkas mode append.
- **`X-Request-Id` + `Keep-Alive: timeout=…, max=…`** (T45), **keep-alive HTTP/1.1** (T42),
  **`--idle-timeout` / `--max-requests`** (T44).
- **Benchmark terukur**: keep-alive 2.60x vs koneksi baru (T43), 2.79x dengan log aktif (T47),
  dan biaya logging < 1% (T50: `--quiet` 67,372.48 req/s vs stderr 67,004.73 req/s).
- **Tes penerimaan T07–T51**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Serve dengan log JSON ke berkas
./build/rb1 serve releases/v0.17.0/rb1-v0.17.0-experts15.rbn --port 8080 \
    --log-format json --log-file access.jsonl

# Tanpa log sama sekali
./build/rb1 serve releases/v0.17.0/rb1-v0.17.0-experts15.rbn --port 8080 --quiet

# Keluaran versi dalam JSON (sejajar GET /v1/version)
./build/rb1 version --json
# -> {"version":"0.17.0","profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"],"runtime":"C++20 CPU","experts":15}
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.16.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.17.0: **324.960 B** (dari `scripts/report.sh` v0.17.0), 0 peringatan kompilasi.

## Batasan

- Bukan LLM, tanpa bahasa alami bebas; router hanya mengenali kosakata instruksi tertutup
  (plus `--fuzzy`/`--synonyms` opt-in).
- Server tetap single-threaded; keep-alive tidak menambah paralelisme.
- Angka benchmark adalah pengukuran loopback satu mesin, bukan tolok ukur lintas platform.
