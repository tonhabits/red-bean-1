# Red Bean 1 v0.45.0 — Vault Ask Record HTTP (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.45.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.45.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.45.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.44.0 (pelatihan deterministik).

## Yang baru di v0.45.0

- **`record_facts` per permintaan pada `POST /v1/vault/ask`** (RB2 slice B3, T92): field opsional
  `"record_facts":"facts.txt"` merekam jawaban `known` ke berkas fakta di dalam direktori vault
  dengan validasi + tulis atomik yang sama seperti `vault record`/`serve --record-facts`. Bila
  diberikan, nilainya menimpa `--record-facts` global untuk permintaan itu; tanpa field tersebut
  perilaku global tetap. `UNKNOWN` tidak merekam dan tidak membuat berkas; kegagalan rekam (mis.
  path di luar vault) tidak mengubah jawaban (paritas T80); tanpa `--vault` tetap 404.
- **Laporan baru** `reports/RB2_VAULT_ASK_RECORD_HTTP_V1.md` (T92) + tes `tests/accept/T92.sh`.
- Fitur v0.44.0 tetap: `rb1 vault ask … --record <facts.txt>` (T91), `POST /v1/vault/record` 400
  untuk isi fakta invalid (T90); model card `Benchmark Version` = `verify.sh` T07–T92.
- Fitur sebelumnya tetap: `vault compact --out`/`--check`/`compact`, `vault facts` + HTTP,
  `vault record`/`--batch`/HTTP, `serve --record-facts`, audit validasi, benchmark lintas sumber
  v3 667/667, checksum rilis, dan seluruh fitur RB1/RB2 sebelumnya.
- **Tes penerimaan T07–T92**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=667/667 sources=7 artifact=768302/34603008 checksums=45 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.44.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.45.0: **482.160 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 768.302 B (2,22%) dari plafon 33 MB, sisa 33.834.706 B.

## Batasan

- Perekaman `record_facts` hanya untuk jawaban integer (`decimals 0`), sama dengan `vault record`;
  kegagalan rekam tidak mengubah jawaban yang dikembalikan.
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
