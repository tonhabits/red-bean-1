# Red Bean 1 v0.39.0 — Vault Compact (RB2 B3) (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.39.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.39.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.39.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.38.0 (pelatihan deterministik);
peningkatan v0.39.0 adalah slice B3 RB2: deduplikasi dataset fakta vault.

## Yang baru di v0.39.0

- **`rb1 vault compact <vault.idx> <facts.txt> [--json]`** (T87):
  - memvalidasi seluruh baris dataset lebih dulu dengan aturan yang sama seperti `vault facts`
    (instruksi dikenal, angka integer, hasil cocok); satu baris tidak valid (konflik/instruksi
    asing/format salah/desimal) → perintah ditolak dan berkas tidak berubah;
  - menghapus duplikat fakta `instruksi | angka | hasil` (kemunculan pertama dipertahankan),
    mempertahankan baris komentar, membuang baris kosong;
  - menulis atomik (`facts.txt.tmp` → `rename`) hanya bila ada duplikat terhapus;
  - keluaran `COMPACT file=<relatif> before=N after=M removed=R` atau JSON
    `{"file","before","after","removed"}`; path relatif diresolusi terhadap direktori vault dan
    wajib di dalamnya.
- Laporan `reports/RB2_VAULT_COMPACT_V1.md`.
- Fitur v0.38.0 tetap: `GET /v1/vault/facts` (T86), `rb1 vault facts` (T85), audit validasi
  menyeluruh (T84), dataset harapan hidup + benchmark lintas sumber v3 667/667 (T83), checksum
  rilis (T82), benchmark v2 557/557 (T81), `serve --record-facts` (T80), `POST /v1/vault/record`
  (T79), dan seluruh fitur sebelumnya.
- **Tes penerimaan T07–T87**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

./build/rb1 vault compact vault.idx facts.txt --json
# {"file":"facts.txt","before":7,"after":4,"removed":3}
./build/rb1 vault facts vault.idx facts.txt
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.38.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Format dataset `facts.txt` tidak berubah (`instruksi | angka | hasil`); `compact` hanya
  menghapus duplikat dan baris kosong.
- Biner Linux v0.39.0: **477.544 B** (dari `scripts/report.sh` v0.39.0), 0 peringatan kompilasi.
- Ukuran artefak B4: 758.919 B (2,19%) dari plafon 33 MB, sisa 33.844.089 B.

## Batasan

- `vault compact` tidak mengurutkan ulang fakta (urutan kemunculan pertama dipertahankan) dan tidak
  memperbaiki dataset yang tidak valid — dataset tidak valid harus diperbaiki manual lalu diulang.
- Benchmark lintas sumber tetap aritmetika deterministik atas dataset yang disertakan.
