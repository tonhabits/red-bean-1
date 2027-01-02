# Benchmark Pemulihan Perilaku & Refresh RB1 v1 (T5 — red-bean tiny model)

- Waktu (UTC): 2027-01-02T13:19:49Z
- Commit: 9e1e52e
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_behavior_recovery.sh` (tanpa angka manual; waktu diukur wall-clock)
- Biner diukur: `build/rb1`
- Status guru: SIMULASI (bank T3 deterministik, bukan API frontier); tanpa API eksternal

## Ringkasan

- Prototipe diukur: 3 (T3 bank artefak, T2 kurasi textbook, T4 distilasi reasoning)
- Rata-rata rasio pemulihan perilaku (siswa/target): **1.00**
- Total waktu refresh (latih/refresh + evaluasi, wall-clock): **8.58 dtk**; maksimum 3.41 dtk (target < 1 hari = 86.400 dtk: LULUS)
- Biaya: **ASUMSI $0** (CPU lokal, tanpa panggilan API berbayar; bukan tagihan nyata)
- Refresh tanpa gradient (T3): bank dikueri saat inferensi; T2/T4 melatih ulang router 2 epoch CPU

## Tabel pemulihan & refresh

| Prototipe | Tugas | Base | Siswa/refresh | Target | Rasio pemulihan | Waktu refresh (dtk) | Update bobot | Biaya |
|---|---:|---:|---:|---:|---:|---:|---|---|
| T3 Artifact Distillation (bank artefak) | 20 | 4/20 (20.0%) | 20/20 (100.0%) | 20/20 | 1.00 | 3.41 | 0 (tanpa gradient) | ASUMSI $0 (CPU lokal) |
| T2 Kurasi data textbook (latih 2 epoch) | 15 | 1/15 (6.7%) | 15/15 (100.0%) | 15/15 | 1.00 | 2.57 | 0 gradient (latih 2 epoch) | ASUMSI $0 (CPU lokal) |
| T4 Distilasi output reasoning (latih 2 epoch) | 14 | 4/14 (28.6%) | 14/14 (100.0%) | 14/14 | 1.00 | 2.60 | 0 gradient (latih 2 epoch) | ASUMSI $0 (CPU lokal) |

## Catatan kejujuran

- Waktu refresh mencakup waktu menjalankan skrip prototipe (latih/refresh + evaluasi) pada biner yang sama; nilainya bervariasi antar mesin/run, bukan klaim benchmark absolut.
- T2 memakai hold-out 15 parafrase baru; T3 memakai 20 tugas tertutup; T4 memakai 14 tugas tertutup (hold-out 15: base 1/15, siswa 1/15, bank 0/15 — tidak diklaim sebagai generalisasi).
- Rasio pemulihan = siswa/target pada tugas prototipe; target adalah kemampuan penuh prototipe (T3 bank 20/20, T2 target 15/15, T4 bank 14/14).
- Biaya $0 adalah ASUMSI (listrik/CPU lokal diabaikan); tidak ada biaya API karena guru berstatus SIMULASI.
- Ukuran model: T3 bank 863 B; T4 model siswa 565 B vs bank 863 B; artefak B4 tetap diukur terpisah (T1/T132).
