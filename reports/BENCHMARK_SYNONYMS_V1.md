# Benchmark Sinonim Terkurasi Opt-in RB1 v1 (2026-12-28)

- Model: `RB1_ROUTER_LAB_V1` 15 expert (dilatih deterministik dari `data/experts_v3_train.txt` + validasi)
- Biner: `build/rb1`
- Tabel: `data/synonyms.txt`
- Metrik: pemetaan sinonim dengan `--synonyms`, penolakan default tanpa `--synonyms`, imbuhan, negatif/konflik/kata asing, dan regresi instruksi kanonik.

## 1. Sinonim inti (15 expert)

| Expert | Sinonim | Input | Default | Synonyms |
|---|---|---|---|---|
| SUM | `tambah` | `2 3 9` | UNKNOWN | `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` |
| MIN | `min` | `2 3 9` | UNKNOWN | `EXPERT=MIN RESULT=2 ROUTER_MARGIN=1` |
| MAX | `max` | `2 3 9` | UNKNOWN | `EXPERT=MAX RESULT=9 ROUTER_MARGIN=1` |
| COUNT | `hitung` | `2 3 9` | UNKNOWN | `EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1` |
| RANGE | `jarak` | `2 3 9` | UNKNOWN | `EXPERT=RANGE RESULT=7 ROUTER_MARGIN=1` |
| SQUARE_SUM | `kuadrat` | `2 3 9` | UNKNOWN | `EXPERT=SQUARE_SUM RESULT=94 ROUTER_MARGIN=1` |
| PRODUCT | `kali` | `2 3 9` | UNKNOWN | `EXPERT=PRODUCT RESULT=54 ROUTER_MARGIN=1` |
| MEAN | `rata` | `2 3 9` | UNKNOWN | `EXPERT=MEAN RESULT=4 ROUTER_MARGIN=1` |
| MEDIAN | `tengah` | `2 3 9` | UNKNOWN | `EXPERT=MEDIAN RESULT=3 ROUTER_MARGIN=1` |
| GCD | `fpb` | `2 3 9` | UNKNOWN | `EXPERT=GCD RESULT=1 ROUTER_MARGIN=1` |
| LCM | `kpk` | `2 3 9` | UNKNOWN | `EXPERT=LCM RESULT=18 ROUTER_MARGIN=1` |
| MODE | `frekuensi` | `2 2 3` | UNKNOWN | `EXPERT=MODE RESULT=2 ROUTER_MARGIN=1` |
| DIFF | `kurang` | `9 4` | UNKNOWN | `EXPERT=DIFF RESULT=5 ROUTER_MARGIN=1` |
| PERCENT | `rasio` | `1 4` | UNKNOWN | `EXPERT=PERCENT RESULT=25 ROUTER_MARGIN=1` |
| RANK | `rank` | `30 10 20 40` | UNKNOWN | `EXPERT=RANK RESULT=2 ROUTER_MARGIN=1` |

## 2. Sinonim berimbuhan

| Expert | Kata | Input | Keluaran |
|---|---|---|---|
| SUM | `tambahnya` | `2 3 9` | `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` |
| DIFF | `kurangnya` | `9 4` | `EXPERT=DIFF RESULT=5 ROUTER_MARGIN=1` |
| MAX | `maxnya` | `2 3 9` | `EXPERT=MAX RESULT=9 ROUTER_MARGIN=1` |
| MIN | `minnya` | `2 3 9` | `EXPERT=MIN RESULT=2 ROUTER_MARGIN=1` |
| COUNT | `hitungnya` | `2 3 9` | `EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1` |
| PRODUCT | `kalinya` | `2 3 9` | `EXPERT=PRODUCT RESULT=54 ROUTER_MARGIN=1` |
| MEAN | `ratanya` | `2 3 9` | `EXPERT=MEAN RESULT=4 ROUTER_MARGIN=1` |
| MEDIAN | `tengahnya` | `2 3 9` | `EXPERT=MEDIAN RESULT=3 ROUTER_MARGIN=1` |
| GCD | `fpbnya` | `2 3 9` | `EXPERT=GCD RESULT=1 ROUTER_MARGIN=1` |
| LCM | `kpknya` | `2 3 9` | `EXPERT=LCM RESULT=18 ROUTER_MARGIN=1` |
| MODE | `frekuensinya` | `2 2 3` | `EXPERT=MODE RESULT=2 ROUTER_MARGIN=1` |
| RANK | `ranknya` | `30 10 20 40` | `EXPERT=RANK RESULT=2 ROUTER_MARGIN=1` |

