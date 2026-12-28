# T57 — Keluaran JSON `rb1 fuzz` (2026-12-28)

## Perubahan

- `rb1 fuzz <file.rbn> [--json]`: dengan `--json` keluaran menjadi satu objek
  `{"ok":true,"mutations":N,"accepted":N,"rejected":N}`.
- Tanpa `--json`, baris `FUZZ_OK mutations=… accepted=… rejected=…` tidak berubah.
- Opsi lain ditolak: `RB1 ERROR: Unknown fuzz option: <opsi>` dengan exit 1.

## Bukti (Instabox `tesoci`)

`tests/accept/T57.sh` → `T57 OK`:

- model v0.18.0 → teks `FUZZ_OK mutations=5181 accepted=1212 rejected=3969`;
  JSON `{"ok":true,"mutations":5181,"accepted":1212,"rejected":3969}`;
- ketiga angka dibandingkan satu per satu antara teks dan JSON, dan `mutations = accepted + rejected`;
- `rb1 fuzz <model> --nope` ditolak.

## Catatan

- `FuzzResult` yang sama dipakai kedua printer, jadi tidak ada jalur hitung kedua.
