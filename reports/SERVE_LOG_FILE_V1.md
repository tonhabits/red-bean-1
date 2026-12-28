# T49 — Opsi `--log-file` pada `rb1 serve` (2026-12-28)

## Perubahan

- `rb1 serve ... [--log-file PATH]`: baris log `REQUEST ...` (T46) ditulis ke berkas
  (mode append), bukan ke stderr. Berkas dibuat bila belum ada.
- `--quiet` (T48) tetap menang: dengan `--quiet` tidak ada baris yang ditulis ke stderr
  maupun ke berkas.
- Path yang tidak bisa dibuka (mis. direktori induk tidak ada) menghasilkan
  `RB1 ERROR: Cannot open log file: <path>` dan exit code 1 sebelum server bind.
- stdout tetap hanya `LISTENING port=…`.

## Bukti (Instabox `tesoci`)

`tests/accept/T49.sh` → `T49 OK`:

- `--log-file`: tiga request (`/health`, `/v1/version`, `/tidak-ada`) → tepat 3 baris di
  berkas, format `REQUEST id=logfile-1 method=GET path=/health status=200 duration_ms=<n.nn>`,
  baris `path=/tidak-ada status=404` tercatat, stderr bersih (0 baris);
- server kedua dengan berkas yang sama → total 4 baris (append, tidak menimpa);
- `--quiet --log-file` → 0 baris di berkas;
- `--log-file <dir tidak ada>/access.log` → server menolak dengan exit non-zero.

## Catatan

- Berkas dibuka sekali saat start dan ditutup saat proses berhenti; tidak ada rotasi log.
