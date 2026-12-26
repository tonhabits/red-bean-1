# PLAN RB1: M2 sampai M6

Aturan (dibaca CI dan agen):
- Kerjakan hanya tugas teratas yang belum dicentang.
- `(auto)` dicentang oleh CI bila `scripts/verify.sh` lulus, tanpa LLM. Beberapa `(auto)` berurutan dicentang sekaligus.
- `(agent)` dikerjakan LLM, satu per run, dan hanya boleh mengubah `src/`.
- Angka metrik hanya boleh berasal dari `scripts/report.sh`.

## Daftar tugas

- [x] T01 (auto) M2: kompilasi C++20 Release dan `ctest`
- [x] T02 (auto) M3: `train`, hold-out, `eval`, round-trip `.rbn`
- [x] T03 (auto) M3: dua kali latih menghasilkan berkas identik; smoke test PBM
- [x] T04 (auto) M4: seluruh gerbang lulus di GitHub Actions
- [x] T05 (auto) M5: `upgrade` lolos dan kemampuan lama bertahan
- [x] T06 (auto) M5: `upgrade` yang bertentangan ditolak (exit 2)
- [x] T07 (agent) M5: instruksi bernegasi ditolak
- [x] T08 (agent) M5: instruksi campuran ditolak
- [x] T09 (auto) M6: tulis `reports/RB1_REPORT.md` dan handover
- [x] T10 (auto) M7: profil `RB1W1` (1-bit) native: `pack`/`unpack`/`ask`/`eval`
- [x] T11 (agent) M7: parser RBN terpadu (`RbnReader` untuk `RB1_ROUTER_LAB_V1`, `RB1W1`, `RBN3CORE`; parser blok tantangan/prompt; fuzz test)
- [x] T12 (agent) M7: skor popcount native + sintesis LUT6 (bitmask + `std::popcount`; `rb1 bench`, `rb1 lut`)
- [ ] T13 (agent) M8: `rb1 serve` — server HTTP OpenAI-compatible minimal (`/health`, `/v1/models`, `/v1/chat/completions`) memakai router yang ada; tes `tests/accept/T13.sh`

## Rincian tugas agen

### T07 Negasi
Baseline: `jangan jumlahkan` tetap dirutekan ke SUM.
Di `Router::predict`, bila fitur instruksi memuat `jangan`, `bukan`, `tidak`, atau `not`,
kembalikan keputusan dengan `known = false`. Instruksi tanpa kata itu tidak berubah.
Tes: `tests/accept/T07.sh`.

### T08 Instruksi campuran
Baseline: `jumlahkan terbesar` diam-diam memilih MAX.
Di `Router::predict`, periksa tiap fitur yang dikenal secara terpisah. Fitur "memilih" suatu expert
bila bobot tertingginya positif dan tidak seri. Bila dua fitur memilih expert berbeda,
kembalikan `known = false`. Fitur yang tidak dikenal tetap diabaikan.
Tes: `tests/accept/T08.sh`.

### T11 Parser RBN terpadu
Implementasi `RbnReader` terpadu untuk profil `RB1_ROUTER_LAB_V1` (teks), `RB1W1` (biner 1-bit),
dan `RBN3CORE` (vault biner berantai SHA-256 + CRC-64/XZ) dengan manifest profil; parser blok
tantangan/prompt bertipe (token instruksi, deret integer, baris gambar PBM, label expert opsional);
perintah `rb1 rbn`/`rb1 inspect`, `rb1 parse`, `rb1 fuzz`; tes penerimaan `tests/accept/T11.sh`
(round-trip, input rusak, fuzz deterministik).

### T13 Server OpenAI-compatible minimal
Implementasi `rb1 serve [--port N]` dengan socket C++20 stdlib tanpa dependensi eksternal; bind `127.0.0.1` secara default. Endpoint: `GET /health`, `GET /v1/models` (model `rb1`), `POST /v1/chat/completions` (JSON OpenAI-compatible: ambil pesan user terakhir, jalankan router/ask yang ada, kembalikan `choices[0].message.content` dan `finish_reason`). Request tidak valid dijawab 400 JSON; server tidak boleh crash. Tes `tests/accept/T13.sh` menjalankan server di port acak, memanggil endpoint dengan curl, memeriksa respons, lalu mematikan server. Tidak mengubah format `RB1W1` dan tidak menambah expert.

### T12 Skor popcount native + sintesis LUT6
Di `Router`, bangun indeks bit dari bobot ±1 (maksimum satu +1 dan satu −1 per fitur): skor tiap
expert = `popcount(mask & positive[e]) − popcount(mask & negative[e])`. Skor harus identik dengan
loop bobot untuk semua instruksi; model dengan bobot di luar ±1 jatuh kembali ke loop. Perintah
`rb1 bench <model.rbn> [iterations]` membandingkan ns/panggilan loop vs popcount dan memverifikasi
skor/keputusan identik; `rb1 lut <model.rbn>` menyintesis tabel kebenaran semua 2^n state fitur
(n ≤ 16) dan melaporkan jumlah state, distribusi expert, ukuran tabel, dan jumlah LUT6. Tes:
`tests/accept/T12.sh`.
