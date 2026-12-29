# T67 — Opsi `--force` pada `rb1 pack` / `rb1 unpack` (2026-12-29)

## Perubahan

- `rb1 pack <in.rbn> <out.rbn1> [--json] [--force]` dan
  `rb1 unpack <in.rbn1> <out.rbn> [--json] [--force]`.
- Tanpa `--force`, perilaku lama dipertahankan: menolak menimpa berkas keluaran yang sudah ada
  (`Output already exists; use a new path`).
- Dengan `--force`, berkas keluaran ditimpa; hasilnya tetap byte-identik dengan proses biasa.
- `--json` dan `--force` bisa dipakai bersama dalam urutan apa pun; opsi asing tetap ditolak
  (`Unknown pack option` / `Unknown unpack option`).
- `Router::save` dan `Router::save_packed` kini menerima parameter `bool force = false`; pemanggil
  lain (`train`, `upgrade`) tetap memakai nilai bawaan sehingga tidak bisa menimpa diam-diam.

## Bukti (Instabox `tesoci`)

`tests/accept/T67.sh` → `T67 OK`:

- pack kedua ke berkas yang sama gagal dengan pesan `Output already exists`, lalu `pack --force`
  berhasil dan hasilnya `cmp`-identik dengan pack ke berkas baru;
- `pack --force --json` menghasilkan `{"packed":…,"bytes":…}` yang `bytes`-nya sama dengan ukuran nyata;
- unpack tanpa `--force` ditolak, dengan `--force` berhasil dan hasilnya identik dengan model asal;
- `--force --nope` tetap ditolak.
