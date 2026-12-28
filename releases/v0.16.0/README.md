# Red Bean 1 v0.16.0 — Keep-Alive Serve (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.16.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.16.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.16.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.15.0 (pelatihan deterministik);
peningkatan v0.16.0 ada pada lapisan HTTP server dan buktinya.

## Yang baru di v0.16.0

- **Keep-alive HTTP/1.1** (T42): `rb1 serve` memakai ulang satu socket untuk banyak request;
  `Connection: close`, HTTP/1.0, dan respons SSE tetap menutup koneksi.
- **Batas koneksi** (T44): `--idle-timeout N` (1–3600 detik, default 30) dan `--max-requests N`
  (1–1.000.000, default 100); nilai di luar rentang ditolak.
- **Benchmark keep-alive** (T43): `GET /v1/version` 2.000 request best of 3 →
  104.926,92 req/s keep-alive vs 40.362,36 req/s koneksi baru (**2,60x**),
  laporan `reports/KEEPALIVE_BENCH_V1.md`.
- **`version --json`** (T41): objek JSON sejajar `GET /v1/version`.
- **Fitur sebelumnya tetap**: `GET /v1/experts` (T39), `inspect`/`rbn --json` (T40),
  `stream --sentence/--json` (T38), HTTP `/v1/version` (T37), image/ask/explain/eval JSON,
  eval opt-in, HTTP explain, image opt-in, batch JSONL, fuzzy/synonyms, desimal.
- **Tes penerimaan T07–T44**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Keluaran versi dalam JSON (sejajar GET /v1/version)
./build/rb1 version --json
# -> {"version":"0.16.0","profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"],"runtime":"C++20 CPU","experts":15}

# Serve dengan keep-alive dan batas koneksi
./build/rb1 serve releases/v0.16.0/rb1-v0.16.0-experts15.rbn --port 8080 --idle-timeout 30 --max-requests 100
curl -sS http://127.0.0.1:8080/v1/version

# Ask JSON
./build/rb1 ask releases/v0.16.0/rb1-v0.16.0-experts15.rbn "jumlahkan" "2 3 9" --json
# -> {"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","sentence":"jumlah 2+3+9 adalah 14","expert":"SUM","result":"14","margin":1,"known":true}
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.15.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.16.0: **315.640 B** (dari `scripts/report.sh` v0.16.0), 0 peringatan kompilasi.

## Batasan

- Bukan LLM, tanpa bahasa alami bebas; router hanya mengenali kosakata instruksi tertutup
  (plus fuzzy/sinonim opt-in).
- Server single-threaded; keep-alive tidak menambah paralelisme, hanya menghapus biaya
  handshake/koneksi per request.
- Angka benchmark adalah pengukuran loopback satu mesin, bukan tolok ukur lintas platform.
