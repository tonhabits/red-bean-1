# T52 — Rotasi berkas log pada `rb1 serve` (2026-12-28)

## Perubahan

- `rb1 serve ... [--log-max-bytes N] [--log-keep N]`
  - `--log-max-bytes N` (0–1.073.741.824, default `0` = rotasi mati): sebelum menulis baris
    berikutnya, bila ukuran berkas aktif sudah mencapai batas, berkas diputar.
  - `--log-keep N` (1–100, default `3`): jumlah arsip yang disimpan, yaitu `PATH.1` sampai `PATH.N`.
    Arsip paling lama (`PATH.N`) dibuang saat putaran baru terjadi.
- Rotasi hanya berlaku bila `--log-file PATH` dipakai; tanpa `--log-file` baris tetap ke stderr
  dan tidak ada berkas yang diputar.
- Berlaku sama untuk `--log-format text` dan `--log-format json`; `--quiet` tetap mematikan log.
- Nilai di luar rentang ditolak sebelum server bind
  (`RB1 ERROR: Invalid log max bytes (0..1073741824)` / `Invalid log keep (1..100)`), exit 1.
- Berkas aktif selalu lebih kecil dari batas setelah putaran; tidak ada baris terbaru yang
  hilang karena rotasi dilakukan sebelum penulisan baris, bukan sesudahnya.

## Bukti (Instabox `tesoci`)

`tests/accept/T52.sh` → `T52 OK`:

- tanpa `--log-max-bytes`: 20 request → 20 baris di berkas, `PATH.1` tidak pernah dibuat;
- `--log-max-bytes 300 --log-keep 3` dengan 60 request: `PATH.1` dan `PATH.2` terbentuk, tiap berkas
  ≤ 800 B, tiap arsip terisi, dan total baris lebih besar daripada baris di berkas aktif;
- `--log-max-bytes 250 --log-keep 2`: baris terakhir (`id=last-line`) tercatat di berkas aktif;
- `--log-format json --log-max-bytes 200`: arsip `.1` dibuat dan berkas aktif tetap berisi objek JSON;
- `--log-max-bytes -1` dan `--log-keep 0` ditolak dengan pesan yang sesuai;
- `--quiet --log-file ... --log-max-bytes 100`: 0 baris ditulis.

## Catatan

- Rotasi memakai `std::filesystem::rename` dengan `std::error_code` (tidak melempar saat arsip
  sumber belum ada); `#include <filesystem>` ditambahkan.
- Pemutaran terjadi di proses yang sama dan single-threaded, jadi tidak ada balapan antar-request.
