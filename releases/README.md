# Rilis Red Bean 1

Rilis disusun mengikuti pola *open-weight*: source code + bobot model `.rbn` + model card + laporan.
Bukan aplikasi desktop.

| Versi | Tanggal | Status | Isi | Catatan |
|---|---|---|---|---|
| [v0.1.0](v0.1.0/README.md) | 2026-12-23 | Research artifact | `rb1-v0.1.0-base.rbn` (248 B), `rb1-v0.1.0-upgraded.rbn` (383 B), model card, laporan | RB1 "The Seed" — router + 6 expert aritmetika; bukan LLM |
| [v0.2.0](v0.2.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.2.0-experts15.rbn` (471 B), `rb1-v0.2.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Fifteen Experts" — 15 expert, RB1W2, server HTTP/SSE, templat C03, keluaran desimal |
| [v0.3.0](v0.3.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.3.0-experts15.rbn` (471 B), `rb1-v0.3.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Decimal Input & Real Data" — masukan desimal fixed-point, benchmark PDB 2 desimal, serve bench v2, OpenAPI |
| [v0.4.0](v0.4.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.4.0-experts15.rbn` (471 B), `rb1-v0.4.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Fuzzy Opt-in" — koreksi typo opt-in `--fuzzy` (T26), default tetap kosakata tertutup |
| [v0.5.0](v0.5.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.5.0-experts15.rbn` (471 B), `rb1-v0.5.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Fuzzy + Synonyms Opt-in" — `--fuzzy` (T26) + `--synonyms` (T27), benchmark fuzzy v1, default tetap kosakata tertutup |
| [v0.6.0](v0.6.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.6.0-experts15.rbn` (471 B), `rb1-v0.6.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Explain + Benchmarks" — `rb1 explain` (T28), benchmark fuzzy v1 & sinonim v1, default tetap kosakata tertutup |
| [v0.7.0](v0.7.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.7.0-experts15.rbn` (471 B), `rb1-v0.7.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Batch JSONL + Explain" — `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy & sinonim, default tetap kosakata tertutup |
| [v0.8.0](v0.8.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.8.0-experts15.rbn` (471 B), `rb1-v0.8.0-experts15.rbn1` (135 B), model card, laporan | RB1 "HTTP Explain + Image Opt-in" — `POST /v1/explain` (T30), `rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29), default tetap kosakata tertutup |
| [v0.9.0](v0.9.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.9.0-experts15.rbn` (471 B), `rb1-v0.9.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Eval Opt-in" — opsi `--fuzzy`/`--synonyms` pada `rb1 eval` (T32), default tetap kosakata tertutup |
| [v0.10.0](v0.10.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.10.0-experts15.rbn` (471 B), `rb1-v0.10.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Eval JSON" — opsi `--json` pada `rb1 eval` (T33), default tetap kosakata tertutup |
| [v0.11.0](v0.11.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.11.0-experts15.rbn` (471 B), `rb1-v0.11.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Explain JSON" — opsi `--json` pada `rb1 explain` (T34), paritas dengan `POST /v1/explain`, default tetap kosakata tertutup |
| [v0.12.0](v0.12.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.12.0-experts15.rbn` (471 B), `rb1-v0.12.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Ask JSON" — opsi `--json` pada `rb1 ask` (T35), paritas dengan `rb1 batch`, default tetap kosakata tertutup |
| [v0.13.0](v0.13.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.13.0-experts15.rbn` (471 B), `rb1-v0.13.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Image JSON" — opsi `--json` pada `rb1 image` (T36), paritas dengan `rb1 ask`, default tetap kosakata tertutup |
| [v0.14.0](v0.14.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.14.0-experts15.rbn` (471 B), `rb1-v0.14.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Stream JSON + HTTP Version" — `stream --sentence/--json` (T38), `GET /v1/version` (T37) |
| [v0.23.0](v0.23.0/README.md) | 2026-12-29 | Research artifact | `rb1-v0.23.0-experts15.rbn` (471 B), `rb1-v0.23.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Pack Force + OpenAPI Check" — `--force` pada `pack`/`unpack` (T67), pemeriksa drift OpenAPI (T68), dossier clear RB1 |
| [v0.22.0](v0.22.0/README.md) | 2026-12-29 | Research artifact | `rb1-v0.22.0-experts15.rbn` (471 B), `rb1-v0.22.0-experts15.rbn1` (135 B), model card, laporan | RB1 "CLI Aliases" — `--version`/`-v`, `--help`/`-h` (T66), dokumen arsitektur, audit kesiapan |
| [v0.21.0](v0.21.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.21.0-experts15.rbn` (471 B), `rb1-v0.21.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Ask Endpoint" — `POST /v1/ask` (T64), benchmark 60.994,87 req/s (T65), OpenAPI 11 path |
| [v0.20.0](v0.20.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.20.0-experts15.rbn` (471 B), `rb1-v0.20.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Serve LUT, Stats Reset, Train JSON" — `GET /v1/lut` (T61), `POST /v1/stats/reset` (T62), `train`/`upgrade --json` (T63) |
| [v0.19.0](v0.19.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.19.0-experts15.rbn` (471 B), `rb1-v0.19.0-experts15.rbn1` (135 B), model card, laporan | RB1 "JSON CLI Outputs" — `lut`/`bench`/`fuzz`/`parse`/`core`/`pack`/`unpack --json` (T55–T60) |
| [v0.18.0](v0.18.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.18.0-experts15.rbn` (471 B), `rb1-v0.18.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Log Rotation + Stats" — rotasi log `--log-max-bytes`/`--log-keep` (T52), endpoint `GET /v1/stats` (T53), benchmark stats 1,02x (T54) |
| [v0.17.0](v0.17.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.17.0-experts15.rbn` (471 B), `rb1-v0.17.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Observability Serve" — log request terstruktur (T46), `--log-format text|json` (T51), `--quiet` (T48), `--log-file` (T49), biaya logging <1% (T50) |
| [v0.16.0](v0.16.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.16.0-experts15.rbn` (471 B), `rb1-v0.16.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Keep-Alive Serve" — HTTP/1.1 keep-alive (T42), batas `--idle-timeout`/`--max-requests` (T44), benchmark keep-alive 2,60x (T43), `version --json` (T41) |
| [v0.15.0](v0.15.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.15.0-experts15.rbn` (471 B), `rb1-v0.15.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Experts + Inspect JSON" — HTTP `/v1/experts` (T39), `inspect`/`rbn --json` (T40) |

Setiap rilis juga diterbitkan sebagai GitHub Release dengan tag yang sama (`v0.1.0`, `v0.2.0`, `v0.3.0`, `v0.4.0`, `v0.5.0`, `v0.6.0`, `v0.7.0`, `v0.8.0`, `v0.9.0`, `v0.10.0`, `v0.11.0`, `v0.12.0`, `v0.13.0`, `v0.14.0`, `v0.15.0`, `v0.16.0`, `v0.17.0`, `v0.18.0`, `v0.19.0`, `v0.20.0`, `v0.21.0`, `v0.22.0`, `v0.23.0`).

Rilis v0.13.0 menambahkan opsi `--json` pada `rb1 image` (T36), di samping ask JSON (T35),
explain JSON (T34), eval JSON (T33), eval opt-in (T32), `POST /v1/explain` (T30),
`rb1 image --fuzzy/--synonyms` (T31), `rb1 batch` (T29), `rb1 explain` (T28), benchmark fuzzy v1,
dan benchmark sinonim v1. Mode default tetap kosakata tertutup (T15 lulus). Bobot model
15 expert identik byte-per-byte dengan v0.2.0–v0.12.0.

Rilis v0.14.0 menambahkan opsi `--sentence` dan `--json` pada `rb1 stream` (T38) serta endpoint
HTTP `GET /v1/version` (T37).

Rilis v0.23.0 menambahkan `--force` pada `pack`/`unpack` (T67) dan pemeriksa drift OpenAPI (T68). Rilis v0.22.0 menambahkan alias CLI `--version`/`--help` (T66) dan dokumen arsitektur RB1 v1. Rilis v0.21.0 menambahkan `POST /v1/ask` (T64) beserta benchmark throughput-nya (T65) dan melengkapi OpenAPI untuk endpoint stats/lut/ask. Rilis v0.20.0 menambahkan `GET /v1/lut`, `POST /v1/stats/reset`, serta keluaran JSON `train`/`upgrade` (T61–T63). Rilis v0.19.0 menambahkan keluaran JSON untuk perintah `lut`, `bench`, `fuzz`, `parse`, `core`, `pack`, dan `unpack` (T55–T60). Rilis v0.18.0 menambahkan rotasi berkas log (`--log-max-bytes`/`--log-keep`, T52), endpoint `GET /v1/stats` (T53), dan benchmarknya (T54). Rilis v0.17.0 menambahkan observability `serve`: log request terstruktur (T46), format `text|json` (T51), `--quiet` (T48), `--log-file` (T49), dengan biaya logging terukur di bawah 1% (T50). Rilis v0.16.0 menambahkan keep-alive HTTP/1.1 pada `serve` (T42) beserta batas `--idle-timeout`/`--max-requests` (T44), benchmark keep-alive 2,60x (T43), dan `rb1 version --json` (T41). Rilis v0.15.0 menambahkan endpoint HTTP `GET /v1/experts` (T39) dan keluaran JSON untuk `inspect`/`rbn` (T40).
