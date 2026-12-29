# Red Bean 1 v0.34.0 — Release Checksum Fix (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.34.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.34.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.34.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.33.0 (pelatihan deterministik);
peningkatan v0.34.0 adalah perbaikan integritas checksum rilis.

## Yang baru di v0.34.0

- **`scripts/check_release_checksums.sh`** (baru): menjalankan `sha256sum -c SHA256SUMS` di semua
  direktori `releases/v*/` (34 rilis) dan mencetak `RELEASE_CHECKSUMS_OK dirs=34`; exit 1 bila ada
  berkas yang tidak cocok.
- **T82 diperluas**: `verify.sh` kini menjalankan pemeriksa checksum semua rilis dan memastikan
  `releases/v0.33.0` (termasuk `README.md`) konsisten, sehingga checksum basi (berkas rilis diedit
  setelah `SHA256SUMS` dibuat) langsung ketahuan.
- **Perbaikan (OPE-7, temuan verifikator HOME-4/REDB-14)**:
  - `releases/v0.33.0/SHA256SUMS` diperbarui setelah koreksi `README.md`; aset GitHub Release
    v0.33.0 (`SHA256SUMS`, `README.md`) disinkronkan.
  - `releases/v0.1.0/SHA256SUMS`: checksum `RB1_MODEL_CARD.md` yang basi diperbaiki; aset GitHub
    Release v0.1.0 diperbarui.
- Fitur v0.33.0 tetap: evaluasi ukuran artefak B4 (710.423 B / 2,05% dari 33 MB, T82), benchmark
  lintas sumber v2 557/557 (T81), `serve --record-facts` (T80), `POST /v1/vault/record` (T79), dan
  seluruh fitur sebelumnya.
- **Tes penerimaan T07–T82**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/check_release_checksums.sh
# RELEASE_CHECKSUMS_OK dirs=34
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.33.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Tidak ada perubahan kode C++; biner Linux v0.34.0 tetap **446.544 B** (0 peringatan kompilasi).

## Batasan

- Pemeriksa checksum hanya memvalidasi berkas yang tercantum di `SHA256SUMS` direktori rilis;
  aset biner CI (`.tar.gz`/`.zip`) diverifikasi terpisah lewat `.sha256` di GitHub Release.
