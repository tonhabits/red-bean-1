# T42 — Keep-alive HTTP/1.1 pada `rb1 serve` (2026-12-28)

## Perubahan

- `rb1 serve` kini mempertahankan koneksi bila client meminta `Connection: keep-alive`
  pada HTTP/1.1 (default HTTP/1.1 tanpa header `Connection` juga keep-alive). Satu socket
  TCP melayani banyak request berurutan.
- `Connection: close` (atau HTTP/1.0) tetap menutup koneksi seperti sebelumnya; respons SSE
  (`text/event-stream`) selalu `close`.
- Client yang menutup koneksi di antara request ditangani sebagai akhir sesi (tanpa error 400).

## Bukti (Instabox `tesoci`)

- `tests/accept/T42.sh` → `T42 OK`:
  - tiga request berurutan pada satu socket (`/health`, `/v1/version`, `/v1/models`) →
    `keep=true`, `keep=true`, `keep=false` (header `Connection: close` terakhir dihormati);
  - HTTP/1.0 tanpa header → koneksi ditutup, tanpa `keep-alive`;
  - `GET /tidak-ada` → `404` dan server tetap melayani.
- `bash scripts/verify.sh` → `LULUS T42`, `VERIFIKASI LULUS`, ctest 1/1.

## Batasan

- Tidak ada batas jumlah request per koneksi; koneksi ditutup oleh client atau oleh timeout
  baca/tulis 5 detik yang sudah ada sebelumnya.
