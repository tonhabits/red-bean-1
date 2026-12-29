# T89 — `rb1 vault compact --out` (tulis hasil deduplikasi ke berkas lain, RB2 B3, 2026-12-30)

## Perubahan

- `rb1 vault compact <vault.idx> <facts.txt> --out <keluaran.txt> [--json]`:
  - memvalidasi seluruh baris seperti `compact`/`vault facts`, lalu menulis hasil deduplikasi ke
    `<keluaran.txt>` (path relatif diresolusi terhadap direktori vault dan wajib di dalamnya);
  - berkas sumber **tidak diubah**; berkas keluaran selalu ditulis bila dataset valid (termasuk
    saat `removed=0`, sehingga bisa dipakai sebagai salinan bersih);
  - tulis atomik (`<keluaran>.tmp` → `rename`); dataset tidak valid ditolak tanpa membuat berkas
    keluaran; `--out` di luar direktori vault ditolak;
  - `--check` dan `--out` tidak bisa digabung; `--out` tanpa nilai ditolak;
  - keluaran teks `COMPACT file=<keluaran> source=<sumber> before=N after=M removed=R` atau JSON
    `{"file","before","after","removed","source"}`.
- Tanpa `--out`, perilaku `compact` dan `compact --check` tidak berubah (T87/T88 tetap lulus).

## Bukti (Instabox `tesoci`)

`tests/accept/T89.sh` → `T89 OK`:

- 6 fakta (2 duplikat) `--out clean.txt` → `COMPACT file=clean.txt source=facts.txt before=6
  after=4 removed=2`; `facts.txt` tidak berubah; `clean.txt` 4 fakta + komentar; tanpa `.tmp`;
- `--out clean2.txt --json` → `{"file":"clean2.txt","before":6,"after":4,"removed":2,"source":"facts.txt"}`;
- tanpa duplikat `--out copy.txt` → `removed=0`, salinan identik dengan sumber;
- `--out ../luar.txt` ditolak tanpa membuat berkas; `--check --out` ditolak; konflik ditolak tanpa
  membuat berkas keluaran; `--out` tanpa nilai dan opsi asing ditolak;
- `clean.txt` lolos `vault facts` dan dipakai `vault derive` → LINK `from_out.rbn`.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T89), 0 peringatan kompilasi,
`OPENAPI_OK paths=15 version=0.41.0`, `rb1 version` → Red Bean 1 v0.41.0.
