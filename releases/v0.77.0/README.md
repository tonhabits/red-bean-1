# Red Bean 1 v0.77.0 — P22: B2 gelombang 16 (indikator World Bank ke-19 — langganan seluler) + INSIGHTS siklus 21 (Research Artifact)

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
| `rb1-v0.77.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.77.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.77.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.76.0 (pelatihan deterministik).

## Yang baru di v0.77.0

- **Dataset langganan seluler World Bank (`IT.CEL.SETS.P2`)**: `data/worldbank_mobile_2019_2023.txt`
  — 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal (ROUND_HALF_UP), lastupdated
  2026-12-16; nilai 80,6–178,4 per 100 penduduk (termasuk multi-SIM >100).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_mobile_tasks.sh` (10 negara × 11
  tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan
  `--decimals 1`; laporan `reports/BENCHMARK_WORLDBANK_MOBILE_V1.md`.
- **Benchmark lintas sumber v16**: `scripts/benchmark_rb2_crosssource_v16.sh` — 20 sumber data
  nyata (repo + 19 indikator World Bank), **2097/2097 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V16.md`; `tests/accept/T121.sh` → `T121 OK`; T84 diperbarui
  ke audit v16; audit validasi memakai v16.
- **`docs/INSIGHTS.md` siklus 21**: 3 sumber nyata — ITU "Measuring digital development: Facts
  and Figures 2026" (6,3 miliar / 76% penduduk dunia online 2026; 2 miliar offline;
  kepemilikan ponsel lebih tinggi dari penggunaan internet), metadata World Bank API
  `IT.CEL.SETS.P2`, dan halaman WDI (1.400 indikator, 217 ekonomi); status P22 selesai;
  kandidat siklus 22 (P23 Sprint 1 CSTLR-CPM, P24 B2 gelombang 17, P25 hardening TMPDIR).
- **Rilis docs/data**: tidak ada perubahan kode; model byte-identik v0.2.0–v0.76.0; biner
  Linux 513.232 B; artefak B4 853.044 B (2,47%, 19 dataset World Bank); audit validasi v16
  (`RB2_AUDIT_OK cross=2097/2097 sources=20 artifact=853044/34603008 checksums=77 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T121.
- Fitur sebelumnya tetap: perbaikan OPE-10 here-string 47 berkas tes + OPE-9 aset v0.1.0 +
  laporan validasi berkala + INSIGHTS siklus 20 (v0.76.0), benchmark lintas sumber v15 19
  sumber 1987/1987 + dataset pertumbuhan PDB World Bank `NY.GDP.MKTP.KD.ZG` (v0.75.0),
  dossier kesiapan RB1/RB2 v3 (v0.74.0), benchmark lintas sumber v14 18 sumber 1877/1877 +
  dataset belanja kesehatan `SH.XPD.CHEX.GD.ZS` (v0.73.0).
- **Tes penerimaan T07–T121**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=2097/2097 sources=20 artifact=853044/34603008 checksums=77 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.76.0.
