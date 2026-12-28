# Benchmark Latensi/Throughput `rb1 serve` v2

- Waktu (UTC): 2026-12-28T00:05:00Z
- Commit: 447fe0c
- Sistem: Linux x86_64
- Biner: build/rb1 (265848 byte)
- Model: releases/v0.2.0/rb1-v0.2.0-experts15.rbn (471 byte)
- Metode: 300 request berurutan per endpoint (curl, koneksi baru tiap request), 3 warmup

| Endpoint | Request | N | p50 (ms) | p95 (ms) | avg (ms) | req/detik | total (s) |
|---|---|---:|---:|---:|---:|---:|---:|
| health | GET /health | 300 | 0.26 | 1.15 | 0.47 | 149.66 | 2.004609 |
| models | GET /v1/models | 300 | 0.28 | 1.33 | 0.76 | 136.28 | 2.201424 |
| chat | POST /v1/chat/completions | 300 | 0.31 | 1.08 | 0.50 | 159.15 | 1.885066 |

## Catatan

- Server single-threaded (satu koneksi pada satu waktu); klien berurutan, tanpa keep-alive.
- Latensi termasuk pembukaan koneksi TCP lokal dan pembuatan proses curl (overhead klien).
- Angka dihasilkan oleh `scripts/benchmark_serve.sh`; tidak ada angka yang ditulis manual.
