# Red Bean 1 v0.22.0 — CLI Aliases (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.22.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.22.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.22.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.21.0 (pelatihan deterministik);
peningkatan v0.22.0 ada pada antarmuka CLI dan dokumentasi arsitektur.

## Yang baru di v0.22.0

- **Alias CLI** (T66): `rb1 --version` / `-v` mencetak baris versi, `rb1 --help` / `-h` mencetak usage;
  alias hanya berlaku tanpa argumen tambahan (selebihnya tetap perintah asing, exit 1).
- **Dokumen arsitektur** (`docs/research/RB1_ARCHITECTURE_V1.md`): peta komponen, format model,
  21 perintah CLI, 11 path HTTP, dan tabel bukti per komponen.
- Audit kesiapan v0.21.0 (`reports/RB1_READINESS_V1.md` bagian T61–T65).
- Fitur v0.21.0 tetap: `POST /v1/ask`, benchmark 60.994,87 req/s, OpenAPI 11 path.
- **Tes penerimaan T07–T66**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 --version      # -> Red Bean 1 v0.22.0
./build/rb1 --help
./build/rb1 version --json
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.21.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.22.0: **352.832 B** (dari `scripts/report.sh` v0.22.0), 0 peringatan kompilasi.

## Batasan

- Bukan LLM, tanpa bahasa alami bebas; router hanya mengenali kosakata instruksi tertutup
  (plus `--fuzzy`/`--synonyms` opt-in).
- Server tetap single-threaded; angka benchmark adalah pengukuran loopback satu mesin.
