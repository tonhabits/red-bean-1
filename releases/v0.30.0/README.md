# Red Bean 1 v0.30.0 — Vault Record HTTP (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.30.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.30.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.30.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.29.0 (pelatihan deterministik);
peningkatan v0.30.0 adalah slice B3 RB2: endpoint tulis HTTP untuk perekaman fakta.

## Yang baru di v0.30.0

- **`POST /v1/vault/record`** (T79): body
  `{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"}, …]}`.
  Semua fakta divalidasi lebih dulu lewat `record_vault_facts` (instruksi dikenal, integer, tidak
  konflik/duplikat); **satu gagal → seluruh batch ditolak** dan berkas tidak berubah. `facts_file`
  relatif terhadap direktori vault; path di luar direktori vault ditolak. Respons 200
  `{"file","count","facts":[{instruction,numbers,expert,result,source,file,appended}]}`; tanpa
  `--vault` 404, body invalid/instruksi asing/konflik/di luar vault 400, vault rusak 500.
- OpenAPI 14 path (`/v1/vault/record` ditambahkan).
- **Hardening tes**: semua loop tunggu kesiapan server di `tests/accept/*.sh` dinaikkan ke
  300×0,1 dtk (30 dtk) untuk menghilangkan flake T75 "server tidak siap" di host ber-load tinggi.
- Fitur v0.29.0 tetap: `rb1 vault record --batch` (T78), benchmark lintas sumber 447/447 (T77),
  `rb1 vault record` (T76), `POST /v1/vault/ask` (T75), `rb1 vault ask` (T74), benchmark vault (T73),
  `rb1 vault derive` (T72), `rb1 vault add` (T71), `rb1 vault` + `serve --vault` (T69–T70).
- **Tes penerimaan T07–T79**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM 135\n' > vault.idx
./build/rb1 serve base.rbn --port 8080 --vault vault.idx &
curl -sS -X POST -H 'Content-Type: application/json' \
  --data-binary '{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"3 4 5 6"}]}' \
  http://127.0.0.1:8080/v1/vault/record
./build/rb1 vault derive vault.idx facts.txt data/validation.txt from_http.rbn SUM --json
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.29.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Format dataset `facts.txt` sama dengan v0.27.0 (`instruksi | angka | hasil`); baris hasil
  ditambahkan oleh `record` (CLI atau HTTP).
- Biner Linux v0.30.0: **442.360 B** (dari `scripts/report.sh` v0.30.0), 0 peringatan kompilasi.

## Batasan

- Endpoint tulis `POST /v1/vault/record` belum punya autentikasi khusus selain `--api-key` global
  server; belum ada perekaman otomatis dari jawaban `serve`. Benchmark lintas sumber tetap
  aritmetika deterministik atas dataset yang disertakan.
- Server tetap single-threaded; validasi vault dijalankan per request.
