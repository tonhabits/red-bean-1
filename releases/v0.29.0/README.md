# Red Bean 1 v0.29.0 — Vault Record Batch (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.29.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.29.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.29.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.28.0 (pelatihan deterministik);
peningkatan v0.29.0 adalah slice B3 RB2: perekaman fakta batch atomik.

## Yang baru di v0.29.0

- **`rb1 vault record --batch`** (T78): `rb1 vault record <vault.idx> <facts.txt> --batch [--json]`
  membaca baris `instruksi | angka` dari stdin (komentar `#` dan baris kosong diabaikan).
  Semua baris divalidasi lebih dulu — instruksi dikenal lewat `vault_ask`, angka integer, tidak
  konflik dengan fakta lama/duplikat dalam batch; **satu baris gagal → seluruh batch ditolak** dan
  `facts.txt` tidak berubah. Duplikat dengan hasil sama ditandai `appended=false`. Berkas ditulis
  sekali secara atomik (`facts.txt.tmp` → `rename`).
- Keluaran `--json` berupa JSONL satu objek per fakta (`instruction`, `numbers`, `expert`,
  `result`, `source`, `file`, `appended`); mode teks mencetak
  `RECORDED <instruksi> | <angka> | <hasil> EXPERT=<expert> SOURCE=<path> APPENDED=0/1`.
  Stdin kosong → tanpa output, exit 0.
- Fitur v0.28.0 tetap: benchmark lintas sumber 447/447 (T77), `rb1 vault record` (T76),
  `POST /v1/vault/ask` (T75), `rb1 vault ask` (T74), benchmark vault (T73), `rb1 vault derive`
  (T72), `rb1 vault add` (T71), `rb1 vault` + `serve --vault` (T69–T70).
- **Tes penerimaan T07–T78**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

printf 'VERSION 1\nBASE base.rbn\nLINK link.rbn1 SUM 135\n' > vault.idx
printf 'add | 3 4 5 6\n' | ./build/rb1 vault record vault.idx facts.txt --batch --json
./build/rb1 vault derive vault.idx facts.txt from_facts.rbn --json
./build/rb1 vault vault.idx --json
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.28.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Format dataset `facts.txt` sama dengan v0.27.0 (`instruksi | angka | hasil`); baris hasil
  ditambahkan oleh `record`.
- Biner Linux v0.29.0: **425.408 B** (dari `scripts/report.sh` v0.29.0), 0 peringatan kompilasi.

## Batasan

- Vault slice B1–B3 baru validasi, pelaporan, penambahan/derivasi LINK eksplisit, routing lintas
  berkas, dan perekaman fakta eksplisit (CLI single dan batch); belum ada endpoint HTTP tulis.
  Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
- Server tetap single-threaded; validasi vault dijalankan per request.
