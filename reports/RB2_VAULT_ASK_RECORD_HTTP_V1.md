# T92 — `record_facts` per permintaan pada `POST /v1/vault/ask` (RB2 B3, 2026-12-30)

## Perubahan

- `POST /v1/vault/ask` menerima field opsional `"record_facts":"<facts.txt>"` (path relatif
  terhadap direktori vault, sama dengan `facts_file` pada `/v1/vault/record` dan `--record-facts`
  global). Bila ada dan tidak kosong, nilainya dipakai sebagai berkas tujuan untuk permintaan itu,
  menimpa `--record-facts` global.
- Perekaman memakai jalur yang sama dengan `serve --record-facts` (validasi + tulis atomik lewat
  `record_vault_facts`): idempoten, menolak konflik/instruksi asing/path di luar vault; `UNKNOWN`
  tidak merekam dan tidak membuat berkas; kegagalan rekam tidak mengubah jawaban (paritas T80).
- Tanpa `record_facts`, perilaku `--record-facts` global tidak berubah; tanpa `--vault` tetap 404.

## Bukti (`tests/accept/T92.sh` → `T92 OK`)

- Tanpa `--vault` → 404.
- Dengan `--vault`, `{"prompt":"add | 21 31 41","record_facts":"facts.txt"}` → 200 `known:true`,
  `expert:SUM`, `result:93`, `source:derived.rbn`, dan `facts.txt` berisi `add | 21 31 41 | 93`.
- Permintaan ulang → idempoten, tetap 1 baris.
- Tanpa `record_facts` → jawaban normal, tidak membuat berkas.
- `UNKNOWN` dengan `record_facts` → `known:false`, berkas tidak dibuat.
- Path di luar vault (`../luar.txt`) → jawaban tetap 200, berkas luar tidak dibuat.
- `--record-facts global.txt`: tanpa `record_facts` → merekam ke `global.txt`; dengan
  `record_facts:per_request.txt` → merekam ke `per_request.txt` dan `global.txt` tidak berubah.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T92), 0 peringatan kompilasi,
`OPENAPI_OK paths=15 version=0.45.0`, `RB2_AUDIT_OK cross=667/667 sources=7
artifact=768302/34603008 checksums=45 openapi=ok ctest=ok`, biner Linux 482.160 B.
