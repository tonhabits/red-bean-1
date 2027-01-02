# Anggaran Artefak "Red Bean Tiny Model" (T1 — ≤1 MB)

- Waktu (UTC): 2027-01-02T02:48:42Z
- Commit: 7a60679
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_tiny_model_budget.sh` (tanpa angka manual)
- Anggaran: 1000000 byte (target owner 2 Jan 2027: artefak ≤1 MB)

## Ringkasan

- Total artefak B4: **823489 byte** (82.35% dari anggaran 1000000 byte)
- Sisa ruang (headroom): **176511 byte**
- Status: **LULUS**

## Rincian komponen

| Komponen | Byte | % anggaran |
|---|---:|---:|
| Biner Linux `rb1` | 466328 | 46.63% |
| Model 15 expert (.rbn + .rbn1) | 606 | 0.06% |
| Data (alias, sinonim, dataset World Bank) | 41786 | 4.18% |
| Source (src/main.cpp + CMakeLists.txt) | 313131 | 31.31% |
| Vault contoh | 1638 | 0.16% |
| **Total** | **823489** | **82.35%** |

## Metode

- Total diukur ulang dari berkas nyata oleh `scripts/benchmark_artifact_size.sh`; skrip ini gagal
  (exit 1) bila total melewati anggaran, sehingga anggaran ≤1 MB terjaga di CI/verify.
- Biner Linux di-strip (`-s`) pada build Release GNU/Clang: 521.952 B → 466.328 B (-10,7%).
- Batas kejujuran: artefak B4 mencakup biner + model + data + source + vault contoh; ini bukan
  klaim model bahasa umum. Lihat `docs/INSIGHTS-AI.md` (T1).
