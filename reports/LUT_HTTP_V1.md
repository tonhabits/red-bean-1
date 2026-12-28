# T61 — Endpoint `GET /v1/lut` pada `rb1 serve` (2026-12-28)

## Perubahan

- `GET /v1/lut` mengembalikan objek JSON yang sama dengan `rb1 lut <model> --json`:
  `{"features","states","known","unknown","per_expert","table_bytes","lut6_table","equivalent"}`.
- Objek dibentuk oleh `lut_summary_json(const LutSummary&)` yang dipakai bersama printer CLI
  (T55) dan handler HTTP, jadi tidak ada jalur hitung kedua.
- Endpoint mengikuti aturan `--api-key` yang sama seperti `/v1/*` lain (401 tanpa header yang benar).
- Tidak ada perubahan pada rute lain, payload, atau perilaku keep-alive.

## Bukti (Instabox `tesoci`)

`tests/accept/T61.sh` → `T61 OK`:

- body HTTP `/v1/lut` identik (dibandingkan sebagai objek JSON) dengan keluaran `rb1 lut … --json`;
  untuk model 15 expert: `features=15`, `states=32768`, `equivalent=true`, 15 `per_expert`; untuk model
  `base.rbn` yang dipakai `verify.sh`: `features=12`, `states=4096` — angka mengikuti model, dan
  `states == 2^features` selalu berlaku;
- server dengan `--api-key secret`: request tanpa header → `401`, dengan `Bearer secret` → `200`.

## Catatan

- LUT dihitung ulang per request dari router di memori; ukurannya kecil (15 fitur → 32768 state),
  jadi tidak ada cache khusus.
