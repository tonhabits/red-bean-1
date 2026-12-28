# T59 — Keluaran JSON `rb1 core` (2026-12-28)

## Perubahan

- `rb1 core <EXPERT> <numbers> [--decimals N] [--json]`: dengan `--json` keluaran menjadi
  `{"expert":"SUM","result":"14","decimals":0}`.
- Tanpa `--json`, keluaran hanya nilai hasil seperti sebelumnya.
- Opsi lain ditolak: `RB1 ERROR: Unknown core option: <opsi>` dengan exit 1; `--decimals`
  di luar 0..6 tetap ditolak.

## Bukti (Instabox `tesoci`)

`tests/accept/T59.sh` → `T59 OK`:

- pasangan teks vs JSON dibandingkan untuk `SUM`, `MAX`, `MEAN` (dua kali, termasuk `--decimals 2`),
  `COUNT`, dan `RANK`; field `expert`, `result`, `decimals` cocok;
- `core SUM "2 3 9" --nope` dan `--decimals 9` ditolak.

## Catatan

- `result` di JSON berupa string agar format desimal (mis. `4.67`) tidak berubah menjadi float.
