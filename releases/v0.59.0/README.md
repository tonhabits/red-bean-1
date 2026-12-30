# Red Bean 1 v0.59.0 — `rb1 batch --expect` / `--expect-file` (INSIGHTS P4: audit batch) + `--round` di batch (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.59.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.59.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.59.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.58.0 (pelatihan deterministik).

## Yang baru di v0.59.0

- **INSIGHTS P4 diwujudkan — audit batch**: `rb1 batch <model> --expect` membaca baris
  `instruksi | angka | harapan` dari stdin dan mengaudit tiap baris — JSONL per baris sama
  seperti batch biasa ditambah field `expect` dan `match` (boolean); ringkasan di stderr
  `BATCH_AUDIT total=N cocok=X beda=Y`; exit code 0 bila semua cocok, 1 bila ada yang beda/error.
  `--expect-file <path>` membaca baris audit dari berkas (implisit `--expect`).
- Mendukung `--decimals N`, `--round half-up|half-even|trunc` (kini juga di batch), `--fuzzy`,
  `--synonyms`. Harapan dibandingkan numerik ter-normalisasi (`15` = `15.0` = `+015`);
  `UNKNOWN` → `known:false`, `match:false`, dihitung beda. Galat: `Missing expect value`,
  `Invalid expect value: <x>`, `Cannot open expect file: <path>`, `Missing expect-file path`.
- **Tes baru T105** (`tests/accept/T105.sh`): 11 kelompok skenario — audit campuran (exit 1),
  semua cocok (exit 0), `--expect-file`, normalisasi, `--decimals` + `--round`, `UNKNOWN`,
  baris tanpa/invalid harapan, berkas hilang, mode batch lama tidak berubah, `--round` di batch
  biasa, bantuan.
- **`docs/INSIGHTS.md`** diperbarui: status implementasi P4 (diwujudkan di v0.59.0); kandidat
  siklus 5: indikator World Bank baru (benchmark v11, 15 sumber), `--round` di HTTP `/v1/ask`,
  atau audit HTTP.
- Fitur sebelumnya tetap: `rb1 ask --round` (v0.58.0), `rb1 ask --from-file` (v0.57.0), audit
  hasil `rb1 ask --expect` + smoke test rilis dari arsip (v0.56.0), `docs/INSIGHTS.md` siklus 1
  + benchmark v10 1437/1437 dari 14 sumber (v0.55.0), benchmark v9 1327/1327 dari 13 sumber
  (v0.54.0), laporan benchmark lengkap di repo + aset v0.53.0, path relatif `record_vault_facts`
  + hardening flake OPE-8 (T97, v0.51.0), `POST /v1/vault/compact` (T93), `record_facts` per
  permintaan (T92), `rb1 vault ask --record` (T91), `POST /v1/vault/record` 400 untuk isi fakta
  invalid (T90); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T105.
- **Tes penerimaan T07–T105**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=807103/34603008 checksums=59 openapi=ok ctest=ok

# Audit batch (P4):
rb1 train data/experts_v3_train.txt data/experts_v3_validation.txt /tmp/v3.rbn
printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\n' | rb1 batch /tmp/v3.rbn --expect
# JSONL per baris dengan "expect"/"match"; stderr: BATCH_AUDIT total=2 cocok=1 beda=1; exit 1
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.58.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.59.0: **495.736 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 807.103 B (2,33%) dari plafon 33 MB, sisa 33.795.905 B.
- Tanpa `--expect`/`--expect-file`, keluaran `rb1 batch` tidak berubah (JSONL tanpa field
  `expect`/`match`, tanpa ringkasan stderr).

## Batasan

- Audit batch memakai pemisah `|`; kolom harapan adalah bagian setelah `|` terakhir pada baris.
- `--round`/`--expect` batch hanya di CLI; endpoint HTTP `/v1/ask` belum menerima `round`.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 14 sumber ini.
