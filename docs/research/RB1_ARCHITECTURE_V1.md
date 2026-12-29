# Arsitektur RB1 v1 — peta komponen (v0.21.0)

Dokumen ini memetakan apa yang benar-benar ada di kode sumber `src/main.cpp` pada v0.21.0,
supaya klaim di README/laporan bisa ditelusuri ke komponen yang kongkret. Ini **bukan** klaim
kemampuan; batas klaim tetap di `docs/research/CLAIM_STATUS.md`.

## 1. Dua lapis: router + expert

```
instruksi (teks) ──► Router (perceptron integer) ──► Expert deterministik ──► hasil
                        │
                        └── skor 15 kelas, margin, known/UNKNOWN
```

- **Router**: perceptron multikelas dengan bobot integer, fitur unigram + normalisasi imbuhan/alias
  (`data/aliases.txt`), plus opsi `--fuzzy` (Levenshtein ≥ 0,75) dan `--synonyms`
  (`data/synonyms.txt`) yang menyetel ulang fitur sebelum prediksi.
- **15 expert deterministik** (`EXPERT_NAMES`): SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT,
  MEAN, MEDIAN, GCD, LCM, MODE, DIFF, PERCENT, RANK. Tidak ada bagian generatif: masukan angka
  dikonversi ke integer berskala (`--decimals 0..6`) lalu dihitung.
- Jika skor tertinggi tidak melewati ambang, keputusan `UNKNOWN` — tidak ada expert yang dipanggil.

## 2. Format model

| Profil | Ekstensi | Isi | Ukuran rilis 15 expert |
| --- | --- | --- | --- |
| `RB1_ROUTER_LAB_V1` | `.rbn` | teks: fitur + bobot integer + header | 471 B |
| `RB1W2` | `.rbn1` | biner 4 bit/sisi (bit-packing 6 bit/popcount) | 135 B |
| `RB1W1` (legacy) | `.rbn1` | format lama, tetap dibaca `RbnReader` | — |
| `RBN3CORE` | — | header vault RB3 (belum interoperabel dengan RB1) | — |

`pack`/`unpack` bolak-balik byte-identik; `inspect`/`rbn` membaca manifest; `fuzz` menguji
penerima/kodek model dengan mutasi byte.

## 3. Permukaan CLI (21 perintah)

- **Pelatihan**: `train`, `upgrade` (menolak hold-out identik dan upgrade yang bertentangan), `selftest`.
- **Inferensi**: `ask`, `explain` (jejak token/fitur/skor), `image` (PBM), `core` (expert langsung).
- **Batch/streaming**: `batch` (JSONL), `stream` (`--sentence`/`--json`).
- **Evaluasi/diagnostik**: `eval`, `bench` (popcount vs loop), `lut` (ringkasan tabel LUT), `parse`,
  `fuzz`, `inspect`/`rbn`, `version`.
- Mulai T55–T63 semua perintah diagnostik punya varian `--json`; mode teks lama tidak berubah.

## 4. Permukaan HTTP (`rb1 serve`)

- Rute: `GET /health`, `/v1/models`, `/v1/version`, `/v1/experts`, `/v1/lut`, `/v1/stats`,
  `POST /v1/stats/reset`, `/v1/ask`, `/v1/chat/completions`, `/v1/completions`, `/v1/explain`
  (11 path, tercermin di `docs/research/RB1_OPENAPI.yaml`).
- Loopback saja (`127.0.0.1`), single-threaded, body ≤ 1 MiB, `Connection: keep-alive` HTTP/1.1
  dengan `--idle-timeout`/`--max-requests`, header `X-Request-Id` dan `Keep-Alive`, log request
  terstruktur (`text`/`json`, `--quiet`, `--log-file`, rotasi `--log-max-bytes`/`--log-keep`).
- Semua builder JSON HTTP memakai fungsi yang sama dengan CLI (`answer_json`, `lut_summary_json`,
  `evaluation_json`), jadi tidak ada jalur hitung kedua.

## 5. Bukti per komponen

| Komponen | Tes | Laporan |
| --- | --- | --- |
| Router/15 expert | `tests/accept/T15.sh`, T19–T22 | `reports/BENCHMARK_REALDATA_V1.md`, `reports/BENCHMARK_WORLDBANK_TASKS_V2.md` |
| Format `.rbn`/`.rbn1` | T19, T55 (`lut`), T60 (`pack`/`unpack`) | `reports/LUT_JSON_V1.md`, `reports/PACK_JSON_V1.md` |
| HTTP serve | T17, T30, T37, T39, T42, T44, T45, T46, T48, T49, T51, T52, T53, T61, T62, T64 | `reports/SERVE_*`, `reports/ASK_HTTP_V1.md` |
| Benchmark | `scripts/benchmark_*.sh` | `reports/KEEPALIVE_BENCH_V1.md`, `reports/OBSERVABILITY_BENCH_V1.md`, `reports/LOG_COST_BENCH_V1.md`, `reports/SERVE_STATS_BENCH_V1.md`, `reports/ASK_BENCH_V1.md` |

## 6. Yang sengaja belum ada

- Generasi bahasa bebas, pengetahuan umum, penalaran multi-langkah, atau memori persisten
  (semua itu wilayah RB2–RB4; lihat `docs/research/GPT_ADA_COVERING_AND_RB_ROADMAP.md`).
- Kosakata instruksi terbuka: kata baru di luar data latih ditolak `UNKNOWN` (C05 duiji dan ditolak).
