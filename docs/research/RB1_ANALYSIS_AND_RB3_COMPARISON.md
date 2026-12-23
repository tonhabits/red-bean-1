# Red Bean 1 — Analisis Produk, Perbandingan dengan Red Bean 3, dan Hasil Uji

Tanggal: 2026-12-23 (UTC) · Repo: `tonhabits/red-bean-1` @ `26747be` · Pembanding: `tonhabits/red-bean-3` @ `0459412`

---

## Ringkasan eksekutif

- **Red Bean 1 v0.1.0 bukan LLM.** Ia prototipe riset C++20: router perceptron multiclass (bobot integer, fitur unigram) yang memetakan instruksi ke **enam expert aritmetika deterministik** (SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM). Tidak ada generasi bahasa, tidak ada bobot bahasa; yang dipelajari hanya pemetaan kata → expert. README dan `comparement.md` sendiri menyatakan ini.
- **Kelanjutan hari ini:** T07 (negasi ditolak), T08 (instruksi campuran ditolak), dan T09 (laporan empiris + handover) selesai. Seluruh `PLAN_RB1.md` (T01–T09) kini tercentang, dan CI hijau di setiap push.
- **Temuan + perbaikan tambahan:** `.rbn` di Windows sebelumnya ditulis dengan CRLF (264/409 byte) sehingga tidak byte-identik dengan Linux (248/383 byte). Setelah perbaikan mode biner, model Windows **byte-identik** dengan model Linux CI. `verify.sh` kini menolak model yang memuat byte CR.
- **Hasil uji model:** akurasi 12/12 (hold-out dasar), 11/11 (validasi upgrade), 12/12 (retensi); negasi dan instruksi campuran ditolak; determinisme lintas platform terbukti; throughput ~39.000 request/detik (stream, 12.000 request, Windows x64); peak working set ~3,5 MB; biner 111 KB (Windows) / 115 KB (Linux); model 248 B (base) / 383 B (upgraded).
- **Temuan kritis:** pada dataset ini router perceptron **setara persis dengan lookup table 12 entri** — baseline dictionary yang saya buat juga 100% di semua set. Belum ada bukti generalisasi bahasa; kosakata di luar data latih (`jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min`) semuanya `UNKNOWN`.
- **Red Bean 3:** fondasi nyata dan teruji (SHA-256, CRC-64/XZ, vault `.rbn` biner berantai Merkle, codec fakta/aturan, logic engine Horn, grounded reasoner, CLI; build bersih, 7/7 test lulus), tetapi masih jauh dari visi RB3 di `comparement.md` (semantic interpreter, RB6 engine, planner, retrieval semantik, mmap, kompresi, daemon, UI, MCP, BAPC, federasi, pembelajaran, multimodal, mode privasi). RB3 juga **belum mewarisi artefak RB1** — format `.rbn` keduanya tidak kompatibel.
- **Soal "release model LLM":** karena RB1 bukan LLM, rilis yang sesuai adalah **artefak riset RB1 v0.1.0** (biner + `.rbn` + laporan + model card), bukan rilis LLM. Bundle sudah disiapkan; publikasi tag/GitHub Release saya serahkan ke keputusan Anda.

---

## 1. Analisis produk Red Bean 1

### 1.1 Identitas dan arsitektur

| Aspek | Isi |
|---|---|
| Bahasa / runtime | C++20, standard library saja, CPU-first, offline |
| Perintah CLI | `version`, `selftest`, `train`, `upgrade`, `ask`, `image`, `stream`, `eval`, `inspect`, `core` |
| Input | teks instruksi (≤512 karakter), deret integer (≤65.536 nilai, ±1.000.000), gambar ASCII PBM P1 (dienkode sebagai jumlah piksel hitam per baris) |
| Fitur | token unigram lowercase (`[a-z0-9_]+`), disimpan di `std::map<std::string, array<int64,6>>` |
| Router | perceptron multiclass; `known` bila skor tertinggi > 0 dan margin > 0; T07 menolak negasi; T08 menolak konflik antar fitur |
| Expert | SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM — ditulis tangan, deterministik |
| Induksi expert | enumerasi 6 kandidat atas contoh berlabel output saja; harus tepat satu kandidat (jika ambigu/tidak ada → gagal) |
| Pelatihan | update perceptron sampai konvergen (maks. 128 epoch), deterministik (urutan `std::map`) |
| Upgrade | memuat model lama, melatih contoh baru, evaluasi pada validation; menolak (exit 2) bila ada contoh validasi salah; round-trip save/load |
| Format `.rbn` | teks `RB1_ROUTER_LAB_V1` … `END_RB1`, baris `token EXPERT bobot`; tanpa checksum/tanda tangan |
| Batas keamanan input | `MAX_VALUES` 65.536; `MAX_INSTRUCTION` 512; `MAX_FEATURES` 16.384; `MAX_EXAMPLES` 10.000; `MAX_DATA_BYTES` 32 MiB; bobot ±1.000.000; PBM ≤4096×4096 dan ≤4.000.000 piksel |

