# Red Bean 1 v0.38.0 — Vault Facts HTTP (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.38.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.38.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.38.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.37.0 (pelatihan deterministik);
peningkatan v0.38.0 adalah slice B3 RB2: validasi dataset fakta lewat HTTP.

## Yang baru di v0.38.0

- **`GET /v1/vault/facts?file=<facts.txt>`** (T86): mengembalikan JSON yang sama dengan
  `rb1 vault facts --json` — `{"file","total","valid","invalid","facts":[{instruction,numbers,
  expected,result,expert,status}]}` dengan status per baris `OK`/`CONFLICT`/`UNKNOWN`/`INVALID`.
  Tanpa `--vault` 404, tanpa parameter `file` 400, berkas tidak ada 404, berkas di luar direktori
  vault 400, vault rusak 500; konflik/UNKNOWN/INVALID tetap 200 dengan status per baris.
- OpenAPI **15 path** (`/v1/vault/facts` ditambahkan).
- Laporan `reports/RB2_VAULT_FACTS_V1.md` (T85 CLI + T86 HTTP); refaktor kecil `vault_facts_json` +
  `vault_facts_file_name` dipakai bersama CLI dan HTTP; T84 memakai regex `paths=[0-9]+` untuk
  asersi drift OpenAPI.
- Fitur v0.37.0 tetap: `rb1 vault facts` (T85), audit validasi menyeluruh (T84), dataset harapan
  hidup 1 desimal + benchmark lintas sumber v3 667/667 (T83), checksum rilis (T82), benchmark v2
  557/557 (T81), `serve --record-facts` (T80), `POST /v1/vault/record` (T79), dan seluruh fitur
  sebelumnya.
- **Tes penerimaan T07–T86**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 serve base.rbn --port 8080 --vault vault.idx &
curl -sS 'http://127.0.0.1:8080/v1/vault/facts?file=facts.txt'
# {"file":"facts.txt","total":3,"valid":3,"invalid":0,"facts":[…]}
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.37.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.38.0: **464.664 B** (dari `scripts/report.sh` v0.38.0), 0 peringatan kompilasi.
- Ukuran artefak B4: 739.439 B (2,14%) dari plafon 33 MB, sisa 33.863.569 B.

## Batasan

- `GET /v1/vault/facts` hanya membaca dan memvalidasi (tanpa `--fuzzy`/`--synonyms`/`--decimals`);
  parameter `file` tidak di-URL-decode (nama berkas sederhana tanpa spasi).
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
