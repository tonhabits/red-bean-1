# Red Bean 1 v0.41.0 — Vault Compact Out (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.41.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.41.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.41.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.40.0 (pelatihan deterministik);
peningkatan v0.41.0 adalah slice B3 RB2: menulis hasil deduplikasi ke berkas lain.

## Yang baru di v0.41.0

- **`rb1 vault compact <vault.idx> <facts.txt> --out <keluaran.txt> [--json]`** (T89):
  - memvalidasi seluruh baris seperti `compact`/`vault facts`, lalu menulis hasil deduplikasi ke
    `<keluaran.txt>` (relatif terhadap direktori vault dan wajib di dalamnya);
  - berkas sumber **tidak diubah**; berkas keluaran selalu ditulis bila dataset valid (termasuk
    saat `removed=0`, sehingga bisa dipakai sebagai salinan bersih);
  - tulis atomik (`<keluaran>.tmp` → `rename`); dataset tidak valid ditolak tanpa membuat berkas
    keluaran; `--out` di luar direktori vault ditolak; `--check` dan `--out` tidak bisa digabung;
  - keluaran `COMPACT file=<keluaran> source=<sumber> before=N after=M removed=R` atau JSON
    `{"file","before","after","removed","source"}`.
- **Laporan baru**: `reports/RB2_VAULT_COMPACT_OUT_V1.md` (T89) dan
  `reports/RB2_VAULT_COMPACT_CHECK_V1.md` (T88, catatan verifikator HOME-4).
- Fitur v0.40.0 tetap: `vault compact --check` (T88), `vault compact` (T87), `GET /v1/vault/facts`
  (T86), `rb1 vault facts` (T85), audit validasi menyeluruh (T84), benchmark lintas sumber v3
  667/667 (T83), checksum rilis (T82), benchmark v2 557/557 (T81), `serve --record-facts` (T80),
  `POST /v1/vault/record` (T79), dan seluruh fitur sebelumnya.
- **Tes penerimaan T07–T89**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 vault compact vault.idx facts.txt --out clean.txt --json
# {"file":"clean.txt","before":6,"after":4,"removed":2,"source":"facts.txt"}
./build/rb1 vault facts vault.idx clean.txt
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.40.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Format dataset `facts.txt` tidak berubah; `--out` menulis berkas baru di dalam direktori vault.
- Biner Linux v0.41.0: **477.232 B** (dari `scripts/report.sh` v0.41.0), 0 peringatan kompilasi.
- Ukuran artefak B4: 761.397 B (2,20%) dari plafon 33 MB, sisa 33.841.611 B.

## Batasan

- `--out` tidak menimpa berkas sumber secara otomatis; untuk mengganti berkas sumber jalankan
  `compact` tanpa `--out` (atau arahkan `--out` ke berkas sumber).
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
