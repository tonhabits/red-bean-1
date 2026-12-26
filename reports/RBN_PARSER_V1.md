# Parser RBN Terpadu v1 — `RbnReader`, Parser Tantangan, Fuzz (T11)

- Waktu (UTC): 2026-12-26T05:31:54Z
- Sistem: Instabox `tesoci`, Linux x86_64, g++ 14.2.0, CMake 3.31.6
- Commit kode: `5ee8c5b` (+ perbaikan tes `63344ca`)
- Berkas: `src/main.cpp`, `tests/accept/T11.sh`, `tests/accept/rbn3core_sample.rbn`, `PLAN_RB1.md`

## Ringkasan perubahan

- `RbnReader` terpadu untuk tiga profil:
  - `RB1_ROUTER_LAB_V1` — teks router (248 B / 383 B).
  - `RB1W1` — biner 1-bit per bobot (75 B / 113 B).
  - `RBN3CORE` — vault biner berantai SHA-256 + CRC-64/XZ (format RB3 v1).
- Manifest profil dicetak oleh `rb1 rbn <file>` dan `rb1 inspect <file>`:
  `PROFILE`, `VERSION`, `SECTIONS`, `FEATURES`/`NONZERO_WEIGHTS` atau
  `BLOCKS`/`MODALITIES`/`TIP_HASH`, dan `VALID=1`.
- Parser blok tantangan/prompt bertipe: `ChallengeRecord` (token instruksi, deret integer,
  baris gambar PBM, expected, label expert opsional) dan `PromptRecord`; `rb1 parse <dataset.txt>`
  mencetak record; `rb1 stream` memakai parser prompt yang sama.
- Fuzz deterministik in-process (`rb1 fuzz <file>`): truncation, bit-flip 8 bit per byte,
  insert/delete byte; setiap mutasi harus menghasilkan manifest valid atau error terkendali.
- Validasi `RBN3CORE`: header 64 B, metadata blok 84 B, trailer 48 B (`CRC64` + `block_hash` +
  `ENDBLOCK`), rantai `prev_block_hash`, SHA-256 payload, CRC-64/XZ payload, batas byte 32 MiB.
- Tes penerimaan `tests/accept/T11.sh`: round-trip RB1W1, manifest tiga profil, parser tantangan
  dan prompt, 40+ input rusak, dan fuzz pada lima berkas.

## Hasil verifikasi (Instabox `tesoci`)

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Ukuran biner `build/rb1` | **163.104 byte** (sebelum T11: 115.040 byte; +48.064 byte) |
| Baris peringatan kompilasi | 0 |
| `rb1 rbn base.rbn` | `PROFILE=RB1_ROUTER_LAB_V1`, `FEATURES=7`, `NONZERO_WEIGHTS=14`, `VALID=1` |
| `rb1 rbn base.rbn1` | `PROFILE=RB1W1`, `FEATURES=7`, `NONZERO_WEIGHTS=14`, `VALID=1` |
| `rb1 rbn upgraded.rbn` | `PROFILE=RB1_ROUTER_LAB_V1`, `FEATURES=12`, `NONZERO_WEIGHTS=24`, `VALID=1` |
| `rb1 rbn upgraded.rbn1` | `PROFILE=RB1W1`, `FEATURES=12`, `NONZERO_WEIGHTS=24`, `VALID=1` |
| `rb1 rbn tests/accept/rbn3core_sample.rbn` | `PROFILE=RBN3CORE`, `VERSION=1`, `BLOCKS=2`, `MODALITIES=text,text`, `TIP_HASH=a5c461b68359a8b317aabf7c2797b8bfb06bcb5c173960351c2844bb279b9f0d`, `VALID=1` |
| `rb1 unpack` + `cmp` | identik byte-per-byte dengan `upgraded.rbn` |
| `rb1 pack` ulang + `cmp` | identik byte-per-byte (idempoten) |
| `rb1 eval upgraded.rbn1 data/upgrade_validation.txt` | `TOTAL=11 CORRECT=11 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1` |
| `bash scripts/benchmark.sh` (regression, output ke `/tmp`) | 12.000/12.000 benar; 0 false acceptance (unknown/negasi/campuran); 1.200/1.200 parafrase benar |

