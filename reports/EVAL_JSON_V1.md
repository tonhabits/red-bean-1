# Keluaran JSON pada Perintah Eval RB1 v1 (2026-12-28)

Menambahkan opsi `--json` pada `rb1 eval <model.rbn> <dataset.txt> [--fuzzy] [--synonyms] [--json]`
agar hasil evaluasi dapat dibaca langsung oleh otomasi/CI.

## Antarmuka

- Tanpa `--json`: keluaran teks lama (`TOTAL`, `CORRECT`, `INCORRECT`, `UNKNOWN`, `ACCURACY`, `COVERAGE`).
- Dengan `--json`: satu baris JSON berisi `total`, `correct`, `incorrect`, `unknown`,
  `accuracy`, `coverage`, `fuzzy`, `synonyms`.
- Bisa digabung dengan `--fuzzy` dan `--synonyms`; opsi tidak dikenal tetap ditolak.
- Exit code tetap 0 bila semua benar, 2 bila ada yang salah/UNKNOWN.

## Contoh

```sh
rb1 eval model.rbn data/experts_v3_validation.txt --json
# {"total":19,"correct":19,"incorrect":0,"unknown":0,"accuracy":1,"coverage":1,"fuzzy":false,"synonyms":false}

rb1 eval model.rbn optin.txt --fuzzy --synonyms --json
# {"total":4,"correct":4,"incorrect":0,"unknown":0,"accuracy":1,"coverage":1,"fuzzy":true,"synonyms":true}
```

## Bukti

- Tes penerimaan: `tests/accept/T33.sh` — default tertutup, `--fuzzy`, `--synonyms`, kombinasi,
  dataset kanonik 19/19, opsi tidak dikenal.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T33 OK`.

## Batasan

- Hanya untuk perintah `eval`; bukan endpoint HTTP.
- Dataset tetap format `instruksi | nilai | expected` dan nilai integer.
