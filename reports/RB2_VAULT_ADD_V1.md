# T71 — `rb1 vault add` (jalur tulis vault relatif, slice B3 RB2, 2026-12-29)

## Perubahan

- `rb1 vault add <vault.idx> <model> <EXPERT> [--json]` menambahkan satu `LINK` baru ke indeks
  vault relatif yang sudah ada:
  - vault lama divalidasi dulu lewat `load_vault` (VERSION 1, BASE, LINK, ukuran, `Router::load`);
  - `<model>` harus berada di dalam direktori vault; path disimpan relatif terhadap direktori
    vault (path absolut di dalam vault dan path relatif dari direktori vault sama-sama diterima);
  - `<EXPERT>` harus nama expert yang dikenal (`expert_id`);
  - berkas model divalidasi dengan `Router::load` sebelum ditulis;
  - ukuran LINK dihitung dari ukuran berkas nyata;
  - `BASE` tidak boleh menjadi `LINK`; path `LINK` duplikat ditolak;
  - indeks ditulis atomik (berkas sementara `vault.idx.tmp` lalu `rename`), sehingga kegagalan
    tidak mengubah indeks lama dan tidak meninggalkan berkas sementara.
- Keluaran teks/JSON sama persis dengan `rb1 vault <vault.idx> [--json]` setelah penambahan
  (`VAULT_BASE`, `VAULT_LINKS`, `VAULT_TOTAL_BYTES`, `VAULT_OK`; atau objek
  `{base, links, total_bytes}`).
- Helper `print_vault_summary` dipakai bersama oleh `rb1 vault` dan `rb1 vault add`.

## Bukti (Instabox `tesoci`)

`tests/accept/T71.sh` → `T71 OK`:

- tambah `LINK derived.rbn1 MEAN <size>` dengan path absolut di dalam vault → tersimpan relatif,
  JSON `vault add` identik dengan `vault --json`, `total_bytes` = BASE + LINK lama + LINK baru;
- tambah `extra.rbn1 MAX` dari dalam direktori vault dengan path relatif → `VAULT_LINKS=3`,
  `VAULT_TOTAL_BYTES` benar, baris `LINK extra.rbn1 MAX <size>` tertulis;
- ditolak tanpa mengubah indeks: LINK duplikat, BASE dijadikan LINK, berkas di luar direktori
  vault, expert tak dikenal, model rusak, model hilang, opsi asing, argumen kurang;
- tidak ada `vault.idx.tmp` tertinggal setelah kegagalan.

## Catatan

- Ini slice B3 pertama (penulisan eksplisit oleh pengguna); belum ada penulisan otomatis fakta
  turunan dan belum ada endpoint HTTP tulis.
- Urutan baris `LINK` mengikuti urutan penambahan; pembacaan tetap tidak bergantung urutan.
