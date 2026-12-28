# Benchmark keep-alive serve v1 (T43)

- Tanggal: 2026-12-28 03:57 UTC
- Biner: `build/rb1` (311544 B)
- Model: `releases/v0.15.0/rb1-v0.15.0-experts15.rbn` (471 B)
- Endpoint: `GET /v1/version`; 2000 request, best of 3 run

| Mode | Detik (best) | req/s | rata-rata per request |
| --- | --- | --- | --- |
| keep-alive (satu koneksi) | 0.0191 | 104926.92 | 0.0095 ms |
| koneksi baru per request | 0.0496 | 40362.36 | 0.0248 ms |

Rasio keep-alive vs koneksi baru: **2.60x** lebih cepat.

Catatan: pengukuran loopback pada satu mesin, beban mesin lain tidak dikontrol; kedua mode memakai request dan respons identik.
