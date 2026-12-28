# T51 — Opsi `--log-format text|json` pada `rb1 serve` (2026-12-28)

## Perubahan

- `rb1 serve ... [--log-format text|json]`, default `text`.
- `text` (default, sama seperti T46):
  `REQUEST id=<id> method=<M> path=<P> status=<kode> duration_ms=<n.nn>`.
- `json`: satu objek JSON per baris dengan kunci tetap
  `{"id":…,"method":…,"path":…,"status":…,"duration_ms":…}`; string di-escape dengan
  `json_escape` yang sama seperti respons HTTP, `duration_ms` berupa angka 3 desimal.
- Nilai selain `text`/`json` ditolak: `RB1 ERROR: Unknown log format: <nilai> (text|json)`, exit 1
  sebelum server bind.
- Berlaku sama untuk stderr maupun `--log-file` (T49); `--quiet` (T48) tetap mematikan log.

## Bukti (Instabox `tesoci`)

`tests/accept/T51.sh` → `T51 OK`:

- default dan `--log-format text` → baris `REQUEST …` seperti T46;
- `--log-format json` → 2 baris objek JSON yang lolos `json.loads`, kunci tepat
  `{id, method, path, status, duration_ms}`, `status` 200/404, `duration_ms` float,
  ID client `fmt-json` diteruskan dan ID otomatis berawalan `rb1-`;
- `--log-format json --log-file <berkas>` → JSON masuk berkas, stderr bersih;
- `--log-format xml` → ditolak dengan pesan `Unknown log format`;
- `--quiet --log-format json` → 0 baris.

## Catatan

- Format JSON memudahkan pipeline log terstruktur tanpa mengubah protokol HTTP.
- Tidak ada dependensi baru; objek dibentuk manual dengan escape yang sudah ada.
