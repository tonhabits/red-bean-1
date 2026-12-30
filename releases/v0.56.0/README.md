# Red Bean 1 v0.56.0 — Audit hasil `rb1 ask --expect` (INSIGHTS P1) + smoke test rilis dari arsip (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.56.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.56.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.56.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.55.0 (pelatihan deterministik).

## Yang baru di v0.56.0

- **INSIGHTS P1 diwujudkan — audit hasil klaim**: `rb1 ask <model> <instruksi> <angka> --expect <nilai>`.
  Baris `EXPERT=… RESULT=…` tetap dicetak, lalu `AUDIT=COCOK` / `AUDIT=BEDA` dengan exit code
  0/1; perbandingan numerik ter-normalisasi (`15` = `15.0` = `+015` = ` 15 `), mendukung negatif
  dan `--decimals N`; instruksi `UNKNOWN` → `AUDIT=BEDA` exit 1; `--expect` tanpa nilai atau
  bukan angka ditolak; `--sentence` tetap kompatibel; tanpa `--expect` perilaku lama tidak
  berubah. Mode `--json` dengan `--expect` menambah field `expect` + `match` (boolean).
- **Tes baru T102** (`tests/accept/T102.sh`): 11 skenario `--expect` (cocok/beda, normalisasi,
  desimal, negatif, `--sentence`, JSON, tanpa `--expect`, `UNKNOWN`, nilai invalid, bantuan).
- **Smoke test rilis dari arsip** (arahan owner 30 Des 11:57 WIB): workflow `release-binaries.yml`
  kini mengekstrak arsip rilis (Linux `.tar.gz` / Windows `.zip`) lalu menjalankan `version`,
  `--help`, `train`, `ask … --expect 15` (COCOK, exit 0) dan `--expect 16` (BEDA, exit 1) dari
  biner di dalam arsip — rilis diuji dari arsip, bukan hanya build lokal.
- **`docs/INSIGHTS.md`** diperbarui: status implementasi P1 (diwujudkan di v0.56.0); kandidat
  siklus 2: P2 (`--from-file`), P3 (`--round`), P4 (audit batch).
- Fitur sebelumnya tetap: `docs/INSIGHTS.md` siklus 1 + benchmark v10 1437/1437 dari 14 sumber
  (v0.55.0), benchmark v9 1327/1327 dari 13 sumber (v0.54.0), laporan benchmark lengkap di repo +
  aset v0.53.0, path relatif `record_vault_facts` + hardening flake OPE-8 (T97, v0.51.0),
  `POST /v1/vault/compact` (T93), `record_facts` per permintaan (T92), `rb1 vault ask --record`
  (T91), `POST /v1/vault/record` 400 untuk isi fakta invalid (T90); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T102.
- **Tes penerimaan T07–T102**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=789882/34603008 checksums=56 openapi=ok ctest=ok

# Audit hasil klaim (P1):
rb1 train data/experts_v3_train.txt data/experts_v3_validation.txt /tmp/v3.rbn
rb1 ask /tmp/v3.rbn jumlahkan "7 8" --expect 15   # AUDIT=COCOK, exit 0
rb1 ask /tmp/v3.rbn jumlahkan "7 8" --expect 16   # AUDIT=BEDA,  exit 1
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.55.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.56.0: **486.664 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 789.882 B (2,28%) dari plafon 33 MB, sisa 33.813.126 B.

## Batasan

- `--expect` membandingkan hasil numerik (desimal/negatif) secara ter-normalisasi; bukan
  pembanding ekspresi atau satuan.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 14 sumber ini.
