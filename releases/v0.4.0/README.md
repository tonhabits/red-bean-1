# Red Bean 1 v0.4.0 — Fuzzy Opt-in (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.4.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.4.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `RB1_MODEL_CARD.md` | — | Model card v0.4.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0/v0.3.0 (pelatihan deterministik); peningkatan
v0.4.0 ada pada engine/antarmuka.

## Yang baru di v0.4.0

- **Pencocokan fuzzy opt-in**: `--fuzzy` pada CLI `ask`/`stream`/`serve` dan field JSON
  `"fuzzy": true|false` mengoreksi **typo** kata instruksi. Token tak dikenal dicocokkan ke
  token bobot/alias dengan kemiripan `1 - jarak_Levenshtein / panjang_maks` (skala 0–10000);
  dipetakan hanya bila skor `>= 7500` dan tunggal. Negasi, konflik, dan kata asing tetap
  `UNKNOWN`; sinonim semantik (`tambah`) tetap `UNKNOWN`.
- **Default tidak berubah**: tanpa `--fuzzy`, kosakata tetap tertutup (T15 lulus).
- **Tes penerimaan T07–T26**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Pakai model 15 expert
./build/rb1 ask releases/v0.4.0/rb1-v0.4.0-experts15.rbn "jumlahkan" "2 3 9"
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Fuzzy opt-in untuk typo
./build/rb1 ask releases/v0.4.0/rb1-v0.4.0-experts15.rbn "jumlahan" "2 3 9" --fuzzy
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Tanpa --fuzzy tetap ditolak
./build/rb1 ask releases/v0.4.0/rb1-v0.4.0-experts15.rbn "jumlahan" "2 3 9"
# -> UNKNOWN

# Server HTTP OpenAI-compatible (fuzzy bisa diaktifkan per request)
./build/rb1 serve releases/v0.4.0/rb1-v0.4.0-experts15.rbn --port 8080 --decimals 2
```

## Integritas dan reproduksibilitas

- Model ditulis dalam mode biner dengan line ending LF; `train` deterministik (dua kali latih
  menghasilkan berkas identik).
- Verifikasi checksum: `sha256sum -c SHA256SUMS` (dari dalam folder ini).
- `bash scripts/verify.sh` menjalankan build, `ctest`, determinisme, `RB1W2`, PBM, upgrade,
  dan tes penerimaan T07–T26.

## Lisensi

Apache-2.0 — lihat [`LICENSE`](../../LICENSE).

## Sitasi

```text
Red Bean 1 v0.4.0 — Fuzzy Opt-in (Research Artifact)
tonhabits/red-bean-1, release v0.4.0
```
