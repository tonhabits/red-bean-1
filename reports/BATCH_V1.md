# Mode Batch JSONL RB1 v1 (2026-12-28)

Menambahkan perintah CLI `rb1 batch <model.rbn> [--decimals N] [--fuzzy] [--synonyms]` yang
membaca baris `instruksi | nilai` dari stdin dan menulis satu objek JSON per baris (JSONL).

## Antarmuka

- Input: baris `<instruksi> | <angka...>` (format sama dengan `rb1 stream`).
- Opsi: `--decimals N` (0–6), `--fuzzy`, `--synonyms` (bisa digabung).
- Output per baris:
  - dikenal: `{"answer":"EXPERT=... RESULT=... ROUTER_MARGIN=...","sentence":"...","expert":"SUM","result":"14","margin":1,"known":true}`
  - ditolak: `{"answer":"UNKNOWN","sentence":"UNKNOWN","expert":"","result":"","margin":0,"known":false}`
  - error parsing: `{"error":"..."}`

## Contoh

```sh
printf 'jumlahkan | 2 3 9\ntambah | 2 3 9\n' | ./build/rb1 batch model.rbn
# {"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","sentence":"jumlah 2+3+9 adalah 14","expert":"SUM","result":"14","margin":1,"known":true}
# {"answer":"UNKNOWN","sentence":"UNKNOWN","expert":"","result":"","margin":0,"known":false}

printf 'tambah | 2 3 9\n' | ./build/rb1 batch model.rbn --synonyms
# {"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1",...,"known":true}

printf 'mean | 1.5 2.5\n' | ./build/rb1 batch model.rbn --decimals 2
# {"answer":"EXPERT=MEAN RESULT=2.00 ROUTER_MARGIN=1","sentence":"rata-rata data 1.5, 2.5 adalah 2.00","expert":"MEAN","result":"2.00","margin":1,"known":true}
```

## Bukti

- Tes penerimaan: `tests/accept/T29.sh` — dua baris campuran, default tertutup, sinonim, fuzzy,
  kombinasi, desimal, negasi, baris error, opsi tidak dikenal.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T29 OK`.

## Batasan

- Format input tetap `instruksi | nilai`; bukan JSON input.
- Setiap baris diproses berurutan dan di-flush; tidak ada paralelisme.
- Tidak tersedia sebagai endpoint HTTP (gunakan `/v1/chat/completions` atau `/v1/completions`).
