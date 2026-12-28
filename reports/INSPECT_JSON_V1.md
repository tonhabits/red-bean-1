# T40 — `inspect` / `rbn --json` (2026-12-28)

## Perubahan

- `rb1 inspect <berkas> [--json]` dan `rb1 rbn <berkas> [--json]`:
  - model teks/biner: `{"profile","version","sections","features","nonzero_weights","valid"}`;
  - vault `RBN3CORE`: `{"profile","version","sections","blocks","modalities","tip_hash","valid"}`;
  - opsi tak dikenal ditolak.
- `print_manifest_json()` di `src/main.cpp`; usage diperbarui.

## Bukti (Instabox `tesoci`)

- `tests/accept/T40.sh` → `T40 OK` (model teks, model `RB1W2`, fixture `RBN3CORE`, opsi tak dikenal).
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` (termasuk T40), ctest 1/1.
