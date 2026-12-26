# Protokol Loop Otonom Red Bean

Status: **DRAFT** — 2026-12-26. Dokumen ini adalah instruksi tetap untuk setiap run otonom (Capy automation, Captain, atau sesi manual "lanjut").

## Tujuan
Setiap run harus menghasilkan **satu kemajuan terverifikasi** dan **satu rekomendasi tugas berikutnya**, sehingga loop tidak berhenti setelah satu tugas.

## Langkah baku setiap run
1. **Baca state**: `docs/research/RB_RESEARCH_PROGRESS.md`, `PLAN_RB1.md`, `docs/research/TEST_LEDGER.md`, `docs/research/CLAIM_STATUS.md`.
2. **Pilih tugas**: ambil tugas teratas yang belum selesai. Jika tidak ada di `PLAN_RB1.md`, pilih dari backlog di `RB_RESEARCH_PROGRESS.md` (mis. T11 parser RBN terpadu, T12 popcount native + logic-gate/LUT6, benchmark v0.3, RB3 retrieval).
3. **Siapkan eksekusi**: jika memakai Instabox, pastikan mesin ada (`instabox__list_machines`; saat ini `tesoci`), atau buat dari snapshot `rb1-base`; jika di laptop, gunakan repo `red-bean-1`.
4. **Kerjakan**: implementasi kecil yang terverifikasi; jalankan `bash scripts/verify.sh` di Instabox via `instabox__exec` (machine `tesoci`, cwd `/data/workspace/red-bean-1`); di Windows lokal jangan andalkan `verify.sh` (path `build/rb1` vs `build/Release/rb1.exe`); catat angka dari `scripts/report.sh`/benchmark.
5. **Bukti**: commit + push ke branch kerja (bukan `main` jika butuh review); update `TEST_LEDGER.md` dan `RB_RESEARCH_PROGRESS.md`; jangan mengklaim angka tanpa output.
6. **Rekomendasi berikutnya**: tulis satu paragraf "Berikutnya" di ledger dan di pesan akhir: tugas berikutnya, alasan, perkiraan risiko, dan apakah butuh keputusan owner.
7. **Berhenti hanya jika**: butuh keputusan owner (merge, biaya, akses, perubahan besar), verifikasi gagal dan tidak bisa diperbaiki dalam run ini, atau batas biaya/waktu tercapai. Dalam hal itu, tulis blocker dan langkah yang sudah dicoba.

## Aturan keras
- Jangan pernah mengekspos/menulis secret di chat, repo, atau log.
- Jangan menghapus machine `tesoci` atau snapshot `rb1-base` tanpa izin owner; `machines:delete`/`images:delete` hanya untuk resource sementara yang dibuat loop.
- Jangan merge PR atau mengaktifkan auto-merge tanpa izin owner.
- Setelah membuka PR, akhiri run; jangan lanjut mengedit file setelah PR dibuka. Tunggu PR di-merge; trigger `pull_request_merged` akan membangunkan run berikutnya. Jika thread masih `working` saat PR di-merge, run event akan `cancelled` (`Run message was removed from the thread before it ran`).
- Sebelum mengakhiri run, pastikan worktree yang dipakai bersih (`git status --short` kosong); jangan tinggalkan file untracked/duplikat di `/data/workspace/red-bean-1` karena menghalangi handoff workspace ke dock.
- Jangan memakai model berbayar/cloud machine tanpa izin owner; hormati `max_runs_per_day` dan batas Instabox free plan.
- Jangan mengubah `source/masterprompt.md` dan `source/comparement.md`.
- Jangan mengklaim "paling ringan di dunia", "kepintaran mutlak", "0% halusinasi" umum, "GPT-Ada-level", atau "bukan eksperimental"; ikuti `CLAIM_STATUS.md`.
- Jika gagal, simpan log dan laporkan error utama; jangan memperbaiki dengan menurunkan tes.

## Format rekomendasi berikutnya
```
Berikutnya: <ID/nama tugas>
Alasan: <1–2 kalimat>
Risiko: <rendah/sedang/tinggi; apa yang bisa gagal>
Butuh keputusan: <ya/tidak; jika ya, apa>
```

## Integrasi
- **Capy automation**: prompt pendek `Jalankan docs/research/AUTONOMOUS_LOOP.md.`; trigger `on_demand` + `schedule`; `thread_mode: single` di thread private khusus loop; `max_runs_per_day` 20.
- **Instabox MCP**: `instabox__create_machine`, `instabox__exec`, `instabox__save_snapshot`, `instabox__suspend_machine`; snapshot `rb1-base` berisi repo + toolchain.
- **Captain** (opsional): Captain "Red Bean Director" di device/VPS; crew thread per tugas; `CREW.md` berisi aturan ini.

## Operasional & batas (2026-12-26)
- Automation `automation_01MAQ2NR4487M2VRJS4J12BAYG` terikat ke **REDB-3**, cap 20, trigger `on_demand` + `schedule` `0 */3 * * *` Asia/Jakarta, model pinned **`particle/particle-1`** (gratis, tanpa iklan).
- **Free-with-ads tidak bisa dipakai dari automation, Slack, Linear, API, atau CLI** — hanya dari thread yang dipesan lewat web/desktop app. Karena itu automation di-pin ke Particle-1; thread REDB-3 tetap bisa memakai model lain untuk pesan manual.
- Automation berjalan di **device**; laptop harus online dan Capy app hidup. Untuk 24/7 tanpa pengaruh lokal perlu cloud machine atau org dock (`capy dock`) di host selalu-online; `capy dock` di Instabox belum diverifikasi.
- **Instabox free**: idle pause 30 menit fixed; max run mulai 120 menit, tumbuh dengan pemakaian sampai 480 menit; cooldown 5 + acak 0–15 menit setelah max run; pause/resume mereset jendela ke 120 menit; `exec`/MCP wake otomatis. Untuk tugas panjang, pecah <120 menit atau pause/resume sebelum batas; jangan andalkan GitHub cron untuk presisi.
- **GitHub Actions**: `instabox-control.yml` sudah dites `status` dan `exec`; push memakai `gh auth git-credential` (tanpa popup multi-akun). Cron GitHub bisa delay; jadwal utama tetap di Capy automation.
- **Jangan trigger automation saat thread loop masih `working`/`waiting`**: run baru akan `cancelled` dengan `Run message was removed from the thread before it ran`. Tunggu thread idle; dashboard sudah mengecek status thread sebelum trigger.
- **Slack** (opsional, belum diuji): mention/DM jalan di semua plan Slack; AI assistant butuh plan Slack berbayar. Free-with-ads tidak jalan dari Slack; pakai Particle-1 atau BYOK.
