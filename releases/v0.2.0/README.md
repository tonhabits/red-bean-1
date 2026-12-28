# Red Bean 1 v0.2.0 — Fifteen Experts (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.2.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.2.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `RB1_MODEL_CARD.md` | — | Model card v0.2.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Source code lengkap ada di repo ini; GitHub Release menyertakan arsip source
(`Source code (zip)` / `(tar.gz)`).

## Yang baru di v0.2.0

- **15 expert deterministik**: SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT, MEAN, MEDIAN,
  GCD, LCM, MODE, DIFF, PERCENT, RANK.
- **`RB1W2` 15 expert** (4 bit/sisi); pembaca menerima model 6–15 expert sehingga model 11 expert
  tetap terbaca. `RB1W1` legacy (6 expert) tetap didukung.
- **Server HTTP OpenAI-compatible**: `/health`, `/v1/models`, `/v1/chat/completions`,
  `/v1/completions`, SSE streaming, `--api-key` opsional, batas body 1 MiB, graceful shutdown.
- **Templat kalimat C03** (`--sentence`, field `sentence` di HTTP/SSE).
- **Format keluaran desimal** `--decimals N` (0–6) di CLI/HTTP/SSE; default integer tidak berubah.
- **Batas nilai 10^12** dengan guard overflow `SQUARE_SUM`.
- **Benchmark**: v0.5–v0.7 (1.320/1.320 per kategori), data repo 7/7, World Bank 10 negara 7/7
  dan 110/110 tugas v2 (termasuk DIFF/PERCENT/MODE/RANK).

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Pakai model 15 expert
./build/rb1 ask releases/v0.2.0/rb1-v0.2.0-experts15.rbn "jumlahkan" "2 3 9"
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

./build/rb1 ask releases/v0.2.0/rb1-v0.2.0-experts15.rbn "modus" "1 2 2 2 3 4 5 6 7" --sentence
# -> EXPERT=MODE RESULT=2 ROUTER_MARGIN=1
#    SENTENCE=modus data 1, 2, 2, 2, 3, 4, 5, 6, 7 adalah 2

./build/rb1 ask releases/v0.2.0/rb1-v0.2.0-experts15.rbn "mean" "1 2" --decimals 2 --sentence
# -> EXPERT=MEAN RESULT=1.50 ROUTER_MARGIN=1
#    SENTENCE=rata-rata data 1, 2 adalah 1.50

./build/rb1 ask releases/v0.2.0/rb1-v0.2.0-experts15.rbn1 "persen" "1 4"
# -> EXPERT=PERCENT RESULT=25 ROUTER_MARGIN=1

# Server HTTP OpenAI-compatible
./build/rb1 serve releases/v0.2.0/rb1-v0.2.0-experts15.rbn --port 8080
```

## Integritas dan reproduksibilitas

- Model ditulis dalam mode biner dengan line ending LF; `train` deterministik (dua kali latih
  menghasilkan berkas identik).
- Verifikasi checksum: `sha256sum -c SHA256SUMS` (dari dalam folder ini).
- `bash scripts/verify.sh` menjalankan build, `ctest`, determinisme, `RB1W2`, PBM, upgrade,
  dan tes penerimaan T07–T24.

## Lisensi

Apache-2.0 — lihat [`LICENSE`](../../LICENSE).

## Sitasi

```text
Red Bean 1 v0.2.0 — Fifteen Experts (Research Artifact)
tonhabits/red-bean-1, release v0.2.0
```
