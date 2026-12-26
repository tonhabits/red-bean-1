# Benchmark Latensi/Throughput `rb1 serve` v1

- Waktu (UTC): 2026-12-26T10:12:21Z
- Commit: 3c344c5
- Sistem: Linux x86_64
- Biner: build/rb1 (230000 byte)
- Model: reports/local/models/upgraded.rbn (383 byte)
- Metode: 300 request berurutan per endpoint (curl, koneksi baru tiap request), 3 warmup

| Endpoint | Request | N | p50 (ms) | p95 (ms) | avg (ms) | req/detik | total (s) |
|---|---|---:|---:|---:|---:|---:|---:|
| health | GET /health | 300 | 0.00 | 2.27 | 4.65 | 85.32 | 3.516000 |
| models | GET /v1/models | 300 | 0.00 | 4.00 | 10.37 | 55.47 | 5.408000 |
| chat | POST /v1/chat/completions | 300 | 0.00 | 20.00 | 3.56 | 86.31 | 3.476000 |

## Catatan

- Server single-threaded (satu koneksi pada satu waktu); klien berurutan, tanpa keep-alive.
- Latensi termasuk pembukaan koneksi TCP lokal dan pembuatan proses curl (overhead klien).
- Angka dihasilkan oleh `scripts/benchmark_serve.sh`; tidak ada angka yang ditulis manual.
