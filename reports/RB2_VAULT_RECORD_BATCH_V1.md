# T78 — `rb1 vault record --batch` (perekaman fakta batch, slice B3 RB2, 2026-12-29)

## Perubahan

- `rb1 vault record <vault.idx> <facts.txt> --batch [--json]` membaca baris `instruksi | angka` dari
  stdin (komentar `#` dan baris kosong diabaikan) dan merekam semua fakta sekaligus:
  - logika perekaman dipecah menjadi `record_vault_facts` (batch) dengan `record_vault_fact`
    (single) sebagai pembungkus;
  - semua baris divalidasi lebih dulu (angka integer, instruksi dikenal lewat `vault_ask`, tidak
    konflik dengan fakta lama maupun duplikat dalam batch); jika satu baris gagal, seluruh batch
    ditolak dan `facts.txt` tidak berubah;
  - duplikat dalam batch/sudah ada dengan hasil sama ditandai `appended=false`;
  - berkas ditulis sekali secara atomik (`facts.txt.tmp` → `rename`).
- Keluaran:
  - `--json`: JSONL satu objek per fakta (`instruction`, `numbers`, `expert`, `result`, `source`,
    `file`, `appended`);
  - teks: satu baris `RECORDED <instruksi> | <angka> | <hasil> EXPERT=<expert> SOURCE=<path> APPENDED=0/1`.
- Stdin kosong → tidak ada output, berkas tidak berubah, exit 0.
- Baris tanpa pemisah `|` atau dengan instruksi/angka kosong ditolak.

## Bukti (Instabox `tesoci`)

`tests/accept/T78.sh` → `T78 OK`:

- batch 5 baris (4 unik + 1 duplikat dalam batch) → 5 objek JSONL, hasil `93/48/15/3/93`, `appended`
  `true/true/true/true/false`, `source=derived.rbn` untuk `add`; `facts.txt` 4 baris;
- batch ulang → semua `APPENDED=0`, berkas tidak berubah;
- batch dengan instruksi asing atau konflik hasil (`add | 21 31 41 | 999`) → ditolak, berkas tidak
  berubah (termasuk baris valid lain di batch yang sama);
- baris tanpa pemisah / instruksi kosong / opsi asing ditolak; stdin kosong → tanpa output;
- `facts.txt` hasil batch dipakai `rb1 vault derive` → menambah `LINK from_facts.rbn`.

## Catatan

- Belum ada endpoint HTTP tulis; batch hanya CLI via stdin.
