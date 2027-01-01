# Red Bean 1 v0.82.0 — P30: B2 gelombang 20 (indikator World Bank ke-23 — lahan pertanian 2 desimal) + INSIGHTS siklus 26 + version manager/launcher + docs visual/QUALITY (Research Artifact)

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
| `rb1-v0.82.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.82.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.82.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.81.0 (pelatihan deterministik).

## Yang baru di v0.82.0

- **Dataset lahan pertanian World Bank 2 desimal (`AG.LND.AGRI.ZS`)**:
  `data/worldbank_agri_land_2019_2023_2dp.txt` — 10 negara × 5 tahun 2019–2023, 50 baris,
  **2 desimal** (ROUND_HALF_UP), lastupdated 2026-12-16, 50/50 nilai terisi, rentang 12,64–77,08
  (Agricultural land % of land area; sumber FAO, CC BY-4.0).
- **Benchmark 110/110 tugas**: `scripts/benchmark_worldbank_agri_land_decimal_tasks.sh`
  (10 negara × 11 tugas: SUM, MAX, MIN, COUNT, RANGE, MEAN, MEDIAN, DIFF, PERCENT, MODE, RANK)
  dengan `--decimals 2`; laporan `reports/BENCHMARK_WORLDBANK_AGRI_LAND_V1.md`.
- **Benchmark lintas sumber v20**: `scripts/benchmark_rb2_crosssource_v20.sh` — 24 sumber data
  nyata (repo + 23 indikator World Bank), **2537/2537 tugas**; laporan
  `reports/RB2_CROSSSOURCE_BENCH_V20.md`; `tests/accept/T126.sh` → `T126 OK`; T84 diperbarui
  ke audit v20; audit validasi memakai v20 (T07–T126); T82 label 23 dataset.
- **Version manager & launcher `rb1-manager`** (`scripts/rb1-manager.sh`, ikut di arsip rilis):
  install/use/switch/reinstall/remove/list/current/run/path/remote/doctor; verifikasi SHA256
  arsip rilis + smoke `rb1 --version`; data pengguna di `$RB1_VM_HOME/data` aman; `tests/accept/T125.sh`
  → `T125 OK`; `docs/VERSION_MANAGER.md`; `packaging/rb1.desktop` + ikon `share/icons/rb1.{png,ico}`.
- **Dokumentasi visual + QUALITY**: `docs/assets/{logo.png,logo.ico,logo-160.png,screenshot-cli.png,screenshot-http.png,flow-15-experts.gif,demo.webm}`
  (dirender dari `build/rb1` oleh `scripts/make_visual_assets.sh`), `docs/QUALITY.md` Q1–Q10,
  README bagian **Demo visual** + **Version manager & launcher**; arsip rilis menyertakan
  `docs/assets/*`, `docs/QUALITY.md`, `docs/VERSION_MANAGER.md`.
- **`docs/INSIGHTS.md` siklus 26**: 3 sumber nyata — metadata World Bank API `AG.LND.AGRI.ZS`,
  data API 2019–2023 (lastupdated 2026-12-16, 50/50 terisi), halaman indikator World Bank
  (FAO, CC BY-4.0); P30 selesai; kandidat siklus 27 (rilis v0.82.0 — UTAMA, P27 cstlr-cpm sisa
  Sprint 6 + rilis v0.7.0 — UTAMA, P31 B2 gelombang 21 — UTAMA, P28 ringkasan JSON verify.sh — SEKUNDER).
- **Rilis docs/data**: tidak ada perubahan kode C++; model byte-identik v0.2.0–v0.81.0; biner
  Linux 513.232 B; artefak B4 859.315 B (2,48%, 23 dataset World Bank); audit validasi v20
  (`RB2_AUDIT_OK cross=2537/2537 sources=24 artifact=859315/34603008 checksums=82 openapi=ok
  ctest=ok`); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T126.
- Fitur sebelumnya tetap: dataset broadband tetap `IT.NET.BBND.P2` + lintas sumber v19 2427/2427
  (v0.81.0), dataset tingkat fertilitas `SP.DYN.TFRT.IN` + lintas sumber v18 2317/2317 (v0.80.0),
  hardening `verify.sh` TMPDIR + OPE-11 (v0.79.0), dataset penggunaan energi `EG.USE.PCAP.KG.OE`
  + lintas sumber v17 2207/2207 (v0.78.0).
- **Tes penerimaan T07–T126**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=2537/2537 sources=24 artifact=859315/34603008 checksums=82 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.81.0.
- Dataset baru `AG.LND.AGRI.ZS` 2 desimal aditif; 23 dataset World Bank + 24 sumber lintas
  sumber v20; dataset broadband v19 tetap diuji lewat T124.
