# Red Bean 1 v0.40.0 — Vault Compact Check (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.40.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.40.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.40.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.39.0 (pelatihan deterministik);
peningkatan v0.40.0 adalah slice B3 RB2: mode periksa untuk `rb1 vault compact`.

## Yang baru di v0.40.0

- **`rb1 vault compact <vault.idx> <facts.txt> --check [--json]`** (T88): mode periksa — melaporkan
  jumlah duplikat tanpa menulis berkas: teks `CHECK file=… before=… after=… removed=…` atau JSON
  `{"file","before","after","removed","check":true}`. Validasi dataset tetap dijalankan (dataset
  tidak valid ditolak tanpa menulis); urutan opsi `--check --json` bebas; tanpa `--check` perilaku
  `compact` tidak berubah.
- Laporan `reports/RB2_VAULT_COMPACT_V1.md` diperluas dengan bagian T88.
- Fitur v0.39.0 tetap: `rb1 vault compact` (T87), `GET /v1/vault/facts` (T86), `rb1 vault facts`
  (T85), audit validasi menyeluruh (T84), dataset harapan hidup + benchmark lintas sumber v3
  667/667 (T83), checksum rilis (T82), benchmark v2 557/557 (T81), `serve --record-facts` (T80),
  `POST /v1/vault/record` (T79), dan seluruh fitur sebelumnya.
- **Tes penerimaan T07–T88**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 vault compact vault.idx facts.txt --check --json
# {"file":"facts.txt","before":4,"after":2,"removed":2,"check":true}
./build/rb1 vault compact vault.idx facts.txt --json
# {"file":"facts.txt","before":4,"after":2,"removed":2}
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.39.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Format dataset `facts.txt` tidak berubah; `--check` tidak menulis berkas apa pun.
- Biner Linux v0.40.0: **477.544 B** (dari `scripts/report.sh` v0.40.0), 0 peringatan kompilasi.
- Ukuran artefak B4: 759.545 B (2,20%) dari plafon 33 MB, sisa 33.843.463 B.

## Batasan

- `--check` hanya menghitung duplikat dan memvalidasi; tidak memperbaiki dataset. Untuk menulis
  hasil deduplikasi jalankan tanpa `--check`.
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
