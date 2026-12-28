# Benchmark throughput `rb1 stream` v1 (2026-12-28)

Perintah: `bash scripts/benchmark_stream.sh`; model `releases/v0.14.0/rb1-v0.14.0-experts15.rbn`; input 70000 baris
(5 agregat x 10 negara, World Bank 2019-2023, diulang 1400x; data nyata).

| Mode | Baris input | Baris keluaran | Baris/detik (terbaik 3 run) | Waktu (ns) |
|---|---|---|---|---|
| plain | 70000 | 70000 | 524144.57 | 133550941 |
| sentence | 70000 | 70000 | 357115.24 | 196015158 |
| json | 70000 | 70000 | 255141.25 | 274357835 |

Catatan: satu proses, stdin/stdout file, 3 run per mode dan diambil waktu tercepat;
angka adalah hasil nyata run ini. Mode dibandingkan hanya untuk indikasi biaya tambahan
`--sentence`/`--json`, bukan benchmark lintas sistem.
