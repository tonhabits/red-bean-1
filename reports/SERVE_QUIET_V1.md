# T48 — Opsi `--quiet` pada `rb1 serve` (2026-12-28)

## Perubahan

- `rb1 serve ... [--quiet]`: mematikan baris log `REQUEST ...` (T46) ke stderr.
- Default tidak berubah: tanpa `--quiet`, setiap request selesai tetap menulis satu baris.
- stdout tetap hanya `LISTENING port=…` sehingga skrip pembaca port tidak terpengaruh.
- Header `X-Request-Id` dan `Keep-Alive: timeout=…, max=…` (T45) tetap dikirim meski `--quiet`.

## Bukti (Instabox `tesoci`)

`tests/accept/T48.sh` → `T48 OK`:

- default: 2 request (`/health` dengan `X-Request-Id: quiet-a`, `/v1/version`) → tepat 2 baris
  `REQUEST`, termasuk `REQUEST id=quiet-a method=GET path=/health status=200 …`;
- `--quiet`: `/health`, `/tidak-ada`, `/v1/version` → 0 baris `REQUEST`, status 200/404/200,
  body `/v1/version` tetap memuat `"experts":15`, stdout tetap `LISTENING port=<n>`;
- `--quiet` tidak menghapus header `X-Request-Id`.

## Catatan

- Opsi ini hanya memengaruhi logging; routing, batas koneksi, dan payload tidak berubah.
