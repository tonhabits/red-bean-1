# Red Bean 1 v0.64.0 — Audit HTTP `POST /v1/vault/ask` (`round` + `expect`) + INSIGHTS siklus 8 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

**Status proprietary (pilot):** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean
(red-bean-1, red-bean-3, red-bean-2..5) menjadi proprietary (pilot mulai sekarang, proprietary
penuh awal Februari 2027). Standar Local Trusted Core (LTC) wajib; freepi dilarang permanen.
Lihat `docs/LTC_REDBEAN.md` di repo.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.64.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.64.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.64.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.63.0 (pelatihan deterministik).

## Yang baru di v0.64.0

- **INSIGHTS P10 diwujudkan — audit HTTP `POST /v1/vault/ask`**: body menerima field opsional
  `round` (`half-up|half-even|trunc`, default `half-up`) dan `expect` (angka). Respons JSON
  menambah `expect` (string) dan `match` (boolean); `UNKNOWN` + `expect` → `known:false`,
  `match:false`, `source` kosong; angka harapan dibandingkan numerik ter-normalisasi
  (`15.0` = `15`, `-1.20` = `-1.2`); nilai `round`/`expect` invalid → **400**; tanpa `expect`
  respons tidak berubah; `source` berkas vault pemenang tetap dikembalikan. Paritas dengan
  `POST /v1/ask` (v0.61.0).
- **OpenAPI diperbarui**: `/v1/vault/ask` request properties `round` (enum + default) dan
  `expect` (number), response properties `expect` + `match`; versi 0.64.0; path tetap **16**.
- **`docs/INSIGHTS.md` siklus 8**: 2 sumber nyata — RFC 9110 HTTP Semantics (semantik 200 vs
  400) dan W3C PROV-O (provenance untuk jejak audit); kebutuhan pengguna; status P10 selesai;
  kandidat siklus 9 (P8 ringkasan audit JSON, P9 benchmark v12, P11 `--csv --out`, P12
  `rb1 vault ask --round/--expect` CLI).
- **Tes baru T110** (`tests/accept/T110.sh`, server start/stop bersih): default tanpa
  `expect`/`match`, `round` half-up/half-even/trunc, `expect` cocok/beda (tetap HTTP 200),
  normalisasi angka, `UNKNOWN` + `expect`, `round`/`expect` invalid → 400.
- Fitur sebelumnya tetap: gate & CI LTC profil `red-bean` + status proprietary (v0.63.0),
  `rb1 batch --csv` + INSIGHTS siklus 7 (v0.62.0), audit HTTP `POST /v1/ask` `round` +
  `expect` + INSIGHTS siklus 6 (v0.61.0), benchmark lintas sumber v11 1547/1547 dari 15 sumber
  + INSIGHTS siklus 5 (v0.60.0), `rb1 batch --expect` / `--expect-file` + `--round` di batch
  (v0.59.0), `rb1 ask --round` (v0.58.0), `rb1 ask --from-file` (v0.57.0), audit hasil
  `rb1 ask --expect` + smoke test rilis dari arsip (v0.56.0); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T110.
- **Tes penerimaan T07–T110**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=832076/34603008 checksums=64 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.63.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.64.0: **508.952 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 832.076 B (2,40%) dari plafon 33 MB, sisa 33.770.932 B.

## Batasan

- `round`/`expect` di vault hanya untuk `POST /v1/vault/ask`; CLI `rb1 vault ask` belum
  menerimanya (kandidat P12).
- `expect` menerima angka JSON atau string numerik; notasi eksponen (`1e2`) ditolak 400.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 15 sumber ini.
