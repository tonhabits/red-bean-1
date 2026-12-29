# T69 — Perintah `rb1 vault` (slice B1 RB2, 2026-12-29)

## Perubahan

- `rb1 vault <vault.idx> [--json]` membaca indeks vault relatif sesuai
  `docs/research/RB2_VAULT_SPEC_V1.md`:
  - baris pertama non-kosong harus `VERSION 1`;
  - tepat satu `BASE <path>`;
  - nol atau lebih `LINK <path> <EXPERT> <bytes>`;
  - komentar `#` dan baris kosong diabaikan; urutan baris tidak memengaruhi hasil.
- Validasi: berkas BASE/LINK harus ada, ukuran LINK harus sama dengan yang tertulis di indeks,
  setiap berkas harus bisa dibaca `Router::load` (format `.rbn`/`.rbn1`), nama expert pada LINK
  harus dikenal, LINK duplikat ditolak, vault tanpa BASE ditolak.
- Keluaran teks: `VAULT_BASE=…`, `VAULT_LINKS=n`, `VAULT_TOTAL_BYTES=n`, `VAULT_OK`.
- Keluaran JSON: `{"base":…,"links":[{"path":…,"expert":…,"bytes":…}],"total_bytes":N}`.
- Opsi lain ditolak (`Unknown vault option: …`).

## Bukti (Instabox `tesoci`)

`tests/accept/T69.sh` → `T69 OK`:

- vault dengan `BASE base.rbn` + `LINK link.rbn1 SUM <size>` → teks dan JSON konsisten,
  `total_bytes` > ukuran LINK;
- ditolak: vault tanpa BASE, `VERSION 2`, ukuran LINK tidak cocok, LINK duplikat, berkas hilang,
  opsi asing.

## Catatan

- Belum ada endpoint HTTP `GET /v1/vault` pada slice ini (masih usulan di spesifikasi).
