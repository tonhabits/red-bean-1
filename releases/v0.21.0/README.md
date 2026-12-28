# Red Bean 1 v0.21.0 — Ask Endpoint (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.21.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.21.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.21.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.20.0 (pelatihan deterministik);
peningkatan v0.21.0 ada pada endpoint HTTP jawaban langsung dan buktinya.

## Yang baru di v0.21.0

- **`POST /v1/ask`** (T64): `{"prompt":"<instruksi> | <angka…>", "fuzzy", "synonyms", "decimals"}` →
  objek yang sama dengan `rb1 ask --json` (`answer`, `sentence`, `expert`, `result`, `margin`, `known`);
  validasi 400 untuk prompt hilang/tanpa angka dan `decimals` di luar 0..6.
- **Benchmark `POST /v1/ask`** (T65): 60.994,87 req/s, 0,0164 ms/request (2.000 request, best of 3, keep-alive).
- **Kontrak OpenAPI** kini mencantumkan `/v1/stats`, `/v1/stats/reset`, `/v1/lut`, dan `/v1/ask` (11 path).
- Fitur v0.20.0 tetap: `GET /v1/lut`, `POST /v1/stats/reset`, `train`/`upgrade --json`.
- **Tes penerimaan T07–T64**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 serve releases/v0.21.0/rb1-v0.21.0-experts15.rbn --port 8080 &
curl -sS -X POST http://127.0.0.1:8080/v1/ask \
    -d '{"prompt":"jumlahkan | 2 3 9"}'
# -> {"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","sentence":"jumlah 2+3+9 adalah 14","expert":"SUM","result":"14","margin":1,"known":true}
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.20.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.21.0: **348.736 B** (dari `scripts/report.sh` v0.21.0), 0 peringatan kompilasi.

## Batasan

- Bukan LLM, tanpa bahasa alami bebas; router hanya mengenali kosakata instruksi tertutup
  (plus `--fuzzy`/`--synonyms` opt-in).
- Server tetap single-threaded; angka benchmark adalah pengukuran loopback satu mesin.
