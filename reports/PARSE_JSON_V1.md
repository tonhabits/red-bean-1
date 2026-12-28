# T58 — Keluaran JSON `rb1 parse` (2026-12-28)

## Perubahan

- `rb1 parse <dataset.txt> [--json]`: dengan `--json` setiap record ditulis sebagai satu objek JSON
  (JSONL): `{"record":N,"tokens":[...],"image":bool,"values":N,"rows":N,"expected":N,"label":"SUM"|…|"NONE"}`.
- Tanpa `--json`, baris `RECORD=… TOKENS=… IMAGE=… VALUES=… ROWS=… EXPECTED=… LABEL=…` tidak berubah.
- Opsi lain ditolak: `RB1 ERROR: Unknown parse option: <opsi>` dengan exit 1.

## Bukti (Instabox `tesoci`)

`tests/accept/T58.sh` → `T58 OK` pada `data/experts_v3_validation.txt`:

- jumlah baris teks = jumlah baris JSON;
- setiap record dibandingkan field per field: `record`, daftar `tokens`, `image`, `values`, `rows`,
  `expected`, `label`;
- `rb1 parse <dataset> --nope` ditolak.

## Catatan

- Token di JSON berupa array (di teks dipisah koma), satu-satunya perbedaan representasi.
