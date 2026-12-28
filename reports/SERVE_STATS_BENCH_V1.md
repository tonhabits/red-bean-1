# Benchmark endpoint stats serve v1 (T54)

- Tanggal: 2026-12-28 12:26 UTC
- Biner: `build/rb1` (330712 B)
- Model: `releases/v0.17.0/rb1-v0.17.0-experts15.rbn` (471 B)
- Mode: satu koneksi keep-alive, 2000 request per run, best of 3 run

| Endpoint | req/s | per request |
| --- | --- | --- |
| `GET /v1/version` | 59105.56 | 0.0169 ms |
| `GET /v1/stats` | 60415.02 | 0.0166 ms |

Rasio /v1/stats terhadap /v1/version: **1.02x** (keduanya diukur pada biner dan run yang sama).

Catatan: pengukuran loopback pada satu mesin tanpa kontrol beban lain; /v1/stats mengembalikan
objek lebih besar (counter per status) sehingga selisih kecil dianggap wajar.
