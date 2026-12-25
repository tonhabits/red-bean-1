# PLAN RB1: M2 sampai M6

Aturan (dibaca CI dan agen):
- Kerjakan hanya tugas teratas yang belum dicentang.
- `(auto)` dicentang oleh CI bila `scripts/verify.sh` lulus, tanpa LLM. Beberapa `(auto)` berurutan dicentang sekaligus.
- `(agent)` dikerjakan LLM, satu per run, dan hanya boleh mengubah `src/`.
- Angka metrik hanya boleh berasal dari `scripts/report.sh`.

## Daftar tugas

- [x] T01 (auto) M2: kompilasi C++20 Release dan `ctest`
- [x] T02 (auto) M3: `train`, hold-out, `eval`, round-trip `.rbn`
- [x] T03 (auto) M3: dua kali latih menghasilkan berkas identik; smoke test PBM
- [x] T04 (auto) M4: seluruh gerbang lulus di GitHub Actions
- [x] T05 (auto) M5: `upgrade` lolos dan kemampuan lama bertahan
- [x] T06 (auto) M5: `upgrade` yang bertentangan ditolak (exit 2)
- [x] T07 (agent) M5: instruksi bernegasi ditolak
- [x] T08 (agent) M5: instruksi campuran ditolak
- [x] T09 (auto) M6: tulis `reports/RB1_REPORT.md` dan handover
- [x] T10 (auto) M7: profil `RB1W1` (1-bit) native: `pack`/`unpack`/`ask`/`eval`

## Rincian tugas agen

### T07 Negasi
Baseline: `jangan jumlahkan` tetap dirutekan ke SUM.
Di `Router::predict`, bila fitur instruksi memuat `jangan`, `bukan`, `tidak`, atau `not`,
kembalikan keputusan dengan `known = false`. Instruksi tanpa kata itu tidak berubah.
Tes: `tests/accept/T07.sh`.

### T08 Instruksi campuran
Baseline: `jumlahkan terbesar` diam-diam memilih MAX.
Di `Router::predict`, periksa tiap fitur yang dikenal secara terpisah. Fitur "memilih" suatu expert
bila bobot tertingginya positif dan tidak seri. Bila dua fitur memilih expert berbeda,
kembalikan `known = false`. Fitur yang tidak dikenal tetap diabaikan.
Tes: `tests/accept/T08.sh`.
