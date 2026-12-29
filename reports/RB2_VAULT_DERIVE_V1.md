# T72 — `rb1 vault derive` (fakta turunan disimpan kembali ke vault, slice B3 RB2, 2026-12-29)

## Perubahan

- `rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]`
  menguatkan model `BASE` vault dengan fakta turunan (dataset `instruksi | angka | hasil`) lalu
  menyimpan model turunannya kembali ke vault sebagai `LINK`:
  - vault lama divalidasi lewat `load_vault`; expert dikenal (`expert_id`);
  - `<out.rbn>` harus berada di dalam direktori vault (path disimpan relatif), bukan `BASE`,
    bukan `LINK` duplikat, dan belum ada;
  - dataset dibaca dengan `load_examples` + `validate_holdout` (validasi tidak boleh tumpang tindih
    dengan latih);
  - `Router::load(BASE)` → `train` → `evaluate`; jika evaluasi tidak 100% benar, derivasi ditolak
    (`CANDIDATE_REJECTED`) tanpa menulis berkas;
  - model disimpan via `Router::save`, diverifikasi round-trip (`candidate == reloaded`), lalu
    ditambahkan sebagai `LINK` lewat `add_vault_link` (ukuran nyata, tulis atomik).
- Keluaran teks/JSON sama dengan `rb1 vault <vault.idx> [--json]` setelah penambahan.

## Bukti (Instabox `tesoci`)

`tests/accept/T72.sh` → `T72 OK`:

- derivasi `data/train.txt` + `data/validation.txt` → `derived.rbn` (expert `MAX`), JSON `derive`
  identik dengan `vault --json`, `total_bytes` = BASE + LINK lama + LINK baru;
- model turunan lolos `rb1 eval` 12/12 pada `data/validation.txt`;
- derivasi kedua dengan input sama menghasilkan berkas byte-identik (deterministik);
- keluaran teks (`VAULT_BASE`, `VAULT_LINKS=4`, `VAULT_OK`);
- ditolak tanpa mengubah indeks dan tanpa meninggalkan berkas: output di luar vault, output sudah
  ada, LINK duplikat, BASE ditimpa, expert tak dikenal, validasi tumpang tindih, opsi asing,
  argumen kurang.

## Catatan

- Ini langkah B3 kedua: fakta turunan (dataset) disimpan kembali sebagai model turunan di vault
  secara eksplisit; belum ada penulisan otomatis dari jawaban `ask`/`serve`.
- Determinisme diwarisi dari `train`/`upgrade` RB1 (tanpa randomness).
