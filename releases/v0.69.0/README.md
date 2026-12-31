# Red Bean 1 v0.69.0 — `rb1 batch --allow-beda N` (INSIGHTS P14) + INSIGHTS siklus 13 (Research Artifact)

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
| `rb1-v0.69.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.69.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.69.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.68.0 (pelatihan deterministik).

## Yang baru di v0.69.0

- **INSIGHTS P14 diwujudkan — `rb1 batch --allow-beda N`**: dengan `--expect`/`--expect-file`,
  audit batch keluar 0 bila `beda <= N` dan 1 bila `beda > N` (default N=0 mempertahankan
  perilaku lama); baris `BATCH_AUDIT` dan `BATCH_AUDIT_JSON` serta keluaran JSONL/CSV tidak
  berubah; berlaku untuk JSONL, `--csv`, `--csv --out`, dan stdin; flag terakhir menang.
  Tanpa audit ditolak (`--allow-beda requires --expect or --expect-file`); nilai invalid →
  `Missing allow-beda value`, `Invalid integer: …`, `Invalid allow-beda (0..1000000)`.
- **`docs/INSIGHTS.md` siklus 13**: 2 sumber nyata — ESLint CLI `--max-warnings` dan GitLab
  CI/CD `allow_failure:exit_codes`; status P14 selesai; kandidat siklus 14 (P15
  `rb1 batch --from-file <path>`, P16 B2 gelombang 13).
- **Tes baru T115** (`tests/accept/T115.sh`): 12 kelompok skenario — default/0/1/2, ambang di
  bawah/sama dengan jumlah beda, semua cocok, UNKNOWN, `--csv`, `--csv --out`, stdin, tanpa
  audit, nilai invalid, flag terakhir menang, opsi asing + usage.
- Fitur sebelumnya tetap: `rb1 vault ask --from-file <path>` + INSIGHTS siklus 12 (v0.68.0),
  benchmark lintas sumber v12 1657/1657 dari 16 sumber + dataset luas hutan World Bank
  `AG.LND.FRST.K2` + INSIGHTS siklus 11 (v0.67.0), ringkasan audit JSON `BATCH_AUDIT_JSON` +
  `rb1 batch --csv --out` + INSIGHTS siklus 10 (v0.66.0), `rb1 vault ask --round/--expect` +
  INSIGHTS siklus 9 (v0.65.0), audit HTTP `POST /v1/vault/ask` `round` + `expect` + INSIGHTS
  siklus 8 (v0.64.0), gate & CI LTC profil `red-bean` + status proprietary (v0.63.0);
  OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T115.
- **Tes penerimaan T07–T115**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1657/1657 sources=16 artifact=843785/34603008 checksums=69 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.68.0.
