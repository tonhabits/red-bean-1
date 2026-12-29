# T88 — `rb1 vault compact --check` (mode periksa tanpa menulis, RB2 B3, 2026-12-30)

## Perubahan

- `rb1 vault compact <vault.idx> <facts.txt> --check [--json]`:
  - melaporkan jumlah duplikat (`removed`) dan jumlah fakta sebelum/sesudah deduplikasi **tanpa
    menulis berkas** (tidak ada `facts.txt.tmp`, isi berkas tidak berubah);
  - validasi dataset tetap dijalankan (instruksi dikenal, integer, hasil cocok) — dataset tidak
    valid (konflik/instruksi asing/format salah/desimal) tetap ditolak;
  - keluaran teks `CHECK file=<relatif> before=N after=M removed=R` atau JSON
    `{"file","before","after","removed","check":true}`; urutan opsi `--check --json` bebas;
  - perilaku `compact` tanpa `--check` tidak berubah (T87 tetap lulus).

## Bukti (Instabox `tesoci`)

`tests/accept/T88.sh` → `T88 OK`:

- 4 fakta (2 duplikat) → `CHECK file=facts.txt before=4 after=2 removed=2`, berkas tidak berubah,
  tidak ada `.tmp`;
- `--check --json` → `{"file":"facts.txt","before":4,"after":2,"removed":2,"check":true}`;
- `--json --check` pada dataset bersih → `removed=0`;
- konflik tetap ditolak pada `--check`; opsi asing dan argumen kurang ditolak;
- compact biasa setelah `--check` menghapus duplikat (`before=4 after=2 removed=2`).

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T88), 0 peringatan kompilasi,
`OPENAPI_OK paths=15 version=0.40.0`, `rb1 version` → Red Bean 1 v0.40.0, biner 477.544 B.