## 3. Negatif, konflik, dan kata asing (dengan `--synonyms`)

| Instruksi | Input | Keluaran |
|---|---|---|
| `jangan tambah` | `2 3 9` | UNKNOWN |
| `tambah max` | `2 3 9` | UNKNOWN |
| `zzzqqq` | `2 3 9` | UNKNOWN |
| `pembagian` | `2 3 9` | UNKNOWN |
| `hello` | `2 3 9` | UNKNOWN |
| `compute` | `2 3 9` | UNKNOWN |
| `tambah kuadrat` | `2 3 9` | UNKNOWN |

## 4. Regresi instruksi kanonik (tanpa `--synonyms`)

| Expert | Instruksi | Input | Keluaran |
|---|---|---|---|
| SUM | `jumlahkan` | `2 3 9` | `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` |
| MIN | `terkecil` | `2 3 9` | `EXPERT=MIN RESULT=2 ROUTER_MARGIN=1` |
| MAX | `terbesar` | `2 3 9` | `EXPERT=MAX RESULT=9 ROUTER_MARGIN=1` |
| COUNT | `banyaknya` | `2 3 9` | `EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1` |
| RANGE | `rentang` | `2 3 9` | `EXPERT=RANGE RESULT=7 ROUTER_MARGIN=1` |
| SQUARE_SUM | `energi` | `2 3 9` | `EXPERT=SQUARE_SUM RESULT=94 ROUTER_MARGIN=1` |
| PRODUCT | `product` | `2 3 9` | `EXPERT=PRODUCT RESULT=54 ROUTER_MARGIN=1` |
| MEAN | `mean` | `2 3 9` | `EXPERT=MEAN RESULT=4 ROUTER_MARGIN=1` |
| MEDIAN | `median` | `2 3 9` | `EXPERT=MEDIAN RESULT=3 ROUTER_MARGIN=1` |
| GCD | `gcd` | `2 3 9` | `EXPERT=GCD RESULT=1 ROUTER_MARGIN=1` |
| LCM | `lcm` | `2 3 9` | `EXPERT=LCM RESULT=18 ROUTER_MARGIN=1` |
| MODE | `modus` | `2 2 3` | `EXPERT=MODE RESULT=2 ROUTER_MARGIN=1` |
| DIFF | `selisih` | `9 4` | `EXPERT=DIFF RESULT=5 ROUTER_MARGIN=1` |
| PERCENT | `persen` | `1 4` | `EXPERT=PERCENT RESULT=25 ROUTER_MARGIN=1` |
| RANK | `peringkat` | `30 10 20 40` | `EXPERT=RANK RESULT=2 ROUTER_MARGIN=1` |

## Ringkasan

| Metrik | Hasil |
|---|---|
| Sinonim dipetakan dengan `--synonyms` | 15/15 |
| Sinonim ditolak default (tanpa `--synonyms`) | 15/15 |
| Sinonim berimbuhan dipetakan | 12/12 |
| Negatif/konflik/asing ditolak dengan `--synonyms` | 7/7 |
| False accept pada set negatif | 0/7 |
| Instruksi kanonik tetap benar (tanpa `--synonyms`) | 15/15 |

## Catatan

- Sinonim adalah tabel eksplisit `data/synonyms.txt`; bukan generalisasi semantik statistik.
- Default tanpa `--synonyms` tetap kosakata tertutup (T15 lulus).
- `--synonyms` bisa digabung `--fuzzy`; T27 menguji kombinasi tersebut.
