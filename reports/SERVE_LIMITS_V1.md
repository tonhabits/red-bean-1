# T44 — Batas koneksi keep-alive pada `rb1 serve` (2026-12-28)

## Perubahan

- `rb1 serve ... [--idle-timeout N] [--max-requests N]`
  - `--idle-timeout N` (1–3600 detik, default 30) mengatur batas diam socket
    (`SO_RCVTIMEO`); koneksi yang tidak mengirim request ditutup.
  - `--max-requests N` (1–1.000.000, default 100) membatasi jumlah request yang
    dilayani pada satu koneksi keep-alive; setelah batas tercapai socket ditutup dan
    client membuka koneksi baru.
- Nilai di luar rentang ditolak dengan `RB1 ERROR: ...` dan exit code 1.

## Bukti (Instabox `tesoci`)

`tests/accept/T44.sh` → `T44 OK`:

- `--max-requests 3`: satu socket melayani tepat 3 request lalu tertutup (`served=3 closed=true`);
- `--idle-timeout 1`: koneksi diam >1 detik ditutup client-side (`closed=true`);
- `--idle-timeout 0` dan `--max-requests 0` ditolak (exit non-zero);
- default: lima request berurutan pada satu socket tetap dilayani (`served=5`).

## Catatan

- Tanpa opsi, perilaku sama seperti T42 kecuali koneksi kini dibatasi 100 request dan
  30 detik idle, sehingga koneksi yang menganggur tidak menggantung.
