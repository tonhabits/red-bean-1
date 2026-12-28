# Red Bean 1 v0.10.0 — Eval JSON (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.10.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.10.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.10.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.9.0 (pelatihan deterministik);
peningkatan v0.10.0 ada pada engine/antarmuka dan bukti benchmark.

## Yang baru di v0.10.0

- **Opsi `--json` pada `rb1 eval`**: satu baris JSON berisi `total`, `correct`, `incorrect`,
  `unknown`, `accuracy`, `coverage`, `fuzzy`, `synonyms` (T33).
- **Bisa digabung** dengan `--fuzzy`/`--synonyms`; tanpa `--json` keluaran teks lama tidak berubah.
- **Opsi tidak dikenal tetap ditolak**; exit code tetap 0 bila semua benar, 2 bila ada yang salah/UNKNOWN.
- **Fitur sebelumnya tetap tersedia**: eval opt-in (T32), `POST /v1/explain` (T30),
  `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` JSONL (T29), `rb1 explain` (T28),
  benchmark fuzzy v1 & sinonim v1.
- **Tes penerimaan T07–T33**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Jalankan dari root repo (data/aliases.txt dan data/synonyms.txt tersedia),
# atau salin folder data/ ke direktori kerja.

# Pakai model 15 expert
./build/rb1 ask releases/v0.10.0/rb1-v0.10.0-experts15.rbn "jumlahkan" "2 3 9"
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Eval dengan opt-in dan keluaran JSON
./build/rb1 eval releases/v0.10.0/rb1-v0.10.0-experts15.rbn data/experts_v3_validation.txt --fuzzy --synonyms --json
# -> {"total":19,"correct":19,"incorrect":0,"unknown":0,"accuracy":1,"coverage":1,"fuzzy":true,"synonyms":true}

# Fuzzy opt-in untuk typo
./build/rb1 ask releases/v0.10.0/rb1-v0.10.0-experts15.rbn "jumlahan" "2 3 9" --fuzzy
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Sinonim opt-in
./build/rb1 ask releases/v0.10.0/rb1-v0.10.0-experts15.rbn "tambah" "2 3 9" --synonyms
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

# Transparansi router via CLI
./build/rb1 explain releases/v0.10.0/rb1-v0.10.0-experts15.rbn tambah --synonyms

# Transparansi router via HTTP
./build/rb1 serve releases/v0.10.0/rb1-v0.10.0-experts15.rbn --port 8080 --synonyms
curl -sS -X POST -H 'Content-Type: application/json' \
  --data-binary '{"prompt":"tambah | 2 3 9"}' \
  http://127.0.0.1:8080/v1/explain

# Image dengan opt-in
./build/rb1 image releases/v0.10.0/rb1-v0.10.0-experts15.rbn jumlahan data/sample.pbm --fuzzy

# Tanpa flag opt-in tetap ditolak
./build/rb1 ask releases/v0.10.0/rb1-v0.10.0-experts15.rbn "tambah" "2 3 9"
# -> UNKNOWN
```

## Integritas dan reproduksibilitas

- Model ditulis dalam mode biner dengan line ending LF; `train` deterministik (dua kali latih
  menghasilkan berkas identik).
- Verifikasi checksum: `sha256sum -c SHA256SUMS` (dari dalam folder ini).
- `bash scripts/verify.sh` menjalankan build, `ctest`, determinisme, `RB1W2`, PBM, upgrade,
  dan tes penerimaan T07–T33.

## Lisensi

Apache-2.0 — lihat [`LICENSE`](../../LICENSE).

## Sitasi

```text
Red Bean 1 v0.10.0 — Eval JSON (Research Artifact)
tonhabits/red-bean-1, release v0.10.0
```
