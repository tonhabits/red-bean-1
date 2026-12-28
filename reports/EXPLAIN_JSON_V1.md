# Keluaran JSON pada Perintah Explain RB1 v1 (2026-12-28)

Menambahkan opsi `--json` pada `rb1 explain <model.rbn> <instruksi> [--fuzzy] [--synonyms] [--json]`
sehingga jejak keputusan router dapat dibaca otomasi dengan format yang sama seperti
`POST /v1/explain`.

## Antarmuka

- Tanpa `--json`: keluaran teks lama (`TOKEN`, `FEATURES`, `SCORES`, `EXPERT`/`MARGIN`/`KNOWN`).
- Dengan `--json`: satu objek JSON berisi `tokens`, `features`, `scores`, `expert`, `margin`, `known`.
- Bisa digabung dengan `--fuzzy` dan `--synonyms`; opsi tidak dikenal tetap ditolak.
- Format JSON identik dengan body HTTP `POST /v1/explain` (satu implementasi bersama).

## Contoh

```sh
rb1 explain model.rbn tambah --synonyms --json
# {"tokens":[{"token":"tambah","normalized":"tambah","feature":"jumlahkan"}],"features":["jumlahkan"],"scores":{"SUM":1,...},"expert":"SUM","margin":1,"known":true}
```

## Bukti

- Tes penerimaan: `tests/accept/T34.sh` — `--synonyms`, `--fuzzy`, default tertutup, negasi,
  opsi tidak dikenal, dan paritas byte-per-byte CLI JSON vs HTTP `/v1/explain`.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T34 OK`.

## Batasan

- Hanya perintah `explain`; tidak mengubah keputusan router.
- `scores` selalu memuat 15 expert.
