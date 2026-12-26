# RB1 Serve v1 — Server HTTP OpenAI-compatible Minimal (T13)

- Waktu (UTC): 2026-12-26
- Sistem: Instabox `tesoci`, Linux x86_64, g++ 14.2.0, CMake 3.31.6
- Commit kode: `e70eef4`
- Berkas: `src/main.cpp`, `tests/accept/T13.sh`

## 1. Perubahan

- `rb1 serve <model.rbn> [--port N]` memakai socket POSIX (C++20 stdlib, tanpa dependensi
  eksternal), bind ke `127.0.0.1`; port default 8080, `--port 0` memilih port acak dan
  mencetak `LISTENING port=<n>`.
- Endpoint:
  - `GET /health` → `200 {"status":"ok"}`
  - `GET /v1/models` → `200 {"object":"list","data":[{"id":"rb1","object":"model",...}]}`
  - `POST /v1/chat/completions` → JSON OpenAI-compatible; mengambil pesan `user` terakhir,
    memetakan `"<instruksi> | <angka>"` (atau angka di akhir pesan) ke router/ask yang ada,
    mengembalikan `choices[0].message.content` dan `finish_reason: "stop"`.
- Konten jawaban mengikuti format CLI: `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1` atau `UNKNOWN`.
- Request tidak valid (JSON rusak, tanpa `messages`, payload angka rusak, route asing) dijawab
  `400`/`404` JSON `invalid_request_error`; server tetap hidup.
- Batas: header + body ≤ 1 MiB (body total ≤ 2 MiB), timeout socket 5 detik, koneksi ditutup
  per request (`Connection: close`).
- Di platform `_WIN32` perintah `serve` mengembalikan error (belum ada backend Winsock).

## 2. Hasil verifikasi (Instabox `tesoci`)

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `LULUS T12`, `LULUS T13`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **210.136 byte** (T12: 181.728 byte; +28.408 byte) |

### Sampel respons

```text
GET /health
{"status":"ok"}

GET /v1/models
{"object":"list","data":[{"id":"rb1","object":"model","created":0,"owned_by":"red-bean"}]}

POST /v1/chat/completions  (user: "jumlahkan | 2 3 9")
{"id":"chatcmpl-rb1","object":"chat.completion","created":0,"model":"rb1","choices":[{"index":0,"message":{"role":"assistant","content":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"},"finish_reason":"stop"}],"usage":{"prompt_tokens":0,"completion_tokens":0,"total_tokens":0}}

POST /v1/chat/completions  (user: "jangan jumlahkan | 2 3 9")
... "content":"UNKNOWN" ...

POST /v1/chat/completions  (body: "not json")
HTTP 400 {"error":{"message":"Invalid request: missing user message","type":"invalid_request_error"}}
```

`tests/accept/T13.sh` menjalankan server di port acak dan menguji 12 kasus: `/health`,
`/v1/models`, chat SUM/MAX/MIN, negasi → `UNKNOWN`, format tanpa pipa, JSON rusak → 400,
tanpa `messages` → 400, payload rusak → 400, route asing → 404, dan server tetap hidup
setelah semua request buruk.

## 3. Batasan

- Server single-threaded; satu koneksi diproses pada satu waktu (cukup untuk smoke test).
- Bukan implementasi OpenAI lengkap: tanpa streaming SSE, tanpa token usage nyata,
  tanpa autentikasi.
- Hanya pesan `user` terakhir yang diproses; riwayat percakapan tidak dipakai.
- Belum diuji di Windows (perintah `serve` ditolak dengan pesan jelas).

## 4. Reproduksi

```sh
bash scripts/verify.sh
build/rb1 serve reports/local/models/upgraded.rbn --port 0
curl -s http://127.0.0.1:<port>/health
curl -s http://127.0.0.1:<port>/v1/models
curl -s -X POST -H 'Content-Type: application/json' \
  --data-binary '{"model":"rb1","messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}' \
  http://127.0.0.1:<port>/v1/chat/completions
```
