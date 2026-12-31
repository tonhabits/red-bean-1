# Red Bean 1 v0.70.0 — `rb1 batch --from-file <path>` (INSIGHTS P15) + INSIGHTS siklus 14 (Research Artifact)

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
| `rb1-v0.70.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.70.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.70.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.69.0 (pelatihan deterministik).

## Yang baru di v0.70.0

- **INSIGHTS P15 diwujudkan — `rb1 batch --from-file <path>`**: membaca baris input batch
  (`instruksi | angka`, atau `instruksi | angka | harapan` dengan `--expect`) dari berkas,
  bukan stdin; stdin tidak dibaca saat `--from-file`; kompatibel dengan `--expect`,
  `--allow-beda N`, `--csv`, `--csv --out`, `--decimals`, `--round`, `--fuzzy`, `--synonyms`;
  flag terakhir menang; berkas kosong → tanpa output exit 0 (audit `total=0 cocok=0 beda=0`).
  Galat: `Missing from-file path`, `Cannot open from-file: <path>`,
  `Cannot combine --from-file with --expect-file`.
- **`docs/INSIGHTS.md` siklus 14**: 2 sumber nyata — Python `fileinput` dan xargs
  `-a/--arg-file`; status P15 selesai; kandidat siklus 15 (P16 B2 gelombang 13 indikator
  World Bank ke-16, P17 `rb1 vault record --from-file <path>`).
- **Tes baru T116** (`tests/accept/T116.sh`): 12 kelompok skenario — JSONL/CSV/`--out`,
  audit `--expect` + `--allow-beda`, stdin diabaikan, gabungan `--expect-file` ditolak, path
  hilang/kosong, berkas kosong, desimal + round, flag terakhir menang, perilaku lama, usage.
- Fitur sebelumnya tetap: `rb1 batch --allow-beda N` + INSIGHTS siklus 13 (v0.69.0),
  `rb1 vault ask --from-file <path>` + INSIGHTS siklus 12 (v0.68.0), benchmark lintas sumber
  v12 1657/1657 dari 16 sumber + dataset luas hutan World Bank `AG.LND.FRST.K2` + INSIGHTS
  siklus 11 (v0.67.0), ringkasan audit JSON `BATCH_AUDIT_JSON` + `rb1 batch --csv --out` +
  INSIGHTS siklus 10 (v0.66.0), `rb1 vault ask --round/--expect` + INSIGHTS siklus 9
  (v0.65.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T116.
- **Tes penerimaan T07–T116**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=844779/34603008 checksums=70 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.69.0.
