# Benchmark observability serve v1 (T47)

- Tanggal: 2026-12-28 04:36 UTC
- Biner: `build/rb1` (320728 B)
- Model: `releases/v0.16.0/rb1-v0.16.0-experts15.rbn` (471 B)
- Endpoint: `GET /v1/version`; 2000 request per run, best of 3 run
- Biner setara T46 (log request stderr aktif, header `X-Request-Id` + `Keep-Alive`)

| Mode | Detik (best) | req/s | rata-rata per request |
| --- | --- | --- | --- |
| keep-alive (satu koneksi) | 0.0330 | 60673.11 | 0.0165 ms |
| koneksi baru per request | 0.0920 | 21742.22 | 0.0460 ms |

Rasio keep-alive vs koneksi baru: **2.79x** lebih cepat.

Catatan: pengukuran loopback pada satu mesin, beban mesin lain tidak dikontrol; kedua mode memakai request dan respons identik.

## Perbandingan dengan baseline sebelum observability

| Biner | keep-alive req/s | koneksi baru req/s | rasio |
| --- | --- | --- | --- |
| v0.16.0 sebelum T45/T46 (T43) | 104.926,92 | 40.362,36 | 2,60x |
| v0.16.0 + T45/T46 (run ini) | 60.673,11 | 21.742,22 | 2,79x |

Throughput turun karena setiap request kini menulis satu baris log ke stderr dan setiap respons
membawa header tambahan; rasio keep-alive terhadap koneksi baru justru naik. Kedua angka diukur
pada mesin dan beban yang sama sekali (`best of 3`), tetapi baseline T43 berasal dari kode pra-T45,
sehingga selisih ini adalah biaya observability, bukan regresi fungsional.

## Perbaikan skrip

`scripts/benchmark_keepalive.sh` dan `scripts/benchmark_serve.sh` kini memulai server dengan
`--max-requests 1000000`: batas default 100 (T44) memutus koneksi di tengah run sehingga mode
keep-alive gagal dengan `ConnectionResetError`. Batas tinggi hanya dipakai untuk pengukuran.
