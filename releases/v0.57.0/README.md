# Red Bean 1 v0.57.0 — `rb1 ask --from-file` (INSIGHTS P2: angka dari berkas teks/CSV) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.57.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.57.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.57.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.56.0 (pelatihan deterministik).

## Yang baru di v0.57.0

- **INSIGHTS P2 diwujudkan — angka dari berkas**: `rb1 ask <model> <instruksi> --from-file <path>`.
  Membaca deretan angka dari berkas teks/CSV: pemisah spasi, koma, titik koma, atau baris baru;
  baris kosong diabaikan; baris berawalan `#` adalah komentar; pemisah berulang diabaikan.
  Kompatibel dengan `--decimals N`, `--expect` (AUDIT=COCOK/BEDA), `--json` (`expect`/`match`),
  `--sentence`, `--fuzzy`, `--synonyms`. Angka posisi dan `--from-file` tidak boleh digabung.
  Galat jelas: `Cannot open numbers file: …`, `Empty numbers file: …`, `Missing from-file path`,
  `Missing numbers (or --from-file)`, `Cannot combine numbers argument with --from-file`,
  `Invalid integer: …`, `Decimal input requires --decimals N (1..6)`.
- **Tes baru T103** (`tests/accept/T103.sh`): 16 skenario `--from-file` (teks, CSV koma, campuran
  komentar/titik koma/baris, pemisah berulang, desimal, `--expect`, `--json`, gabungan ditolak,
  berkas hilang/kosong, token invalid, desimal tanpa flag, tanpa path, tanpa angka, perilaku lama,
  bantuan).
- **`docs/INSIGHTS.md`** diperbarui: status implementasi P2 (diwujudkan di v0.57.0); kandidat
  siklus 3: P3 (`--round`), P4 (audit batch `--expect-file`), atau indikator World Bank baru.
- Fitur sebelumnya tetap: audit hasil `rb1 ask --expect` + smoke test rilis dari arsip (v0.56.0),
  `docs/INSIGHTS.md` siklus 1 + benchmark v10 1437/1437 dari 14 sumber (v0.55.0), benchmark v9
  1327/1327 dari 13 sumber (v0.54.0), laporan benchmark lengkap di repo + aset v0.53.0, path
  relatif `record_vault_facts` + hardening flake OPE-8 (T97, v0.51.0), `POST /v1/vault/compact`
  (T93), `record_facts` per permintaan (T92), `rb1 vault ask --record` (T91),
  `POST /v1/vault/record` 400 untuk isi fakta invalid (T90); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T103.
- **Tes penerimaan T07–T103**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1437/1437 sources=14 artifact=796609/34603008 checksums=57 openapi=ok ctest=ok

# Angka dari berkas (P2) + audit hasil (P1):
printf '7, 8\n' > /tmp/angka.csv
rb1 train data/experts_v3_train.txt data/experts_v3_validation.txt /tmp/v3.rbn
rb1 ask /tmp/v3.rbn jumlahkan --from-file /tmp/angka.csv --expect 15   # AUDIT=COCOK, exit 0
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.56.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.57.0: **490.984 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 796.609 B (2,30%) dari plafon 33 MB, sisa 33.806.399 B.

## Batasan

- `--from-file` membaca token numerik; baris judul CSV harus dikomentari dengan `#` (token
  bukan angka ditolak dengan `Invalid integer: …`). Bukan parser CSV penuh (tidak ada kutipan
  atau kolom bernama).
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 14 sumber ini.
