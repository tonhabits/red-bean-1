# Red Bean 1 v0.1.0 — The Seed (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram) + enam expert aritmetika deterministik
(SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM). Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn`) + model card + laporan**.
Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.1.0-base.rbn` | 248 B | Model dasar: 7 fitur, 14 bobot nonzero |
| `rb1-v0.1.0-upgraded.rbn` | 383 B | Model setelah upgrade: 12 fitur, 24 bobot nonzero |
| `RB1_MODEL_CARD.md` | — | Model card (template `source/comparement.md` §43) |
| `RB1_REPORT.md` | — | Laporan empiris dari CI Linux x86_64 (g++ 15.2.0) |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |

Source code lengkap ada di repo ini; GitHub Release menyertakan arsip source (`Source code (zip)` / `(tar.gz)`).

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

# Pakai model yang tersedia
./build/rb1 ask releases/v0.1.0/rb1-v0.1.0-upgraded.rbn "jumlahkan" "2 3 9"
# -> EXPERT=SUM RESULT=14 ROUTER_MARGIN=1

./build/rb1 ask releases/v0.1.0/rb1-v0.1.0-upgraded.rbn "jangan jumlahkan" "2 3 9"
# -> UNKNOWN

./build/rb1 image releases/v0.1.0/rb1-v0.1.0-base.rbn jumlahkan data/sample.pbm
# -> EXPERT=SUM RESULT=13 ROUTER_MARGIN=1

# Latih ulang dari nol (deterministik)
./build/rb1 train data/train.txt data/validation.txt models/base.rbn
./build/rb1 upgrade models/base.rbn data/upgrade_train.txt data/upgrade_validation.txt models/upgraded.rbn
```

## Integrasi OpenAI-compatible

RB1 v0.1.0 **belum** memiliki server HTTP/OpenAI-compatible (`/v1/models`, `/v1/chat/completions`).
Antarmuka integrasi saat ini adalah CLI `rb1 stream <model.rbn>` dengan protokol baris:

```text
masukan : <instruksi> | <payload angka atau P1:...>
keluaran: EXPERT=<NAMA> RESULT=<angka> ROUTER_MARGIN=<angka> | UNKNOWN | ERROR=<pesan>
```

Server OpenAI-compatible mandiri direncanakan untuk v0.2 (lihat `docs/research/RB_RESEARCH_PROGRESS.md`).
Jangan mengklaim kompatibilitas OpenAI sebelum fitur itu ada dan teruji.

## Integritas dan reproduksibilitas

- Model ditulis dalam mode biner dengan line ending LF; `base.rbn` dan `upgraded.rbn` **byte-identik**
  antara Windows x64 dan Linux x86_64 (commit `26747be`).
- Tidak ada randomness: dua kali latih menghasilkan berkas identik.
- Verifikasi checksum: `sha256sum -c SHA256SUMS` (dari dalam folder ini).

## Lisensi

**Belum ditentukan** (lihat README utama). Sebelum menggunakan ulang atau mendistribusikan,
hubungi pemilik repo.

## Sitasi

```text
Red Bean 1 v0.1.0 — The Seed (Research Artifact)
tonhabits/red-bean-1, commit 26747be, release v0.1.0
```
