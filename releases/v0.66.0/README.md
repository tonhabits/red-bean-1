# Red Bean 1 v0.66.0 — Ringkasan audit JSON `BATCH_AUDIT_JSON` (P8) + `rb1 batch --csv --out` (P11) + INSIGHTS siklus 10 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

**Status proprietary (pilot):** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean
(red-bean-1, red-bean-3, red-bean-2..5) menjadi proprietary (pilot mulai sekarang, proprietary
penuh awal Februari 2027). Standar Local Trusted Core (LTC) wajib; freepi dilarang permanen.
Lihat `docs/LTC_REDBEAN.md` di repo.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.66.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.66.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.66.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.65.0 (pelatihan deterministik).

## Yang baru di v0.66.0

- **INSIGHTS P8 diwujudkan — ringkasan audit JSON**: setiap audit `rb1 batch`
  (`--expect`/`--expect-file`, JSONL maupun `--csv`) mencetak
  `BATCH_AUDIT_JSON {"total":N,"cocok":X,"beda":Y}` di stderr bersama baris lama
  `BATCH_AUDIT total=N cocok=X beda=Y`; tanpa audit stderr tetap kosong. Pipeline CI bisa
  membaca ringkasan sebagai JSON tanpa parsing teks.
- **INSIGHTS P11 diwujudkan — `rb1 batch --csv --out <path>`**: menulis CSV RFC 4180 ke berkas
  (stdout kosong, berkas lama ditimpa); `--out` tanpa `--csv` ditolak
  (`--out requires --csv`); path hilang → `Missing out path`; gagal buka →
  `Cannot open out file: <path>`; exit code dan ringkasan audit tetap sama.
- **`docs/INSIGHTS.md` siklus 10**: 2 sumber nyata — The Twelve-Factor App XI (Logs) dan JSON
  Lines; kebutuhan pengguna; status P8 + P11 selesai; kandidat siklus 11 (P9 benchmark v12,
  P13 `rb1 vault ask --from-file`, P14 `rb1 batch --allow-beda N`).
- **Tes baru T112** (`tests/accept/T112.sh`): 9 kelompok skenario — JSON audit
  campuran/cocok/error, CSV + JSON, tanpa audit, `--out` isi sama dengan stdout, `--out` +
  audit, overwrite, galat opsi/path.
- Fitur sebelumnya tetap: `rb1 vault ask --round/--expect` + INSIGHTS siklus 9 (v0.65.0),
  audit HTTP `POST /v1/vault/ask` `round` + `expect` + INSIGHTS siklus 8 (v0.64.0), gate &
  CI LTC profil `red-bean` + status proprietary (v0.63.0), `rb1 batch --csv` + INSIGHTS
  siklus 7 (v0.62.0), audit HTTP `POST /v1/ask` `round` + `expect` + INSIGHTS siklus 6
  (v0.61.0), benchmark lintas sumber v11 1547/1547 dari 15 sumber + INSIGHTS siklus 5
  (v0.60.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T112.
- **Tes penerimaan T07–T112**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=835741/34603008 checksums=66 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.65.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.66.0: **509.208 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 835.741 B (2,42%) dari plafon 33 MB, sisa 33.767.267 B.

## Batasan

- `--out` hanya untuk `--csv`; JSONL tetap ke stdout.
- `BATCH_AUDIT_JSON` hanya muncul saat audit aktif (`--expect`/`--expect-file`).
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 15 sumber ini.
