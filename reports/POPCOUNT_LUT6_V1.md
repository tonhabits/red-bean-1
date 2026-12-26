# Skor Popcount Native & Sintesis LUT6 v1 (T12)

- Waktu (UTC): 2026-12-26T06:46Z
- Sistem: Instabox `tesoci`, Linux x86_64 (AMD EPYC, 4 vCPU), g++ 14.2.0, CMake 3.31.6
- Commit kode: `e3750ed` … `cc57011` (merge `460b25b`)
- Berkas: `src/main.cpp`, `tests/accept/T12.sh`, `PLAN_RB1.md`

## 1. Perubahan

- `Router` membangun indeks bit dari bobot ±1 (maksimum satu +1 dan satu −1 per fitur):
  `positive[e]`, `negative[e]` berupa bitmask, plus peta token → indeks.
- Skor popcount: `score[e] = popcount(mask & positive[e]) − popcount(mask & negative[e])`.
- `scores_from_tokens` memilih jalur popcount hanya untuk query padat (`tokens > 2 × words`);
  query jarang tetap memakai loop bobot karena lebih cepat pada model 12 fitur.
  Model dengan bobot di luar ±1 selalu memakai loop.
- `rb1 bench <model.rbn> [iterations]` membandingkan ns/panggilan loop vs popcount
  (instr-level dan core scoring) dan memverifikasi skor/keputusan identik;
  `rb1 lut <model.rbn>` menyintesis tabel kebenaran semua 2^n state fitur (n ≤ 16).
- `tests/accept/T12.sh` menguji paritas teks vs `RB1W1`, fallback bobot non-±1, dan keluaran
  `bench`/`lut`.

## 2. Verifikasi (Instabox `tesoci`)

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `LULUS T12`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **181.728 byte** (T11: 163.104 byte; +18.624 byte) |
| `rb1 bench` (teks & RB1W1) | `SCORES_IDENTICAL=1`, `PREDICTIONS_IDENTICAL=1` |
| Fallback model bobot `2` | `BENCH_USES_POPCOUNT=0`, skor identik, `ask` benar |
| `bash scripts/benchmark.sh` (regresi) | 12.000/12.000 benar; 0 false acceptance; 1.200/1.200 parafrase benar |

## 3. Sintesis LUT6 (`rb1 lut`)

| Model | Fitur | State | Known | Unknown | Tabel | LUT6 (ROM) | Equivalent |
|---|---:|---:|---:|---:|---:|---:|---|
| `base.rbn` | 7 | 128 | 8 | 120 | 48 B | 6 | 1 |
| `upgraded.rbn` | 12 | 4.096 | 20 | 4.076 | 1.536 B | 192 | 1 |

Distribusi outcome `upgraded.rbn`: SUM 7, MIN 3, MAX 3, COUNT 3, RANGE 3, SQUARE_SUM 1,
UNKNOWN 4.076. Distribusi `base.rbn`: SUM 3, MIN 1, MAX 1, COUNT 1, RANGE 1, SQUARE_SUM 1,
UNKNOWN 120.

- `LUT_EQUIVALENT=1`: untuk semua 2^n state fitur, jalur popcount dan loop memberi
  `known`/expert/margin yang sama; keputusan router adalah fungsi Boolean murni dari bit fitur.
- Biaya tabel kebenaran langsung 3 bit × 2^n (1.536 B untuk 12 fitur; ≈ 192 LUT6 × 64 bit),
  sedangkan representasi bitmask runtime hanya 12 × 64 bit = 96 B untuk model 12 fitur.

## 4. Pengukuran latensi (`rb1 bench`, 1.000.000 iterasi × 7 query)

Pengukuran pada vCPU bersama `tesoci` sangat bervariasi antar-run; rentang yang teramati:

| Fase | Loop (ns/panggilan) | Popcount (ns/panggilan) | Rasio teramati |
|---|---:|---:|---|
| Query jarang (6 query tanpa query padat) | 53–64 | 69–82 | 0,68–0,83× |
| Query padat ikut (7 query) | 70–160 | 145–198 | 0,35–0,98× |
| Core scoring, query jarang | 11–20 | 27–43 | 0,43–0,57× |
| Core scoring, 7 query | 24–64 | 33–54 | 0,45–1,05× |

- Pada rentang kecil (1–2 token cocok), loop bobot lebih cepat daripada bitmask + popcount
  karena loop hanya menyentuh token query (sparse), sedangkan popcount mengevaluasi 12 operasi
  popcount untuk 6 expert per word.
- Microbenchmark kernel terpisah `scripts/popcount_bench.cpp` di Linux g++ 14.2.0:
  loop **6,72 ns/query** vs popcount **14,88 ns/query** → **0,45×**, berbeda arah dengan
  laporan Windows MSVC sebelumnya (18,28 vs 8,81 ns → 2,07×). Hasil popcount sensitif
  terhadap compiler/platform.
- Karena itu jalur default adaptif: popcount hanya untuk query padat; loop untuk query jarang.
  Popcount native tidak mempercepat beban kerja RB1 saat ini (12 fitur, 1–2 token query).

## 5. Batasan

- Benchmark in-process bervariasi pada vCPU bersama; angka di atas adalah rentang, bukan
  angka tunggal. Pengujian di CPU khusus dan ARM belum dilakukan.
- `rb1 bench` hanya mengukur jalur skor, bukan throughput end-to-end `stream`/server.
- Sintesis LUT6 adalah tabel kebenaran langsung (ROM), bukan minimalisasi gerbang atau
  pemetaan FPGA. Belum ada rangkaian LUT6 terkompilasi.
- Model dengan > 16 fitur ditolak oleh `rb1 lut` (eksponensial 2^n).
- Format `RB1W1` tidak berubah (indeks expert 3 bit, tetap 6 expert).

## 6. Reproduksi

```sh
bash scripts/verify.sh
build/rb1 bench reports/local/models/upgraded.rbn 1000000
build/rb1 bench reports/local/models/upgraded.rbn1 1000000
build/rb1 lut reports/local/models/upgraded.rbn
build/rb1 lut reports/local/models/base.rbn
g++ -O2 -std=c++20 scripts/popcount_bench.cpp -o /tmp/popcount_bench
/tmp/popcount_bench reports/local/models/upgraded.rbn 50000000
```
