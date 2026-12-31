# Red Bean 1 v0.72.0 — `rb1 vault record --from-file <path>` (INSIGHTS P17) + INSIGHTS siklus 16 (Research Artifact)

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
| `rb1-v0.72.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.72.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.72.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.71.0 (pelatihan deterministik).

## Yang baru di v0.72.0

- **INSIGHTS P17 diwujudkan — `rb1 vault record --from-file <path>`**: membaca fakta batch
  `instruksi | angka` dari berkas (komentar `#` dan baris kosong dilewati, CRLF didukung);
  validasi atomik tetap (satu baris invalid/instruksi asing → seluruh batch ditolak tanpa
  menulis berkas); keluaran teks `RECORDED … EXPERT=… SOURCE=… APPENDED=0|1` dan JSONL sama
  dengan `--batch`; berkas kosong → tanpa output exit 0; idempoten. Galat: `Missing
  from-file path`, `Cannot open from-file: <path>`, `Cannot combine --batch with --from-file`.
- **`docs/INSIGHTS.md` siklus 16**: 2 sumber nyata — PostgreSQL psql `-f/--file` dan SQLite
  CLI `.read FILE`; status P17 selesai; kandidat siklus 17 (P18 B2 gelombang 14 indikator
  World Bank ke-17, P19 laporan validasi akhir bulan + dossier kesiapan RB1/RB2).
- **Tes baru T118** (`tests/accept/T118.sh`): 13 kelompok skenario — from-file teks/json,
  paritas dengan stdin `--batch`, CRLF/komentar, baris invalid + instruksi asing atomik,
  berkas kosong, path hilang/kosong, kombinasi `--batch` ditolak, opsi asing, idempoten, mode
  posisional lama, usage.
- Fitur sebelumnya tetap: benchmark lintas sumber v13 1767/1767 dari 17 sumber + dataset
  inflasi World Bank `FP.CPI.TOTL.ZG` + INSIGHTS siklus 15 (v0.71.0), `rb1 batch --from-file
  <path>` + INSIGHTS siklus 14 (v0.70.0), `rb1 batch --allow-beda N` + INSIGHTS siklus 13
  (v0.69.0), `rb1 vault ask --from-file <path>` + INSIGHTS siklus 12 (v0.68.0), benchmark
  lintas sumber v12 1657/1657 dari 16 sumber + INSIGHTS siklus 11 (v0.67.0), ringkasan audit
  JSON `BATCH_AUDIT_JSON` + `rb1 batch --csv --out` + INSIGHTS siklus 10 (v0.66.0); OpenAPI
  16 path; model card `Benchmark Version` = `verify.sh` T07–T118.
- **Tes penerimaan T07–T118**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1767/1767 sources=17 artifact=848526/34603008 checksums=72 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.71.0.
