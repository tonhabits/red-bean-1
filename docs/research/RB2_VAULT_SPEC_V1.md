# Spesifikasi usulan vault relatif RB2 (draf v1, 2026-12-29)

Status: **draf usulan** untuk slice B1 pada `docs/research/RB2_PLAN_V1.md`. Belum ada kode.
RB1 dinyatakan clear oleh owner (disampaikan REDB-13, 2026-12-29); dokumen ini menunggu arahan
owner soal lingkup RB2 sebelum diimplementasikan.

## 1. Masalah yang dijawab

RB1 menyimpan satu berkas model (`.rbn` / `.rbn1`) berisi bobot router + 15 expert. Pengetahuan
turunan (hasil hitungan atas data nyata) tidak pernah disimpan kembali — setiap jawaban dihitung
ulang dari masukan. RB2 perlu wadah agar fakta turunan bisa disimpan dan **saling menguatkan**
antar-berkas tanpa mengubah determinisme.

## 2. Bentuk yang diusulkan

Sebuah vault adalah **direktori** berisi berkas `.rbn`/`.rbn1` biasa plus satu berkas indeks
`vault.idx` (teks baris-per-baris, pola sama seperti `data/aliases.txt`):

```
VERSION 1
BASE model.rbn
LINK population.rbn1 SUM 471
LINK gdp.rbn1 MEAN 135
```

- `BASE` menunjuk model router utama (wajib).
- `LINK` menunjuk model turunan; kolom 3 = expert terkait, kolom 4 = ukuran berkas (byte) sebagai
  penjaga integritas cepat.
- Tidak ada siklus: `BASE` tidak boleh menjadi `LINK`.

## 3. Aturan validasi deterministik (diusulkan untuk diuji)

1. `vault.idx` harus diawali `VERSION 1` dan punya tepat satu `BASE`.
2. Setiap berkas `LINK` harus ada dan ukurannya sama dengan kolom 4.
3. Semua berkas harus lolos `RbnReader` (profil yang dikenali: `RB1_ROUTER_LAB_V1` atau `RB1W2`).
4. Urutan baris tidak memengaruhi hasil (indeks dibaca ke peta terurut).
5. Vault tanpa `BASE` ditolak; vault dengan `LINK` duplikat ditolak.

## 4. Antarmuka yang diusulkan

- CLI: `rb1 vault <vault.idx> [--json]` → ringkasan `{base, links, total_bytes}`.
- HTTP: `GET /v1/vault` (mengikuti aturan `--api-key`).
- Tidak ada penulisan otomatis ke vault pada draf ini (slice B3).

## 5. Pertanyaan terbuka untuk owner

1. Apakah RB2 memang dimulai dari vault relatif (B1) atau benchmark lintas sumber (B2) lebih dulu?
2. Apakah `vault.idx` cukup teks baris-per-baris, atau perlu format biner sejak awal?
3. Apakah `RB1W2` tetap menjadi format acuan RB2?

## 6. Slice B3 — penulisan eksplisit (T71, 2026-12-29)

- `rb1 vault add <vault.idx> <model> <EXPERT> [--json]` menambahkan satu `LINK` ke indeks yang
  sudah valid: model harus berada di dalam direktori vault (path disimpan relatif), expert dikenal,
  berkas lolos `Router::load`, ukuran dihitung dari berkas nyata, `BASE`/duplikat ditolak, indeks
  ditulis atomik (`vault.idx.tmp` → `rename`). Keluaran sama dengan `rb1 vault --json`.
- `rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]`
  (T72) menguatkan model `BASE` dengan dataset fakta turunan, mewajibkan evaluasi validasi 100%
  benar, menyimpan model turunan ke direktori vault (round-trip), lalu menambahkannya sebagai
  `LINK`.
- `rb1 vault ask <vault.idx> <instruction> <numbers> [--json] [--decimals N] [--fuzzy] [--synonyms]`
  (T74) menjawab lintas `BASE` + semua `LINK`: model yang mengenal instruksi dipilih berdasarkan
  margin tertinggi (seri ke berkas lebih awal), keluaran menyertakan `SOURCE=<path>`.
- `POST /v1/vault/ask` (T75) menyajikan `vault ask` lewat HTTP pada `serve --vault`:
  objek sama dengan `rb1 vault ask --json`; tanpa `--vault` 404, vault rusak 500, body invalid 400.
- `rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]` (T76)
  merekam fakta turunan hasil jawaban vault ke dataset di dalam vault (`instruksi | angka | hasil`),
  idempoten, menolak instruksi asing/konflik, tulis atomik; dapat dipakai `rb1 vault derive`.
- `rb1 vault record <vault.idx> <facts.txt> --batch [--json]` (T78) merekam banyak fakta dari
  stdin (`instruksi | angka`) secara atomik: semua baris divalidasi dulu, satu gagal → seluruh batch
  ditolak, duplikat ditandai `appended=false`.
- `POST /v1/vault/record` (T79) merekam fakta batch lewat HTTP: body `facts_file` + `facts`,
  validasi atomik yang sama dengan `rb1 vault record --batch`, `facts_file` relatif terhadap direktori
  vault; 400 untuk invalid/konflik/di luar vault, 404 tanpa `--vault`, 500 vault rusak.
- `serve --vault <vault.idx> --record-facts <facts.txt>` (T80) merekam otomatis jawaban
  `POST /v1/vault/ask` yang `known=true` (validasi + tulis atomik sama); `UNKNOWN`/non-integer tidak
  terekam; `--record-facts` tanpa `--vault` ditolak.
- `rb1 vault facts <vault.idx> <facts.txt> [--json]` (T85) memvalidasi dataset fakta terhadap
  jawaban vault (status per baris `OK`/`CONFLICT`/`UNKNOWN`/`INVALID`, exit 1 bila ada yang tidak
  valid) sebelum dipakai `vault derive`.
- `GET /v1/vault/facts?file=<facts.txt>` (T86) mengembalikan hasil validasi yang sama dengan
  `rb1 vault facts --json`; 404 tanpa `--vault`/berkas hilang, 400 tanpa `file`/di luar vault, 500 vault
  rusak.
- `rb1 vault compact <vault.idx> <facts.txt> [--json]` (T87) memvalidasi dataset lalu menghapus
  duplikat fakta (komentar dipertahankan, tulis atomik bila ada yang dihapus); dataset tidak valid
  ditolak tanpa mengubah berkas.
- `rb1 vault compact … --check` (T88) melaporkan duplikat tanpa menulis berkas.
- `rb1 vault compact … --out <keluaran.txt>` (T89) menulis hasil deduplikasi ke berkas lain di
  dalam vault tanpa mengubah sumber.
- Belum ada autentikasi khusus endpoint tulis di luar `--api-key` global.

## 7. Bukti awal dan yang belum dibuktikan

- `scripts/benchmark_rb2_vault.sh` / `reports/RB2_VAULT_BENCH_V1.md` (T73): penguatan data lewat
  `vault derive` menaikkan akurasi pada fakta turunan 6/11 → 11/11 dengan retensi 12/12 pada
  validasi dasar; vault 631 B + indeks 49 B; derivasi deterministik (byte-identik).
- Dataset masih kecil (30/20/18/12 baris); belum ada benchmark lintas sumber skala besar dan klaim
  33 MB tetap tidak didukung bukti.
