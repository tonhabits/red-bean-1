# Protokol Persistensi & Recovery — Belajar dari GPT-Ada

Disusun: **2026-12-25 (UTC)** · Menjawab: *bagaimana "recovery" dan persistensi kerja agen
dijaga agar setara disiplin GPT-Ada?*

GPT-Ada unggul karena **persistent mode**: ia bekerja dalam loop panjang beranggaran waktu,
dengan verifier, log, dan bukti — bukan mengandalkan ingatan sesaat. Red Bean meniru prinsip itu
di level proyek: **state tidak disimpan di ingatan model, tetapi di repo yang dapat direkonstruksi.**

## 1. Tiga lapis persistensi

| Lapis | Media | Isi | Cara recovery |
|---|---|---|---|
| **Bukti eksekusi** | Git + GitHub Actions | Commit, CI run, artefak `reports/local/`, release | `git log`, `gh run view`, unduh artefak |
| **Pengetahuan** | `docs/research/`, `source/`, `reports/*.md` | Master prompt, comparement, tabel progres, benchmark, referensi, ledger | baca `docs/research/README.md` → dokumen terkait |
| **Artefak deterministik** | `.rbn`, `RB1W1`, biner | Model 248/383 B, packed 75/113 B, biner 111–115 KB | build ulang + `verify.sh`; hasil bit-identik |

## 2. Protokol setiap sesi (mulai → selesai)

1. **Pull & cek state:** `git pull --ff-only`; `git log --oneline -5`; cek CI terakhir.
2. **Verifikasi ulang:** `bash scripts/verify.sh` (atau build Windows + `ctest`); jalankan
   `scripts/benchmark.sh` bila menyentuh perilaku model.
3. **Catat di ledger:** setiap task → commit, run CI, perintah, angka hasil (lihat `TEST_LEDGER.md`).
4. **Update tabel progres:** `RB_RESEARCH_PROGRESS.md` (status, temuan `RB-FIND-*`, bukti).
5. **Push & CI:** commit kecil dengan pesan jelas; tunggu CI hijau; jangan klaim tanpa bukti.
6. **Tutup sesi:** ringkasan hasil + lampiran; tidak ada state yang hanya ada di kepala agen.

## 3. Prinsip "recovery"

- **Deterministik = recovery sempurna:** input yang sama → output bit-identik; model Windows =
  Linux byte-identik; dua kali latih identik. Tidak ada drift antar sesi.
- **Ledger = memori eksternal:** `TEST_LEDGER.md` memuat semua task, commit, CI, dan angka tanpa
  diringkas — sesi berikutnya dapat merekonstruksi konteks tanpa bergantung pada riwayat chat.
- **Sumber asli abadi:** `source/masterprompt.md` dan `source/comparement.md` tidak boleh diubah.
- **Kegagalan dicatat:** insiden (mis. file kredensial git) dan eksperimen gagal (mis. validasi
  substrate scaling yang salah token) dicatat di ledger, bukan dihapus.

## 4. Yang belum (setara GPT-Ada)

- Belum ada *persistent mode* runtime (loop otonom berjam-jam di dalam produk).
- Belum ada uji persistent reasoning 10.000+ langkah (target RB4).
- Belum ada checkpoint/rollback otomatis untuk state agen (baru level git + CI).

## 5. Referensi

- `docs/research/TEST_LEDGER.md` — ledger lengkap
- `docs/research/GPT_ADA_COVERING_AND_RB_ROADMAP.md` — konteks GPT-Ada
- `docs/research/RB_RESEARCH_PROGRESS.md` — tabel progres hidup
