# T87 — `rb1 vault compact` (deduplikasi dataset fakta, RB2 B3, 2026-12-30)

## Perubahan

- `rb1 vault compact <vault.idx> <facts.txt> [--json]`:
  - memvalidasi seluruh baris dataset lebih dulu dengan aturan yang sama seperti `vault facts`
    (instruksi dikenal, angka integer, hasil cocok dengan jawaban vault); satu baris tidak valid
    (konflik/instruksi asing/format salah/desimal) → perintah ditolak dan berkas tidak berubah;
  - menghapus duplikat fakta `instruksi | angka | hasil` (kemunculan pertama dipertahankan),
    mempertahankan baris komentar, membuang baris kosong;
  - menulis atomik (`facts.txt.tmp` → `rename`) hanya bila ada duplikat terhapus;
  - keluaran teks `COMPACT file=<relatif> before=N after=M removed=R` atau JSON
    `{"file","before","after","removed"}`; exit 0 (error validasi → exit non-zero).
- Path relatif diresolusi terhadap direktori vault dan wajib berada di dalamnya; berkas kosong/
  komentar saja → `before=0 after=0 removed=0`.

## Bukti (Instabox `tesoci`)

`tests/accept/T87.sh` → `T87 OK`:

- dataset 7 fakta (duplikat ganda + komentar) → `COMPACT file=facts.txt before=7 after=4 removed=3`;
  berkas tersisa 4 fakta unik + komentar, tidak ada `.tmp`;
- compact ulang → `{"file":"facts.txt","before":4,"after":4,"removed":0}`, berkas tidak berubah;
- path relatif `facts.txt` diterima;
- konflik, instruksi asing, baris rusak, angka desimal → ditolak tanpa mengubah berkas;
- berkas komentar saja → `before=0 after=0 removed=0`; berkas hilang/di luar vault/opsi asing ditolak;
- hasil compact lolos `vault facts` dan dipakai `vault derive` → LINK `from_compact.rbn`.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T87), 0 peringatan kompilasi,
`OPENAPI_OK paths=15 version=0.39.0`, `rb1 version` → Red Bean 1 v0.39.0, biner 477.544 B,
total artefak B4 758.919 B (2,19%) dari 33 MB, sisa 33.844.089 B.

## T88 — mode `--check` (2026-12-30)

- `rb1 vault compact <vault.idx> <facts.txt> --check [--json]` melaporkan jumlah duplikat tanpa
  menulis berkas: teks `CHECK file=… before=… after=… removed=…` atau JSON dengan field tambahan
  `"check":true`; dataset tidak valid tetap ditolak; urutan opsi `--check --json` bebas.
- Bukti: `tests/accept/T88.sh` → `T88 OK` (4 fakta → `removed=2` tanpa ubah berkas, `--json --check`,
  konflik ditolak, opsi asing ditolak, compact biasa setelahnya tetap menghapus duplikat).
