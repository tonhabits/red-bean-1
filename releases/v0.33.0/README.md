# Red Bean 1 v0.33.0 — Artifact Size Evaluation (RB2 B4) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.33.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.33.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.33.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.32.0 (pelatihan deterministik);
peningkatan v0.33.0 adalah slice B4 RB2: pembuktian plafon ukuran artefak 33 MB.

## Yang baru di v0.33.0

- **Evaluasi ukuran artefak** (T82): `scripts/benchmark_artifact_size.sh` mengukur langsung dari
  berkas — biner Linux `rb1`, model 15 expert (`.rbn` + `.rbn1`), data (alias, sinonim, 5 dataset
  World Bank), source (`src/main.cpp` + `CMakeLists.txt`), dan vault contoh (BASE + turunan + LINK
  + fakta) — terhadap plafon **33 MB = 34.603.008 byte**.
  Hasil: **710.423 B (2,05%)**, sisa ruang 33.892.076 B; rincian di `reports/RB2_ARTIFACT_SIZE_V1.md`.
  Skrip mencetak `RB2_ARTIFACT_SIZE_OK total=<byte> budget=<byte> pct=<x>` dan **exit 1** bila total
  melewati plafon (plafon dapat ditimpa lewat `BUDGET_BYTES` untuk uji).
- Fitur v0.32.0 tetap: dataset rural `SP.RUR.TOTL` + benchmark lintas sumber v2 557/557 (T81),
  benchmark v1 447/447 (T77), `serve --record-facts` (T80), `POST /v1/vault/record` (T79),
  `rb1 vault record --batch` (T78), dan seluruh fitur vault/CLI/HTTP sebelumnya.
- **Tes penerimaan T07–T82**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

RB1=build/rb1 bash scripts/benchmark_artifact_size.sh
# RB2_ARTIFACT_SIZE_OK total=710423 budget=34603008 pct=205
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.32.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Tidak ada perubahan kode C++; biner Linux v0.33.0 tetap **446.544 B** (0 peringatan kompilasi).

## Batasan

- Pengukuran hanya atas berkas yang disertakan di repo/rilis (biner Linux, model, data, source,
  vault contoh); biner Windows tidak diukur di skrip ini (dibangun terpisah oleh CI).
- Evaluasi ukuran bukan klaim performa atau generalisasi; benchmark tetap aritmetika deterministik
  atas dataset yang disertakan.
