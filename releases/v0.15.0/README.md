# Red Bean 1 v0.15.0 — Stream JSON + HTTP Version (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.15.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.15.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.15.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.14.0 (pelatihan deterministik);
peningkatan v0.15.0 ada pada engine/antarmuka dan bukti benchmark.

## Yang baru di v0.15.0

- **HTTP `GET /v1/experts`** (T39): daftar 15 expert berurutan + `count`; menghormati `--api-key`.
- **`inspect`/`rbn --json`** (T40): manifest JSON (`profile`, `version`, `sections`, `features`,
  `nonzero_weights`, `valid`; vault `RBN3CORE` memuat `blocks`, `modalities`, `tip_hash`).
- **Fitur sebelumnya tetap**: `stream --sentence/--json` (T38), HTTP `/v1/version` (T37),
  image/ask/explain/eval JSON, eval opt-in, HTTP explain, image opt-in, batch JSONL, fuzzy/synonyms, desimal.
- **Tes penerimaan T07–T40**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Jalankan dari root repo (data/aliases.txt dan data/synonyms.txt tersedia),
# atau salin folder data/ ke direktori kerja.

# Image JSON
./build/rb1 image releases/v0.15.0/rb1-v0.15.0-experts15.rbn jumlahkan data/sample.pbm --json
# -> {"answer":"EXPERT=SUM RESULT=13 ROUTER_MARGIN=1","sentence":"jumlah 1+3+5+3+1 adalah 13","expert":"SUM","result":"13","margin":1,"known":true}

# Ask JSON
./build/rb1 ask releases/v0.15.0/rb1-v0.15.0-experts15.rbn "jumlahkan" "2 3 9" --json
# -> {"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","sentence":"jumlah 2+3+9 adalah 14","expert":"SUM","result":"14","margin":1,"known":true}

# Explain JSON (identik dengan HTTP /v1/explain)
./build/rb1 explain releases/v0.15.0/rb1-v0.15.0-experts15.rbn tambah --synonyms --json
# -> {"tokens":[{"token":"tambah","normalized":"tambah","feature":"jumlahkan"}],"features":["jumlahkan"],"scores":{"SUM":1,...},"expert":"SUM","margin":1,"known":true}

# Eval dengan opt-in dan keluaran JSON
./build/rb1 eval releases/v0.15.0/rb1-v0.15.0-experts15.rbn data/experts_v3_validation.txt --fuzzy --synonyms --json
# -> {"total":19,"correct":19,"incorrect":0,"unknown":0,"accuracy":1,"coverage":1,"fuzzy":true,"synonyms":true}

# Fuzzy opt-in untuk typo
./build/rb1 ask releases/v0.15.0/rb1-v0.15.0-experts15.rbn "jumlahan" "2 3 9" --fuzzy
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Sinonim opt-in
./build/rb1 ask releases/v0.15.0/rb1-v0.15.0-experts15.rbn "tambah" "2 3 9" --synonyms
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Transparansi router via HTTP
./build/rb1 serve releases/v0.15.0/rb1-v0.15.0-experts15.rbn --port 8080 --synonyms
curl -sS -X POST -H 'Content-Type: application/json' \
  --data-binary '{"prompt":"tambah | 2 3 9"}' \
  http://127.0.0.1:8080/v1/explain

# Tanpa flag opt-in tetap ditolak
./build/rb1 ask releases/v0.15.0/rb1-v0.15.0-experts15.rbn "tambah" "2 3 9"
# -> UNKNOWN

# Stream: --sentence menempel di baris jawaban
printf 'jumlahkan | 2 3 9\n' | ./build/rb1 stream releases/v0.15.0/rb1-v0.15.0-experts15.rbn --sentence
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 SENTENCE=jumlah 2+3+9 adalah 14

# Stream: --json satu objek per baris
printf 'jumlahkan | 2 3 9\n' | ./build/rb1 stream releases/v0.15.0/rb1-v0.15.0-experts15.rbn --json

# HTTP version (saat server berjalan)
curl -s http://127.0.0.1:8080/v1/version
```

## Integritas dan reproduksibilitas

- Model ditulis dalam mode biner dengan line ending LF; `train` deterministik (dua kali latih
  menghasilkan berkas identik).
- Verifikasi checksum: `sha256sum -c SHA256SUMS` (dari dalam folder ini).
- `bash scripts/verify.sh` menjalankan build, `ctest`, determinisme, `RB1W2`, PBM, upgrade,
  dan tes penerimaan T07–T40.

## Lisensi

Apache-2.0 — lihat [`LICENSE`](../../LICENSE).

## Sitasi

```text
Red Bean 1 v0.15.0 — Stream JSON + HTTP Version (Research Artifact)
tonhabits/red-bean-1, release v0.15.0
```