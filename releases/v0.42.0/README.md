# Red Bean 1 v0.42.0 — Monthly Validation Checkpoint (RB2) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.42.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.42.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.42.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.41.0 (pelatihan deterministik);
peningkatan v0.42.0 adalah checkpoint validasi akhir bulan.

## Yang baru di v0.42.0

- **Checkpoint validasi akhir bulan** `reports/RB2_MONTHLY_CHECKPOINT_2026_12_30.md`: bukti diukur
  ulang dari repo dan biner yang dibangun dari source:
  - tes penerimaan `verify.sh` → T07–T89 LULUS, `ctest` 1/1, 0 peringatan kompilasi;
  - benchmark lintas sumber v3 → **667/667** dari 7 sumber data nyata (v1 447/447, v2 557/557);
  - ukuran artefak B4 → **761.397 B** dari plafon 34.603.008 B (2,20%), sisa 33.841.611 B;
  - checksum semua direktori rilis OK (42 direktori), OpenAPI 15 path;
  - biner Linux Release 477.232 B (`rb1 version` → v0.42.0), model byte-identik v0.2.0–v0.41.0;
  - 0 proses `rb1 serve` tertinggal; verifikasi silang HOME-4/REDB-14 v0.41.0 tanpa temuan, OPE-7 ditutup.
- Rangkuman cakupan fitur RB2 Desember: B1 vault relatif, B2 benchmark lintas sumber, B3 penguatan
  data (add, derive, ask, ask HTTP, record, record batch, record HTTP, serve record, facts,
  facts HTTP, compact, --check, --out), B4 ukuran artefak, integritas rilis + CI.
- Fitur v0.41.0 tetap: `vault compact --out` (T89), `--check` (T88), `compact` (T87),
  `GET /v1/vault/facts` (T86), `rb1 vault facts` (T85), audit validasi (T84), benchmark v3
  667/667 (T83), checksum rilis (T82), dan seluruh fitur sebelumnya.
- **Tes penerimaan T07–T89**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=667/667 sources=7 artifact=761397/34603008 checksums=42 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.41.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Tidak ada perubahan kode C++; biner Linux v0.42.0 tetap **477.232 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 761.397 B (2,20%) dari plafon 33 MB, sisa 33.841.611 B.

## Batasan

- Checkpoint ini merangkum bukti lokal + aset rilis; tidak menambah fitur baru. Audit memerlukan
  biner hasil build (`build/rb1` atau `RB1=…`).
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
