# Analisis Benchmark Terkini — Red Bean

Tanggal analisis: **2026-12-23** · RB1 @ `26747be` · RB3 @ `0459412`

> Semua angka di bawah berasal dari pengukuran nyata: `scripts/report.sh` di CI Linux,
> verifikasi lokal Windows (MSVC 19.51), dan probe independen yang dijalankan pada hari yang sama.
> Tidak ada angka prediksi.

## 1. Ringkasan eksekutif

- **RB1 v0.1.0** lulus seluruh gerbang smoke: akurasi 12/12 (hold-out dasar), 11/11 (validasi upgrade),
  12/12 (retensi); negasi dan instruksi campuran ditolak; determinisme lintas platform terbukti.
- **Efisiensi:** biner 115 KB (Linux) / 111 KB (Windows); model 248 B (base) / 383 B (upgraded);
  peak working set ~3,5 MB; throughput stream ~39.000 request/detik (Windows x64).
- **Baseline dictionary** (12 entri) mencapai akurasi identik 100% di semua set dan perilaku probe yang sama.
  Pada dataset ini perceptron belum menunjukkan keunggulan atas lookup table.
- **RB3** lulus 7/7 unit test infrastruktur (hash, CRC, vault Merkle, codec, logic engine, provenance),
  tetapi belum ada benchmark kemampuan/hipotesis MDCI.
- **Kesimpulan jujur:** RB1 = Level 1 kerangka comparement (routing + RBN + benchmark smoke).
  Belum ada bukti bahwa pendekatan ini lebih pintar/lebih efisien daripada LLM pada tugas umum;
  yang terbukti adalah mekanisme kecil deterministik yang bekerja pada 6 expert aritmetika.

## 2. Hasil resmi RB1 (`reports/RB1_REPORT.md`, CI Linux x86_64, g++ 15.2.0)

