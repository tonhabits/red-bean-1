# T80 — `serve --record-facts` (perekaman otomatis jawaban vault, RB2 B3, 2026-12-30)

## Perubahan

- Opsi baru `rb1 serve <model.rbn> --vault <vault.idx> --record-facts <facts.txt>`:
  - setiap jawaban `POST /v1/vault/ask` dengan `known=true` direkam otomatis ke berkas fakta
    (path relatif terhadap direktori vault) lewat `record_vault_facts` — validasi dan penulisan
    atomik yang sama dengan CLI `rb1 vault record`/`POST /v1/vault/record`;
  - prompt dengan pemisah `instruksi | angka` direkam apa adanya (setelah trim); prompt tanpa `|`
    direkam dengan token instruksi + token angka yang dipisah satu spasi;
  - jawaban `UNKNOWN` tidak direkam; duplikat dengan hasil sama tidak menambah baris
    (`appended=false` di lapisan record); fakta non-integer (mis. prompt desimal) gagal validasi dan
    diabaikan tanpa mengubah jawaban HTTP (tetap 200);
  - `--record-facts` tanpa `--vault` ditolak saat start (`record-facts requires --vault`);
  - kegagalan perekaman tidak mengubah jawaban HTTP (server tetap menjawab seperti biasa).
- Usage `serve` diperbarui; tanpa opsi ini perilaku `serve` tidak berubah.

## Bukti (Instabox `tesoci`)

`tests/accept/T80.sh` → `T80 OK`:

- `--record-facts` tanpa `--vault` → exit non-zero;
- ask `add | 21 31 41` → 200 `result=93`, `facts.txt` 1 baris `add | 21 31 41 | 93`; ask ulang → tetap
  1 baris;
- ask `add 15 16 17` (tanpa `|`) → terekam `add | 15 16 17 | 48` (2 baris);
- ask `halo | 1 2` → `known=false`, tidak terekam;
- ask desimal `add | 1.5 2.5` `decimals=2` → 200 `4.00`, tidak terekam;
- tanpa `--record-facts` → tidak ada `facts.txt` dibuat;
- 4 fakta hasil `serve --record-facts` dipakai `rb1 vault derive` → menambah `LINK from_serve.rbn`;
  tidak ada `facts.txt.tmp` tertinggal.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T80), 0 peringatan kompilasi,
`OPENAPI_OK paths=14 version=0.31.0`, `rb1 version` → Red Bean 1 v0.31.0, biner 446.544 B.
