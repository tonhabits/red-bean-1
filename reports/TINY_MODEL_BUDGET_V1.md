# Anggaran Artefak "Red Bean Tiny Model" (T1 — ≤1 MB)

- Waktu (UTC): 2027-01-02T11:17:48Z
- Commit: ee51750
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_tiny_model_budget.sh` (tanpa angka manual)
- Anggaran: 1000000 byte (target owner 2 Jan 2027: artefak ≤1 MB)
- Biner diukur: `build/rb1`

## Ringkasan

- Total artefak B4: **828174 byte** (82.82% dari anggaran 1000000 byte)
- Sisa ruang (headroom): **171826 byte**
- Status: **LULUS**

## Rincian komponen

| Komponen | Byte | % anggaran |
|---|---:|---:|
| Biner Linux `rb1` | 466328 | 46.63% |
| Model 15 expert (.rbn + .rbn1) | 606 | 0.06% |
| Data (alias, sinonim, dataset World Bank) | 46471 | 4.65% |
| Source (src/main.cpp + CMakeLists.txt) | 313131 | 31.31% |
| Vault contoh | 1638 | 0.16% |
| **Total** | **828174** | **82.82%** |

## Metode

- Total diukur ulang dari berkas nyata oleh `scripts/benchmark_artifact_size.sh`; skrip ini gagal
  (exit 1) bila total melewati anggaran, sehingga anggaran ≤1 MB terjaga di CI/verify.
- Biner Linux di-strip (`-s`) pada build Release GNU/Clang: 521.952 B → 466.328 B (-10,7%).
- Batas kejujuran: artefak B4 mencakup biner + model + data + source + vault contoh; ini bukan
  klaim model bahasa umum. Lihat `docs/INSIGHTS-AI.md` (T1).

## Perbandingan biner build lokal vs biner arsip rilis

| Varian biner | Biner (byte) | Total artefak B4 (byte) | % anggaran 1 MB | % plafon 33 MB | Headroom (byte) | Status |
|---|---:|---:|---:|---:|---:|---|
| Build lokal (`build/rb1`) | 466328 | 828174 | 82.82% | 2.39% | 171826 | LULUS |
| Arsip rilis (`ARCHIVE_RB1`) | 588256 | 950102 | 95.01% | 2.75% | 49898 | LULUS |

- Ukuran biner bergantung pada toolchain build (build lokal GCC 14.2.0 vs biner arsip CI);
  keduanya diukur dari berkas nyata, bukan angka manual.
