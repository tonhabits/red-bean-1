# Endpoint HTTP Explain RB1 v1 (2026-12-28)

Menambahkan endpoint `POST /v1/explain` pada `rb1 serve` untuk mengakses jejak keputusan router
(token, normalisasi, fitur, skor 15 expert, keputusan) lewat HTTP.

## Antarmuka

- `POST /v1/explain` dengan body JSON:
  `{"prompt":"tambah | 2 3 9","fuzzy":true,"synonyms":true}`
- Field `prompt` wajib (format `<instruksi> | <angka...>`); `fuzzy` dan `synonyms` opsional dan
  menimpa default server (`--fuzzy`, `--synonyms`).
- Respons 200:
  ```json
  {
    "tokens": [{"token":"tambah","normalized":"tambah","feature":"jumlahkan"}],
    "features": ["jumlahkan"],
    "scores": {"SUM":1,"MIN":-1,"MAX":0,"COUNT":0,"RANGE":0,"SQUARE_SUM":0,"PRODUCT":0,"MEAN":0,"MEDIAN":0,"GCD":0,"LCM":0,"MODE":0,"DIFF":0,"PERCENT":0,"RANK":0},
    "expert": "SUM",
    "margin": 1,
    "known": true
  }
  ```
- Bila ditolak: `"expert":""`, `"margin":0`, `"known":false`.
- Prompt tidak valid atau field `prompt` hilang → `400` JSON error; body > 1 MiB → `413`;
  `--api-key` tetap berlaku untuk path `/v1/`.

## Contoh

```sh
curl -sS -X POST -H 'Content-Type: application/json' \
  --data-binary '{"prompt":"tambah | 2 3 9"}' \
  http://127.0.0.1:8080/v1/explain
```

## Bukti

- Tes penerimaan: `tests/accept/T30.sh` — server `--synonyms`, override `synonyms:false`,
  `fuzzy:true`, negasi, konflik, prompt tidak valid, prompt hilang, server default tanpa
  `--synonyms` + override `synonyms:true`.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T30 OK`.
- `docs/research/RB1_OPENAPI.yaml` memuat path `/v1/explain` dan schema `ExplainRequest`,
  `ExplainToken`, `ExplainResponse`.

## Batasan

- Hanya diagnostik; tidak mengubah keputusan router atau model.
- Prompt tetap harus memuat `instruksi | nilai`; nilai tidak dipakai untuk skor, hanya untuk
  validasi format.
