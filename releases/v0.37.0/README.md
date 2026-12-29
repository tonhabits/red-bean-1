# Red Bean 1 v0.37.0 — Vault Facts (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.37.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.37.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.37.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.36.0 (pelatihan deterministik);
peningkatan v0.37.0 adalah slice B3 RB2: validasi dataset fakta terhadap jawaban vault.

## Yang baru di v0.37.0

- **`rb1 vault facts <vault.idx> <facts.txt> [--json]`** (T85): memvalidasi dataset
  `instruksi | angka | hasil` terhadap jawaban vault sebelum dipakai `vault derive`:
  - setiap baris diberi status `OK`, `CONFLICT` (hasil berbeda), `UNKNOWN` (instruksi asing),
    atau `INVALID` (format salah/angka non-integer);
  - mode teks: `FACT <instruksi> | <angka> | <hasil> RESULT=<hasil> EXPERT=<expert> STATUS=<status>`
    lalu `FACTS total=N valid=V invalid=I`; mode `--json`: `{"file","total","valid","invalid","facts":[…]}`;
  - exit 1 bila ada baris yang tidak valid; path relatif diresolusi terhadap direktori vault dan
    wajib berada di dalamnya.
- **Ukuran artefak B4 diperbarui** karena kode baru: total **732.745 B (2,12%)** dari 33 MB,
  sisa **33.870.263 B**; biner Linux **459.808 B** (0 peringatan kompilasi).
- Perbaikan model card: label bullet kapabilitas v0.36.0 dan v0.37.0 dirapikan (nama fitur sesuai
  isinya); `SHA256SUMS` v0.36.0 diperbarui dan aset GitHub Release v0.36.0 disinkronkan.
- Fitur v0.36.0 tetap: audit validasi menyeluruh (T84), dataset harapan hidup 1 desimal +
  benchmark lintas sumber v3 667/667 (T83), checksum rilis (T82), benchmark v2 557/557 (T81),
  `serve --record-facts` (T80), `POST /v1/vault/record` (T79), dan seluruh fitur sebelumnya.
- **Tes penerimaan T07–T85**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

printf 'add | 21 31 41 | 93\njumlahkan | 7 8 | 15\n' > facts.txt
./build/rb1 vault facts vault.idx facts.txt --json
# {"file":"facts.txt","total":2,"valid":2,"invalid":0,"facts":[…]}
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.36.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Format dataset `facts.txt` sama dengan v0.27.0 (`instruksi | angka | hasil`).
- Biner Linux v0.37.0: **459.808 B** (dari `scripts/report.sh` v0.37.0), 0 peringatan kompilasi.

## Batasan

- `vault facts` hanya membaca dan memvalidasi; tidak mengubah dataset atau vault. Validasi memakai
  jawaban vault apa adanya (tanpa `--fuzzy`/`--synonyms`/`--decimals`).
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
