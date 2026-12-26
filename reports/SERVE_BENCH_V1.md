# Benchmark Latensi/Throughput `rb1 serve` v1

- Waktu (UTC): 2026-12-26T10:11:38Z
- Commit: 568328e
- Sistem: Linux x86_64
- Biner: build/rb1 (230000 byte)
- Model: reports/local/models/upgraded.rbn (383 byte)
- Metode: 300 request berurutan per endpoint (curl, koneksi baru tiap request), 3 warmup

| Endpoint | Request | N | p50 (ms) | p95 (ms) | avg (ms) | req/detik | total (s) |
|---|---|---:|---:|---:|---:|---:|---:|
| health | GET /health | 300 | 0.00 | 0.67 | 1.73 | 116.10 | 2.584000 |
| models | GET /v1/models | 300 | 0.00 | 4.00 | 3.90 | 97.21 | 3.086124 |
| chat | POST /v1/chat/completions | 300 | 0.00 | 1.02 | 6.15 | 77.26 | 3.883152 |

## Catatan

- Server single-threaded (satu koneksi pada satu waktu); klien berurutan, tanpa keep-alive.
- Latensi termasuk pembukaan koneksi TCP lokal dan pembuatan proses curl (overhead klien).
- Angka dihasilkan oleh `scripts/benchmark_serve.sh`; tidak ada angka yang ditulis manual.
