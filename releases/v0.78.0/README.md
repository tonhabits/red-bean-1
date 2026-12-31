# Red Bean 1 v0.78.0 — P24: B2 gelombang 17 (indikator World Bank ke-20 — penggunaan energi) + INSIGHTS siklus 22 (Research Artifact)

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
| `rb1-v0.78.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.78.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.78.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.77.0 (pelatihan deterministik).

## Yang baru di v0.78.0

- **Dataset penggunaan energi World Bank (`EG.USE.PCAP.KG.OE`)**: `data/worldbank_energy_use_2019_2023.txt`
  — 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal (ROUND_HALF_UP), lastupdated
  2026-12-16; nilai 320,9–6700,9 kg setara minyak per kapita (sumber IEA Energy Statistics
  Data Browser).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_energy_use_tasks.sh` (10 negara ×
  11 tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan
  `--decimals 1`; laporan `reports/BENCHMARK_WORLDBANK_ENERGY_USE_V1.md`.
- **Benchmark lintas sumber v17**: `scripts/benchmark_rb2_crosssource_v17.sh` — 21 sumber data
  nyata (repo + 20 indikator World Bank), **2207/2207 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V17.md`; `tests/accept/T122.sh` → `T122 OK`; T84 diperbarui
  ke audit v17; audit validasi memakai v17.
- **`docs/INSIGHTS.md` siklus 22**: 3 sumber nyata — IEA "Energy Statistics Data Browser"
  (16 topik energi, 170+ negara/region, last updated 28 Sep 2026, CC BY 4.0), IEA "World
  Energy Outlook 2026" (19 Nov 2026, CC BY 4.0), dan metadata World Bank API
  `EG.USE.PCAP.KG.OE` (IEA; definisi energi primer sebelum transformasi); status P24 selesai;
  kandidat siklus 23 (P25 hardening TMPDIR verify.sh, P26 B2 gelombang 18, P27 Sprint 2
  CSTLR-CPM CSP/CFG).
- **Rilis docs/data**: tidak ada perubahan kode; model byte-identik v0.2.0–v0.77.0; biner
  Linux 513.232 B; artefak B4 854.653 B (2,47%, 20 dataset World Bank); audit validasi v17
  (`RB2_AUDIT_OK cross=2207/2207 sources=21 artifact=854653/34603008 checksums=78 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T122.
- Fitur sebelumnya tetap: dataset langganan seluler + lintas sumber v16 2097/2097 (v0.77.0),
  perbaikan OPE-10 here-string 47 berkas tes + OPE-9 aset v0.1.0 + laporan validasi berkala
  (v0.76.0), benchmark lintas sumber v15 19 sumber 1987/1987 + dataset pertumbuhan PDB
  `NY.GDP.MKTP.KD.ZG` (v0.75.0), dossier kesiapan RB1/RB2 v3 (v0.74.0), benchmark lintas
  sumber v14 18 sumber 1877/1877 + dataset belanja kesehatan `SH.XPD.CHEX.GD.ZS` (v0.73.0).
- **Tes penerimaan T07–T122**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=2207/2207 sources=21 artifact=854653/34603008 checksums=78 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.77.0.
