# RB1 Serve SSE v1 — Streaming SSE + `--api-key` Opsional (T14)

- Waktu (UTC): 2026-12-26
- Sistem: Instabox `tesoci`, Linux x86_64, g++ 14.2.0, CMake 3.31.6
- Commit kode: `c04372f`
- Berkas: `src/main.cpp`, `tests/accept/T14.sh`

## 1. Perubahan

- `POST /v1/chat/completions` mendeteksi `"stream": true` pada body JSON dan menjawab
  `Content-Type: text/event-stream` dengan tiga event SSE:
  1. `chat.completion.chunk` berisi `delta.role = assistant` dan `delta.content` (jawaban),
  2. `chat.completion.chunk` berisi `delta: {}` dan `finish_reason: "stop"`,
  3. `data: [DONE]`.
  Tanpa `stream` (atau `stream: false`) respons tetap JSON seperti T13.
- Opsi `--api-key KEY` pada `rb1 serve <model.rbn> [--port N] [--api-key KEY]` (urutan bebas):
  bila diisi, semua path `/v1/*` mewajibkan header `Authorization: Bearer KEY`; tanpa key
  atau key salah → `401 {"error":{"message":"Invalid or missing API key",...}}`.
  `GET /health` tetap terbuka. Tanpa `--api-key`, perilaku sama seperti T13.
- Opsi `serve` tak dikenal ditolak dengan `RB1 ERROR: Unknown serve option: ...`.

## 2. Hasil verifikasi (Instabox `tesoci`)

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`, `LULUS T08`, `LULUS T11`, `LULUS T12`, `LULUS T13`, `LULUS T14`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **211.088 byte** (T13: 210.136 byte; +952 byte) |

### Sampel respons SSE (`jumlahkan | 2 3 9`, dengan `--api-key testkey123`)

```text
HTTP/1.1 200 OK
Content-Type: text/event-stream
Cache-Control: no-cache
Content-Length: 371
Connection: close

data: {"id":"chatcmpl-rb1","object":"chat.completion.chunk","created":0,"model":"rb1","choices":[{"index":0,"delta":{"role":"assistant","content":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1"},"finish_reason":null}]}

data: {"id":"chatcmpl-rb1","object":"chat.completion.chunk","created":0,"model":"rb1","choices":[{"index":0,"delta":{},"finish_reason":"stop"}]}

data: [DONE]
```

### Sampel tanpa API key (`GET /v1/models`)

```text
HTTP 401
{"error":{"message":"Invalid or missing API key","type":"invalid_request_error"}}
```

`tests/accept/T14.sh` menjalankan dua server di port acak: tanpa key (SSE 200,
`text/event-stream`, content `EXPERT=SUM RESULT=14 ROUTER_MARGIN=1`, `finish_reason: stop`,
`data: [DONE]`, non-stream tetap 200) dan dengan `--api-key testkey123` (`/health` 200 tanpa
key, `/v1/models` 401 tanpa key, 200 dengan key, 401 key salah, chat 401 tanpa key, 200 SSE
dengan key).

## 3. Batasan

- SSE mengirim jawaban penuh dalam satu chunk `delta` (bukan token-by-token streaming);
  event ditutup (`Connection: close`), bukan chunked transfer encoding.
- Server single-threaded; tanpa rate-limit, tanpa auth untuk `/health`.
- Perbandingan API key memakai perbandingan string biasa (bukan constant-time).
- Belum diuji di Windows.

## 4. Reproduksi

```sh
bash scripts/verify.sh
build/rb1 serve reports/local/models/upgraded.rbn --port 0 --api-key testkey123
curl -s -X POST -H 'Content-Type: application/json' -H 'Authorization: Bearer testkey123' \
  --data-binary '{"model":"rb1","stream":true,"messages":[{"role":"user","content":"jumlahkan | 2 3 9"}]}' \
  http://127.0.0.1:<port>/v1/chat/completions
```