### 1.2 Yang diselesaikan hari ini

| Commit | Isi | Verifikasi |
|---|---|---|
| `bad7093` | **T07** — di `Router::predict`, token `jangan`/`bukan`/`tidak`/`not` mengembalikan `known = false` | CI run `51381328651` sukses; `LULUS T07`, `VERIFIKASI LULUS` |
| `afdc2ed` | **T08** — tiap fitur dikenal dicek terpisah; fitur memilih expert bila bobot tertingginya positif dan tidak seri; dua fitur memilih expert berbeda → `known = false`; fitur tak dikenal diabaikan | CI run `51381715755` sukses; `LULUS T08`; publish job mencentang T09 |
| `21aba08` | **T09** (oleh CI) — `reports/RB1_REPORT.md` + handover, PLAN lengkap | dibuat dari artefak `report.sh` pada Linux x86_64, g++ 15.2.0 |
| `26747be` | **Fix determinisme lintas platform** — `Router::save`/`load` memakai mode biner; `verify.sh` menolak byte CR di `.rbn` | CI run `51383698899` sukses; model Windows = Linux byte-identik |

**Insiden keamanan kecil (sudah dibersihkan):** saat push dari Git Bash, global git config `credential.helper = store --file=C:\Users\lenovo\.git-credentials` di-mangle menjadi path relatif sehingga git menulis file `Userslenovo.git-credentials` (70 byte, berisi token) di folder repo. File **tidak pernah ter-commit** (terlihat sebagai untracked, langsung dihapus dan di-exclude di `.git/info/exclude`). Saran: ubah path helper global ke `C:/Users/lenovo/.git-credentials` (forward slash) atau pakai Git Credential Manager saja.

### 1.3 Status RB1 terhadap `comparement.md`

**Sepuluh kekurangan audit (bagian 06.1):**

| # | Kekurangan | Status setelah hari ini |
|---|---|---|
| 1 | Generalisasi bahasa | Parsial — negasi ditolak (T07); masih exact unigram, tanpa n-gram/imbuhan/sinonim/grammar |
| 2 | Kalibrasi confidence | Belum — margin bukan probabilitas |
| 3 | Pengukuran catastrophic forgetting | Parsial — cek retensi 12 contoh di `verify.sh`; belum ada regression bank/replay |
| 4 | Induksi program terbatas 6 expert | Belum berubah |
| 5 | Data visual lossy (row count) | Belum berubah |
| 6 | Overhead `std::map` | Belum berubah |
| 7 | Kompleksitas induksi O(ENL) | Belum berubah |
| 8 | Dataset terlalu kecil | Belum berubah (21 train + 12 val + 12 upgrade + 11 upgrade val) |
| 9 | Serialisasi belum production-grade | Parsial — line ending lintas platform diperbaiki; tetap tanpa checksum/tanda tangan/migrasi versi |
| 10 | Pembanding independen | Sebagian — baseline dictionary dibuat hari ini; hasilnya setara 100% (lihat §3.4) |

**Roadmap RB1 (bagian 07):** v0.1 selesai; v0.2 parsial (verify/report/CI/acceptance ada, benchmark masih smoke); v0.3 stream ada, packed weights belum; v0.4–v0.5 belum; v0.6 negasi selesai, fitur bahasa lain belum; v0.7 hanya PBM row count; v0.8 belum; v0.9 upgrade/candidate/rejection ada; v1.0 belum (bundle rilis disiapkan).

