# Red Bean 1 v0.46.0 — Vault Compact HTTP (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.46.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.46.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.46.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.45.0 (pelatihan deterministik).

## Yang baru di v0.46.0

- **`POST /v1/vault/compact`** (RB2 slice B3, T93): deduplikasi dataset fakta lewat HTTP dengan
  perilaku yang sama persis dengan `rb1 vault compact` (T87–T89). Body
  `{"file":"facts.txt","check":false,"out":"…"}`: `check:true` hanya melaporkan duplikat tanpa
  menulis; `out` menulis hasil ke berkas lain di dalam direktori vault tanpa mengubah sumber;
  `check`+`out` ditolak 400. Respons 200 JSON `{file,before,after,removed[,source][,check]}`.
  Berkas tidak ada → 404; dataset invalid/instruksi asing/konflik/path di luar vault → 400 tanpa
  mengubah berkas; tanpa `--vault` → 404; kegagalan tulis → 500.
- **OpenAPI**: path `/v1/vault/compact` ditambahkan → `OPENAPI_OK paths=16 version=0.46.0`.
- **Laporan baru** `reports/RB2_VAULT_COMPACT_HTTP_V1.md` (T93) + tes `tests/accept/T93.sh`.
- Fitur v0.45.0 tetap: `record_facts` per permintaan di `POST /v1/vault/ask` (T92),
  `rb1 vault ask … --record` (T91), `POST /v1/vault/record` 400 untuk isi fakta invalid (T90);
  model card `Benchmark Version` = `verify.sh` T07–T93.
- Fitur sebelumnya tetap: `vault compact --out`/`--check`/`compact`, `vault facts` + HTTP,
  `vault record`/`--batch`/HTTP, `serve --record-facts`, audit validasi, benchmark lintas sumber
  v3 667/667, checksum rilis, dan seluruh fitur RB1/RB2 sebelumnya.
- **Tes penerimaan T07–T93**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=667/667 sources=7 artifact=770796/34603008 checksums=46 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.45.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.46.0: **482.064 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 770.796 B (2,23%) dari plafon 33 MB, sisa 33.832.212 B.

## Batasan

- Endpoint compact tidak membuat berkas baru untuk sumber yang tidak ada (404) dan menolak `out`
  di luar direktori vault; sama seperti CLI.
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
