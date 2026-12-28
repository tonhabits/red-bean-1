# Red Bean 1 v0.19.0 — JSON CLI Outputs (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.19.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.19.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.19.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.18.0 (pelatihan deterministik);
peningkatan v0.19.0 ada pada keluaran JSON antarmuka CLI dan buktinya.

## Yang baru di v0.19.0

- **`rb1 lut <model> --json`** (T55): `features`, `states`, `known`, `unknown`, `per_expert`, `table_bytes`, `lut6_table`, `equivalent`.
- **`rb1 bench <model> [iterations] --json`** (T56): `uses_popcount`, `queries`, `iterations`, `instr_*_ns`, `instr_speedup`, `core_*_ns`, `core_speedup`, `scores_identical`, `predictions_identical`.
- **`rb1 fuzz <file> --json`** (T57): `ok`, `mutations`, `accepted`, `rejected`.
- **`rb1 parse <dataset> --json`** (T58): JSONL per record dengan `record`, `tokens`, `image`, `values`, `rows`, `expected`, `label`.
- **`rb1 core <EXPERT> <numbers> --json`** (T59): `expert`, `result` (string), `decimals`.
- **`rb1 pack`/`unpack --json`** (T60): `packed`/`unpacked`, `profile`, `bytes`.
- Semua mode teks sebelumnya tidak berubah; opsi asing tetap ditolak.
- **Tes penerimaan T07–T60**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 lut releases/v0.19.0/rb1-v0.19.0-experts15.rbn --json
./build/rb1 bench releases/v0.19.0/rb1-v0.19.0-experts15.rbn 1000 --json
./build/rb1 core SUM "2 3 9" --json
./build/rb1 version --json
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.18.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.19.0: **339.320 B** (dari `scripts/report.sh` v0.19.0), 0 peringatan kompilasi.

## Batasan

- Bukan LLM, tanpa bahasa alami bebas; router hanya mengenali kosakata instruksi tertutup
  (plus `--fuzzy`/`--synonyms` opt-in).
- Server tetap single-threaded; keep-alive tidak menambah paralelisme.
- Angka benchmark adalah pengukuran loopback satu mesin, bukan tolok ukur lintas platform.
