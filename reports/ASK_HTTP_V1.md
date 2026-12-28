# T64 — Endpoint `POST /v1/ask` pada `rb1 serve` (2026-12-28)

## Perubahan

- `POST /v1/ask` menerima body `{"prompt":"<instruksi> | <angka…>", "fuzzy":false, "synonyms":false, "decimals":0}`
  (semua field opsional kecuali `prompt`) dan mengembalikan objek yang sama dengan `rb1 ask --json`:
  `answer`, `sentence`, `expert`, `result`, `margin`, `known`.
- `fuzzy`/`synonyms` menimpa default server (`--fuzzy`/`--synonyms`), `decimals` menimpa `--decimals`
  dan dibatasi 0..6 (`Invalid decimals (0..6)` → 400).
- `prompt` hilang → 400 `Invalid request: missing prompt`; tanpa pemisah `|` → 400
  `Invalid prompt: expected '<instruction> | <numbers>'`.
- Instruksi di luar kosakata → `known=false` dengan `answer: "UNKNOWN"`.
- Mengikuti aturan `--api-key` seperti `/v1/*` lain.

## Bukti (Instabox `tesoci`)

`tests/accept/T64.sh` → `T64 OK`:

- enam pasangan instruksi (`jumlahkan`, `terkecil`, `mean`, `mean --decimals 2`, `modus`, instruksi
  tak dikenal) dibandingkan HTTP vs `rb1 ask --json` → identik;
- `xyzzy | 1 2 3` → `known=false`, `answer="UNKNOWN"`;
- body `{}` dan `{"prompt":"tanpa angka"}` → 400; `decimals: 9` → 400.

## Catatan

- Endpoint ini memakai `answer_json(...)` yang sama dengan CLI sehingga tidak ada jalur hitung kedua.
