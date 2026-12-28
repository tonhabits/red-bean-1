# Keluaran JSON pada Perintah Ask RB1 v1 (2026-12-28)

Menambahkan opsi `--json` pada `rb1 ask <model.rbn> <instruksi> <nilai> [--sentence] [--decimals N] [--fuzzy] [--synonyms] [--json]`
agar jawaban tunggal dapat dibaca otomasi dengan format yang sama seperti `rb1 batch`.

## Antarmuka

- Tanpa `--json`: keluaran teks lama (`EXPERT=... RESULT=... ROUTER_MARGIN=...`, `UNKNOWN`, atau `SENTENCE=...`).
- Dengan `--json`: satu objek JSON berisi `answer`, `sentence`, `expert`, `result`, `margin`, `known`.
- Format identik dengan satu baris `rb1 batch` untuk input yang sama (satu implementasi bersama `answer_json`).
- Bisa digabung dengan `--fuzzy`, `--synonyms`, `--decimals N`; opsi tidak dikenal tetap ditolak.
- Untuk input `UNKNOWN`: `answer`/`sentence` = `UNKNOWN`, `expert`/`result` kosong, `margin` 0, `known` false.

## Contoh

```sh
rb1 ask model.rbn jumlahkan "2 3 9" --json
# {"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","sentence":"jumlah 2+3+9 adalah 14","expert":"SUM","result":"14","margin":1,"known":true}

rb1 ask model.rbn tambah "2 3 9" --json
# {"answer":"UNKNOWN","sentence":"UNKNOWN","expert":"","result":"","margin":0,"known":false}
```

## Bukti

- Tes penerimaan: `tests/accept/T35.sh` — known, `--synonyms`, default tertutup, `--fuzzy`,
  `--decimals 2`, paritas dengan `batch`, opsi tidak dikenal.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T35 OK`.

## Batasan

- Hanya perintah `ask`; `batch` tetap menjadi antarmuka banyak baris.
- `sentence` selalu disertakan di JSON; `--sentence` hanya memengaruhi keluaran teks.
