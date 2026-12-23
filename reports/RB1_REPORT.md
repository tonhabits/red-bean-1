# Laporan Empiris RB1 v0.1.0

- Waktu (UTC): 2026-12-23T16:27:45Z
- Commit: afdc2ed
- Sistem: Linux x86_64
- Compiler: /usr/bin/c++ 15.2.0
- Ukuran biner rb1: 115040 byte
- Baris peringatan kompilasi: 0
- Model dasar: 248 byte
- Model setelah upgrade: 383 byte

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

### Fitur dan bobot aktif
```text
PROFILE=RB1_ROUTER_LAB_V1
FEATURES=7
NONZERO_WEIGHTS=14
PROFILE=RB1_ROUTER_LAB_V1
FEATURES=12
NONZERO_WEIGHTS=24
```

## Perilaku yang teramati (input: 2 3 9)

| Instruksi | Keluaran |
|---|---|
| jangan jumlahkan | UNKNOWN |
| jumlahkan terbesar | UNKNOWN |
| energi jumlahkan | UNKNOWN |
| jumlah | UNKNOWN |
| jumlahkanlah | UNKNOWN |
| sum | UNKNOWN |

## Keterbatasan

- Dataset sangat kecil. Akurasi di atas hanya smoke test, bukan bukti generalisasi.
- Router mencocokkan kata persis: tidak ada sinonim, imbuhan, atau tata bahasa.
- Kata baru pada data upgrade tidak tumpang tindih dengan kata lama, jadi retensi di atas belum menguji forgetting secara berat.
- Enam expert ditulis tangan; yang dipelajari hanya pemetaan kata ke expert.
- Format .rbn tanpa checksum atau tanda tangan.
- Belum diukur: RAM puncak, latensi, energi, Windows, macOS, perangkat kelas bawah.

## Handover ke RB2 dan RB3

- Warisan: data/, tests/accept/, model .rbn (RB1_ROUTER_LAB_V1), laporan ini.
- RB2: komposisi beberapa operasi dan pemahaman instruksi di luar pencocokan kata.
- RB3: format header RBN3CORE belum diputuskan; model RB1 belum interoperabel.
