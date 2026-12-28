# Red Bean 1 v0.20.0 — Serve LUT, Stats Reset, Train JSON (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.20.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.20.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.20.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.19.0 (pelatihan deterministik);
peningkatan v0.20.0 ada pada antarmuka HTTP dan keluaran JSON pelatihan.

## Yang baru di v0.20.0

- **`GET /v1/lut`** (T61): objek yang sama dengan `rb1 lut --json`; mengikuti aturan `--api-key`.
- **`POST /v1/stats/reset`** (T62): mengosongkan counter `GET /v1/stats` dan mengulang `uptime_seconds`.
- **`rb1 train … --json` / `rb1 upgrade … --json`** (T63): `upgrading`, `epochs`, `discovered`,
  `evaluation` (plus `baseline` untuk upgrade), `output`, `features`, `nonzero_weights`.
- Fitur v0.19.0 tetap: keluaran JSON untuk `lut`, `bench`, `fuzz`, `parse`, `core`, `pack`/`unpack`.
- **Tes penerimaan T07–T63**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 serve releases/v0.20.0/rb1-v0.20.0-experts15.rbn --port 8080 &
curl -sS http://127.0.0.1:8080/v1/lut
curl -sS -X POST http://127.0.0.1:8080/v1/stats/reset

./build/rb1 train data/train.txt data/validation.txt /tmp/model.rbn --json
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.19.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.20.0: **344.400 B** (dari `scripts/report.sh` v0.20.0), 0 peringatan kompilasi.

## Batasan

- Bukan LLM, tanpa bahasa alami bebas; router hanya mengenali kosakata instruksi tertutup
  (plus `--fuzzy`/`--synonyms` opt-in).
- Server tetap single-threaded; statistik bersifat per-proses tanpa persistensi.
- Angka benchmark adalah pengukuran loopback satu mesin, bukan tolok ukur lintas platform.