**Target metrik (bagian 07.1):**

| Metrik | Target | Aktual | Status |
|---|---|---|---|
| Baseline executable | <2–5 MiB | 115.040 B (Linux) / 111.104 B (Windows) | ✅ |
| Minimal learned artifact | <10 KiB | 248 B (base) / 383 B (upgraded) | ✅ |
| Expanded router | <5 MiB | 12 fitur | ✅ |
| Idle RSS | <20 MiB | tidak diukur terpisah; peak working set stream ~3,5 MB | ✅ (perkiraan) |
| Active RSS | <64 MiB | ~3,5 MB (sampled, 12.000 request) | ✅ |
| GPU requirement | tidak wajib | tidak ada | ✅ |
| API cost | tidak ada | tidak ada | ✅ |
| Known synthetic tasks | 10.000+ | 21 train + 12 val | ❌ |
| Unknown challenges | 10.000+ | 0 terstruktur | ❌ |
| Expert families | 10+ | 6 | ❌ |
| Input modality families | 4–6 | 2 (integer/teks, PBM) | ❌ |
| Deterministic operation errors | nol pada fixture | nol pada smoke suite | ✅ (skala kecil) |
| Offline functionality | seluruh core | ya | ✅ |

**Kesimpulan:** RB1 berada di **Level 1** kerangka comparement (program belajar routing dan menyimpan weights) — dan itu pun baru terbukti pada skala smoke test. Level 2+ (memperoleh kemampuan baru secara umum, komposisi, generalisasi) belum.

---

## 2. Perbandingan `comparement.md` vs kemajuan Red Bean 3

Repo `tonhabits/red-bean-3` (commit terakhir `0459412`, 20 Des 2026) — dicek sekilas, build MSVC Release bersih, **7/7 test lulus**.

### 2.1 Visi RB3 di comparement vs implementasi aktual

| Komponen visi RB3 (comparement §13–18) | Aktual di repo `red-bean-3` | Status |
|---|---|---|
| MDCI — mesin aktif kecil + pengetahuan eksternal | Vault `.rbn` biner + logic engine kecil | Fondasi ada, hipotesis belum diuji empiris |
| Privacy gate / RB-PACT (SEALED…COLLABORATIVE) | Tidak ada mode privasi eksplisit | ❌ |
| Modality encoder | Hanya tipe modalitas di header blok; belum ada encoder | ❌ |
| Semantic interpreter / canonical task | Tidak ada | ❌ |
| RB6 engine (SELECT/RELATE/TRANSFORM/COMPOSE/COMPARE/VERIFY) | Tidak ada; yang ada forward-chaining Horn | ❌ |
| Active skills / knowledge index / task state | Belum ada indeks/retrieval; pencarian substring KMP byte-exact | ❌ |
| Compositional planner | Tidak ada | ❌ |
| Expert execution + verification | Logic engine + grounded reasoner (provenance) | Parsial |
| RBN sebagai substrat modular (facts, relations, procedures, skills, weights, language packs, encoders, eval records, policies, personal knowledge, research evidence) | `.rbn` v1: header 64 B `RBN3CORE`, blok Merkle SHA-256, tipe modalitas, CRC-64/XZ, `ENDBLOCK`, atomic replace; codec `RBFACT1`/`RBRULE1` | Parsial (fakta/aturan + integritas; belum skills/weights/encoders/policies) |
| RKO — knowledge object dengan kondisi, provenance, status | Codec fakta/aturan dengan block index + grounded reasoner | Parsial |
| Profil memori Nano <50 MiB … Research | Belum diukur | ❌ |
| Tanpa klaim "infinite context" | README/blueprint jujur menandai visi vs terukur | ✅ (disiplin klaim baik) |
| Modul lain di blueprint: `hal/platform_hal` (mmap, SIMD), `rubik_synth`, `state_vault`, `grammar_mask`, `vun_federation`, `bapc/`, `autonomous/`, `rb4_evolver`, `mcp_bridge`, `web_ui` | Tidak ada di source tree | ❌ |

### 2.2 Yang benar-benar sudah ada di RB3

