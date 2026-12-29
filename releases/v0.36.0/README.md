# Red Bean 1 v0.36.0 — Validation Audit (RB2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.36.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.36.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.36.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.35.0 (pelatihan deterministik);
peningkatan v0.36.0 adalah audit validasi menyeluruh RB2.

## Yang baru di v0.36.0

- **`scripts/audit_validation.sh`** (baru, T84): audit validasi menyeluruh dalam satu perintah —
  `ctest`, benchmark lintas sumber v3 (667/667 dari 7 sumber), ukuran artefak B4
  (711.932 / 34.603.008 B), checksum semua direktori rilis, dan drift OpenAPI. Menulis laporan
  `reports/RB2_AUDIT_V1.md` dengan status per pemeriksaan dan mencetak
  `RB2_AUDIT_OK cross=… artifact=… checksums=… openapi=ok ctest=ok`; exit 1 bila ada yang gagal
  atau biner tidak ada.
- **Kebersihan proses tes**: T79 dan T80 kini memanggil `stop_server` di trap `EXIT` sehingga
  tidak meninggalkan proses `rb1 serve` bila tes berhenti lebih awal (ditemukan dari audit proses
  oleh verifikator HOME-4).
- Laporan audit: `reports/RB2_AUDIT_V1.md`.
- Fitur v0.35.0 tetap: dataset harapan hidup `SP.DYN.LE00.IN` 1 desimal + benchmark lintas sumber
  v3 667/667 (T83), ukuran artefak B4 711.932 B (2,06%) (T82), `check_release_checksums.sh` + OPE-7
  (T82), benchmark v2 557/557 (T81), `serve --record-facts` (T80), `POST /v1/vault/record` (T79),
  dan seluruh fitur sebelumnya.
- **Tes penerimaan T07–T84**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=667/667 sources=7 artifact=711932/34603008 checksums=36 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.35.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Tidak ada perubahan kode C++; biner Linux v0.36.0 tetap **446.544 B** (0 peringatan kompilasi).

## Batasan

- Audit memerlukan biner hasil build (`build/rb1` atau `RB1=…`); `verify.sh` dijalankan terpisah
  karena membangun ulang biner. Audit tidak mengubah kode atau berkas rilis.
