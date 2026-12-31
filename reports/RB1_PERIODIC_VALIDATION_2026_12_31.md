# Laporan Validasi Berkala RB1 — 2026-12-31

Tujuan: merangkum status validasi terkini `origin/main` setelah perbaikan OPE-9 dan OPE-10,
sebagai pelengkap dossier `reports/RB1_READINESS_V3.md`. Dokumen ini bukan klaim clear;
keputusan clear tetap milik owner.

## Basis

- `origin/main` = `4d089c1` (merge PR #218, perbaikan OPE-10) di atas rilis terbaru
  **v0.75.0** (`581eb63`, tag `v0.75.0`).
- Rilis terbaru: v0.75.0 "Benchmark lintas sumber v15 (INSIGHTS P20: pertumbuhan PDB World
  Bank) + INSIGHTS siklus 19" — 152 aset GitHub Release (148 berkas + 4 biner Linux/Windows
  dari `release-binaries.yml` run 52951149678).
- Mesin: Instabox `tesoci` (Linux x86_64, g++ 14.2.0, CMake 3.31.6).

## Bukti terverifikasi (angka dari skrip, bukan manual)

| Pemeriksaan | Hasil | Sumber |
|---|---|---|
| `verify.sh` v0.75.0 | **T07–T120 LULUS** (105 baris `LULUS T…`), `VERIFIKASI LULUS`, 0 peringatan kompilasi | `scripts/verify.sh` (run 10:32 UTC) |
| `ctest` | 1/1 passed | `ctest --test-dir build -C Release` |
| Benchmark lintas sumber v15 | **1987/1987 tugas dari 19 sumber data nyata** | `scripts/benchmark_rb2_crosssource_v15.sh`, `reports/RB2_CROSSSOURCE_BENCH_V15.md` |
| Benchmark pertumbuhan PDB | 110/110 (1 desimal, 11 nilai negatif; PERCENT negatif Germany -91.0, Japan -233.0) | `scripts/benchmark_worldbank_gdp_growth_tasks.sh`, `reports/BENCHMARK_WORLDBANK_GDP_GROWTH_V1.md` |
| Dataset World Bank | 18 dataset 2019–2023 (10 negara × 5 tahun) | `data/worldbank_*_2019_2023*.txt` |
| Ukuran artefak B4 | **851.492 B / 34.603.008 B (2,46%)**, sisa 33.751.516 B | `scripts/benchmark_artifact_size.sh`, `reports/RB2_ARTIFACT_SIZE_V1.md` |
| Checksum rilis | 75 direktori `releases/v*/` OK | `scripts/check_release_checksums.sh` |
| Drift OpenAPI | `OPENAPI_OK paths=16 version=0.75.0` | `scripts/check_openapi.py` |
| Audit validasi | `RB2_AUDIT_OK cross=1987/1987 sources=19 artifact=851492/34603008 checksums=75 openapi=ok ctest=ok` | `scripts/audit_validation.sh`, `reports/RB2_AUDIT_V1.md` |
| Biner Linux lokal | 513.232 B, `rb1 version` → Red Bean 1 v0.75.0 | `build/rb1` |
| Aset GitHub v0.75.0 | 152 aset; `sha256sum -c SHA256SUMS` 7/7 OK; arsip Linux + Windows + sidecar OK; smoke arsip Linux: biner CI 640.104 B, `--version` v0.75.0, `selftest` SELFTEST PASS, `tests/accept/T120.sh` → `T120 OK`; `rb1.exe` 417.280 B PE32+ x86-64 | aset GitHub Release v0.75.0 |
| Verifikasi silang HOME-4 | v0.74.0 LULUS setelah 1 flake T109 (OPE-10); audit statis + smoke arsip v0.75.0 LULUS tanpa temuan; verify penuh v0.75.0 menyusul | `~/.capy/drive/project-red-bean-1/ops/COORDINATION.md` |

## Tindak lanjut temuan

- **OPE-9 (low, historis v0.1.0) — SELESAI**: aset GitHub Release v0.1.0 diselaraskan dengan
  tag `v0.1.0` — `README.md` diunggah dari `releases/v0.1.0/README.md` tag, `RB1_MODEL_CARD.md`,
  `RB1_REPORT.md`, dan `SHA256SUMS` (format `*nama`) diambil dari tag; `sha256sum -c SHA256SUMS`
  pada unduhan aset segar → 5/5 OK (base, upgraded, model card, report, README).
- **OPE-10 (low, flake pipefail) — DIPERBAIKI, menunggu verify penuh**: 242 baris
  `echo "$var" | grep -q ...` di 47 berkas `tests/accept/*.sh` diganti here-string
  `grep -q ... <<<"$var"` (PR #218, `4d089c1`); `bash -n` seluruh tes OK; subset T109/T118/T112/
  T104/T33/T15 lulus. Verify penuh (semua 242 baris) dijadwalkan pada rilis v0.76.0.

## Kesenjangan & keputusan owner

- Keputusan owner yang masih terbuka: clear tahap RB1/RB2 dan pembukaan seri Red Bean 2
  (bahan: `reports/RB1_READINESS_V3.md`); issue `owner-decision` #151 dan #142.
- Tidak ada benchmark pihak ketiga independen; kosakata instruksi tertutup (C05) tetap batasan
  yang diwarisi; tidak ada klaim interoperabilitas `RBN3CORE`.