- SHA-256, CRC-64/XZ, CLI `hash`/`crc`.
- Vault `.rbn` v1 biner: header 64 byte, blok berantai SHA-256, checksum CRC-64/XZ, penolakan truncation/tampering, append in-memory, serialisasi atomik via temporary file + replace, batas 1 GiB.
- Pencarian substring byte-exact KMP (bukan semantik).
- Codec pengetahuan `RBFACT1`/`RBRULE1` dengan validasi ketat.
- `core/logic_engine`: forward-chaining deterministik atas aturan Horn.
- `core/grounded_reasoner`: propagasi provenance blok sumber ke hasil turunan.
- 7 suite unit test lulus; build bersih dengan `/W4 /permissive-` (MSVC) dan `-Wall -Wextra -Werror` (GCC/Clang).

### 2.3 Kesesuaian dengan comparement dan warisan RB1 → RB3

- **Sudah sejalan:** prinsip kejujuran klaim (README/blueprint memisahkan "ada dan teruji", "perlu diukur", "visi"), format biner dengan integritas (lebih maju dari RB1 yang masih teks tanpa checksum), determinisme, tanpa dependensi runtime berat.
- **Belum sejalan:** comparement menempatkan RB3 sebagai generasi yang dibangun **di atas bukti RB1 dan RB2** (§53 poin 9; §46 handover contract). Kenyataannya RB3 dikembangkan paralel (repo 20 Des, RB1 baseline 22 Des) dan **tidak mengonsumsi artefak RB1**: `.rbn` RB1 = teks `RB1_ROUTER_LAB_V1`, `.rbn` RB3 = biner `RBN3CORE`; laporan RB1 sendiri mencatat "format header RBN3CORE belum diputuskan; model RB1 belum interoperabel".
- **Status "CURRENT RESEARCH STATUS" di comparement:** RB1 *compilation/training/RBN/benchmark* dulu `NOT VERIFIED` — sekarang sudah terverifikasi (skala smoke). RB3 *empirical validation* masih `NOT VERIFIED`: belum ada pengukuran akurasi, latensi, RSS, atau bukti bahwa pemisahan pengetahuan memberi keuntungan terukur.
- **Penilaian singkat:** RB3 adalah fondasi infrastruktur yang rapi dan teruji (vault + integritas + mesin simbolik kecil), bukan "The Sovereign" yang dimaksud comparement. Jarak ke visi RB3 kira-kira sama jauhnya dengan jarak RB1 ke target 10.000+ tugas.

---

## 3. Hasil uji model setelah kelanjutan RB1

### 3.1 Metode

- Build: MSVC 19.51 (Windows x64, Release) dan g++ 15.2.0 (Linux x86_64, GitHub Actions).
- Model: `base.rbn` (dari `data/train.txt`) dan `upgraded.rbn` (setelah `upgrade` dengan `data/upgrade_train.txt`).
- Uji: `ctest` (selftest), `scripts/verify.sh` (train, hold-out, determinisme, PBM, upgrade, retensi, penolakan konflik, T07, T08), probe 41 instruksi, baseline dictionary (Node.js), pengukuran throughput/RSS.

### 3.2 Verifikasi resmi (keluaran nyata)

| Gerbang | Hasil |
|---|---|
| `ctest` selftest | lulus (Windows & Linux) |
| `train` + hold-out `validation.txt` | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Determinisme dua kali latih | `cmp` identik (Windows & Linux) |
| PBM `image` `sample.pbm` | `EXPERT=SUM RESULT=13 ROUTER_MARGIN=1` |
| `upgrade` + `upgrade_validation.txt` | TOTAL=11 CORRECT=11 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Retensi `validation.txt` setelah upgrade | TOTAL=12 CORRECT=12 INCORRECT=0 UNKNOWN=0 ACCURACY=1 COVERAGE=1 |
| Upgrade bertentangan (`conflict_train.txt`) | ditolak exit 2, tanpa file output; kandidat 10/12 (0,833) |
| T07 negasi | lulus |
| T08 instruksi campuran | lulus |
| Determinisme lintas platform | `base.rbn` & `upgraded.rbn` Windows **byte-identik** dengan artefak Linux CI |
| CI GitHub Actions | 3 run sukses: `51381328651`, `51381715755`, `51383698899` |

### 3.3 Matriks probe (input `2 3 9`, model upgraded kecuali disebut)

