# Keluaran JSON pada Perintah Image RB1 v1 (2026-12-28)

Menambahkan opsi `--json` pada `rb1 image <model.rbn> <instruksi> <image.pbm> [--fuzzy] [--synonyms] [--json]`
agar hasil pembacaan gambar PBM dapat dibaca otomasi dengan format yang sama seperti `rb1 ask`/`rb1 batch`.

## Antarmuka

- Tanpa `--json`: keluaran teks lama (`EXPERT=... RESULT=... ROUTER_MARGIN=...` atau `UNKNOWN`).
- Dengan `--json`: satu objek JSON berisi `answer`, `sentence`, `expert`, `result`, `margin`, `known`.
- Format identik dengan `rb1 ask --json` untuk nilai baris PBM yang sama (satu implementasi bersama `answer_json`).
- Bisa digabung dengan `--fuzzy` dan `--synonyms`; opsi tidak dikenal tetap ditolak.

## Contoh

```sh
rb1 image model.rbn jumlahkan data/sample.pbm --json
# {"answer":"EXPERT=SUM RESULT=13 ROUTER_MARGIN=1","sentence":"jumlah 1+3+5+3+1 adalah 13","expert":"SUM","result":"13","margin":1,"known":true}

rb1 image model.rbn tambah data/sample.pbm --json
# {"answer":"UNKNOWN","sentence":"UNKNOWN","expert":"","result":"","margin":0,"known":false}
```

## Bukti

- Tes penerimaan: `tests/accept/T36.sh` — known, default tertutup, `--synonyms`, `--fuzzy`,
  paritas dengan `ask`, opsi tidak dikenal.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T36 OK`.

## Batasan

- Hanya perintah `image`; input tetap PBM P1 (jumlah piksel hitam per baris).
- Tidak ada `--decimals` pada `image` (sama seperti sebelumnya).
