# T62 — Endpoint `POST /v1/stats/reset` pada `rb1 serve` (2026-12-28)

## Perubahan

- `POST /v1/stats/reset` mengosongkan counter statistik (T53) dan memulai ulang `uptime_seconds`,
  lalu mengembalikan `{"reset":true}`.
- Request reset itu sendiri dihitung setelah responsnya terkirim (sama seperti semua request lain),
  jadi `GET /v1/stats` berikutnya melaporkan `requests_total = 1`.
- `GET /v1/stats/reset` tetap 404 (hanya `POST` yang dilayani).
- Mengikuti aturan `--api-key` seperti `/v1/*` lain.

## Bukti (Instabox `tesoci`)

`tests/accept/T62.sh` → `T62 OK`:

- dua request (`/health`, `/v1/experts`) → `/v1/stats` melaporkan `requests_total=2`;
- `POST /v1/stats/reset` → `{"reset":true}`;
- `/v1/stats` berikutnya: `requests_total=1`, `requests_by_status={"200":1}`,
  `keep_alive_connections=0`, `bytes_sent_total>0`, `uptime_seconds>=0`;
- `GET /v1/stats/reset` → `404`.

## Catatan

- Reset berguna untuk mengukur fase tertentu (mis. setelah warm-up) tanpa me-restart server.
