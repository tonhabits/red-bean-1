# Red Bean 1 v0.61.0 — Audit HTTP `POST /v1/ask` (`round` + `expect`) + INSIGHTS siklus 6 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.61.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.61.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.61.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.60.0 (pelatihan deterministik).

## Yang baru di v0.61.0

- **INSIGHTS P6 diwujudkan — audit HTTP `POST /v1/ask`**: body menerima field opsional `round`
  (`half-up|half-even|trunc`, default `half-up`) dan `expect` (angka). Respons JSON menambah
  `expect` (string) dan `match` (boolean); `UNKNOWN` + `expect` → `known:false`, `match:false`;
  angka harapan dibandingkan numerik ter-normalisasi (`15.0` = `15`, `-1.20` = `-1.2`); nilai
  `round`/`expect` invalid → **400**. Paritas penuh dengan `rb1 ask --round/--expect` dan
  `rb1 batch --expect`.
- **OpenAPI diperbarui**: `/v1/ask` request properties `round` (enum + default) dan `expect`
  (number), response properties `expect` + `match`; versi 0.61.0; path tetap **16**.
- **`docs/INSIGHTS.md` siklus 6**: 3 sumber nyata (IEEE Std 754-2019 — mode pembulatan
  `roundTiesToEven`/`roundTiesToAway`/`roundTowardZero`; OpenAPI Specification v3.1.0; RFC 9457
  Problem Details for HTTP APIs), kebutuhan pengguna, status P6 selesai, kandidat siklus 7
  (P7 `rb1 batch --csv`, P8 ringkasan audit JSON, P9 benchmark v12, P10 `round`/`expect` di
  `/v1/vault/ask`).
- **Tes baru T107** (`tests/accept/T107.sh`, server start/stop bersih): default tanpa
  `expect`/`match`, `round` half-up/half-even/trunc, `expect` cocok/beda (tetap HTTP 200),
  normalisasi angka, `UNKNOWN` + `expect`, `round`/`expect` invalid → 400.
- Fitur sebelumnya tetap: benchmark lintas sumber v11 1547/1547 dari 15 sumber + INSIGHTS
  siklus 5 (v0.60.0), `rb1 batch --expect` / `--expect-file` + `--round` di batch (v0.59.0),
  `rb1 ask --round` (v0.58.0), `rb1 ask --from-file` (v0.57.0), audit hasil `rb1 ask --expect` +
  smoke test rilis dari arsip (v0.56.0), `docs/INSIGHTS.md` siklus 1 + benchmark v10 1437/1437
  dari 14 sumber (v0.55.0), benchmark v9 1327/1327 dari 13 sumber (v0.54.0), laporan benchmark
  lengkap di repo + aset v0.53.0, path relatif `record_vault_facts` + hardening flake OPE-8
  (T97, v0.51.0), `POST /v1/vault/compact` (T93), `record_facts` per permintaan (T92),
  `rb1 vault ask --record` (T91), `POST /v1/vault/record` 400 untuk isi fakta invalid (T90);
  OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T107.
- **Tes penerimaan T07–T107**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=812041/34603008 checksums=61 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.60.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.61.0: **495.976 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 812.041 B (2,35%) dari plafon 33 MB, sisa 33.790.967 B.

## Batasan

- `round`/`expect` di HTTP hanya untuk `POST /v1/ask`; `/v1/vault/ask` belum menerimanya
  (kandidat P10).
- `expect` menerima angka JSON atau string numerik; notasi eksponen (`1e2`) ditolak 400.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 15 sumber ini.
