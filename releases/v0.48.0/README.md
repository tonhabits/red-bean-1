# Red Bean 1 v0.48.0 — RB1/RB2 Readiness v2 (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.48.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.48.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.48.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.47.0 (pelatihan deterministik).

## Yang baru di v0.48.0

- **Laporan kesiapan RB1/RB2 v2** `reports/RB1_READINESS_V2.md`: rangkuman bukti terkini yang dapat
  diulang di `origin/main` sebagai bahan keputusan owner (dokumen ini bukan klaim clear):
  - `verify.sh` **T07–T94 LULUS** (79 baris `LULUS T…`), `ctest` 1/1, 0 peringatan kompilasi;
  - benchmark lintas sumber v4 **777/777 tugas dari 8 sumber data nyata** (repo + 7 indikator
    World Bank: populasi, PDB integer, PDB 2 desimal, urban, rural, harapan hidup 1 desimal,
    pengangguran 2 desimal);
  - artefak B4 **772.326 B / 34.603.008 B (2,23%)**, sisa 33.830.682 B; biner Linux 482.064 B;
  - checksum 48 direktori rilis OK, `OPENAPI_OK paths=16 version=0.48.0`;
  - klaim vs bukti (didukung / terbatas / tidak diklaim), kesenjangan, dan rekomendasi menutup
    RB1/RB2 lalu membuka seri Red Bean 2.
- **Tanpa perubahan kode C++** (biner tetap 482.064 B, 0 warning); model byte-identik v0.2.0–v0.47.0.
- Fitur v0.47.0 tetap: benchmark lintas sumber v4 (T94); v0.46.0: `POST /v1/vault/compact` (T93);
  v0.45.0: `record_facts` per permintaan (T92); v0.44.0: `rb1 vault ask --record` (T91);
  v0.43.0: `POST /v1/vault/record` 400 untuk isi fakta invalid (T90); OpenAPI 16 path;
  model card `Benchmark Version` = `verify.sh` T07–T94.
- **Tes penerimaan T07–T94**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=777/777 sources=8 artifact=772326/34603008 checksums=48 openapi=ok ctest=ok
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.47.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.48.0: **482.064 B** (0 peringatan kompilasi).
- Ukuran artefak B4: 772.326 B (2,23%) dari plafon 33 MB, sisa 33.830.682 B.

## Batasan

- Rilis ini hanya menambahkan laporan kesiapan; tidak ada fitur atau perubahan perilaku.
- Keputusan clear RB1/RB2 dan pembukaan seri Red Bean 2 tetap milik owner.
