# Popcount Router Benchmark v0

- Waktu (UTC): 2026-12-25T16:05Z
- Sistem: Windows x64 (MINGW64_NT-10.0-22621), MSVC 19.51, `/O2 /std:c++20`
- Sumber: `scripts/popcount_bench.cpp`
- Model: `upgraded.rbn` (12 fitur, 6 expert, bobot ±1)
- Query: `jumlahkan add` → mask `0x0011` (2 token dikenal)
- Iterasi: 50.000.000 per pendekatan

## Hasil

| Pendekatan | Waktu per query | Catatan |
|---|---:|---|
| Loop bobot (seperti `Router::scores` saat ini) | 18,28 ns | iterasi token + array bobot |
| Bitmask + `std::popcount` | 8,81 ns | 6 expert × 2 popcount, tanpa cabang |
| **Speedup** | **2,07×** | skor kedua pendekatan diverifikasi identik |

## Reproduksi

```bat
cl /nologo /O2 /std:c++20 /EHsc scripts\popcount_bench.cpp /Fe:popcount_bench.exe
popcount_bench.exe reports\local\win\models\upgraded.rbn 50000000
```

## Catatan

- Ini microbenchmark skor router saja (bukan end-to-end `ask`/`stream`); belum diuji di Linux/ARM.
- Hasil mendukung jalur T10: profil `RB1W1` native + skor popcount di C++20.
