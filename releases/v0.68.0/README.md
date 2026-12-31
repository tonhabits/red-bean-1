# Red Bean 1 v0.68.0 — `rb1 vault ask --from-file <path>` (INSIGHTS P13) + INSIGHTS siklus 12 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

**Status proprietary (pilot):** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean
(red-bean-1, red-bean-3, red-bean-2..5) menjadi proprietary (pilot mulai sekarang, proprietary
penuh awal Februari 2027); repo tetap publik selama pembangunan. Standar Local Trusted Core
(LTC) wajib; freepi dilarang permanen. Lihat `docs/LTC_REDBEAN.md` di repo.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.68.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.68.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.68.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.67.0 (pelatihan deterministik).

## Yang baru di v0.68.0

- **INSIGHTS P13 diwujudkan — `rb1 vault ask --from-file <path>`**: angka dibaca dari berkas
  teks/CSV (pemisah spasi/tab/koma/titik koma, komentar `#` diabaikan, berkas kosong ditolak)
  dengan makna identik argumen posisi `<numbers>`; kompatibel dengan `--json`, `--decimals`,
  `--round`, `--fuzzy`, `--synonyms`, `--expect`, dan `--record` (fakta direkam dari angka
  berkas); `--record` + `--decimals` tetap ditolak. Galat: `Missing from-file path`,
  `Cannot combine numbers argument with --from-file`, `Cannot open numbers file: <path>`,
  `Empty numbers file: <path>`, `Missing numbers (or --from-file)`.
- **`docs/INSIGHTS.md` siklus 12**: 2 sumber nyata — Python argparse "Arguments read from a
  file" dan curl `-K, --config <file>`; status P13 selesai; kandidat siklus 13 (P14
  `rb1 batch --allow-beda N`, P15 `rb1 batch --from-file <path>`).
- **Tes baru T114** (`tests/accept/T114.sh`): 15 kelompok skenario — from-file
  teks/CSV/campuran/desimal, `--round` + `--expect`, `--json` + `--expect`, `--record` +
  `vault facts`, kombinasi ditolak, berkas hilang/kosong/token invalid, perilaku lama, opsi
  asing, usage.
- Fitur sebelumnya tetap: benchmark lintas sumber v12 1657/1657 dari 16 sumber + dataset
  luas hutan World Bank `AG.LND.FRST.K2` + INSIGHTS siklus 11 (v0.67.0), ringkasan audit JSON
  `BATCH_AUDIT_JSON` + `rb1 batch --csv --out` + INSIGHTS siklus 10 (v0.66.0), `rb1 vault ask
  --round/--expect` + INSIGHTS siklus 9 (v0.65.0), audit HTTP `POST /v1/vault/ask` `round` +
  `expect` + INSIGHTS siklus 8 (v0.64.0), gate & CI LTC profil `red-bean` + status proprietary
  (v0.63.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T114.
- **Tes penerimaan T07–T114**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=842843/34603008 checksums=68 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.67.0.
