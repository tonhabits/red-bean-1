# T63 — Keluaran JSON `rb1 train` / `rb1 upgrade` (2026-12-28)

## Perubahan

- `rb1 train <train.txt> <validation.txt> <candidate.rbn> [--json]` →
  `{"upgrading":false,"epochs":N,"discovered":{…},"evaluation":{…},"output":"<path>","features":N,"nonzero_weights":N}`.
- `rb1 upgrade <base.rbn> <train.txt> <validation.txt> <candidate.rbn> [--json]` →
  objek yang sama ditambah `"baseline":{…}` (evaluasi sebelum upgrade).
- Mode teks tidak berubah (`DISCOVERED …`, `TRAINING_CONVERGED N epochs`, blok
  `BASELINE_EVALUATION`/`CANDIDATE_EVALUATION`, `CANDIDATE_SAVED=`/`FEATURES=`/`NONZERO_WEIGHTS=`).
- Opsi lain ditolak: `Unknown train option: …` / `Unknown upgrade option: …`, exit 1.
- Dua helper dipakai bersama: `Router::train(..., announce, discovered_out)` mengembalikan jumlah
  epoch dan mengisi peta `discovered`, serta `evaluation_json(...)` yang dipakai juga oleh
  `print_evaluation_json`.

## Bukti (Instabox `tesoci`)

`tests/accept/T63.sh` → `T63 OK`:

- `train` teks vs JSON: peta `discovered` sama dengan baris `DISCOVERED` (7 instruksi → expert),
  `epochs` sama dengan `TRAINING_CONVERGED`, `evaluation.correct == total`, dan model yang dihasilkan
  kedua mode identik byte-per-byte (`cmp`);
- `upgrade` teks vs JSON: `baseline` cocok dengan blok `BASELINE_EVALUATION` dan `evaluation` dengan
  `CANDIDATE_EVALUATION`; berkas model kedua mode identik (`cmp`);
- `--nope` ditolak pada keduanya.

## Catatan

- `features`/`nonzero_weights` di JSON sama dengan `FEATURES=`/`NONZERO_WEIGHTS=` di teks.
- Peta `discovered` di JSON berurutan alfabetis (kunci `std::map`), sedangkan baris teks mengikuti
  urutan yang sama karena juga berasal dari `std::map`.
