# T75 — Endpoint `POST /v1/vault/ask` (slice B3 RB2, 2026-12-29)

## Perubahan

- `POST /v1/vault/ask` pada `rb1 serve ... --vault <vault.idx>` mengembalikan objek JSON yang sama
  dengan `rb1 vault ask <vault.idx> <instruction> <numbers> --json`:
  `{"answer","sentence","expert","result","margin","known","source"}`.
  - Body: `{"prompt":"<instruksi> | <angka>", "fuzzy", "synonyms", "decimals"}`; `decimals` 0..6,
    `fuzzy`/`synonyms` menimpa default server seperti `POST /v1/ask`.
  - Tanpa `--vault` → `404 Not Found` (`Vault not configured`).
  - Vault tidak valid → `500` dengan pesan error validasi.
  - Body tanpa `prompt`, prompt tanpa angka, atau `decimals` di luar 0..6 → `400`.
  - Mengikuti aturan `--api-key` (401 bila key salah/tidak ada).
- Helper `vault_answer_json` dipakai bersama oleh CLI `rb1 vault ask --json` dan HTTP.
- `RB1_OPENAPI.yaml` mendapat path `/v1/vault/ask` (13 path); `scripts/check_openapi.py` →
  `OPENAPI_OK paths=13 version=0.25.0`.

## Bukti (Instabox `tesoci`)

`tests/accept/T75.sh` → `T75 OK`:

- server tanpa `--vault` → `POST /v1/vault/ask` 404;
- server dengan `--vault` → HTTP identik dengan CLI untuk `add | 21 31 41`
  (`known=true`, `expert=SUM`, `result=93`, `source=derived.rbn`), `jumlahkan | 2 3 4`, dan
  `halo | 1 2` (`known=false`, `answer=UNKNOWN`, `source=""`);
- 400 untuk body tanpa prompt, prompt tanpa angka, `decimals: 9`;
- vault rusak (`BASE hilang.rbn`) → 500.

## Catatan

- Validasi vault + pemuatan model tetap dilakukan per request (belum ada cache), konsisten dengan
  `GET /v1/vault` (T70).
