# T93 — `POST /v1/vault/compact` (RB2 B3, 2026-12-30)

## Perubahan

- Endpoint baru `POST /v1/vault/compact` (paritas penuh `rb1 vault compact`, T87–T89):
  - body `{"file":"facts.txt","check":false,"out":"keluaran.txt"}` — `file` wajib;
  - `check:true` melaporkan duplikat tanpa menulis berkas;
  - `out` menulis hasil deduplikasi ke berkas lain di dalam direktori vault tanpa mengubah sumber;
  - `check`+`out` ditolak 400 (`Cannot combine --check and --out`);
  - validasi sama dengan CLI: komentar dipertahankan, baris kosong dibuang, instruksi asing/konflik/
    angka invalid ditolak tanpa mengubah berkas, tulis atomik hanya bila ada duplikat atau `out`;
  - respons 200 JSON `{"file":…,"before":N,"after":N,"removed":N[, "source":…][, "check":true]}`.
- Status: tanpa `--vault` 404; tanpa `file` 400; berkas tidak ada 404; path `file`/`out` di luar
  direktori vault 400; dataset invalid 400; kegagalan tulis 500.
- OpenAPI: path `/v1/vault/compact` ditambahkan (`OPENAPI_OK paths=16`).

## Bukti (`tests/accept/T93.sh` → `T93 OK`)

- Tanpa `--vault` → 404.
- `{"file":"facts.txt","check":true}` → `{"file":"facts.txt","before":3,"after":2,"removed":1,"check":true}`, berkas tidak berubah.
- `{"file":"facts.txt"}` → `{"file":"facts.txt","before":3,"after":2,"removed":1}`, duplikat dihapus, komentar dipertahankan.
- Compact ulang → `removed:0`.
- `{"file":"dup.txt","out":"out.txt"}` → `{"file":"out.txt","before":2,"after":1,"removed":1,"source":"dup.txt"}`, sumber tidak berubah, `out.txt` berisi 1 fakta.
- Error: `check`+`out` → 400, tanpa `file` → 400, berkas tidak ada → 404, path luar → 400, `out` luar → 400 tanpa membuat berkas, dataset invalid (`mul`) → 400 tanpa mengubah berkas; tidak ada `.tmp` tertinggal.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T93; T75 sempat flake "server tidak siap"
pada host load ~4–5 lalu lulus pada run berikutnya), 0 peringatan kompilasi,
`OPENAPI_OK paths=16 version=0.46.0`, `RB2_AUDIT_OK cross=667/667 sources=7
artifact=770796/34603008 checksums=46 openapi=ok ctest=ok`, biner Linux 482.064 B.
