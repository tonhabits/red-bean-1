# Red Bean 1 v0.65.0 — `rb1 vault ask --round/--expect` (INSIGHTS P12) + INSIGHTS siklus 9 (Research Artifact)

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
| `rb1-v0.65.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.65.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.65.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.64.0 (pelatihan deterministik).

## Yang baru di v0.65.0

- **INSIGHTS P12 diwujudkan — paritas penuh CLI ↔ HTTP vault**: `rb1 vault ask <vault.idx>
  <instruction> <numbers>` menerima `--round half-up|half-even|trunc` (default `half-up`) dan
  `--expect <nilai>`. Teks tetap `EXPERT=… RESULT=… ROUTER_MARGIN=… SOURCE=…` lalu
  `AUDIT=COCOK`/`AUDIT=BEDA` dengan exit 0/1; `--json` menambah `expect`/`match` dan tetap
  memuat `source`; `UNKNOWN` + `--expect` → `UNKNOWN` + `AUDIT=BEDA` exit 1 (JSON
  `known:false`, `match:false`, `source:""`); normalisasi numerik (`15.0` = `15`,
  `-1.20` = `-1.2`); `--record` + `--expect` tetap merekam fakta integer; galat
  `Invalid round mode: …`, `Missing round mode`, `Invalid expect value: …`, `Missing expect value`.
- **`docs/INSIGHTS.md` siklus 9**: 2 sumber nyata — The Twelve-Factor App X (Dev/prod parity)
  dan POSIX.1-2024 Utility Conventions Exit Status; kebutuhan pengguna; status P12 selesai;
  kandidat siklus 10 (P8 ringkasan audit JSON, P9 benchmark v12, P11 `--csv --out`,
  P13 `rb1 vault ask --from-file`).
- **Tes baru T111** (`tests/accept/T111.sh`): 10 kelompok skenario CLI vault — default,
  `--round` half-up/half-even/trunc, `--expect` cocok/beda (teks + `--json`), normalisasi angka,
  `UNKNOWN`, galat opsi, `--record` + `--expect`.
- Fitur sebelumnya tetap: audit HTTP `POST /v1/vault/ask` `round` + `expect` + INSIGHTS
  siklus 8 (v0.64.0), gate & CI LTC profil `red-bean` + status proprietary (v0.63.0),
  `rb1 batch --csv` + INSIGHTS siklus 7 (v0.62.0), audit HTTP `POST /v1/ask` `round` +
  `expect` + INSIGHTS siklus 6 (v0.61.0), benchmark lintas sumber v11 1547/1547 dari 15 sumber
  + INSIGHTS siklus 5 (v0.60.0), `rb1 batch --expect` / `--expect-file` + `--round` di batch
  (v0.59.0), `rb1 ask --round` (v0.58.0), `rb1 ask --from-file` (v0.57.0), audit hasil
  `rb1 ask --expect` + smoke test rilis dari arsip (v0.56.0); OpenAPI 16 path; model card
  `Benchmark Version` = `verify.sh` T07–T111.
- **Tes penerimaan T07–T111**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=834077/34603008 checksums=65 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.64.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.65.0: **508.952 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 834.077 B (2,41%) dari plafon 33 MB, sisa 33.768.931 B.

## Batasan

- `--round`/`--expect` di vault berlaku di CLI (`rb1 vault ask`) dan HTTP
  (`POST /v1/vault/ask`); `rb1 vault record`/`vault facts` tetap integer.
- `--expect` menerima angka/string numerik; notasi eksponen (`1e2`) ditolak.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 15 sumber ini.
