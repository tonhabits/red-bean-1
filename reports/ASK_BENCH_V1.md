# Benchmark throughput POST /v1/ask (T65)

- Tanggal: 2026-12-28 22:31 UTC
- Biner: `build/rb1` (348736 B)
- Model: `releases/v0.20.0/rb1-v0.20.0-experts15.rbn` (471 B)
- Prompt tetap `jumlahkan | 2 3 9`; satu koneksi keep-alive; 2000 request per run, best of 3 run

| Metrik | Nilai |
| --- | --- |
| req/s | 60994.87 |
| per request | 0.0164 ms |

Catatan: pengukuran loopback satu mesin tanpa kontrol beban; setiap respons divalidasi
sekali per run (`expert=SUM`, `result=14`) agar bukan pengukuran respons error.
