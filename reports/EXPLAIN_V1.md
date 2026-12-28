# Perintah Explain RB1 v1 (2026-12-28)

Menambahkan perintah CLI `rb1 explain <model.rbn> <instruksi> [--fuzzy] [--synonyms]` untuk
menampilkan jejak keputusan router secara deterministik: token mentah, hasil normalisasi, fitur
yang dipakai, skor tiap expert, dan keputusan akhir.

## Keluaran

```text
TOKEN=jumlahkan NORMALIZED=jumlahkan FEATURE=jumlahkan
FEATURES=jumlahkan
SCORES=SUM:1 MIN:-1 MAX:0 COUNT:0 RANGE:0 SQUARE_SUM:0 PRODUCT:0 MEAN:0 MEDIAN:0 GCD:0 LCM:0 MODE:0 DIFF:0 PERCENT:0 RANK:0
EXPERT=SUM MARGIN=1 KNOWN=1
```

- `TOKEN`: token mentah hasil tokenisasi.
- `NORMALIZED`: token setelah alias/imbuhan (dan sebelum sinonim/fuzzy).
- `FEATURE`: fitur yang benar-benar masuk ke router; `-` bila tidak ada.
- `FEATURES`: daftar fitur unik yang dipakai (dipisah koma).
- `SCORES`: skor tiap expert (15 expert, urutan tetap).
- `EXPERT`/`MARGIN`/`KNOWN`: keputusan akhir; `EXPERT=NONE MARGIN=0 KNOWN=0` bila ditolak.

## Opsi

- `--synonyms`: tampilkan pemetaan sinonim dari `data/synonyms.txt`.
- `--fuzzy`: tampilkan koreksi typo (Levenshtein ≥ 0,75, tunggal).
- Bisa digabung; default tanpa opsi tetap kosakata tertutup.

## Contoh

| Perintah | Baris penting |
|---|---|
| `explain model jumlahkan` | `FEATURES=jumlahkan`, `EXPERT=SUM MARGIN=1 KNOWN=1` |
| `explain model tambah` | `FEATURE=-`, `EXPERT=NONE MARGIN=0 KNOWN=0` |
| `explain model tambah --synonyms` | `FEATURE=jumlahkan`, `EXPERT=SUM MARGIN=1 KNOWN=1` |
| `explain model tambahnya --synonyms` | `FEATURE=jumlahkan`, `EXPERT=SUM MARGIN=1 KNOWN=1` |
| `explain model jumlahan --fuzzy` | `FEATURE=jumlahkan`, `EXPERT=SUM MARGIN=1 KNOWN=1` |
| `explain model "jangan jumlahkan"` | `EXPERT=NONE MARGIN=0 KNOWN=0` |
| `explain model "jumlahkan terbesar"` | `EXPERT=NONE MARGIN=0 KNOWN=0` |

## Bukti

- Tes penerimaan: `tests/accept/T28.sh` — kanonik, default tertutup, sinonim, imbuhan, fuzzy,
  kombinasi, negasi, konflik, opsi tidak dikenal.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T28 OK`.

## Batasan

- Hanya diagnostik CLI; tidak menambah expert, tidak mengubah model, dan tidak mengubah
  keputusan router.
- Tidak tersedia sebagai endpoint HTTP.
