# Red Bean 1 v0.18.0 — Log Rotation + Stats (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.18.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.18.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.18.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.17.0 (pelatihan deterministik);
peningkatan v0.18.0 ada pada operasional server HTTP dan buktinya.

## Yang baru di v0.18.0

- **Rotasi berkas log** (T52): `--log-max-bytes N` (0–1 GiB, default 0 = mati) memutar berkas
  `--log-file` saat mencapai batas, dengan rantai arsip `--log-keep N` (default 3) `PATH.1`…`PATH.N`;
  berlaku untuk `text` dan `json`, dan rotasi dilakukan sebelum menulis baris sehingga baris
  terbaru tidak hilang.
- **Endpoint `GET /v1/stats`** (T53): `uptime_seconds`, `requests_total`, `requests_by_status`,
  `bytes_sent_total`, `keep_alive_connections`.
- **Benchmark endpoint stats** (T54): `/v1/stats` 60.415,02 req/s vs `/v1/version` 59.105,56 req/s
  (1,02x) pada biner dan run yang sama.
- Fitur v0.17.0 tetap: log request terstruktur (T46), `--quiet` (T48), `--log-file` (T49),
  `--log-format text|json` (T51), biaya logging <1% (T50).
- **Tes penerimaan T07–T54**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Serve dengan rotasi log
./build/rb1 serve releases/v0.18.0/rb1-v0.18.0-experts15.rbn --port 8080 \
    --log-file access.log --log-max-bytes 1048576 --log-keep 3

# Statistik server
curl -sS http://127.0.0.1:8080/v1/stats

# Keluaran versi dalam JSON (sejajar GET /v1/version)
./build/rb1 version --json
# -> {"version":"0.18.0","profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"],"runtime":"C++20 CPU","experts":15}
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.17.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.18.0: **330.712 B** (dari `scripts/report.sh` v0.18.0), 0 peringatan kompilasi.

## Batasan

- Bukan LLM, tanpa bahasa alami bebas; router hanya mengenali kosakata instruksi tertutup
  (plus `--fuzzy`/`--synonyms` opt-in).
- Server tetap single-threaded; keep-alive tidak menambah paralelisme.
- Statistik bersifat per-proses, tanpa persistensi maupun endpoint reset.
- Angka benchmark adalah pengukuran loopback satu mesin, bukan tolok ukur lintas platform.
