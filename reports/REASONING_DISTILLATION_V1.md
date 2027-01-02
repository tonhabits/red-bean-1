# Prototipe Distilasi Output Reasoning RB1 v1 (T4 — red-bean tiny model)

- Waktu (UTC): 2027-01-02T07:05:57Z
- Commit: 87ad161
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_reasoning_distillation.sh` (tanpa angka manual)
- Guru: SIMULASI guru (bank `scripts/artifact_bank_v1.txt`), output reasoning deterministik; bukan API frontier

## Ringkasan

- Tugas tertutup (14 frasa token-disjoint dari bank T3): base 4/14 (28.6%) · siswa distilasi 14/14 (100.0%) · bank artefak T3 14/14 (100.0%)
- Hold-out 15 parafrase baru (tidak ada di output guru): base 1/15 (6.7%) · siswa 1/15 (6.7%) · bank 0/15 (0.0%)
- Rasio pemulihan perilaku (siswa/bank pada tugas tertutup): 1.00
- Ukuran artefak: model guru 471 B · model siswa 565 B · bank T3 863 B
- Latih siswa: 2 epoch CPU (deterministik, tanpa GPU/API); gradient update bank: 0

## Rincian tugas tertutup

| Frasa | Expert diharapkan | Base | Siswa distilasi | Bank T3 |
|---|---|---|---|---|
| tambahin | SUM | UNKNOWN (SALAH) | SUM (BENAR) | jumlahkan → SUM (BENAR) |
| totalin | SUM | UNKNOWN (SALAH) | SUM (BENAR) | jumlahkan → SUM (BENAR) |
| angka paling gede | MAX | UNKNOWN (SALAH) | MAX (BENAR) | terbesar → MAX (BENAR) |
| paling besar | MAX | UNKNOWN (SALAH) | MAX (BENAR) | terbesar → MAX (BENAR) |
| ratanya | MEAN | UNKNOWN (SALAH) | MEAN (BENAR) | mean → MEAN (BENAR) |
| hitung rata | MEAN | UNKNOWN (SALAH) | MEAN (BENAR) | mean → MEAN (BENAR) |
| nilai tengahnya | MEDIAN | UNKNOWN (SALAH) | MEDIAN (BENAR) | median → MEDIAN (BENAR) |
| mediannya | MEDIAN | MEDIAN (BENAR) | MEDIAN (BENAR) | median → MEDIAN (BENAR) |
| selisihnya | DIFF | DIFF (BENAR) | DIFF (BENAR) | selisih → DIFF (BENAR) |
| urutan naik | RANK | UNKNOWN (SALAH) | RANK (BENAR) | peringkat → RANK (BENAR) |
| peringkatnya | RANK | RANK (BENAR) | RANK (BENAR) | peringkat → RANK (BENAR) |
| rentangnya | RANGE | RANGE (BENAR) | RANGE (BENAR) | rentang → RANGE (BENAR) |
| hasil kali | PRODUCT | UNKNOWN (SALAH) | PRODUCT (BENAR) | product → PRODUCT (BENAR) |
| kaliin | PRODUCT | UNKNOWN (SALAH) | PRODUCT (BENAR) | product → PRODUCT (BENAR) |

## Rincian hold-out

| Frasa hold-out | Expert diharapkan | Base | Siswa distilasi | Bank T3 |
|---|---|---|---|---|
| tambahin ya | SUM | UNKNOWN (SALAH) | SUM (BENAR) | UNKNOWN (tidak ada di bank) (SALAH) |
| maksimum dong | MAX | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| minimum ya | MIN | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| count dong | COUNT | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| range ya | RANGE | RANGE (BENAR) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| rerata dong | MEAN | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| tengah ya | MEDIAN | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| difference dong | DIFF | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| percent ya | PERCENT | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| mode dong | MODE | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| rank ya | RANK | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| fpb dong | GCD | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| kpk dong | LCM | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| perkalian ya | PRODUCT | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |
| kuadrat dong | SQUARE_SUM | UNKNOWN (SALAH) | UNKNOWN (SALAH) | UNKNOWN (tidak ada di bank) (SALAH) |

## Metode & kejujuran

- Mekanisme yang diuji (T4, `docs/INSIGHTS-AI.md` §5): guru menghasilkan output reasoning
  (frasa → kanonik → expert → hasil) untuk tugas tertutup; siswa RB1 dilatih ringan dari output
  guru (2 set angka per frasa, 28 baris latih + 14 validasi) lalu diuji pada tugas tertutup dan
  hold-out parafrase baru; dibandingkan dengan bank artefak T3 (tanpa training).
- **Guru = SIMULASI guru** (bukan LLM frontier); hasil aritmetika dihitung expert RB1 kanonik;
  tidak ada API eksternal, tidak ada RNG. Hold-out tidak dipakai saat latih/validasi.
- Catatan batas: siswa dilatih dari nol (bukan fine-tune model guru), sehingga token yang
  hanya ada di model guru (mis. "range") tidak terbawa; pada hold-out siswa 1/15 (sama dengan
  base 1/15, berbeda tugas) dan bank 0/15. Distilasi di sini memulihkan tugas tertutup dengan
  model lebih kecil dari bank (565 B vs 863 B), bukan menambah generalisasi parafrase.
- Tugas kecil (14 + 15); hasil tidak mengklaim generalisasi bahasa umum. Model siswa adalah
  router perceptron RB1 (bukan LLM); ukuran & waktu latih dilaporkan apa adanya.