### Fixture `RBN3CORE`

`tests/accept/rbn3core_sample.rbn` (370 B) dibuat dengan CLI RB3 (`redbean vault-init` +
dua `vault-add` modalitas `text`, payload `RBFACT1` 23 B dan `RBRULE1` 19 B). Verifikasi silang:

- RB3 `redbean vault-verify`: `OK: 2 blocks, tip a5c461b6...`.
- Pemeriksaan independen Node.js (SHA-256): kedua payload hash, CRC, `prev_block_hash`,
  `block_hash`, dan `ENDBLOCK` cocok; tip hash sama dengan keluaran `rb1 rbn`.
- `rb1 rbn` menolak fixture yang diubah: payload, CRC, block hash, rantai, header, modalitas,
  reserved, `ENDBLOCK`, data sisa, dan magic asing.

### Fuzz deterministik

| Berkas | Mutasi | Diterima | Ditolak |
|---|---:|---:|---:|
| `base.rbn` (248 B) | 2.728 | 652 | 2.076 |
| `base.rbn1` (75 B) | 825 | 288 | 537 |
| `upgraded.rbn` (383 B) | 4.213 | 1.000 | 3.213 |
| `upgraded.rbn1` (113 B) | 1.243 | 444 | 799 |
| `rbn3core_sample.rbn` (370 B) | 4.070 | 0 | 4.070 |

Semua mutasi berakhir dengan manifest valid atau `RB1 ERROR:` terkendali; tidak ada crash.
Mutasi yang diterima pada model teks/RB1W1 adalah perubahan yang tetap memenuhi struktur
(mis. bobot teks berubah nilai tetapi masih dalam rentang, atau token RB1W1 berubah menjadi
token valid lain). Pada RBN3CORE, setiap perubahan bit merusak integritas sehingga ditolak.

### Parser blok tantangan/prompt

| Perintah | Keluaran |
|---|---|
| `rb1 parse data/train.txt` (record 1) | `RECORD=1 TOKENS=jumlahkan IMAGE=0 VALUES=3 ROWS=0 EXPECTED=9 LABEL=NONE` |
| `rb1 parse data/train.txt` (record 19, PBM) | `RECORD=19 TOKENS=piksel IMAGE=1 VALUES=2 ROWS=2 EXPECTED=5 LABEL=NONE` |
| `rb1 parse data/upgrade_validation.txt` (record 11) | `RECORD=11 TOKENS=spread IMAGE=0 VALUES=3 ROWS=0 EXPECTED=400 LABEL=NONE` |
| `rb1 parse` label `SUM` / `EXPERT=MAX` | `LABEL=SUM` / `LABEL=MAX` |
| `rb1 stream` prompt valid | `EXPERT=SUM RESULT=9 ROUTER_MARGIN=1` |
| `rb1 stream` tanpa pemisah | `ERROR=INVALID_REQUEST` |
| `rb1 stream` payload rusak | `ERROR=Invalid integer: x` |

## Batasan

- `RB1W1` belum memiliki checksum/CRC atau Merkle root; integritas masih struktural.
- `RB1_ROUTER_LAB_V1` teks juga belum memiliki checksum.
- `RbnReader` untuk `RBN3CORE` memvalidasi dan meringkas vault (manifest), tetapi RB1 belum
  mengeksekusi fakta/aturan Horn di dalamnya; interoperabilitas eksekusi tetap pekerjaan RB3/RB1
  berikutnya.
- Fuzz dibatasi input ≤ 4.096 byte; bukan fuzzer coverage-guided.
- Ukuran biner naik 48.064 byte (115.040 → 163.104 byte) karena SHA-256, parser RBN3CORE,
  parser tantangan, dan harness fuzz; masih di bawah 1 MB.

## Reproduksi

```sh
bash scripts/verify.sh
build/rb1 rbn reports/local/models/base.rbn
build/rb1 rbn reports/local/models/base.rbn1
build/rb1 rbn tests/accept/rbn3core_sample.rbn
build/rb1 parse data/train.txt | sed -n '1p;19p'
build/rb1 fuzz tests/accept/rbn3core_sample.rbn
```