| Gerbang | Hasil |
|---|---|
| Kompilasi Release + `ctest` | lulus, 0 warning |
| Model dasar pada `validation.txt` | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Setelah upgrade pada `upgrade_validation.txt` | TOTAL=11 CORRECT=11 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Retensi setelah upgrade pada `validation.txt` | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Upgrade bertentangan | `CANDIDATE_REJECTED`, exit 2, kandidat 10/12 (0,833) |
| PBM `sample.pbm` | `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| Determinisme dua kali latih | `cmp` identik |
| T07 negasi / T08 campuran | lulus |
| Ukuran biner / model | 115.040 B / 248 B (base), 383 B (upgraded) |
| Fitur / bobot nonzero | 7 / 14 (base); 12 / 24 (upgraded) |

## 3. Uji independen (Windows x64, MSVC 19.51, 2026-12-23)

### 3.1 Matriks probe (input `2 3 9`, model upgraded)

| Kategori | Instruksi | Keluaran |
|---|---|---|
| Expert dasar | `jumlahkan`, `terbesar`, `terkecil`, `banyaknya`, `rentang`, `energi` | SUM 14, MAX 9, MIN 2, COUNT 3, RANGE 7, SQUARE_SUM 94 |
| Expert upgrade | `add`, `maximum`, `minimum`, `count`, `spread` | SUM 14, MAX 9, MIN 2, COUNT 3, RANGE 7 |
| Negasi | `jangan jumlahkan`, `bukan terbesar`, `tidak terkecil`, `not maximum`, `Jangan JUMLAHKAN`, `jumlahkan jangan` | UNKNOWN |
| Campuran konflik | `jumlahkan terbesar`, `terbesar jumlahkan`, `energi jumlahkan`, `add maximum`, `terbesar terkecil`, `add minimum`, `count maximum` | UNKNOWN |
| Campuran sepakat | `jumlahkan add`, `add jumlahkan`, `terbesar maximum` | SUM 14 (margin 2), SUM 14 (margin 2), MAX 9 (margin 2) |
| Kata pengisi | `tolong jumlahkan semua`, `tolong terbesar` | SUM 14, MAX 9 |
| Kapitalisasi / tanda baca | `JUMLAHKAN`, `ADD`, `jumlahkan!` | SUM 14, SUM 14, SUM 14 |
| Kosakata tak dikenal | `jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min` | UNKNOWN |
| Gambar PBM | `image … jumlahkan sample.pbm`, `image … piksel sample.pbm` | SUM 13, SUM 13 |

Catatan: `piksel` dipetakan ke expert SUM (target latih = jumlah piksel hitam per baris), bukan expert visual terpisah.

### 3.2 Baseline dictionary (pembanding independen)

Skrip Node.js dengan data latih yang sama: induksi expert per instruksi + tabel token→expert + aturan negasi/konflik yang sama.

| Dataset | Router perceptron | Dictionary baseline |
|---|---|---|
| Base pada `validation.txt` | 12/12 (100%) | 12/12 (100%) |
| Base pada `upgrade_validation.txt` | 6/11 (5 UNKNOWN) | 6/11 (5 UNKNOWN) |
| Upgraded pada `validation.txt` | 12/12 (100%) | 12/12 (100%) |
| Upgraded pada `upgrade_validation.txt` | 11/11 (100%) | 11/11 (100%) |

**Implikasi:** pada dataset ini bobot perceptron ekuivalen dengan tabel 12 entri. Nilai RB1 ada pada
pipeline belajar/induksi/upgrade dengan penolakan konflik, bukan pada keunggulan generalisasi.

### 3.3 Efisiensi terukur

| Metrik | Nilai |
|---|---|
| Biner `rb1` | 115.040 B (Linux) / 111.104 B (Windows) |
| Model | 248 B (base) / 383 B (upgraded) |
| Waktu `train` / `upgrade` (wall, Windows) | 141 ms / 145 ms (termasuk startup proses) |
| Throughput `stream` | 12.000 request dalam 307 ms → ~39.000 request/detik |
| Peak working set (sampled) | ~3,5 MB (3.556 KB) saat stream 12.000 request |
| Determinisme lintas platform | `base.rbn` & `upgraded.rbn` Windows = Linux byte-identik |

### 3.4 Benchmark sintetis v0.2 (`scripts/benchmark.sh`, 2026-12-23)

Generator deterministik (LCG seed 20261223) membuat 16.400 tugas sintetis; hasil lengkap di
[`reports/BENCHMARK_V02.md`](../../reports/BENCHMARK_V02.md).

| Kategori | Total | Hasil | Metrik |
|---|---:|---|---|
| Tugas dikenal (12 instruksi × 1.000 deret acak) | 12.000 | 12.000 benar | accuracy 1,0; coverage 1,0 |
| Instruksi tak dikenal (10 token) | 1.000 | 0 diterima | false acceptance 0,0 |
| Negasi (`jangan`/`bukan`/`tidak`/`not`) | 1.200 | 0 diterima | false acceptance 0,0 |
| Campuran konflik (pasangan expert berbeda) | 1.000 | 0 diterima | false acceptance 0,0 |
| Parafrase valid (`tolong`/`mohon`/`!`/KAPITAL) | 1.200 | 1.200 benar | false rejection 0,0; accuracy 1,0 |

Catatan: ini menguji konsistensi numerik dan perilaku penolakan pada 12 instruksi yang dikenal —
bukan pemahaman bahasa umum. Kosakata baru tetap `UNKNOWN`.

## 4. Status Red Bean 3 (bukan benchmark kemampuan)

| Aspek | Hasil |
|---|---|
| Build MSVC Release (`/W4 /permissive-`) | bersih |
| Unit test | 7/7 lulus (CRC64, SHA-256, logic engine, grounded reasoner, Merkle vault, knowledge codec, vault store) |
| Yang teruji | integritas vault `.rbn` biner, forward-chaining Horn, propagasi provenance, codec fakta/aturan, pencarian substring KMP |
| Yang belum diukur | akurasi tugas, latensi, RSS, ukuran knowledge, manfaat pemisahan pengetahuan (hipotesis MDCI) |

## 5. Celah terhadap target comparement (§07.1)

| Metrik target RB1 | Target | Aktual | Status |
|---|---|---|---|
| Baseline executable | <2–5 MiB | 115 KB / 111 KB | ✅ |
| Minimal learned artifact | <10 KiB | 248 B / 383 B | ✅ |
| Expanded router | <5 MiB | 12 fitur | ✅ |
| Idle RSS | <20 MiB | tidak diukur terpisah; peak stream ~3,5 MB | ✅ (perkiraan) |
| Active RSS | <64 MiB | ~3,5 MB | ✅ |
| GPU requirement | tidak wajib | tidak ada | ✅ |
| API cost | tidak ada | tidak ada | ✅ |
| Known synthetic tasks | 10.000+ | 12.000 (benchmark v0.2) + 21 train + 12 val | ✅ |
| Unknown challenges | 10.000+ | 4.400 (unknown + negasi + campuran + parafrase) | ❌ (belum 10.000) |
| Expert families | 10+ | 6 | ❌ |
| Input modality families | 4–6 | 2 (integer/teks, PBM) | ❌ |
| Deterministic operation errors | nol pada fixture | nol pada smoke suite | ✅ (skala kecil) |
| Offline functionality | seluruh core | ya | ✅ |

## 6. Ancaman terhadap validitas

- Dataset sangat kecil dan ditulis tangan; tidak ada hidden test atau signifikansi statistik.
- Semua token instruksi di data latih unik per expert — tidak menguji tumpang tindih fitur.
- Retensi diuji pada 12 contoh dengan kosakata upgrade yang tidak tumpang tindih (forgetting ringan).
- Pengukuran throughput/RSS dilakukan di Windows x64 dengan output ke file; belum diukur di Linux/perangkat kelas bawah.
- `ROUTER_MARGIN` bukan probabilitas; belum ada kalibrasi confidence.
- `.rbn` belum memiliki checksum/tanda tangan.

## 7. Reproduksi

```sh
# Linux / CI
bash scripts/verify.sh
bash scripts/report.sh

# Windows (MSVC + CMake)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure
```
