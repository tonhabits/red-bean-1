# Red Bean 1 v0.43.0 — Vault Record HTTP Client Errors (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.43.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.43.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.43.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.42.0 (pelatihan deterministik).

## Yang baru di v0.43.0

- **Perbaikan kontrak `POST /v1/vault/record`** (temuan minor berulang HOME-4/REDB-14, sekarang
  ditutup): isi fakta invalid dari klien kini dijawab **400 Bad Request** dengan pesan yang sama
  seperti CLI, bukan 500 — mencakup angka bukan bilangan (`Invalid integer: …`), angka desimal tanpa
  `--decimals` (`Decimal input requires --decimals N (1..6)`), angka di luar rentang, deret angka
  kosong/terlalu besar, dan `Invalid decimals`. Validasi tetap atomik: batch campuran valid+invalid
  ditolak utuh tanpa menulis berkas. Vault rusak tetap 500.
- **Tes penerimaan T90** (`tests/accept/T90.sh`): 400 untuk angka invalid/desimal/batch campuran,
  body invalid lama tetap 400, fakta valid tetap 200 `appended:true` dan tercatat.
- **Model card**: catatan kosmetik `Benchmark Version` diperbarui ke `verify.sh` T07–T90.
- **Checkpoint bulanan v0.42.0** tetap berlaku: `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md`.
- Fitur v0.42.0 dan sebelumnya tetap: `vault compact --out`/`--check`/`compact`, `vault facts`
  + HTTP, audit validasi, benchmark lintas sumber v3 667/667, checksum rilis, dan seluruh fitur
  RB1/RB2 sebelumnya.
- **Tes penerimaan T07–T90**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=667/667 sources=7 artifact=761896/34603008 checksums=43 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.42.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.43.0: **477.232 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 761.896 B (2,20%) dari plafon 33 MB, sisa 33.841.112 B.

## Batasan

- Perubahan v0.43.0 hanya pada pemetaan kode status HTTP untuk isi fakta invalid dari klien;
  perilaku CLI dan format data tidak berubah.
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
