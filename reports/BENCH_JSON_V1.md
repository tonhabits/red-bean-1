# T56 — Keluaran JSON `rb1 bench` (2026-12-28)

## Perubahan

- `rb1 bench <model.rbn> [iterations] [--json]`: argumen `--json` boleh sebelum atau sesudah
  jumlah iterasi. Keluaran JSON:
  `{"uses_popcount":bool,"queries":N,"iterations":N,"instr_loop_ns":x,"instr_popcount_ns":x,"instr_speedup":x,"core_loop_ns":x,"core_popcount_ns":x,"core_speedup":x,"scores_identical":bool,"predictions_identical":bool}`.
- Tanpa `--json`, baris `BENCH_*` tidak berubah.
- Iterasi tetap dibatasi 1..100.000.000; nilai invalid ditolak seperti sebelumnya, dan opsi
  tak dikenal menghasilkan `RB1 ERROR: Unknown bench option: <opsi>` dengan exit 1.
- `run_bench` sekarang mengembalikan `BenchSummary`; printer teks dan JSON membaca struct yang sama
  sehingga tidak ada jalur hitung kedua.

## Bukti (Instabox `tesoci`)

`tests/accept/T56.sh` → `T56 OK`:

- `bench <model> 1` (teks) dan `bench <model> 1 --json` sama-sama melaporkan `queries=7`,
  `iterations=1`, `scores_identical`/`predictions_identical` true;
- urutan `bench <model> --json 1` menghasilkan objek dengan `iterations=1`, `queries=7`;
- `bench <model> 1 --nope` dan `bench <model> 0` ditolak.

## Catatan

- Waktu (`*_ns`, `*_speedup`) berbeda antar-run karena diukur langsung; tes membandingkan struktur
  dan field deterministik, bukan angka waktunya.
