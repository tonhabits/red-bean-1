# T97 — Path relatif berkas fakta vault + hardening flake tes server (OPE-8) (2026-12-30)

## Perubahan

- `record_vault_facts` (`src/main.cpp`): bila `facts_path` relatif, dinormalkan ke
  `base_dir / requested` sebelum `weakly_canonical` — sama dengan `vault_facts` dan
  `compact_vault_facts`. Menutup temuan minor berulang HOME-4/REDB-14: dengan cwd = direktori vault,
  `rb1 vault ask vault.idx add "21 31 41" --record rekam.txt` dan
  `rb1 vault record vault.idx rekam.txt jumlahkan "7 8"` sebelumnya gagal
  `Facts file must be inside vault directory`; kini berhasil. Path yang keluar vault (`../luar.txt`)
  tetap ditolak; jalur HTTP `record_facts` tidak berubah.
- Hardening flake (OPE-8): `start_server()` di T53/T61/T62/T64/T75/T79/T80/T86/T90/T92/T93
  mengosongkan `$TMP/server.out` dan `$TMP/server.err` sebelum meluncurkan server baru, serta
  memeriksa `kill -0 "$SERVER_PID"` di loop tunggu port dan health (gagal cepat dengan pesan
  "server berhenti sebelum siap" bila proses mati). Menghilangkan race baca `LISTENING port=`
  basi dari panggilan `start_server` sebelumnya saat host sibuk.

## Bukti (`tests/accept/T97.sh` → `T97 OK`)

- `cd vault && rb1 vault ask vault.idx add "21 31 41" --record rekam.txt` → `EXPERT=SUM RESULT=93 …`,
  `rekam.txt` berisi `add | 21 31 41 | 93`; diulang tetap 1 baris.
- `cd vault && rb1 vault record vault.idx rekam.txt jumlahkan "7 8"` → `RECORD_APPENDED=1`, baris
  `jumlahkan | 7 8 | 15` tertulis.
- `cd vault && rb1 vault ask vault.idx add "1 2" --record ../luar.txt` → ditolak
  `Facts file must be inside vault directory`, berkas luar tidak dibuat.
- `POST /v1/vault/ask` dengan `record_facts:"http_rel.txt"` → 200 `result:"48"`, berkas tertulis.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T97, 82 baris `LULUS T…`), 0 peringatan
kompilasi, `OPENAPI_OK paths=16 version=0.51.0`, `RB2_AUDIT_OK cross=997/997 sources=10
artifact=775546/34603008 checksums=51 openapi=ok ctest=ok`, biner Linux 482.064 B.
