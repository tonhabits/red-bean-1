# T70 — Endpoint `GET /v1/vault` pada `rb1 serve` (2026-12-29)

## Perubahan

- `rb1 serve ... --vault <vault.idx>`: menyimpan path indeks vault relatif untuk dilayani lewat HTTP.
- `GET /v1/vault` mengembalikan objek yang sama dengan `rb1 vault <vault.idx> --json`:
  `{"base":…,"links":[{"path":…,"expert":…,"bytes":…}],"total_bytes":N}`.
  - Tanpa `--vault` → `404 Not Found` (`Vault not configured`).
  - Vault yang tidak valid → `500` dengan pesan error parsing/validasi.
- `RB1_OPENAPI.yaml` mendapat path `/v1/vault` (12 path); `scripts/check_openapi.py` memastikan tetap sinkron.

## Bukti (Instabox `tesoci`)

`tests/accept/T70.sh` → `T70 OK`:

- server tanpa `--vault` → `GET /v1/vault` 404;
- server dengan `--vault vault.idx` → 200 dan objeknya identik dengan `rb1 vault --json`.

## Catatan

- Validasi vault tetap dilakukan setiap request lewat `load_vault` (belum ada cache); ukuran vault kecil
  sehingga biayanya kecil, tetapi ini bisa dioptimalkan pada slice berikutnya.
