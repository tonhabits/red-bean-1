# Red Bean 1 v0.81.0 — P29: B2 gelombang 19 (indikator World Bank ke-22 — broadband tetap 2 desimal) + INSIGHTS siklus 25 (Research Artifact)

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
| `rb1-v0.81.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.81.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.81.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.80.0 (pelatihan deterministik).

## Yang baru di v0.81.0

- **Dataset broadband tetap World Bank 2 desimal (`IT.NET.BBND.P2`)**:
  `data/worldbank_broadband_2019_2023_2dp.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **2 desimal** (ROUND_HALF_UP), lastupdated 2026-12-16; nilai 0,03–48,67 langganan per 100
  penduduk (sumber World Telecommunication/ICT Indicators Database, ITU; topik Infrastructure).
  Nigeria 0,03–0,05 kini nonzero (pada 1 desimal dibulatkan 0,0 → PERCENT membagi nol).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_broadband_decimal_tasks.sh`
  (10 negara × 11 tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK)
  dengan `--decimals 2`; laporan `reports/BENCHMARK_WORLDBANK_BROADBAND_V1.md`.
- **Benchmark lintas sumber v19**: `scripts/benchmark_rb2_crosssource_v19.sh` — 23 sumber data
  nyata (repo + 22 indikator World Bank), **2427/2427 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V19.md`; `tests/accept/T124.sh` → `T124 OK`; T84 diperbarui
  ke audit v19; audit validasi memakai v19 (T07–T124); T82 label 22 dataset.
- **OPE-13**: `tests/accept/T116.sh` stdin `--from-file` diganti here-string (flake SIGPIPE 141
  terukur 71/2000 pada v0.80.0).
- **`docs/INSIGHTS.md` siklus 25**: 4 sumber nyata — metadata World Bank API `IT.NET.BBND.P2`
  (definisi fixed broadband ≥ 256 kbit/s, mengecualikan seluler; sumber ITU; topik
  Infrastructure), halaman World Bank Data indikator (ITU, CC BY-4.0, label 2006–2024), ITU
  "Measuring digital development: Facts and Figures 2024" (Internet use tumbuh, universality
  masih sulit di region berpendapatan rendah, kesenjangan urban-rural), ITU DataHub (ratusan
  indikator ICT untuk ~200 ekonomi; contoh Swiss 46,7 per 100 penduduk 2025); status P29
  selesai; kandidat siklus 26 (P27 Sprint 2 CSTLR-CPM lanjutan — UTAMA, P30 B2 gelombang 20 —
  UTAMA, P28 ringkasan JSON verify.sh — SEKUNDER).
- **Rilis docs/data**: tidak ada perubahan kode C++; model byte-identik v0.2.0–v0.80.0; biner
  Linux 513.232 B; artefak B4 857.716 B (2,47%, 22 dataset World Bank); audit validasi v19
  (`RB2_AUDIT_OK cross=2427/2427 sources=23 artifact=857716/34603008 checksums=81 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T124.
- Fitur sebelumnya tetap: dataset tingkat fertilitas `SP.DYN.TFRT.IN` + lintas sumber v18
  2317/2317 (v0.80.0), hardening `verify.sh` TMPDIR + OPE-11 (v0.79.0), dataset penggunaan
  energi `EG.USE.PCAP.KG.OE` + lintas sumber v17 2207/2207 (v0.78.0), dataset langganan seluler
  + lintas sumber v16 2097/2097 (v0.77.0).
- **Tes penerimaan T07–T124**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=2427/2427 sources=23 artifact=857716/34603008 checksums=81 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.80.0.
