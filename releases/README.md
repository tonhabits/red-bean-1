# Rilis Red Bean 1

Rilis disusun mengikuti pola *open-weight*: source code + bobot model `.rbn` + model card + laporan.
Bukan aplikasi desktop.

| Versi | Tanggal | Status | Isi | Catatan |
|---|---|---|---|---|
| [v0.1.0](v0.1.0/README.md) | 2026-12-23 | Research artifact | `rb1-v0.1.0-base.rbn` (248 B), `rb1-v0.1.0-upgraded.rbn` (383 B), model card, laporan | RB1 "The Seed" — router + 6 expert aritmetika; bukan LLM |
| [v0.2.0](v0.2.0/README.md) | 2026-12-28 | Research artifact | `rb1-v0.2.0-experts15.rbn` (471 B), `rb1-v0.2.0-experts15.rbn1` (135 B), model card, laporan | RB1 "Fifteen Experts" — 15 expert, RB1W2, server HTTP/SSE, templat C03, keluaran desimal |

Setiap rilis juga diterbitkan sebagai GitHub Release dengan tag yang sama (`v0.1.0`, `v0.2.0`).

Rilis v0.2.0 memuat model 15 expert (termasuk MODE, DIFF, PERCENT, RANK), format biner `RB1W2`
15 expert, server HTTP OpenAI-compatible + SSE, templat kalimat C03, dan format keluaran desimal
`--decimals 0..6`. Model 11 expert dan `RB1W1` legacy tetap terbaca oleh pembaca saat ini.
