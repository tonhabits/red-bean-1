# Prototipe Kurasi Data Textbook RB1 v1 (T2 — red-bean tiny model)

- Waktu (UTC): 2027-01-02T03:10:21Z
- Commit: 62aae38
- Sistem: Linux x86_64
- Sumber angka: `scripts/benchmark_textbook_curation.sh` (tanpa angka manual)

## Ringkasan

- Data latih terkurasi: 15 expert × 3 varian instruksi × 2 set angka = 90 baris; label hasil dari guru RB1 kanonik (deterministik).
- Validasi textbook: 19 baris (instruksi kanonik, angka validasi standar).
- Hold-out: 15 parafrase baru (tidak ada persis di data latih; berbagi token dengan varian).
- Base (guru, latih standar): 1/15 benar (6.7%)
- Siswa (latih data textbook, 2 epoch): 15/15 benar (100.0%)
- Selisih siswa − base: +93.3 poin persen

## Rincian hold-out

| Frasa hold-out | Expert diharapkan | Base | Siswa |
|---|---|---|---|
| tambahin ya | SUM | UNKNOWN (SALAH) | SUM (BENAR) |
| maksimum dong | MAX | UNKNOWN (SALAH) | MAX (BENAR) |
| minimum ya | MIN | UNKNOWN (SALAH) | MIN (BENAR) |
| count dong | COUNT | UNKNOWN (SALAH) | COUNT (BENAR) |
| range ya | RANGE | RANGE (BENAR) | RANGE (BENAR) |
| rerata dong | MEAN | UNKNOWN (SALAH) | MEAN (BENAR) |
| tengah ya | MEDIAN | UNKNOWN (SALAH) | MEDIAN (BENAR) |
| difference dong | DIFF | UNKNOWN (SALAH) | DIFF (BENAR) |
| percent ya | PERCENT | UNKNOWN (SALAH) | PERCENT (BENAR) |
| mode dong | MODE | UNKNOWN (SALAH) | MODE (BENAR) |
| rank ya | RANK | UNKNOWN (SALAH) | RANK (BENAR) |
| fpb dong | GCD | UNKNOWN (SALAH) | GCD (BENAR) |
| kpk dong | LCM | UNKNOWN (SALAH) | LCM (BENAR) |
| perkalian ya | PRODUCT | UNKNOWN (SALAH) | PRODUCT (BENAR) |
| kuadrat dong | SQUARE_SUM | UNKNOWN (SALAH) | SQUARE_SUM (BENAR) |

## Metode & kejujuran

- Mekanisme yang diuji: kurasi data "textbook" (varian parafrase terkontrol + label guru
  deterministik) untuk meningkatkan ketahanan router RB1 pada parafrase baru, analog Phi-1/
  TinyStories pada skala RB1 (lihat `docs/INSIGHTS-AI.md` §3, §5 T2).
- Catatan iterasi: varian parafrase yang berbagi token generik (mis. "paling", "hitung",
  "nilai") gagal pada konsistensi latih (`Training consistency failure`); versi final
  memakai token pembeda unik per expert.
- Guru = model RB1 15 expert hasil latih standar (bukan LLM frontier); tidak ada API eksternal,
  tidak ada RNG; hold-out tidak dipakai saat latih maupun validasi.
- Hold-out kecil (15 tugas) dan berbagi token dengan data latih; hasil tidak mengklaim
  generalisasi bahasa umum. Bila siswa tidak meningkat, angka itu dilaporkan apa adanya.
