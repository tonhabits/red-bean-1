# Red Bean 1 v0.31.0 — Vault Serve Record (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.31.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.31.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.31.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.30.0 (pelatihan deterministik);
peningkatan v0.31.0 adalah slice B3 RB2: perekaman otomatis jawaban vault dari `serve`.

## Yang baru di v0.31.0

- **`serve --record-facts`** (T80): `rb1 serve <model.rbn> --vault <vault.idx> --record-facts <facts.txt>`
  merekam otomatis setiap jawaban `POST /v1/vault/ask` yang `known=true` ke berkas fakta (path
  relatif terhadap direktori vault) lewat validasi + tulis atomik yang sama dengan CLI/HTTP record.
  Prompt dengan `instruksi | angka` direkam apa adanya (setelah trim); prompt tanpa `|` direkam
  dengan token instruksi + angka dipisah satu spasi. Jawaban `UNKNOWN` dan fakta non-integer
  (mis. prompt desimal) tidak terekam; kegagalan rekam tidak mengubah jawaban HTTP (tetap 200).
  `--record-facts` tanpa `--vault` ditolak saat start.
- Fitur v0.30.0 tetap: `POST /v1/vault/record` (T79), hardening loop tunggu server 30 dtk,
  `rb1 vault record --batch` (T78), benchmark lintas sumber 447/447 (T77), `rb1 vault record` (T76),
  `POST /v1/vault/ask` (T75), `rb1 vault ask` (T74), benchmark vault (T73), `rb1 vault derive`
  (T72), `rb1 vault add` (T71), `rb1 vault` + `serve --vault` (T69–T70).
- **Tes penerimaan T07–T80**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM 135\n' > vault.idx
./build/rb1 serve base.rbn --port 8080 --vault vault.idx --record-facts facts.txt &
curl -sS -X POST -H 'Content-Type: application/json' \
  --data-binary '{"prompt":"add | 3 4 5 6"}' http://127.0.0.1:8080/v1/vault/ask
cat facts.txt   # add | 3 4 5 6 | 18
./build/rb1 vault derive vault.idx facts.txt data/validation.txt from_serve.rbn SUM --json
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.30.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Format dataset `facts.txt` sama dengan v0.27.0 (`instruksi | angka | hasil`); baris hasil
  ditambahkan oleh `record` (CLI/HTTP) maupun `serve --record-facts`.
- Tanpa `--record-facts`, perilaku `serve` tidak berubah.
- Biner Linux v0.31.0: **446.544 B** (dari `scripts/report.sh` v0.31.0), 0 peringatan kompilasi.

## Batasan

- Perekaman otomatis hanya untuk jawaban vault (`POST /v1/vault/ask`), bukan `POST /v1/ask` atau
  chat completion; fakta non-integer diabaikan; belum ada autentikasi khusus selain `--api-key`
  global server. Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
- Server tetap single-threaded; validasi vault dijalankan per request.