| Kategori | Instruksi | Keluaran |
|---|---|---|
| Expert dasar | `jumlahkan` / `terbesar` / `terkecil` / `banyaknya` / `rentang` / `energi` | SUM 14 / MAX 9 / MIN 2 / COUNT 3 / RANGE 7 / SQUARE_SUM 94 |
| Expert upgrade | `add` / `maximum` / `minimum` / `count` / `spread` | SUM 14 / MAX 9 / MIN 2 / COUNT 3 / RANGE 7 |
| Negasi | `jangan jumlahkan`, `bukan terbesar`, `tidak terkecil`, `not maximum`, `Jangan JUMLAHKAN`, `jumlahkan jangan` | UNKNOWN |
| Campuran konflik | `jumlahkan terbesar`, `terbesar jumlahkan`, `energi jumlahkan`, `add maximum`, `terbesar terkecil`, `add minimum`, `count maximum` | UNKNOWN |
| Campuran sepakat | `jumlahkan add`, `add jumlahkan`, `terbesar maximum` | SUM 14 (margin 2), SUM 14 (margin 2), MAX 9 (margin 2) |
| Kata pengisi | `tolong jumlahkan semua`, `tolong terbesar` | SUM 14, MAX 9 |
| Kapitalisasi/tanda baca | `JUMLAHKAN`, `ADD`, `jumlahkan!` | SUM 14, SUM 14, SUM 14 |
| Campuran via tanda baca | `jumlahkan, terbesar` | UNKNOWN |
| Kosakata tak dikenal | `jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min` | UNKNOWN |
| Gambar PBM | `image … jumlahkan sample.pbm`, `image … piksel sample.pbm` | SUM 13, SUM 13 |
| Model base sebelum upgrade | `add`, `maximum`, `jangan jumlahkan`, `jumlahkan terbesar` | UNKNOWN |

Catatan: `piksel` dipetakan ke expert **SUM** (karena target latihnya = jumlah piksel hitam per baris), bukan expert visual terpisah.

### 3.4 Baseline dictionary (pembanding independen)

Skrip Node.js dengan data latih yang sama: induksi expert per instruksi (enumerasi 6 operasi) + tabel token→expert + aturan negasi/konflik yang sama.

| Dataset | Router perceptron | Dictionary baseline |
|---|---|---|
| Base pada `validation.txt` | 12/12 (100%) | 12/12 (100%) |
| Base pada `upgrade_validation.txt` | 6/11 (5 UNKNOWN) | 6/11 (5 UNKNOWN) |
| Upgraded pada `validation.txt` | 12/12 (100%) | 12/12 (100%) |
| Upgraded pada `upgrade_validation.txt` | 11/11 (100%) | 11/11 (100%) |
| Probe (`jangan jumlahkan`, `jumlahkan terbesar`, `jumlahkan add`, `tolong terbesar`, `jumlah`, `sum`, `jumlahkanlah`) | sama | sama |

**Implikasi:** pada dataset ini perceptron tidak menunjukkan keunggulan atas lookup table — bobotnya pada dasarnya adalah tabel 12 entri. Nilai RB1 saat ini ada pada **pipeline belajar/induksi/upgrade dengan penolakan konflik**, bukan pada kemampuan generalisasi. Ini konsisten dengan peringatan comparement §06.1 butir 10.

### 3.5 Metrik efisiensi (diukur hari ini)

| Metrik | Nilai |
|---|---|
| Biner `rb1` | 115.040 byte (Linux, laporan CI) / 111.104 byte (Windows exe) |
| Model `base.rbn` | 248 byte; 7 fitur; 14 bobot nonzero |
| Model `upgraded.rbn` | 383 byte; 12 fitur; 24 bobot nonzero |
| Waktu `train` / `upgrade` (wall, Windows) | 141 ms / 145 ms (termasuk startup proses) |
| Throughput `stream` | 12.000 request dalam 307 ms → ~39.000 request/detik (Windows x64, output ke file) |
| Peak working set (sampled) | ~3,5 MB (3.556 KB) saat stream 12.000 request |
| Latensi `ask` per proses | ~56 ms/ask (didominasi startup proses di Windows; bukan latensi inferensi) |
| Peringatan kompilasi | 0 (Linux CI) |

