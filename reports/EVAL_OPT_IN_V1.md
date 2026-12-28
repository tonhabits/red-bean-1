# Opsi Opt-in pada Perintah Eval RB1 v1 (2026-12-28)

Memperluas `rb1 eval <model.rbn> <dataset.txt> [--fuzzy] [--synonyms]` agar dataset dapat
dievaluasi dengan mode opt-in yang sama seperti `ask`/`stream`/`batch`/`serve`.

## Antarmuka

- `rb1 eval <model.rbn> <dataset.txt>` — perilaku lama, kosakata tertutup.
- `--fuzzy`: koreksi typo kata instruksi (Levenshtein ≥ 0,75, tunggal).
- `--synonyms`: petakan sinonim dari `data/synonyms.txt` (termasuk imbuhan).
- Bisa digabung; default tanpa opsi tetap menolak kata di luar kosakata.

## Contoh

Dataset `optin.txt`:

```text
terbesarr | 2 3 9 | 9
banyaknye | 2 3 9 | 3
tambah | 2 3 9 | 14
max | 2 3 9 | 9
```

| Perintah | TOTAL | CORRECT | UNKNOWN |
|---|---:|---:|---:|
| `eval model optin.txt` | 4 | 0 | 4 |
| `eval model optin.txt --fuzzy` | 4 | 2 | 2 |
| `eval model optin.txt --synonyms` | 4 | 2 | 2 |
| `eval model optin.txt --fuzzy --synonyms` | 4 | 4 | 0 |
| `eval model data/experts_v3_validation.txt --fuzzy --synonyms` | 19 | 19 | 0 |

## Bukti

- Tes penerimaan: `tests/accept/T32.sh` — default tertutup, fuzzy, sinonim, kombinasi, dataset
  kanonik 19/19, opsi tidak dikenal.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T32 OK`.

## Batasan

- Dataset tetap format `instruksi | nilai | expected` dan nilai integer (sama seperti `eval` lama).
- Tidak mengubah model atau expert; hanya memilih jalur routing opt-in saat evaluasi.
