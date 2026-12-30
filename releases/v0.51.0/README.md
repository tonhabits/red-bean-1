# Red Bean 1 v0.51.0 — Vault Record Relative Path + Test Race Fix (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.51.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.51.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.51.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.50.0 (pelatihan deterministik).

## Yang baru di v0.51.0

- **Perbaikan path relatif `record_vault_facts`** (temuan minor berulang HOME-4/REDB-14): path
  berkas fakta relatif kini dinormalkan terhadap direktori vault (`base_dir / requested`), sama
  seperti `vault facts` dan `vault compact`. `rb1 vault ask vault.idx add "21 31 41" --record rekam.txt`
  dan `rb1 vault record vault.idx rekam.txt jumlahkan "7 8"` kini bekerja dengan cwd = direktori
  vault; path yang keluar vault tetap ditolak; jalur HTTP `record_facts` tidak berubah.
- **Perbaikan flake tes server (OPE-8)**: semua `start_server()` di T53/T61/T62/T64/T75/T79/T80/
  T86/T90/T92/T93 mengosongkan `server.out`/`server.err` sebelum meluncurkan server baru dan
  memeriksa `kill -0 "$SERVER_PID"` di loop tunggu port/health, sehingga tidak lagi membaca
  `LISTENING port=` basi dari server sebelumnya saat host sibuk.
- **Tes baru T97** (`tests/accept/T97.sh`): `vault ask --record` relatif + idempoten, `vault record`
  relatif, path luar vault ditolak, `record_facts` HTTP relatif tetap bekerja.
- **Laporan baru** `reports/RB2_VAULT_RECORD_RELATIVE_V1.md` (T97 + OPE-8).
- Fitur sebelumnya tetap: benchmark lintas sumber v6 997/997 dari 10 sumber (T96), laporan
  kesiapan `reports/RB1_READINESS_V2.md` (v0.48.0), `POST /v1/vault/compact` (T93), `record_facts`
  per permintaan (T92), `rb1 vault ask --record` (T91), `POST /v1/vault/record` 400 untuk isi fakta
  invalid (T90); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T97.
- **Tes penerimaan T07–T97**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=997/997 sources=10 artifact=775546/34603008 checksums=51 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.50.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.51.0: **482.064 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 775.546 B (2,24%) dari plafon 33 MB, sisa 33.827.462 B.

## Batasan

- Path relatif pada perintah vault kini selalu diartikan relatif terhadap direktori vault (bukan
  cwd); path absolut di luar vault tetap ditolak.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan.
