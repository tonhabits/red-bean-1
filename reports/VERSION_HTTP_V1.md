# Endpoint HTTP Version RB1 v1 (2026-12-28)

Menambahkan `GET /v1/version` pada `rb1 serve` agar versi biner, profil model, jumlah expert,
dan runtime dapat dibaca otomasi/deployment.

## Antarmuka

- `GET /v1/version` → `{"version":"<versi>","profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"],"experts":15,"runtime":"C++20 CPU"}`.
- Jika server dijalankan dengan `--api-key`, endpoint mengikuti aturan `/v1/*` (401 tanpa key,
  200 dengan `Authorization: Bearer <key>`).
- Versi diambil dari definisi compile `RB1_VERSION` (CMake `PROJECT_VERSION`), sama dengan
  keluaran `rb1 version`.

## Contoh

```sh
rb1 serve model.rbn --port 8080
curl -sS http://127.0.0.1:8080/v1/version
# {"version":"0.13.0","profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"],"experts":15,"runtime":"C++20 CPU"}
```

## Bukti

- Tes penerimaan: `tests/accept/T37.sh` — field `version`/`profiles`/`experts`/`runtime`,
  paritas versi dengan `rb1 version`, dan autentikasi `--api-key` (401/200).
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T37 OK`.

## Batasan

- Endpoint read-only; tidak mengubah model atau keputusan router.
- Daftar profil bersifat tetap sesuai biner RB1.
