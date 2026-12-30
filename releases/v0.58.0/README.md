# Red Bean 1 v0.58.0 — `rb1 ask --round half-up|half-even|trunc` (INSIGHTS P3: mode pembulatan desimal) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.58.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.58.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.58.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.57.0 (pelatihan deterministik).

## Yang baru di v0.58.0

- **INSIGHTS P3 diwujudkan — mode pembulatan**: `rb1 ask … --round half-up|half-even|trunc`.
  `half-up` = default lama (setengah menjauh dari nol), `half-even` = banker's rounding (seri ke
  genap), `trunc` = potong ke nol. Berlaku di MEAN/MEDIAN (integer & masukan desimal),
  PRODUCT/SQUARE_SUM (masukan desimal), PERCENT (pembulatan integer); konsisten di `--expect`
  (AUDIT=COCOK/BEDA), `--json` (field `result`), `--sentence`, `--from-file`. Galat jelas:
  `Invalid round mode: <x> (expected half-up|half-even|trunc)`, `Missing round mode`.
- **Tes baru T104** (`tests/accept/T104.sh`): 12 kelompok skenario — default = half-up, tie
  1.25/1.75, negatif -1.25, masukan desimal 1.245, median desimal, PERCENT 12.5/66.67,
  `--expect`, `--json`, `--from-file` + `--sentence`, mode invalid, bantuan.
- **`docs/INSIGHTS.md`** diperbarui: status implementasi P3 (diwujudkan di v0.58.0); kandidat
  siklus 4: P4 (audit batch `--expect-file`), indikator World Bank baru, atau `--round` di
  HTTP/batch.
- Fitur sebelumnya tetap: angka dari berkas `rb1 ask --from-file` (v0.57.0), audit hasil
  `rb1 ask --expect` + smoke test rilis dari arsip (v0.56.0), `docs/INSIGHTS.md` siklus 1 +
  benchmark v10 1437/1437 dari 14 sumber (v0.55.0), benchmark v9 1327/1327 dari 13 sumber
  (v0.54.0), laporan benchmark lengkap di repo + aset v0.53.0, path relatif `record_vault_facts`
  + hardening flake OPE-8 (T97, v0.51.0), `POST /v1/vault/compact` (T93), `record_facts` per
  permintaan (T92), `rb1 vault ask --record` (T91), `POST /v1/vault/record` 400 untuk isi fakta
  invalid (T90); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T104.
- **Tes penerimaan T07–T104**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=798251/34603008 checksums=58 openapi=ok ctest=ok

# Mode pembulatan (P3): mean 1 1 1 2 = 1.25 dengan 1 desimal
rb1 train data/experts_v3_train.txt data/experts_v3_validation.txt /tmp/v3.rbn
rb1 ask /tmp/v3.rbn mean "1 1 1 2" --decimals 1 --round half-up     # RESULT=1.3
rb1 ask /tmp/v3.rbn mean "1 1 1 2" --decimals 1 --round half-even   # RESULT=1.2
rb1 ask /tmp/v3.rbn mean "1 1 1 2" --decimals 1 --round trunc       # RESULT=1.2
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.57.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.58.0: **491.424 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 798.251 B (2,31%) dari plafon 33 MB, sisa 33.804.757 B.
- Default `--round` = `half-up` = perilaku semua rilis sebelumnya; keluaran tanpa `--round`
  tidak berubah.

## Batasan

- `--round` saat ini hanya di CLI `rb1 ask` (termasuk `--json`/`--expect`/`--sentence`/
  `--from-file`); endpoint HTTP `/v1/ask` dan `rb1 batch`/`stream`/`core` belum menerima flag
  ini (default tetap half-up).
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 14 sumber ini.
