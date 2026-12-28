# T46 — Log request terstruktur pada `rb1 serve` (2026-12-28)

## Perubahan

- Setiap request yang selesai dilayani menulis satu baris ke stderr:
  `REQUEST id=<X-Request-Id> method=<METHOD> path=<PATH> status=<KODE> duration_ms=<milidetik 3 desimal>`.
- `id` mengikuti header `X-Request-Id` yang valid dari client, selain itu `rb1-<counter>` (T45).
- `path` tidak memuat query string; `status` adalah kode respons yang benar-benar dikirim.
- `duration_ms` diukur dari mulai menunggu request sampai respons selesai dikirim
  (`std::chrono::steady_clock`, resolusi mikrodetik, dicetak 3 desimal).
- Baris log tidak ditulis bila koneksi ditutup sebelum ada request (keep-alive idle) atau
  bila pengiriman respons gagal.

## Bukti (Instabox `tesoci`)

`tests/accept/T46.sh` → `T46 OK`:

- `GET /health` dengan `X-Request-Id: log-test-1` → `REQUEST id=log-test-1 method=GET path=/health status=200 duration_ms=<n.nn>`;
- `GET /tidak-ada` → `status=404` dengan id otomatis `rb1-<n>`;
- `POST /v1/chat/completions` → `status=200`, `method=POST`;
- tepat 3 baris `REQUEST` untuk 3 request.

## Catatan

- Log hanya memakai stderr; stdout tetap `LISTENING port=…` sehingga skrip yang membaca
  port tidak terpengaruh.
- Tidak ada buffering khusus: setiap baris diakhiri `std::endl` agar langsung terlihat saat
  server dijalankan di foreground maupun di-redirect ke berkas.
