# Red Bean 1 v0.8.0 — HTTP Explain + Image Opt-in (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.8.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.8.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.8.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.7.0 (pelatihan deterministik);
peningkatan v0.8.0 ada pada engine/antarmuka dan bukti benchmark.

## Yang baru di v0.8.0

- **Endpoint HTTP `POST /v1/explain`**: mengembalikan `tokens`, `features`, `scores` 15 expert,
  `expert`, `margin`, `known`; mendukung `fuzzy`/`synonyms` per request dan default server.
- **Opsi opt-in pada `rb1 image`**: `--fuzzy` dan `--synonyms` untuk instruksi pada gambar PBM.
- **Mode batch JSONL** `rb1 batch` (T29) dan **`rb1 explain`** (T28) tetap tersedia.
- **Benchmark fuzzy v1 & sinonim v1** tetap menjadi bukti utama.
- **Default tidak berubah**: tanpa `--fuzzy`/`--synonyms`, kosakata tetap tertutup (T15 lulus).
- **Tes penerimaan T07–T31**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Jalankan dari root repo (data/aliases.txt dan data/synonyms.txt tersedia),
# atau salin folder data/ ke direktori kerja.

# Pakai model 15 expert
./build/rb1 ask releases/v0.8.0/rb1-v0.8.0-experts15.rbn "jumlahkan" "2 3 9"
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Fuzzy opt-in untuk typo
./build/rb1 ask releases/v0.8.0/rb1-v0.8.0-experts15.rbn "jumlahan" "2 3 9" --fuzzy
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Sinonim opt-in
./build/rb1 ask releases/v0.8.0/rb1-v0.8.0-experts15.rbn "tambah" "2 3 9" --synonyms
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Transparansi router via CLI
./build/rb1 explain releases/v0.8.0/rb1-v0.8.0-experts15.rbn tambah --synonyms

# Transparansi router via HTTP
./build/rb1 serve releases/v0.8.0/rb1-v0.8.0-experts15.rbn --port 8080 --synonyms
curl -sS -X POST -H 'Content-Type: application/json' \
  --data-binary '{"prompt":"tambah | 2 3 9"}' \
  http://127.0.0.1:8080/v1/explain

# Image dengan opt-in
./build/rb1 image releases/v0.8.0/rb1-v0.8.0-experts15.rbn jumlahan data/sample.pbm --fuzzy

# Tanpa flag opt-in tetap ditolak
./build/rb1 ask releases/v0.8.0/rb1-v0.8.0-experts15.rbn "tambah" "2 3 9"
# -> UNKNOWN
```

## Integritas dan reproduksibilitas

- Model ditulis dalam mode biner dengan line ending LF; `train` deterministik (dua kali latih
  menghasilkan berkas identik).
- Verifikasi checksum: `sha256sum -c SHA256SUMS` (dari dalam folder ini).
- `bash scripts/verify.sh` menjalankan build, `ctest`, determinisme, `RB1W2`, PBM, upgrade,
  dan tes penerimaan T07–T31.

## Lisensi

Apache-2.0 — lihat [`LICENSE`](../../LICENSE).

## Sitasi

```text
Red Bean 1 v0.8.0 — HTTP Explain + Image Opt-in (Research Artifact)
tonhabits/red-bean-1, release v0.8.0
```
