# T60 — Keluaran JSON `rb1 pack` / `rb1 unpack` (2026-12-28)

## Perubahan

- `rb1 pack <in.rbn> <out.rbn1> [--json]` → `{"packed":"<out>","profile":"RB1W2","bytes":N}`.
- `rb1 unpack <in.rbn1> <out.rbn> [--json]` → `{"unpacked":"<out>","profile":"RB1_ROUTER_LAB_V1","bytes":N}`.
- Tanpa `--json`, baris `PACKED=`/`UNPACKED=` + `PROFILE=` tidak berubah; opsi lain ditolak
  (`Unknown pack option` / `Unknown unpack option`, exit 1).
- Field `bytes` diukur dari berkas keluaran yang baru ditulis (`std::filesystem::file_size`), jadi
  bisa dipakai langsung sebagai bukti ukuran artefak.

## Bukti (Instabox `tesoci`)

`tests/accept/T60.sh` → `T60 OK`:

- pack model v0.18.0 → teks `PACKED=…` `PROFILE=RB1W2`; JSON `{"packed":"…","profile":"RB1W2","bytes":135}`,
  dan `bytes` sama dengan ukuran berkas nyata (135 B untuk model 15 expert; 113 B untuk model `base.rbn`
  yang dipakai `verify.sh` — angka mengikuti berkas, bukan konstanta);
- unpack → `{"unpacked":"…","profile":"RB1_ROUTER_LAB_V1","bytes":471}` untuk model 15 expert, dan
  hasilnya `cmp`-identik dengan model asal;
- `--nope` ditolak pada keduanya.

## Catatan

- Perintah menolak menimpa berkas keluaran yang sudah ada (perilaku lama, tidak berubah); tes
  menghapus berkas antara dua run.
