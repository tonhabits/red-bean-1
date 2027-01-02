# Baseline Efisiensi RB1 (T0 — red-bean tiny model)

- Waktu (UTC): 2027-01-02T02:11:43Z
- Commit: ceda327
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_efficiency_baseline.sh` (terukur; tanpa angka manual)
- Kemampuan: lintas sumber v23 (repo + 26 indikator World Bank) — 2867/2867 tugas, 27 sumber

## Ringkasan metrik

| Metrik | Nilai | Status |
|---|---:|---|
| Kemampuan terverifikasi | 100.00 poin (2867/2867) | FAKTA (benchmark) |
| Ukuran artefak B4 | 879073 byte (2.54% dari plafon 34603008) | FAKTA (wc -c) |
| Kemampuan / byte (artefak) | 113.76 poin per MB | FAKTA (turunan) |
| Kemampuan / byte (model .rbn + .rbn1) | 165016.5 poin per MB | FAKTA (turunan) |
| Waktu latih model 15 expert | 0.2176 dtk (217.6 ms; 2 epoch; CPU) | FAKTA (terukur) |
| Kemampuan / detik latih | 459.6 poin per detik | FAKTA (turunan) |
| Latensi inferensi CLI | 21.06 ms/kueri (100 pemanggilan, termasuk startup) | FAKTA (terukur) |
| Estimasi FLOP latih | 27000 FLOP | ESTIMASI KASAR (epochs × 30 × 15 × fitur × 2) |
| Biaya latih (listrik/GPU) | $0 (CPU lokal; listrik diabaikan) | ASUMSI |

## Komponen artefak (terukur)

| Komponen | Byte | % artefak |
|---|---:|---:|
| Biner Linux `rb1` | 521952 | 59.38% |
| Model 15 expert (.rbn + .rbn1) | 606 | 0.07% |
| Data (alias, sinonim, dataset World Bank) | 41786 | 4.75% |
| Source (src/main.cpp + CMakeLists.txt) | 313091 | 35.62% |
| Vault contoh | 1638 | 0.19% |
| **Total** | **879073** | **100.00%** |

## Latih & inferensi (terukur)

- Latih: `rb1 train data/experts_v3_train.txt data/experts_v3_validation.txt` → 2 epoch,
  ACCURACY=1 COVERAGE=1 FEATURES=15 NONZERO_WEIGHTS=30;
  model v3 471 byte; waktu dinding 217.6 ms di CPU (termasuk startup proses).
- Inferensi: 100× `rb1 ask <model> jumlahkan "2 3 4"` → 21.06 ms/kueri (termasuk startup).
- Tidak ada GPU, tidak ada RNG, tidak ada jaringan pada jalur latih/inferensi.

## Metode & kejujuran

- **Kemampuan** = persentase tugas lulus benchmark yang bisa dijalankan ulang (bukan opini).
- **Kemampuan/byte** = kemampuan ÷ (byte artefak / 10^6); dihitung untuk artefak total dan model saja.
- **Kemampuan/detik latih** = kemampuan ÷ waktu latih dinding (detik).
- **FLOP latih** hanya ESTIMASI KASAR dari jumlah epoch × contoh × expert × fitur; bukan hitungan
  hardware counter. Biaya $0 adalah asumsi CPU lokal tanpa listrik/amortisasi.
- **Batas:** RB1 bukan LLM (tidak ada bahasa bebas/generasi teks umum); skor hanya berlaku untuk
  benchmark tertutup yang disertakan. Bandingkan metrik ini hanya pada benchmark yang sama.
- Target konsep radikal (owner 2 Jan 2027): artefak ≤1 MB, latih <30 hari, benchmark pemulihan
  perilaku; laporan ini adalah titik nol (T0). Lihat `docs/INSIGHTS-AI.md`.
