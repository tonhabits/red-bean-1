# T38 — `rb1 stream` dengan `--sentence` dan `--json` (2026-12-28)

## Perubahan

- `rb1 stream <model.rbn> [--decimals N] [--fuzzy] [--synonyms] [--sentence] [--json]`:
  - default tetap satu baris `EXPERT=... RESULT=... ROUTER_MARGIN=...` per input;
  - `--sentence` menambahkan `SENTENCE=<kalimat templat>` pada baris yang sama (satu baris per input);
  - `--json` mengeluarkan satu objek JSON per input memakai format yang sama dengan `rb1 ask --json`
    (`answer`, `sentence`, `expert`, `result`, `margin`, `known`);
  - baris rusak menjadi `{"error":"..."}` (mode JSON) atau `ERROR=...` (mode teks), tanpa menghentikan stream.

## Bukti (Instabox `tesoci`)

- `tests/accept/T38.sh`: 6 kasus (default, `--sentence`, field JSON, banyak baris, baris rusak satu
  baris error, tolak opsi tak dikenal) → `T38 OK`.
- `bash scripts/verify.sh` → `LULUS ... T37 T38`, `VERIFIKASI LULUS`, ctest 1/1.

## Batasan

- `--sentence` mempertahankan satu baris per input sehingga kalimatnya menempel pada baris jawaban
  (berbeda dari `ask --sentence` yang memakai baris terpisah).
