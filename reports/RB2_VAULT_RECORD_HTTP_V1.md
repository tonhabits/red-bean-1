# T79 — `POST /v1/vault/record` + hardening jendela tunggu server (RB2 B3, 2026-12-30)

## Perubahan

- Endpoint tulis baru `POST /v1/vault/record` (paritas dengan `rb1 vault record --batch`):
  - body `{"facts_file":"facts.txt","facts":[{"instruction":"add","numbers":"21 31 41"}, ...]}`;
  - `facts_file` relatif terhadap direktori vault (`--vault <vault.idx>`); path di luar direktori
    vault ditolak 400;
  - semua fakta divalidasi lebih dulu lewat `record_vault_facts` (instruksi dikenal, integer, tidak
    konflik/duplikat); satu gagal → seluruh batch ditolak dan berkas tidak berubah;
  - respons 200 `{"file":"facts.txt","count":N,"facts":[{instruction,numbers,expert,result,source,file,appended}]}`;
  - tanpa `--vault` → 404; body tidak lengkap/entri invalid/instruksi asing/konflik/facts_file di luar
    vault → 400; kegagalan tulis/vault rusak → 500.
- OpenAPI: path `/v1/vault/record` ditambahkan (`OPENAPI_OK paths=14 version=0.30.0`).
- Hardening flake: semua loop tunggu kesiapan server di `tests/accept/*.sh` dinaikkan dari
  100×0,1 dtk (10 dtk) dan 50×0,1 dtk (5 dtk) menjadi 300×0,1 dtk (30 dtk) — menghilangkan merah
  palsu T75 "server tidak siap" di host ber-load tinggi (catatan verifikator HOME-4/REDB-14).

## Bukti (Instabox `tesoci`)

`tests/accept/T79.sh` → `T79 OK`:

- tanpa `--vault` → 404;
- batch 5 fakta (4 unik + 1 duplikat) → 200, `count=5`, hasil `93/15/48/3/93`, `appended`
  `true/true/true/true/false`, `facts.txt` 4 baris;
- POST ulang → `appended=false`, berkas tidak berubah;
- body invalid (tanpa `facts_file`/`facts`/`facts:[]`/entri tanpa `numbers`/instruksi kosong/bukan
  JSON) → 400; instruksi asing, konflik hasil, `facts_file` di luar vault → 400 tanpa mengubah berkas;
- vault rusak (`BASE hilang.rbn`) → 500;
- `facts.txt` hasil HTTP dipakai `rb1 vault derive` → menambah `LINK from_http.rbn`.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T79), 0 peringatan kompilasi,
`OPENAPI_OK paths=14 version=0.30.0`, `rb1 version` → Red Bean 1 v0.30.0.

## T90 — Isi fakta invalid dari klien → 400 (2026-12-30)

Temuan minor berulang verifikator HOME-4/REDB-14: `POST /v1/vault/record` menjawab 500 untuk isi
angka yang invalid dari klien, padahal kontrak menyebut 400 untuk body/isi invalid dan 500 hanya
untuk kegagalan server/vault rusak.

Perbaikan di `handle_vault_record`: pesan parse dari `parse_input_numbers` yang berasal dari input
klien dipetakan ke 400 dengan pesan yang sama seperti CLI — `Invalid integer…`, `Invalid number…`,
`Decimal input requires --decimals N (1..6)`, `Too many decimal digits…`,
`Input value outside supported range`, `Empty input sequence`, `Numeric sequence too large`,
`Invalid decimals…`. Validasi tetap atomik (satu fakta gagal → seluruh batch ditolak, berkas tidak
ditulis); vault rusak tetap 500.

Bukti `tests/accept/T90.sh` → `T90 OK`: `numbers:"bukan"` → 400, `numbers:"1.5 2"` → 400, batch
campuran valid+invalid → 400 tanpa berkas dibuat, `numbers:""` tetap 400, fakta valid tetap 200
`appended:true` dan `facts.txt` tercatat.

Verifikasi penuh: `bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T90), 0 peringatan,
`OPENAPI_OK paths=15 version=0.43.0`, `RB2_AUDIT_OK cross=667/667 sources=7
artifact=761896/34603008 checksums=43 openapi=ok ctest=ok`.
