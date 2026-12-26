# RB1 Serve T17 v1 — Legacy `/v1/completions`, Batas Body, Graceful Shutdown

- Waktu (UTC): 2026-12-26
- Sistem: Instabox `tesoci`, Linux x86_64, g++ 14.2.0, CMake 3.31.6
- Commit kode: `aa745a5`
- Berkas: `src/main.cpp`, `tests/accept/T17.sh`

## 1. Perubahan

- `POST /v1/completions` (OpenAI legacy) memetakan field `prompt` (format
  `"<instruksi> | <angka>"` atau angka di akhir) ke router/ask yang ada; respons
  `{"id":"cmpl-rb1","object":"text_completion","choices":[{"text":"...","index":0,
  "logprobs":null,"finish_reason":"stop"}],"usage":{...}}`. Tanpa `prompt` / prompt rusak → 400 JSON.
  Jalur `/v1/*` tetap dilindungi `--api-key` bila diaktifkan.
- Batas ukuran body: `Content-Length` > 1 MiB → `413 Payload Too Large`
  `{"error":{"message":"Request body exceeds 1 MiB","type":"invalid_request_error"}}`;
  pembacaan body juga dihentikan > 1 MiB.
- Graceful shutdown: `SIGTERM`/`SIGINT` menghentikan loop `accept` (handler `sigaction`,
  `EINTR` ditangani), listener ditutup, proses keluar dengan kode 0.
- Refactor kecil: jawaban diformat oleh `format_answer` (dipakai chat & completions).

## 2. Hasil verifikasi (Instabox `tesoci`)

| Uji | Hasil |
|---|---|
| `bash scripts/verify.sh` | `LULUS T07`–`LULUS T15`, `LULUS T17`, `VERIFIKASI LULUS` |
| `ctest` (`rb1_selftest`) | `100% tests passed, 0 tests failed out of 1` |
| Baris peringatan kompilasi | 0 |
| Ukuran biner `build/rb1` | **230.000 byte** (T15: 225.360 byte; +4.640 byte) |

### Sampel

```text
POST /v1/completions  {"model":"rb1","prompt":"jumlahkan | 2 3 9"}
{"id":"cmpl-rb1","object":"text_completion","created":0,"model":"rb1","choices":[{"text":"EXPERT=SUM RESULT=14 ROUTER_MARGIN=1","index":0,"logprobs":null,"finish_reason":"stop"}],"usage":{"prompt_tokens":0,"completion_tokens":0,"total_tokens":0}}

Content-Length: 2000000
HTTP/1.1 413 Payload Too Large
Content-Type: application/json
Content-Length: 81
Connection: close

{"error":{"message":"Request body exceeds 1 MiB","type":"invalid_request_error"}}

kill -TERM <pid> -> exit=0
```

`tests/accept/T17.sh`: `/v1/completions` valid (SUM), negasi → `UNKNOWN`, tanpa prompt → 400,
prompt rusak → 400, header `Content-Length: 2000000` → 413 JSON (via `/dev/tcp`), `/health`
tetap 200 setelah 413, `SIGTERM` menghentikan server dengan exit 0, dan port tertutup setelah
shutdown.

## 3. Batasan

- `/v1/completions` belum mendukung `stream` SSE (hanya `/v1/chat/completions`).
- Server single-threaded; tanpa autentikasi untuk `/health`; belum ada chunked transfer encoding.
- Belum diuji di Windows.

## 4. Reproduksi

```sh
bash scripts/verify.sh
build/rb1 serve reports/local/models/upgraded.rbn --port 0
curl -s -X POST -H 'Content-Type: application/json' \
  --data-binary '{"model":"rb1","prompt":"jumlahkan | 2 3 9"}' \
  http://127.0.0.1:<port>/v1/completions
```
