# T76 — `rb1 vault record` (fakta turunan dari jawaban vault, slice B3 RB2, 2026-12-29)

## Perubahan

- `rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]` merekam satu fakta
  turunan hasil jawaban vault ke dataset di dalam direktori vault:
  - vault divalidasi lewat `load_vault`; `facts.txt` wajib berada di dalam direktori vault
    (disimpan relatif terhadap vault);
  - jawaban dihitung lewat `vault_ask` (`BASE` + semua `LINK`, margin tertinggi);
    instruksi tak dikenal ditolak (`Cannot record unknown instruction`), angka harus integer
    (dataset latih RB1);
  - baris fakta berformat sama dengan dataset latih: `<instruction> | <numbers> | <result>`;
  - idempoten: fakta sama (instruksi + angka sama, hasil sama) tidak menambah baris
    (`appended=false`); fakta sama dengan hasil berbeda ditolak (`Conflicting fact`);
  - berkas ditulis atomik (`facts.txt.tmp` → `rename`), sehingga kegagalan tidak mengubah isi.
- Keluaran teks: `RECORD_EXPERT=…`, `RECORD_RESULT=…`, `RECORD_SOURCE=…`, `RECORD_FILE=…`,
  `RECORD_APPENDED=0/1`. Keluaran JSON: `instruction`, `numbers`, `expert`, `result`, `source`,
  `file`, `appended`.
- Dataset hasil rekaman bisa langsung dipakai `rb1 vault derive` untuk menguatkan model.

## Bukti (Instabox `tesoci`)

`tests/accept/T76.sh` → `T76 OK`:

- rekam `add 21 31 41` (dijawab `LINK derived.rbn`) → `result=93`, `expert=SUM`, `source=derived.rbn`,
  `file=facts.txt`, `appended=true`; isi `facts.txt`: `add | 21 31 41 | 93`;
- rekam ulang fakta sama → `appended=false`, tidak ada baris duplikat;
- rekam `jumlahkan 7 8` (dari `BASE`) → keluaran teks `RECORD_*` benar, baris tertulis;
- `facts.txt` (4 fakta) dipakai `rb1 vault derive` dengan `data/validation.txt` → menambah
  `LINK from_facts.rbn` (vault 2 LINK);
- ditolak tanpa mengubah berkas: instruksi asing, angka desimal, facts di luar vault, opsi asing,
  argumen kurang, dan konflik hasil (`add | 21 31 41 | 999`); tidak ada berkas `.tmp` tertinggal.

## Catatan

- Ini langkah B3 penulisan otomatis dari jawaban vault (CLI); belum ada endpoint HTTP tulis.
- Fakta direkam eksplisit per instruksi (tanpa batch), dan hasil selalu dihitung ulang dari vault
  saat direkam sehingga tidak ada hasil yang ditulis manual.
