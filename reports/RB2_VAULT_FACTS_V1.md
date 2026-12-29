# T85 + T86 — Validasi dataset fakta vault: `rb1 vault facts` dan `GET /v1/vault/facts` (RB2 B3, 2026-12-30)

## Perubahan

- **CLI** `rb1 vault facts <vault.idx> <facts.txt> [--json]` (T85): memvalidasi dataset
  `instruksi | angka | hasil` terhadap jawaban vault sebelum dipakai `vault derive`:
  - status per baris: `OK`, `CONFLICT` (hasil berbeda), `UNKNOWN` (instruksi asing),
    `INVALID` (format salah/angka non-integer);
  - teks: `FACT <instruksi> | <angka> | <hasil> RESULT=<hasil> EXPERT=<expert> STATUS=<status>` lalu
    `FACTS total=N valid=V invalid=I`; `--json`: `{"file","total","valid","invalid","facts":[{instruction,numbers,expected,result,expert,status}]}`;
  - exit 1 bila ada baris yang tidak valid; path relatif diresolusi terhadap direktori vault dan
    wajib berada di dalamnya; berkas komentar/kosong → total 0, exit 0.
- **HTTP** `GET /v1/vault/facts?file=<facts.txt>` (T86): mengembalikan JSON yang sama dengan
  `rb1 vault facts --json`; tanpa `--vault` 404, tanpa parameter `file` 400, berkas tidak ada 404,
  berkas di luar direktori vault 400, vault rusak 500; konflik/UNKNOWN/INVALID tetap 200 dengan
  status per baris.
- OpenAPI: path `/v1/vault/facts` ditambahkan (`OPENAPI_OK paths=15 version=0.38.0`).
- Refaktor kecil: pembentuk JSON `vault_facts_json` + resolusi nama berkas `vault_facts_file_name`
  dipakai bersama CLI dan HTTP.

## Bukti (Instabox `tesoci`)

- `tests/accept/T85.sh` → `T85 OK`: 3 fakta valid → `FACTS total=3 valid=3 invalid=0` + JSON; path
  relatif; konflik → `CONFLICT` exit 1; instruksi asing → `UNKNOWN`; baris rusak/desimal → `INVALID`;
  berkas hilang/di luar vault/opsi asing/argumen kurang ditolak; berkas komentar saja total 0.
- `tests/accept/T86.sh` → `T86 OK`: 404 tanpa `--vault`; 200 dan JSON identik dengan CLI; campuran
  CONFLICT/UNKNOWN/INVALID tetap 200 dengan `invalid=3`; parameter `file` hilang/kosong 400; berkas
  hilang 404; `../luar.txt` 400; parameter tambahan 200; vault rusak 500.

## Verifikasi penuh

`bash scripts/verify.sh` → `VERIFIKASI LULUS` (T07–T86), 0 peringatan kompilasi,
`OPENAPI_OK paths=15 version=0.38.0`, `rb1 version` → Red Bean 1 v0.38.0, biner 464.664 B,
total artefak B4 739.439 B (2,14%) dari 33 MB.
