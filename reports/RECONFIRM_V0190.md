# Rekonfirmasi benchmark data nyata pada v0.19.0 (2026-12-28)

Tujuan: memastikan klaim angka tetap berlaku pada `main` sekarang (setelah T55–T61 yang hanya
menambah keluaran JSON/CLI dan endpoint HTTP), bukan hanya pada rilis saat angka pertama diukur.

- Basis: `origin/main` = `644851e` (v0.19.0 + T61), mesin Instabox `tesoci`, g++ 14.2.0.
- Biner diukur ulang: `build/rb1` 339.544 B, `rb1 version --json` → `{"version":"0.19.0",…,"experts":15}`.
- Perintah yang dijalankan (masing-masing dengan `RB1=build/rb1`):

| Skrip | Hasil |
| --- | --- |
| `scripts/benchmark_realdata.sh` | `Lulus: 7/7` |
| `scripts/benchmark_worldbank_tasks_v2.sh` | `Lulus: 110/110` |
| `scripts/benchmark_worldbank_gdp_tasks.sh` | `Lulus: 110/110` |
| `scripts/benchmark_worldbank_gdp_decimal_tasks.sh` | `Lulus: 110/110` |

- Angka di atas identik dengan yang tercatat pada laporan benchmark rilis sebelumnya
  (`reports/BENCHMARK_REALDATA_V1.md`, `reports/BENCHMARK_WORLDBANK_TASKS_V2.md`,
  `reports/BENCHMARK_WORLDBANK_GDP_TASKS_V1.md`, `reports/BENCHMARK_WORLDBANK_GDP_DECIMAL_V1.md`),
  jadi tidak ada regresi dari perubahan T55–T61.
- Tidak ada berkas data atau bobot yang berubah: model 15 expert tetap 471 B teks / 135 B `RB1W2`.

Catatan cakupan: ini data nyata World Bank (populasi 2019–2023 dan PDB per kapita 2019–2023) yang
dioperasikan oleh 15 expert deterministik; bukan benchmark bahasa umum, bukan AA/Epoch-style.
