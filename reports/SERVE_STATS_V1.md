# T53 — Endpoint `GET /v1/stats` pada `rb1 serve` (2026-12-28)

## Perubahan

- `GET /v1/stats` mengembalikan objek JSON:
  `{"uptime_seconds":N,"requests_total":N,"requests_by_status":{"200":N,…},"bytes_sent_total":N,"keep_alive_connections":N}`.
- `uptime_seconds` dihitung dari `std::chrono::steady_clock` sejak `serve_http` mulai (dibulatkan ke bawah).
- `requests_total` dan `requests_by_status` dihitung saat respons selesai dikirim; `bytes_sent_total`
  menjumlahkan byte yang benar-benar terkirim ke socket.
- `keep_alive_connections` menghitung koneksi yang benar-benar dipakai ulang (request kedua dan
  seterusnya pada satu socket), bukan jumlah koneksi TCP.
- Counter adalah snapshot **sebelum** respons `/v1/stats` itu sendiri selesai dikirim, sehingga
  respons `/v1/stats` yang sedang berjalan tidak menghitung dirinya sendiri; request berikutnya
  melihat nilai yang sudah bertambah.
- Endpoint mengikuti aturan `--api-key` yang sama seperti `/v1/*` lainnya.

## Bukti (Instabox `tesoci`)

`tests/accept/T53.sh` → `T53 OK`:

- tiga request (`/health`, rute tak ada, `/v1/experts`) lalu `/v1/stats` →
  `requests_total=3`, `requests_by_status={"200":2,"404":1}`, `bytes_sent_total>0`,
  `keep_alive_connections=0`;
- `/v1/stats` kedua melihat `requests_total=4` (bukti counter maju);
- dua request pada satu socket keep-alive (`/health` lalu `/v1/stats` dengan `Connection: close`) →
  snapshot menunjuk `requests_total=6`, `keep_alive_connections=0`; `/v1/stats` berikutnya
  melaporkan `requests_total=7`, `200:6`, `404:1`, `keep_alive_connections=1`.

## Catatan

- Counter per-proses, tanpa persistensi, tanpa endpoint reset.
- Tidak ada perubahan pada rute lain, payload, atau perilaku keep-alive.
