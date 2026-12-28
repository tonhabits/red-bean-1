# Benchmark biaya logging serve v1 (T50)

- Tanggal: 2026-12-28 05:07 UTC
- Biner: `build/rb1` (321008 B)
- Model: `releases/v0.16.0/rb1-v0.16.0-experts15.rbn` (471 B)
- Endpoint: `GET /v1/version` pada satu koneksi keep-alive; 2000 request, best of 3 run
- Ketiga mode memakai biner yang sama; hanya tujuan log yang berbeda.

| Mode | req/s | per request | relatif ke `--quiet` |
| --- | --- | --- | --- |
| `--quiet` (tanpa log) | 67372.48 | 0.0148 ms | +0.0% |
| `--log-file` | 66767.98 | 0.0150 ms | -0.9% |
| default (stderr) | 67004.73 | 0.0149 ms | -0.5% |

Baris log yang ditulis: mode default menulis 6000 baris ke stderr,
mode log-file menulis 6000 baris ke berkas, mode `--quiet` menulis 0 baris.

Catatan: pengukuran loopback satu mesin tanpa kontrol beban; selisih di bawah beberapa persen
berada dalam derau antar-run.
