# C03 — Generator Templat Terstruktur (T20)

Tanggal: 2026-12-28. Keputusan owner (auto-approve issue #15): opsi 1 — generator templat
terstruktur deterministik di atas hasil expert, tanpa parameter tambahan.

## Perubahan

- `format_sentence(expert, values, result)` di `src/main.cpp`: satu templat tetap per expert
  (bahasa Indonesia), tanpa model bahasa tambahan.
- CLI baru: `rb1 ask <model> <instruksi> <nilai> --sentence` mencetak baris `EXPERT=... RESULT=...
  ROUTER_MARGIN=...` lalu `SENTENCE=<kalimat>`. Instruksi tak dikenal tetap `UNKNOWN`.

## Templat (11 expert)

| Expert | Templat | Contoh |
|---|---|---|
| SUM | `jumlah a+b+c adalah R` | `jumlah 2+3+9 adalah 14` |
| MIN | `nilai terkecil dari a, b, c adalah R` | `nilai terkecil dari 4, 1, 7 adalah 1` |
| MAX | `nilai terbesar dari a, b, c adalah R` | `nilai terbesar dari 4, 1, 7 adalah 7` |
| COUNT | `banyaknya data a, b, c adalah R` | `banyaknya data 4, 1, 7 adalah 3` |
| RANGE | `rentang data a, b, c adalah R` | `rentang data 4, 1, 7 adalah 6` |
| SQUARE_SUM | `jumlah kuadrat data ... adalah R` | — |
| PRODUCT | `hasil kali axbxc adalah R` | `hasil kali 3x4x5 adalah 60` |
| MEAN | `rata-rata data ... adalah R` | `rata-rata data 6, 10 adalah 8` |
| MEDIAN | `median data ... adalah R` | `median data 9, 1, 4 adalah 4` |
| GCD | `FPB data ... adalah R` | `FPB data 8, 12, 20 adalah 4` |
| LCM | `KPK data ... adalah R` | `KPK data 6, 8 adalah 24` |

## Verifikasi (Instabox `tesoci`, g++ 14.2.0, CMake 3.31.6)

`bash scripts/verify.sh` → `LULUS T07 T08 T11 T12 T13 T14 T15 T17 T19 T20`, `T20 OK`,
`VERIFIKASI LULUS`; `ctest` 1/1. `tests/accept/T20.sh` memeriksa 10 templat (5 dasar + 5 baru),
determinisme dua pemanggilan identik, dan `UNKNOWN` untuk instruksi tak dikenal.

## Batasan

- Templat tetap, bukan generasi bebas; kosakatanya terbatas pada 11 expert di atas.
- Pemotongan integer untuk MEAN/MEDIAN ikut tercermin di kalimat.
- Diekspos di `rb1 serve` sebagai field JSON `"sentence"` pada `/v1/chat/completions` dan
  `/v1/completions` (T21, 2026-12-28); SSE streaming belum menyertakan field tersebut.

## Berikutnya

Benchmark v0.5 dengan 11 expert (dataset lebih besar + parafrase) untuk mengukur cakupan dan
akurasi sebelum klaim kesiapan tahap RB1.
