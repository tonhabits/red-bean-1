# Red Bean 1 v0.74.0 — Dossier kesiapan RB1/RB2 v3 (INSIGHTS P19) + INSIGHTS siklus 18 (Research Artifact)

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
| `rb1-v0.74.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.74.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.74.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.73.0 (pelatihan deterministik).

## Yang baru di v0.74.0

- **INSIGHTS P19 diwujudkan — dossier kesiapan RB1/RB2 v3**: `reports/RB1_READINESS_V3.md`
  merangkum bukti terkini yang dapat diulang di origin/main 951161f (v0.73.0) sebagai bahan
  keputusan owner menutup tahap RB1/RB2 dan membuka Red Bean 2 — T07–T119 104 LULUS / 0 GAGAL,
  lintas sumber v14 1877/1877 dari 18 sumber, artefak B4 850.026 B (2,46%), 73 rilis
  terchecksum, OpenAPI 16 path v0.73.0, biner Linux/Windows + smoke arsip, LTC gate/CI,
  verifikasi silang HOME-4, perubahan sejak v2, klaim vs bukti, keterbatasan, kesenjangan
  (termasuk OPE-9 low historis), dan rekomendasi.
- **`docs/INSIGHTS.md` siklus 18**: 2 sumber nyata — SLSA v1.0 specification dan NIST SP 800-218
  SSDF v1.1; status P19 selesai; kandidat siklus 19 (P20 B2 gelombang 15 indikator World Bank
  ke-18, P21 tindak lanjut OPE-9 + laporan validasi berkala).
- Rilis docs-only: tidak ada perubahan kode; model byte-identik v0.2.0–v0.73.0; tes
  T07–T119 tetap; audit validasi v14 (`RB2_AUDIT_OK cross=1877/1877 sources=18 artifact=850026/34603008
  checksums=74 openapi=ok ctest=ok`).
- Fitur sebelumnya tetap: benchmark lintas sumber v14 18 sumber 1877/1877 + dataset belanja
  kesehatan World Bank `SH.XPD.CHEX.GD.ZS` + INSIGHTS siklus 17 (v0.73.0), `rb1 vault record
  --from-file <path>` + INSIGHTS siklus 16 (v0.72.0), benchmark lintas sumber v13 1767/1767
  dari 17 sumber + dataset inflasi World Bank `FP.CPI.TOTL.ZG` + INSIGHTS siklus 15 (v0.71.0),
  `rb1 batch --from-file <path>` + INSIGHTS siklus 14 (v0.70.0), `rb1 batch --allow-beda N` +
  INSIGHTS siklus 13 (v0.69.0), `rb1 vault ask --from-file <path>` + INSIGHTS siklus 12
  (v0.68.0), benchmark lintas sumber v12 1657/1657 dari 16 sumber + INSIGHTS siklus 11
  (v0.67.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T119.
- **Tes penerimaan T07–T119**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1877/1877 sources=18 artifact=850026/34603008 checksums=74 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.73.0.
