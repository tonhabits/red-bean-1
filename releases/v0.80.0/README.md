# Red Bean 1 v0.80.0 — P26: B2 gelombang 18 (indikator World Bank ke-21 — tingkat fertilitas) + INSIGHTS siklus 24 (Research Artifact)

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
| `rb1-v0.80.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.80.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.80.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.79.0 (pelatihan deterministik).

## Yang baru di v0.80.0

- **Dataset tingkat fertilitas World Bank (`SP.DYN.TFRT.IN`)**: `data/worldbank_fertility_2019_2023.txt`
  — 10 negara × 5 tahun 2019–2023, 50 baris, 1 desimal (ROUND_HALF_UP), lastupdated
  2026-12-16; nilai 1,0–4,9 kelahiran per perempuan (sumber UN World Population Prospects,
  NSO, Eurostat; topik Health/Gender).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_fertility_tasks.sh` (10 negara ×
  11 tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK) dengan
  `--decimals 1`; laporan `reports/BENCHMARK_WORLDBANK_FERTILITY_V1.md`. Kandidat broadband
  tetap `IT.NET.BBND.P2` ditolak untuk 1 desimal (Nigeria 2019–2022 → 0,0, PERCENT bagi nol;
  perlu varian 2 desimal).
- **Benchmark lintas sumber v18**: `scripts/benchmark_rb2_crosssource_v18.sh` — 22 sumber data
  nyata (repo + 21 indikator World Bank), **2317/2317 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V18.md`; `tests/accept/T123.sh` → `T123 OK`; T84 diperbarui
  ke audit v18; audit validasi memakai v18 (T07–T123).
- **OPE-12**: sisa pola `| grep -q` di bawah `set -o pipefail` diganti here-string —
  `tests/accept/T109.sh` (flake SIGPIPE 141 pada audit tail) dan 9 baris `"$RB1" --help 2>&1 |
  grep -q` di T102–T118; T82 label `21 dataset World Bank`.
- **`docs/INSIGHTS.md` siklus 24**: 4 sumber nyata — metadata World Bank API `SP.DYN.TFRT.IN`
  (definisi total fertility rate; sumber UN World Population Prospects, NSO, Eurostat; topik
  Health/Gender), UN DESA "World Population Prospects 2024" (edisi ke-28, 237 negara/area,
  1.910 sensus 1950–2023, 3.189 survei, proyeksi sampai 2100), halaman World Bank Data
  indikator (CC BY-4.0, label 1960–2024), UNFPA "World Population Dashboard"; status P26
  selesai; kandidat siklus 25 (P27 Sprint 2 CSTLR-CPM, P28 ringkasan JSON verify.sh, P29 B2
  gelombang 19 broadband 2 desimal).
- **Rilis docs/data**: tidak ada perubahan kode C++; model byte-identik v0.2.0–v0.79.0; biner
  Linux 513.232 B; artefak B4 856.140 B (2,47%, 21 dataset World Bank); audit validasi v18
  (`RB2_AUDIT_OK cross=2317/2317 sources=22 artifact=856140/34603008 checksums=80 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T123.
- Fitur sebelumnya tetap: hardening `verify.sh` TMPDIR otomatis + OPE-11 (v0.79.0), dataset
  penggunaan energi World Bank `EG.USE.PCAP.KG.OE` + lintas sumber v17 2207/2207 (v0.78.0),
  dataset langganan seluler + lintas sumber v16 2097/2097 (v0.77.0), perbaikan OPE-10
  here-string 47 berkas tes + OPE-9 aset v0.1.0 + laporan validasi berkala (v0.76.0).
- **Tes penerimaan T07–T123**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=2317/2317 sources=22 artifact=856140/34603008 checksums=80 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.79.0.
