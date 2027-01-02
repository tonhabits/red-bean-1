# Prototipe Artifact Distillation RB1 v1 (T3 — red-bean tiny model)

- Waktu (UTC): 2027-01-02T02:37:17Z
- Commit: 3e7d4af
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_artifact_distillation.sh` (tanpa angka manual)
- Bank: `scripts/artifact_bank_v1.txt` — 22 entri (frasa → instruksi kanonik → expert); status: SIMULASI guru

## Ringkasan

- Tugas tertutup: 20 (parafrase instruksi di luar kosakata router)
- RB1 tanpa bank (base): 4/20 benar (20.0%)
- RB1 dengan bank artefak: 20/20 benar (100.0%)
- Rasio pemulihan perilaku (dengan bank / target): 1.00
- Gradient update: 0 (bank dikueri saat inferensi)

## Rincian

| Frasa | Expert diharapkan | Base RB1 | Dengan bank |
|---|---|---|---|
| tambahin | SUM | UNKNOWN (SALAH) | jumlahkan → SUM (BENAR) |
| totalin | SUM | UNKNOWN (SALAH) | jumlahkan → SUM (BENAR) |
| angka paling gede | MAX | UNKNOWN (SALAH) | terbesar → MAX (BENAR) |
| paling besar | MAX | UNKNOWN (SALAH) | terbesar → MAX (BENAR) |
| nilai paling kecil | MIN | UNKNOWN (SALAH) | terkecil → MIN (BENAR) |
| paling kecil | MIN | UNKNOWN (SALAH) | terkecil → MIN (BENAR) |
| ratanya | MEAN | UNKNOWN (SALAH) | mean → MEAN (BENAR) |
| hitung rata | MEAN | UNKNOWN (SALAH) | mean → MEAN (BENAR) |
| nilai tengahnya | MEDIAN | UNKNOWN (SALAH) | median → MEDIAN (BENAR) |
| mediannya | MEDIAN | MEDIAN (BENAR) | median → MEDIAN (BENAR) |
| selisihnya | DIFF | DIFF (BENAR) | selisih → DIFF (BENAR) |
| urutan naik | RANK | UNKNOWN (SALAH) | peringkat → RANK (BENAR) |
| peringkatnya | RANK | RANK (BENAR) | peringkat → RANK (BENAR) |
| bentang nilai | RANGE | UNKNOWN (SALAH) | rentang → RANGE (BENAR) |
| rentangnya | RANGE | RANGE (BENAR) | rentang → RANGE (BENAR) |
| hasil kali | PRODUCT | UNKNOWN (SALAH) | product → PRODUCT (BENAR) |
| kaliin | PRODUCT | UNKNOWN (SALAH) | product → PRODUCT (BENAR) |
| fpb dua angka | GCD | UNKNOWN (SALAH) | gcd → GCD (BENAR) |
| kpk dua angka | LCM | UNKNOWN (SALAH) | lcm → LCM (BENAR) |
| nilai yang sering muncul | MODE | UNKNOWN (SALAH) | modus → MODE (BENAR) |

## Metode & kejujuran

- Mekanisme yang diuji: guru mengeksternalisasi prosedur ke bank artefak; siswa (RB1) mengueri
  bank saat inferensi lalu menjalankan instruksi kanonik lewat router + expert deterministik,
  tanpa perubahan bobot (selaras `docs/INSIGHTS-AI.md` §3 Artifact Distillation).
- **Status bank: SIMULASI guru** — entri disusun deterministik untuk membuktikan mekanisme,
  BUKAN output API GPT/Claude (tidak ada panggilan API di benchmark ini). Produksi berikutnya:
  bank ditulis dari guru frontier terbaru yang tersedia + audit lisensi.
- Tugas tertutup & kecil (20 tugas); hasil tidak mengklaim generalisasi bahasa umum.
- Bank prototipe di `scripts/` (di luar hitungan artefak B4); bila dipindah ke artefak rilis,
  ukurannya masuk anggaran ≤1 MB (headroom T1 ±176 KB).
