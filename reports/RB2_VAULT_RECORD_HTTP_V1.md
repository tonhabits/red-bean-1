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
