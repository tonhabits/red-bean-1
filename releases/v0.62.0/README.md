# Red Bean 1 v0.62.0 — `rb1 batch --csv` (INSIGHTS P7) + INSIGHTS siklus 7 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.62.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.62.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.62.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.61.0 (pelatihan deterministik).

## Yang baru di v0.62.0

- **INSIGHTS P7 diwujudkan — `rb1 batch <model> --csv`**: keluaran CSV RFC 4180 berheader
  `instruksi,angka,harapan,hasil,status`. Tanpa audit: status `OK`/`UNKNOWN`. Dengan
  `--expect`/`--expect-file`: status `COCOK`/`BEDA` (UNKNOWN dihitung beda, hasil kosong).
  Baris invalid → status `ERROR: <pesan>` dan tetap dihitung beda. Field dengan koma, kutip,
  atau baris baru dikutip dan kutip di dalamnya digandakan (`""`). Ringkasan
  `BATCH_AUDIT total=N cocok=X beda=Y` tetap di stderr dan exit code 0/1 sama seperti JSONL.
  Kompatibel `--decimals`, `--round`, `--fuzzy`, `--synonyms`.
- **`docs/INSIGHTS.md` siklus 7**: 2 sumber nyata — RFC 4180 (format CSV) dan OWASP CSV
  Injection (risiko formula spreadsheet); kebutuhan pengguna; status P7 selesai; kandidat
  siklus 8 (P8 ringkasan audit JSON, P9 benchmark v12, P10 `round`/`expect` di
  `/v1/vault/ask`, P11 `--csv --out`).
- **Tes baru T108** (`tests/accept/T108.sh`): 9 kelompok skenario — CSV biasa, audit campuran,
  `--expect-file`, normalisasi harapan (`15.0`/`+015`/`15`), `--decimals 1 --round half-even`
  vs default half-up, UNKNOWN + expect, baris error, quoting RFC 4180 (diparse ulang dengan
  modul `csv` Python), opsi asing ditolak.
- Fitur sebelumnya tetap: audit HTTP `POST /v1/ask` `round` + `expect` + INSIGHTS siklus 6
  (v0.61.0), benchmark lintas sumber v11 1547/1547 dari 15 sumber + INSIGHTS siklus 5 (v0.60.0),
  `rb1 batch --expect` / `--expect-file` + `--round` di batch (v0.59.0), `rb1 ask --round`
  (v0.58.0), `rb1 ask --from-file` (v0.57.0), audit hasil `rb1 ask --expect` + smoke test rilis
  dari arsip (v0.56.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T108.
- **Tes penerimaan T07–T108**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=825388/34603008 checksums=62 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.61.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.62.0: **504.704 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 825.388 B (2,39%) dari plafon 33 MB, sisa 33.777.620 B.

## Batasan

- `--csv` hanya untuk `rb1 batch`; `--json` tidak berlaku di mode CSV (JSONL tetap default).
- CSV tidak menetralkan formula spreadsheet untuk instruksi yang diketik pemanggil sendiri
  (lihat OWASP CSV Injection di `docs/INSIGHTS.md` siklus 7); angka tetap numerik.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 15 sumber ini.
