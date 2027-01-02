# Laporan Empiris RB1 v0.89.0

- Waktu (UTC): 2027-01-02T14:48:10Z
- Commit: 3b379d4
- Sistem: Linux x86_64
- Compiler: /usr/bin/c++ 14.2.0
- Ukuran biner rb1: 466328 byte
- Baris peringatan kompilasi: 0
- Model dasar: 248 byte
- Model setelah upgrade: 383 byte
- Model 15 expert (teks): 471 byte
- Model 15 expert (RB1W2): 135 byte

## Keluaran pengujian

### Model dasar, hold-out
```text
TOTAL=12
CORRECT=12
INCORRECT=0
UNKNOWN=0
ACCURACY=1
COVERAGE=1
```

### Setelah upgrade, data upgrade_validation
```text
TOTAL=11
CORRECT=11
INCORRECT=0
UNKNOWN=0
ACCURACY=1
COVERAGE=1
```

### Setelah upgrade, kemampuan lama (validation)
```text
TOTAL=12
CORRECT=12
INCORRECT=0
UNKNOWN=0
ACCURACY=1
COVERAGE=1
```

### Upgrade yang sengaja bertentangan (harus ditolak)
```text
BASELINE_EVALUATION
TOTAL=12
CORRECT=12
INCORRECT=0
UNKNOWN=0
ACCURACY=1
COVERAGE=1
DISCOVERED jumlahkan -> MAX
TRAINING_CONVERGED 2 epochs
CANDIDATE_EVALUATION
TOTAL=12
CORRECT=10
INCORRECT=2
UNKNOWN=0
ACCURACY=0.833333
COVERAGE=1
CANDIDATE_REJECTED
```

### Model 15 expert, validasi (teks)
```text
TOTAL=19
CORRECT=19
INCORRECT=0
UNKNOWN=0
ACCURACY=1
COVERAGE=1
```

### Model 15 expert, validasi (RB1W2)
```text
TOTAL=19
CORRECT=19
INCORRECT=0
UNKNOWN=0
ACCURACY=1
COVERAGE=1
```

### Fitur dan bobot aktif
```text
PROFILE=RB1_ROUTER_LAB_V1
VERSION=1
SECTIONS=router_weights
FEATURES=7
NONZERO_WEIGHTS=14
VALID=1
PROFILE=RB1_ROUTER_LAB_V1
VERSION=1
SECTIONS=router_weights
FEATURES=12
NONZERO_WEIGHTS=24
VALID=1
PROFILE=RB1_ROUTER_LAB_V1
VERSION=1
SECTIONS=router_weights
FEATURES=15
NONZERO_WEIGHTS=30
VALID=1
PROFILE=RB1W2
VERSION=2
SECTIONS=router_weights
FEATURES=15
NONZERO_WEIGHTS=30
VALID=1
```

## Perilaku yang teramati (input: 2 3 9)

| Instruksi | Keluaran |
|---|---|
| jangan jumlahkan | UNKNOWN |
| jumlahkan terbesar | UNKNOWN |
| energi jumlahkan | UNKNOWN |
| jumlah | UNKNOWN |
| jumlahkanlah | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1 |
| sum | UNKNOWN |

## Expert v3 dan format desimal (model 15 expert)

| Perintah | Keluaran |
|---|---|
| modus 1 2 2 2 3 4 5 6 7 --sentence | EXPERT=MODE RESULT=2 ROUTER_MARGIN=1 SENTENCE=modus data 1, 2, 2, 2, 3, 4, 5, 6, 7 adalah 2  |
| selisih 4 9 --sentence | EXPERT=DIFF RESULT=-5 ROUTER_MARGIN=1 SENTENCE=selisih 4 - 9 adalah -5  |
| persen 1 4 --sentence | EXPERT=PERCENT RESULT=25 ROUTER_MARGIN=1 SENTENCE=persentase 1 dari 4 adalah 25%  |
| peringkat 30 10 20 40 --sentence | EXPERT=RANK RESULT=2 ROUTER_MARGIN=1 SENTENCE=peringkat 30 pada data 30, 10, 20, 40 adalah 2  |
| mean 1 2 --decimals 2 --sentence | EXPERT=MEAN RESULT=1.50 ROUTER_MARGIN=1 SENTENCE=rata-rata data 1, 2 adalah 1.50  |
| median 1 2 --decimals 1 --sentence | EXPERT=MEDIAN RESULT=1.5 ROUTER_MARGIN=1 SENTENCE=median data 1, 2 adalah 1.5  |
| mean 1.5 2.5 --decimals 2 --sentence | EXPERT=MEAN RESULT=2.00 ROUTER_MARGIN=1 SENTENCE=rata-rata data 1.5, 2.5 adalah 2.00  |
| product 1.5 2.5 --decimals 2 | EXPERT=PRODUCT RESULT=3.75 ROUTER_MARGIN=1  |
| jumlahan 2 3 9 --fuzzy | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1  |
| terbesarr 2 3 9 --fuzzy | EXPERT=MAX RESULT=9 ROUTER_MARGIN=1  |
| jumlahan 2 3 9 (tanpa --fuzzy) | UNKNOWN  |
| tambah 2 3 9 --synonyms | EXPERT=SUM RESULT=14 ROUTER_MARGIN=1  |
| tambah 2 3 9 (tanpa --synonyms) | UNKNOWN  |
| explain tambah --synonyms | TOKEN=tambah NORMALIZED=tambah FEATURE=jumlahkan FEATURES=jumlahkan SCORES=SUM:1 MIN:-1 MAX:0 COUNT:0 RANGE:0 SQUARE_SUM:0 PRODUCT:0 MEAN:0 MEDIAN:0 GCD:0 LCM:0 MODE:0 DIFF:0 PERCENT:0 RANK:0 EXPERT=SUM MARGIN=1 KNOWN=1  |
| batch tambah --synonyms | {"answer":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","sentence":"jumlah 2+3+9 adalah 14","expert":"SUM","result":"14","margin":1,"known":true}  |

## Keterbatasan

- Dataset sangat kecil. Akurasi di atas hanya smoke test, bukan bukti generalisasi.
- Kosakata instruksi tertutup: kata baru di luar alias/imbuhan ditolak UNKNOWN (C05).
- Kata baru pada data upgrade tidak tumpang tindih dengan kata lama, jadi retensi di atas belum menguji forgetting secara berat.
- 15 expert ditulis tangan; yang dipelajari hanya pemetaan kata ke expert.
- MODE mengembalikan 0 bila tidak ada modus tunggal; RANK 0-based; PERCENT memakai dua nilai pertama.
- Masukan desimal fixed-point didukung dengan --decimals 1..6; batas |v| <= 10^12/10^N; eval tetap integer.
- Pencocokan fuzzy opt-in (--fuzzy) hanya mengoreksi typo (Levenshtein >= 0,75, tunggal); default tetap kosakata tertutup dan sinonim tetap UNKNOWN.
- Sinonim terkurasi opt-in (--synonyms) memakai data/synonyms.txt; default tetap kosakata tertutup dan bukan generalisasi semantik statistik.
- Format .rbn tanpa checksum atau tanda tangan.
- Belum diukur: RAM puncak, latensi, energi, Windows, macOS, perangkat kelas bawah.

## Handover ke RB2 dan RB3

- Warisan: data/, tests/accept/, model .rbn (RB1_ROUTER_LAB_V1 / RB1W2), laporan ini.
- RB2: komposisi beberapa operasi dan pemahaman instruksi di luar pencocokan kata.
- RB3: format header RBN3CORE belum diputuskan; model RB1 belum interoperabel.
