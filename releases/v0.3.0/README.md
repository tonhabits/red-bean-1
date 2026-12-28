# Red Bean 1 v0.3.0 — Decimal Input & Real Data (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.3.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.3.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `RB1_MODEL_CARD.md` | — | Model card v0.3.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0 (pelatihan deterministik); peningkatan v0.3.0
ada pada engine/antarmuka dan bukti benchmark.

## Yang baru di v0.3.0

- **Parsing masukan desimal fixed-point**: dengan `--decimals N` (1–6), masukan boleh memakai
  titik desimal (mis. `1.5 2.5`) di CLI `ask`/`stream`/`core` dan HTTP/SSE (prompt dengan/tanpa
  bar, override field `decimals`). Batas `|v| <= 10^12 / 10^N`; MEAN/MEDIAN dibulatkan setengah
  menjauhi nol; PRODUCT/SQUARE_SUM dihitung pada skala `10^(2N)` lalu dibulatkan; COUNT/PERCENT/RANK
  diskalakan; kalimat templat menampilkan nilai asli yang dirapikan. Tanpa titik desimal, perilaku
  integer lama tidak berubah.
- **Benchmark data nyata baru**:
  - PDB per kapita World Bank (integer, 10 negara × 11 tugas) — **110/110**.
  - PDB per kapita 2 desimal dengan `--decimals 2` — **110/110** tanpa pembulatan ke integer.
- **Benchmark serve v2** dengan model 15 expert: health 149,66 req/s, models 136,28 req/s,
  chat 159,15 req/s (p50 0,26–0,31 ms; 300 req/endpoint, curl koneksi baru).
- **OpenAPI 3.0** (`docs/research/RB1_OPENAPI.yaml`) dan dashboard default thread REDB-3.
- **Tes penerimaan T07–T25**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Pakai model 15 expert
./build/rb1 ask releases/v0.3.0/rb1-v0.3.0-experts15.rbn "jumlahkan" "2 3 9"
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

./build/rb1 ask releases/v0.3.0/rb1-v0.3.0-experts15.rbn "mean" "1.5 2.5" --decimals 2 --sentence
# -> EXPERT=MEAN RESULT=2.00 ROUTER_MARGIN=1
#    SENTENCE=rata-rata data 1.5, 2.5 adalah 2.00

./build/rb1 ask releases/v0.3.0/rb1-v0.3.0-experts15.rbn "product" "1.5 2.5" --decimals 2
# -> EXPERT=PRODUCT RESULT=3.75 ROUTER_MARGIN=1

./build/rb1 ask releases/v0.3.0/rb1-v0.3.0-experts15.rbn1 "persen" "1 4"
# -> EXPERT=PERCENT RESULT=25 ROUTER_MARGIN=1

# Server HTTP OpenAI-compatible
./build/rb1 serve releases/v0.3.0/rb1-v0.3.0-experts15.rbn --port 8080 --decimals 2
```

## Integritas dan reproduksibilitas

- Model ditulis dalam mode biner dengan line ending LF; `train` deterministik (dua kali latih
  menghasilkan berkas identik).
- Verifikasi checksum: `sha256sum -c SHA256SUMS` (dari dalam folder ini).
- `bash scripts/verify.sh` menjalankan build, `ctest`, determinisme, `RB1W2`, PBM, upgrade,
  dan tes penerimaan T07–T25.

## Lisensi

Apache-2.0 — lihat [`LICENSE`](../../LICENSE).

## Sitasi

```text
Red Bean 1 v0.3.0 — Decimal Input & Real Data (Research Artifact)
tonhabits/red-bean-1, release v0.3.0
```
