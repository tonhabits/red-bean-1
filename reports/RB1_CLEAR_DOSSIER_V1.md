# Dossier keputusan "clear RB1" (v1) — 2026-12-29

Dokumen ini merangkum bukti yang bisa diulang di `origin/main` agar owner dapat memutuskan
apakah tahap RB1 sudah **clear**. Ini **bukan** klaim clear: keputusan tetap milik owner, dan
tidak ada pekerjaan RB2 yang dimulai sebelum keputusan itu.

## 1. Basis yang diuji

- `origin/main` = `02559cf` (setelah rilis v0.22.0 dan T67).
- Mesin: Instabox `tesoci`, g++ 14.2.0, CMake 3.31.6.
- Run ini: `bash scripts/verify.sh` → `LULUS T07–T67`, `VERIFIKASI LULUS`, ctest 1/1;
  `bash scripts/report.sh` → biner **344.784 B**, **0 peringatan** kompilasi.

## 2. Bukti yang lolos ulang (per komponen)

| Komponen | Bukti | Angka kunci |
| --- | --- | --- |
| Router + 15 expert | `tests/accept/T15.sh`, T19–T22; `reports/BENCHMARK_REALDATA_V1.md`, `BENCHMARK_WORLDBANK_TASKS_V2.md` | data repo 7/7; World Bank 110/110 (tasks v2, PDB, PDB 2-desimal) |
| Determinisme artefak | `verify.sh` (train dua kali `cmp`), T19 (`pack`/`unpack` bolak-balik) | 471 B teks / 135 B `RB1W2`, byte-identik v0.2.0–v0.21.0 |
| Format model | T55 `lut --json`, T60 `pack`/`unpack --json`, T67 `--force` | `.rbn`, `.rbn1` (RB1W2/RB1W1), RBN3CORE belum interoperabel |
| HTTP `serve` | T17, T30, T37, T39, T42, T44–T46, T48, T49, T51–T53, T61, T62, T64 | 11 path; keep-alive 2,60x; `/v1/ask` 60.994,87 req/s |
| CLI JSON | T41, T55–T60, T63, T66 | semua perintah diagnostik punya pasangan JSON |
| Log & operasi | T46, T48–T52 | biaya logging <1%; rotasi `--log-max-bytes`/`--log-keep` |
| Kesiapan & klaim | `reports/RB1_READINESS_V1.md`, `docs/research/CLAIM_STATUS.md` | tiap angka menunjuk tes/perintah |

## 3. Yang belum proven (jujur)

- Kosakata instruksi tertutup secara default; generalisasi semantik belum ada (C05 diuji dan
  ditolak berbasis bukti). `--fuzzy` hanya koreksi typo, `--synonyms` hanya daftar terkurasi.
- MEAN/MEDIAN memakai pembagian integer.
- Belum ada benchmark AA/Epoch-style, belum ada dataset pihak ketiga non-agregat.
- Klaim ukuran 33 MB dan "bahasa umum" tetap **tidak** didukung bukti.
- Tidak ada persistensi, penalaran multi-langkah, atau tool calling (wilayah RB2–RB4).

## 4. Perintah reproduksi

```sh
bash scripts/verify.sh          # build + ctest + seluruh tes penerimaan T07–T67
bash scripts/report.sh          # ukuran biner, peringatan, model
RB1=build/rb1 bash scripts/benchmark_realdata.sh
RB1=build/rb1 bash scripts/benchmark_worldbank_tasks_v2.sh
RB1=build/rb1 bash scripts/benchmark_ask.sh
```

## 5. Pertanyaan untuk owner

1. Apakah tahap RB1 dinyatakan **clear**?
2. Jika ya, apakah RB2 boleh dimulai (komposisi multi-operasi / pemahaman instruksi di luar
   pencocokan kata), dan apakah ada prioritas yang diminta?
