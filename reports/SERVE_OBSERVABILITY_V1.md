# T45 — Header observability `rb1 serve` (2026-12-28)

## Perubahan

- **`X-Request-Id`**: header client diteruskan apa adanya bila valid (≤64 karakter,
  `A-Z a-z 0-9 - _ .`); bila tidak ada atau tidak valid, server membuat ID sendiri
  berbentuk `rb1-<counter>` (counter per proses). Header selalu ada di setiap respons.
- **`Keep-Alive: timeout=<idle>, max=<max>`**: dikirim hanya saat koneksi dipakai ulang,
  memakai nilai `--idle-timeout` dan `--max-requests` yang aktif (default 30 / 100).

## Bukti (Instabox `tesoci`)

`tests/accept/T45.sh` → `T45 OK` (serve `--idle-timeout 7 --max-requests 5`):

- `X-Request-Id: abc-123` → respons memuat header `X-Request-Id: abc-123`;
- `X-Request-Id: bad id!!` → diganti `rb1-<n>`;
- ID 65 karakter → diganti `rb1-<n>`;
- dua request pada satu socket → keduanya `Keep-Alive: timeout=7, max=5` dan `X-Request-Id: rb1-<n>`.

## Catatan

- Header ini murni observability: tidak mengubah routing, jawaban, atau semantik keep-alive.
- Counter request ID tidak direset antar koneksi; ia hanya unik di dalam satu proses server.
