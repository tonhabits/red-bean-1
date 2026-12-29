# T91 — `rb1 vault ask --record` (RB2 B3, 2026-12-30)

## Perubahan

- Opsi baru `--record <facts.txt>` pada `rb1 vault ask <vault.idx> <instruction> <numbers>
  [--json] [--decimals N] [--fuzzy] [--synonyms] [--record <facts.txt>]`.
- Setelah jawaban `known` dihitung, fakta `instruksi | angka | hasil` direkam ke berkas fakta di
  dalam direktori vault lewat `record_vault_facts` (validasi + tulis atomik yang sama dengan
  `rb1 vault record`): idempoten, menolak konflik hasil/instruksi asing/path di luar vault.
- Keluaran `vault ask` tidak berubah (teks `EXPERT=… RESULT=… ROUTER_MARGIN=… SOURCE=…` atau
  `UNKNOWN`; JSON `--json` sama).
- `UNKNOWN` tidak merekam dan tidak membuat berkas; `--record` + `--decimals` ditolak
  (`Cannot combine --record with --decimals`); `--record` tanpa nilai ditolak
  (`Missing record facts file`).
- `--record` relatif terhadap direktori kerja seperti `rb1 vault record` (path di luar direktori
  vault ditolak).

## Bukti (`tests/accept/T91.sh` → `T91 OK`)

- `vault ask … add "21 31 41" --record facts.txt` → keluaran `EXPERT=SUM RESULT=93 … SOURCE=derived.rbn`,
  `facts.txt` berisi `add | 21 31 41 | 93`.
- Rekam ulang → idempoten, tetap 1 baris.
- `--json --record` → JSON ask sama (`known:true`, `expert:SUM`, `result:15`, `source:base.rbn`) dan
  baris `jumlahkan | 7 8 | 15` terekam.
- `halo "1 2" --record unknown.txt` → `UNKNOWN`, berkas tidak dibuat.
- `--decimals 2 --record` → ditolak; `--record` di luar vault → ditolak tanpa menulis; `--record`
  tanpa nilai → ditolak; konflik hasil → ditolak dan berkas tidak berubah.
- Dataset hasil `--record` (4 fakta) dipakai `rb1 vault derive` → menambah `LINK from_ask.rbn`.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T91), 0 peringatan kompilasi,
`OPENAPI_OK paths=15 version=0.44.0`, `RB2_AUDIT_OK cross=667/667 sources=7
artifact=767829/34603008 checksums=44 openapi=ok ctest=ok`, biner Linux 482.160 B.
