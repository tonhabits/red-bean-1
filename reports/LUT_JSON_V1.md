# T55 — Keluaran JSON `rb1 lut` (2026-12-28)

## Perubahan

- `rb1 lut <model.rbn> [--json]`: dengan `--json` keluaran menjadi satu objek JSON:
  `{"features":N,"states":N,"known":N,"unknown":N,"per_expert":{...},"table_bytes":N,"lut6_table":N,"equivalent":true|false}`.
- Tanpa `--json`, keluaran tetap baris `LUT_*` seperti sebelumnya (tidak berubah).
- Opsi lain ditolak: `RB1 ERROR: Unknown lut option: <opsi>` dengan exit 1.
- Nilai JSON dibaca dari `LutSummary` yang sama dengan printer teks, jadi tidak ada jalur hitung kedua.

## Bukti (Instabox `tesoci`)

`tests/accept/T55.sh` → `T55 OK`:

- model v0.18.0 → teks `LUT_FEATURES=15 LUT_STATES=32768 LUT_KNOWN=15 LUT_UNKNOWN=32753 …`;
  JSON `{"features":15,"states":32768,"known":15,"unknown":32753,"per_expert":{…},"table_bytes":12288,"lut6_table":1536,"equivalent":true}`;
- seluruh field teks dan JSON dibandingkan satu per satu (termasuk 15 `per_expert`) dan cocok;
- `rb1 lut <model> --nope` ditolak.

## Catatan

- `equivalent` di JSON berupa boolean (di teks berupa `1`/`0`), satu-satunya perbedaan representasi.
