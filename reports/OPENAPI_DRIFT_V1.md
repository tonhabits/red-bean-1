# T68 — Pemeriksa drift OpenAPI vs rute (2026-12-29)

## Perubahan

- `scripts/check_openapi.py`: membandingkan daftar path di `docs/research/RB1_OPENAPI.yaml` dengan
  seluruh `path == "..."` di `src/main.cpp`, dan membandingkan `info.version` OpenAPI dengan
  `VERSION` di `CMakeLists.txt`. Keluar 0 dengan `OPENAPI_OK paths=<n> version=<v>`, atau 2 jenis
  pesan drift (`PATH tidak ada di OpenAPI`, `PATH di OpenAPI tanpa handler`,
  `Versi tidak sinkron`) dan exit 1.
- Argumen opsional memungkinkan pemeriksaan terhadap berkas lain (dipakai untuk uji negatif).
- `tests/accept/T68.sh` menjalankan pemeriksa pada repo dan dua uji negatif (path dihapus,
  versi diubah).

## Bukti (Instabox `tesoci`)

`tests/accept/T68.sh` → `T68 OK`:

- repo saat ini: `OPENAPI_OK paths=11 version=0.22.0`;
- OpenAPI tanpa `/v1/ask` → exit 1;
- OpenAPI dengan versi diganti `0.0.0` → exit 1.

## Catatan

- Pemeriksa ini mencegah kejadian seperti sebelum T126/T61: endpoint/versi bertambah di kode
  tetapi kontrak OpenAPI tidak ikut diperbarui.
