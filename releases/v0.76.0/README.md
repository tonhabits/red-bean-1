# Red Bean 1 v0.76.0 — P21: perbaikan OPE-10 (here-string tests/accept) + OPE-9 (aset v0.1.0) + validasi berkala + INSIGHTS siklus 20 (Research Artifact)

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
| `rb1-v0.76.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.76.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.76.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.75.0 (pelatihan deterministik).

## Yang baru di v0.76.0

- **OPE-10 diperbaiki — here-string di 47 berkas tes**: 242 baris `echo "$var" | grep -q ...`
  di `tests/accept/*.sh` diganti `grep -q ... <<<"$var"` (325 here-string di 79 berkas) untuk
  menutup kelas flake SIGPIPE dengan `set -o pipefail` (T109 dkk; PR #218). `bash -n` seluruh
  tes OK; subset T109/T118/T112/T104/T33/T15 lulus; verify penuh T07–T120 lulus di rilis ini.
- **OPE-9 selesai — aset historis v0.1.0 selaras tag**: `README.md` diunggah dari
  `releases/v0.1.0/README.md` tag; `RB1_MODEL_CARD.md`, `RB1_REPORT.md`, `SHA256SUMS` (format
  `*nama`) diambil dari tag; unduhan segar `sha256sum -c SHA256SUMS` → 5/5 OK; total aset
  v0.1.0 kini 9 (PR #219).
- **Laporan validasi berkala**: `reports/RB1_PERIODIC_VALIDATION_2026_12_31.md` — bukti
  terverifikasi v0.75.0 (T07–T120, 1987/1987 dari 19 sumber, artefak 851.492 B / 2,46%, 75
  rilis terchecksum, OpenAPI 16 path, biner Linux/Windows + smoke arsip, verifikasi silang
  HOME-4), status OPE-9/OPE-10, kesenjangan, keputusan owner.
- **`docs/INSIGHTS.md` siklus 20**: 2 sumber nyata — GitHub Docs "About releases" dan GNU
  Coreutils manual "sha2 utilities" (`sha256sum -c`); status P21 selesai; kandidat siklus 21
  (P22 B2 gelombang 16, P23 Sprint 1 CSTLR-CPM).
- Rilis docs/hygiene: tidak ada perubahan kode; model byte-identik v0.2.0–v0.75.0; audit
  validasi v15 (`RB2_AUDIT_OK cross=1987/1987 sources=19 artifact=851492/34603008
  checksums=76 openapi=ok ctest=ok`).
- Fitur sebelumnya tetap: benchmark lintas sumber v15 19 sumber 1987/1987 + dataset
  pertumbuhan PDB World Bank `NY.GDP.MKTP.KD.ZG` + INSIGHTS siklus 19 (v0.75.0), dossier
  kesiapan RB1/RB2 v3 + INSIGHTS siklus 18 (v0.74.0), benchmark lintas sumber v14 18 sumber
  1877/1877 + dataset belanja kesehatan World Bank `SH.XPD.CHEX.GD.ZS` + INSIGHTS siklus 17
  (v0.73.0), `rb1 vault record --from-file <path>` + INSIGHTS siklus 16 (v0.72.0); OpenAPI
  16 path; model card `Benchmark Version` = `verify.sh` T07–T120.
- **Tes penerimaan T07–T120**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1987/1987 sources=19 artifact=851492/34603008 checksums=76 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.75.0.