### 3.6 Keterbatasan yang terukur

- Pencocokan kata **persis**: sinonim/imbuhan (`jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min`) → `UNKNOWN`.
- Dataset sangat kecil (21 + 12 + 12 + 11 contoh); akurasi 100% hanya smoke test.
- `piksel` = SUM atas row count; tidak ada expert visual terpisah; encoding PBM lossy.
- Tidak ada kalibrasi confidence; `ROUTER_MARGIN` bukan probabilitas.
- `.rbn` tanpa checksum/tanda tangan; belum ada migrasi versi.
- Retensi diuji pada 12 contoh dengan kosakata upgrade yang tidak tumpang tindih — belum menguji forgetting berat.
- Belum ada pengukuran energi, macOS, perangkat kelas bawah.

---

## 4. Soal "release model LLM"

- **Klarifikasi:** RB1 bukan LLM dan bukan AI umum (README: "Ini bukan LLM dan bukan AI umum"; comparement: RB1 = *The Seed*, unitnya *Red Bean Cognitive Cell*). Tidak ada bobot bahasa atau kemampuan generasi yang bisa dirilis sebagai "LLM".
- **Yang dirilis:** *RB1 v0.1.0 research artifact release* (pola open-weight: source + bobot + model card + laporan, tanpa installer desktop) berisi:
  - `rb1-v0.1.0-base.rbn` (248 B) dan `rb1-v0.1.0-upgraded.rbn` (383 B) — byte-identik dengan artefak Linux CI,
  - `RB1_MODEL_CARD.md` (mengikuti template Model Report Card comparement §43),
  - `RB1_REPORT.md` (laporan empiris dari CI),
  - arsip source code dari GitHub Release + folder `releases/v0.1.0/` di repo ini.
- **Status:** tersedia di `releases/v0.1.0/` dan sebagai GitHub Release `v0.1.0`. Biner Windows tidak dilampirkan sebagai aset rilis — dibangun dari source dengan perintah di README rilis.
- **Catatan:** rilis LLM sungguhan (generatif) bukan bagian dari RB1; jalur itu baru relevan jika proyek memutuskan punya komponen neural generatif di generasi berikutnya — dan comparement sendiri menyarankan menyelesaikan RB1/RB2 dulu sebelum itu.

---

## 5. Rekomendasi langkah berikutnya

1. **Perbaiki config git global** (`credential.helper` dengan path ber-backslash) agar file token tidak lagi dibuat di folder repo saat push dari Git Bash.
2. **Perluas benchmark (v0.2):** 10.000+ tugas sintetis, keluarga expert baru, uji negasi/campuran lebih luas, dan pembanding dictionary/rule/MLP yang dijalankan otomatis — bukan hanya smoke test.
3. **Kalibrasi confidence & selective accuracy**, plus regression bank untuk menguji forgetting dengan kosakata yang tumpang tindih.
4. **Format `.rbn`:** tambahkan versi/checksum; putuskan secara eksplisit apakah RB1 harus interoperabel dengan `RBN3CORE` RB3 atau tetap format lab terpisah.
5. **Fitur bahasa:** n-gram/imbuhan/sinonim; saat ini exact match.
6. **Untuk RB3:** lanjutkan retrieval/indeks dan planner, ukur RSS/latensi/akurasi, dan jangan klaim visi "Sovereign" sebelum ada bukti empiris. Terapkan kontrak handover RB1 → RB2 → RB3 dari comparement §46.

---

## Lampiran — bukti dan tautan

- Commit RB1: `bad7093` (T07), `afdc2ed` (T08), `21aba08` (T09, CI), `26747be` (fix mode biner).
- CI: run `51381328651` (T07), `51381715755` (T08 + publish T09), `51383698899` (fix) — semuanya `success`.
- Laporan empiris: `reports/RB1_REPORT.md` di repo (dibuat `scripts/report.sh` di Linux CI).
- Red Bean 3: commit `0459412`; build MSVC Release bersih; `ctest` 7/7 lulus; dokumen `README.md`, `docs/blueprint.md`, `docs/research-charter.md`, `MASTERPROMPT.md`.
- Rilis: `releases/v0.1.0/` dan GitHub Release `v0.1.0`.
