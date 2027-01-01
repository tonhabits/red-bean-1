# Red Bean 1 v0.79.0 — P25: hardening verify.sh (TMPDIR otomatis) + INSIGHTS siklus 23 (Research Artifact)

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
| `rb1-v0.79.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.79.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.79.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.78.0 (pelatihan deterministik).

## Yang baru di v0.79.0

- **Hardening `scripts/verify.sh` (TMPDIR otomatis)**: bila `TMPDIR` kosong dan `/tmp` bebas
  < 1 GiB (tmpfs sempit di device), `verify.sh` otomatis memakai `.rb1-verify-tmp` di direktori
  induk repo, mencetak `TMPDIR=... (bebas /tmp N KB < 1048576 KB)`, dan membersihkannya lewat
  trap EXIT; `TMPDIR` yang sudah diset atau `/tmp` lega (≥ 1 GiB, mis. runner CI) tidak berubah
  (PR #230, commit 111d360; blok TMPDIR dipindah setelah `flock` untuk menutup balapan dua run
  bersamaan — OPE-11). Menutup timeout verifikasi akibat `/tmp` 86% (v0.76.0).
- **`docs/INSIGHTS.md` siklus 23**: 4 sumber nyata — GNU Coreutils "mktemp: Create temporary
  file or directory" (`mktemp` mengelola berkas/direktori sementara; contoh resmi memakai
  `TMPDIR`), Linux kernel "Tmpfs" (berkas di memori virtual, hilang saat unmount, tampil sebagai
  Shmem), Python `tempfile` (antarmuka sementara portabel), POSIX.1-2024 Environment Variables
  (`TMPDIR` variabel lingkungan standar); status P25 selesai; kandidat siklus 24 (P26 B2
  gelombang 18, P27 Sprint 2 CSTLR-CPM CSP/CFG, P28 ringkasan JSON verify.sh).
- **Rilis docs**: tidak ada perubahan kode C++ (hanya `scripts/verify.sh` + dokumen); model
  byte-identik v0.2.0–v0.78.0; biner Linux 513.232 B; artefak B4 854.653 B (2,47%, 20 dataset
  World Bank); audit validasi v17 (`RB2_AUDIT_OK cross=2207/2207 sources=21
  artifact=854653/34603008 checksums=79 openapi=ok ctest=ok`); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T122.
- Fitur sebelumnya tetap: dataset penggunaan energi World Bank `EG.USE.PCAP.KG.OE` + lintas
  sumber v17 2207/2207 (v0.78.0), dataset langganan seluler + lintas sumber v16 2097/2097
  (v0.77.0), perbaikan OPE-10 here-string 47 berkas tes + OPE-9 aset v0.1.0 + laporan validasi
  berkala (v0.76.0), benchmark lintas sumber v15 19 sumber 1987/1987 + dataset pertumbuhan PDB
  `NY.GDP.MKTP.KD.ZG` (v0.75.0), dossier kesiapan RB1/RB2 v3 (v0.74.0).
- **Tes penerimaan T07–T122**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=2207/2207 sources=21 artifact=854653/34603008 checksums=79 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.78.0.
