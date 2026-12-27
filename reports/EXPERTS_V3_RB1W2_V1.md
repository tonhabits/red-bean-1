# Expert v3 — MODE, DIFF, PERCENT, RANK + RB1W2 15 expert (2026-12-28)

Paket ini menutup sebagian kesenjangan "tugas non-agregat (rasio/peringkat/persen)" yang
sebelumnya dicatat di antrean RB1. Empat expert deterministik ditambahkan sehingga total
menjadi **15 expert** — batas maksimum indeks 4-bit `RB1W2` (0–14, sentinel 15).

## Semantik expert baru

| Expert | Instruksi kanonik | Definisi | Contoh |
|---|---|---|---|
| `MODE` | `modus` | Nilai paling sering; **0** bila tidak ada modus tunggal (seri) | `modus 1 2 2 2 3 4 5 6 7` → 2 |
| `DIFF` | `selisih` | Nilai pertama dikurangi nilai kedua (butuh ≥ 2 nilai) | `selisih 4 9` → −5 |
| `PERCENT` | `persen` | Persentase nilai pertama terhadap nilai kedua, dibulatkan ke integer terdekat (setengah menjauhi nol); pembagi 0 ditolak | `persen 1 4` → 25; `persen 2 3` → 67 |
| `RANK` | `peringkat` | Peringkat 0-based nilai pertama secara menaik = banyaknya nilai yang lebih kecil | `peringkat 30 10 20 40` → 2 |

Alias baru di `data/aliases.txt`: `persentase = persen`, `prosentase = persen`.
Imbuhan standar (`-nya`, `-lah`, dll.) berlaku lewat normalisasi yang sudah ada.

## Format dan kompatibilitas

- `RB1W2` kini menulis 15 expert (byte expert = 15). Pembaca menerima model `RB1W2`
  dengan jumlah expert 6–15, sehingga model 11 expert lama tetap terbaca dan dieksekusi.
- `RB1W1` legacy (6 expert, 3 bit/sisi) tidak berubah.
- Model teks `RB1_ROUTER_LAB_V1` tidak berubah formatnya.

## Bukti

- Dataset: `data/experts_v3_train.txt` (30 baris, 15 expert × 2) dan
  `data/experts_v3_validation.txt` (19 baris, input berbeda).
- Tes penerimaan: `tests/accept/T23.sh` — latih 15 expert, eval validasi, nilai & kalimat
  expert baru, alias/imbuhan, pack/unpack round-trip, kompatibilitas model 11 expert,
  error domain (DIFF < 2 nilai, PERCENT pembagi 0), UNKNOWN.
- Ukuran model v3 (15 fitur, 30 bobot nonzero): teks **471 B**, `RB1W2` **135 B**.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T23 OK`; benchmark v0.5/v0.6/v0.7
  tetap 1.320/1.320 per kategori.

## Batasan

- Kosakata instruksi tetap tertutup; kata baru di luar alias/imbuhan ditolak `UNKNOWN`.
- `MODE` mengembalikan 0 untuk data tanpa modus tunggal; tidak membedakan modus bernilai 0.
- `PERCENT` memakai dua nilai pertama dan pembulatan integer; belum ada angka desimal.
- `RANK` 0-based; peringkat 1-based belum disediakan.
