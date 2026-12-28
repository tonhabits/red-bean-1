# Benchmark Fuzzy Opt-in RB1 v1 (2026-12-28)

- Model: `RB1_ROUTER_LAB_V1` 15 expert (dilatih deterministik dari `data/experts_v3_train.txt` + validasi)
- Biner: `build/rb1`
- Metrik: koreksi typo dengan `--fuzzy`, penolakan default tanpa `--fuzzy`, penolakan negatif/konflik/sinonim/kata asing, dan regresi instruksi kanonik.

## 1. Typo kata instruksi (15 expert)

| Expert | Kanonik | Typo | Input | Default | Fuzzy |
|---|---|---|---|---|---|
| SUM | `jumlahkan` | `jumlahkann` | `2 3 9` | UNKNOWN | `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` |
| MIN | `terkecil` | `terkecill` | `2 3 9` | UNKNOWN | `EXPERT=MIN RESULT=2 ROUTER_MARGIN=1` |
| MAX | `terbesar` | `terbesarr` | `2 3 9` | UNKNOWN | `EXPERT=MAX RESULT=9 ROUTER_MARGIN=1` |
| COUNT | `banyaknya` | `banyaknyaa` | `2 3 9` | UNKNOWN | `EXPERT=COUNT RESULT=3 ROUTER_MARGIN=1` |
| RANGE | `rentang` | `rentangg` | `2 3 9` | UNKNOWN | `EXPERT=RANGE RESULT=7 ROUTER_MARGIN=1` |
| SQUARE_SUM | `energi` | `energix` | `2 3 9` | UNKNOWN | `EXPERT=SQUARE_SUM RESULT=94 ROUTER_MARGIN=1` |
| PRODUCT | `product` | `productt` | `2 3 9` | UNKNOWN | `EXPERT=PRODUCT RESULT=54 ROUTER_MARGIN=1` |
| MEAN | `mean` | `meann` | `2 3 9` | UNKNOWN | `EXPERT=MEAN RESULT=4 ROUTER_MARGIN=1` |
| MEDIAN | `median` | `mediana` | `2 3 9` | UNKNOWN | `EXPERT=MEDIAN RESULT=3 ROUTER_MARGIN=1` |
| GCD | `gcd` | `gccd` | `2 3 9` | UNKNOWN | `EXPERT=GCD RESULT=1 ROUTER_MARGIN=1` |
| LCM | `lcm` | `lcmm` | `2 3 9` | UNKNOWN | `EXPERT=LCM RESULT=18 ROUTER_MARGIN=1` |
| MODE | `modus` | `moduss` | `2 2 3` | UNKNOWN | `EXPERT=MODE RESULT=2 ROUTER_MARGIN=1` |
| DIFF | `selisih` | `selisihh` | `9 4` | UNKNOWN | `EXPERT=DIFF RESULT=5 ROUTER_MARGIN=1` |
| PERCENT | `persen` | `persenn` | `1 4` | UNKNOWN | `EXPERT=PERCENT RESULT=25 ROUTER_MARGIN=1` |
| RANK | `peringkat` | `peringkatt` | `30 10 20 40` | UNKNOWN | `EXPERT=RANK RESULT=2 ROUTER_MARGIN=1` |

## 2. Negatif, konflik, sinonim, dan kata asing (dengan `--fuzzy`)

| Instruksi | Input | Keluaran |
|---|---|---|
| `jangan jumlahan` | `2 3 9` | UNKNOWN |
| `jumlahan terbesarr` | `2 3 9` | UNKNOWN |
| `zzzqqq` | `2 3 9` | UNKNOWN |
| `tambah` | `2 3 9` | UNKNOWN |
| `total` | `2 3 9` | UNKNOWN |
| `kali` | `2 3 9` | UNKNOWN |
| `rata` | `2 3 9` | UNKNOWN |
| `hitung` | `2 3 9` | UNKNOWN |
| `hello` | `2 3 9` | UNKNOWN |
| `compute` | `2 3 9` | UNKNOWN |

## 3. Regresi instruksi kanonik (tanpa `--fuzzy`)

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
| Typo dikoreksi dengan `--fuzzy` | 15/15 |
| Typo ditolak default (tanpa `--fuzzy`) | 15/15 |
| Negatif/konflik/sinonim/asing ditolak dengan `--fuzzy` | 10/10 |
| False accept pada set negatif | 0/10 |
| Instruksi kanonik tetap benar (tanpa `--fuzzy`) | 15/15 |

## Catatan

- Set typo sengaja memakai satu varian per expert (umumnya duplikasi huruf terakhir); ini smoke benchmark, bukan klaim generalisasi typo.
- `--fuzzy` hanya mengoreksi typo; sinonim (`tambah`, `total`, `kali`, `rata`, `hitung`) tetap `UNKNOWN`.
- Default tanpa `--fuzzy` tetap kosakata tertutup (T15 lulus).
