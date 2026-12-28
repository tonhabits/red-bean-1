# Opsi Opt-in pada Perintah Image RB1 v1 (2026-12-28)

Memperluas `rb1 image <model.rbn> <instruksi> <image.pbm> [--fuzzy] [--synonyms]` agar koreksi
typo dan sinonim terkurasi juga berlaku untuk instruksi pada input gambar PBM.

## Antarmuka

- `rb1 image <model.rbn> <instruksi> <image.pbm>` — perilaku lama, kosakata tertutup.
- `--fuzzy`: koreksi typo kata instruksi (Levenshtein ≥ 0,75, tunggal).
- `--synonyms`: petakan sinonim dari `data/synonyms.txt` (termasuk imbuhan).
- Bisa digabung; default tanpa opsi tetap menolak kata di luar kosakata.

## Contoh

| Perintah | Keluaran |
|---|---|
| `image model jumlahkan data/sample.pbm` | `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| `image model jumlahan data/sample.pbm` | `UNKNOWN` |
| `image model jumlahan data/sample.pbm --fuzzy` | `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| `image model tambah data/sample.pbm` | `UNKNOWN` |
| `image model tambah data/sample.pbm --synonyms` | `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| `image model tambahnya data/sample.pbm --synonyms` | `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| `image model "jangan jumlahkan" data/sample.pbm --fuzzy --synonyms` | `UNKNOWN` |

## Bukti

- Tes penerimaan: `tests/accept/T31.sh` — kanonik, default tertutup, fuzzy, sinonim, imbuhan,
  kombinasi, negasi, opsi tidak dikenal.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T31 OK`.

## Batasan

- Hanya untuk instruksi teks pada `rb1 image`; tidak mengubah ekstraksi piksel PBM.
- Tidak ada opsi `--decimals` pada `image` (hasil tetap integer).
