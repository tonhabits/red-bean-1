# INSIGHTS — Riset trend & kebutuhan nyata untuk Red Bean 1

Dokumen hidup (arahan owner 30 Des 2026): setiap gelombang B2 atau tiap 5–8 turn, catat
sumber nyata (web/paper/industri) + kebutuhan pengguna + usulan fitur; satu peningkatan nyata
diwujudkan di gelombang berikutnya. Semua tautan di bawah nyata dan bisa dicek ulang.

## Siklus 1 — 2026-12-30 (gelombang B2 ke-10, v0.55.0)

### Sumber nyata

1. **World Bank, WDR 2026 "The Promise of Artificial Intelligence" — reproducibility package**
   (https://reproducibility.worldbank.org/catalog/624). Paket reproduksi memakai indikator
   *Individuals using the Internet, % of population* (`IT.NET.USER.ZS`) — indikator yang sama
   dengan dataset `data/worldbank_internet_2019_2023.txt` (v0.54.0, T100). Indikasi: kebutuhan
   nyata menghitung ulang indikator resmi secara deterministik dan bisa diaudit.
2. **World Bank Indicators API documentation**
   (https://datahelpdesk.worldbank.org/knowledgebase/articles/889392-about-the-indicators-api-documentation)
   — "nearly 16,000 time series indicators". Sumber data eksternal yang luas, terstruktur,
   dan punya tanggal `lastupdated` yang bisa dicatat per dataset (dipakai di header
   `data/worldbank_*_2019_2023.txt`).
3. **Sketchpad: certified exact arithmetic with a small vision-language model**
   (https://arxiv.org/html/2611.04434v1, Nov 2026). Model kecil menjalankan prosedur aritmetika
   di atas runtime tetap; ketepatan menjadi sifat yang bisa dicek terbatas (finite) dan
   dibuktikan di Lean. Sejalan dengan tesis RB1: model memilih operasi, mesin deterministik
   yang menghitung.
4. **Lilavati technical report — Udgam Labs** (https://udgamlabs.com/research/lilavati, Okt 2026).
   Model 94,7M menulis fungsi Python pendek; *"the model does the reasoning and Python does the
   arithmetic"* — sandbox menjalankan fungsi, checker memperkirakan probabilitas benar.
   Kontras RB1: 471 B bobot + biner 482 KB, tanpa sandbox dan tanpa sampling.
5. **Towards a Deterministic Math Solver for Clinical Language Models**
   (https://arxiv.org/abs/2609.10728, Sep 2026). *"the model does not calculate. Instead, it
   writes case-specific Python that a restricted local executor runs as a deterministic
   solver"*. Trend yang sama: pemisahan tegas antara pemahaman instruksi dan eksekusi eksak,
   termasuk di domain berisiko tinggi (klinis).
6. **Panko, "What We Don't Know About Spreadsheet Errors Today"**
   (https://arxiv.org/pdf/1602.02601) dan ringkasan studi (https://formulaudit.com/blog/spreadsheet-error-rates/;
   review Poon, Lau, Yu & Tang 2024, Frontiers of Computer Science,
   https://doi.org/10.1007/s11704-023-2384-6). Enam audit (85 spreadsheet) menemukan error di
   94% spreadsheet; laju error sel 1–5% (intensif: 1,2–2,5%). Survey industri 2026
   (https://www.doss.com/resources/research/spreadsheet-error-costs-operations-thousands):
   22% profesional operasi menghadapi error spreadsheet setiap hari, rata-rata kerugian satu
   error signifikan $4.315. Kebutuhan: alat hitung yang bisa diverifikasi ulang, bukan sekadar
   cepat.
7. **Triolet-1.7B (LISN, Université Paris-Saclay)**
   (https://huggingface.co/LISNlab/Triolet-1.7B). Tren model bobot ternary (−1/0/+1), 355 MB,
   berjalan di browser/offline. Kontras RB1: bobot integer 471 B teks / 135 B biner, offline penuh,
   CPU saja.

### Kebutuhan pengguna (yang muncul dari sumber di atas)

- **Audit ulang hasil hitung**: pengguna spreadsheet/laporan butuh cara cepat mengecek apakah
  hasil yang tertulis di dokumen benar — bukan hanya menghitung dari awal.
- **Input dari berkas, bukan tempel manual**: data nyata ada di CSV/berkas teks; menyalin angka
  ke argumen CLI rawan salah ketik (59% error survey = kesalahan input manual).
- **Pembulatan eksplisit**: laporan keuangan/publik memakai pembulatan setengah ke atas
  (half-up), sedangkan sebagian alat memakai half-even; pengguna perlu memilih mode.
- **Jejak yang bisa dibaca mesin**: `explain --json` sudah ada; untuk audit batch perlu keluaran
  yang menyatakan cocok/tidak cocok dengan nilai yang diklaim.
- **Reproduksibilitas dataset**: setiap dataset eksternal mencatat indikator + `lastupdated`
  (sudah dilakukan di 13 dataset World Bank).

### Usulan fitur (kandidat gelombang berikutnya)

| # | Usulan | Nilai | Ukuran perubahan |
|---|---|---|---|
| P1 | `rb1 ask <model> <instruksi> <angka> --expect <nilai>` (atau `rb1 check`): mencetak `COCOK`/`BEDA` dan exit code 0/1 untuk audit hasil klaim | Menutup kebutuhan audit ulang; deterministik, mudah diuji | Kecil–sedang (CLI + tes T102) |
| P2 | `rb1 ask ... --from-file <path>`: membaca deretan angka dari berkas teks/CSV (kolom pertama numerik) | Mengurangi salah ketik input manual | Sedang (parser + validasi batas) |
| P3 | `--round half-up\|half-even\|trunc` untuk keluaran desimal | Cocok dengan konvensi laporan berbeda | Sedang (menyentuh semua expert desimal) |
| P4 | `rb1 batch --expect-file <path>`: batch audit jawaban klaim per baris | Audit massal spreadsheet | Sedang (format baru) |
| P5 | `rb1 ask --decimals 1` untuk `PERCENT` dengan basis eksplisit (`--base <nilai>`) | Menghindari ambiguitas "persen dari" | Kecil |

**Pilihan siklus ini: P1** — paling kecil, paling langsung menjawab kebutuhan audit dari
sumber 6, dan bisa diuji tuntas tanpa mengubah format model/HTTP. Direncanakan untuk
gelombang B2 ke-11 (v0.56.0, T102) dengan tes penerimaan baru dan pembaruan OpenAPI bila
menyentuh HTTP.

**Status implementasi (30 Des 2026, v0.56.0):** P1 **diwujudkan** — `rb1 ask … --expect <nilai>`
(AUDIT=COCOK/BEDA + exit code 0/1, JSON `expect`/`match`, normalisasi numerik, desimal & negatif)
dengan tes `tests/accept/T102.sh`; workflow rilis menambah smoke test dari arsip.

**Status implementasi (30 Des 2026, v0.57.0):** P2 **diwujudkan** — `rb1 ask … --from-file <path>`
membaca deretan angka dari berkas teks/CSV (pemisah spasi/koma/titik koma/baris, komentar `#`),
kompatibel `--decimals`, `--expect`, `--json`; tes `tests/accept/T103.sh` (16 skenario).

**Status implementasi (30 Des 2026, v0.58.0):** P3 **diwujudkan** — `rb1 ask … --round
half-up|half-even|trunc` untuk keluaran desimal (MEAN/MEDIAN, PRODUCT/SQUARE_SUM desimal,
PERCENT; konsisten di `--expect`, `--json`, `--sentence`, `--from-file`; default `half-up` =
perilaku lama); tes `tests/accept/T104.sh` (12 kelompok skenario).

**Status implementasi (30 Des 2026, v0.59.0):** P4 **diwujudkan** — `rb1 batch <model> --expect`
(baris `instruksi | angka | harapan`) / `--expect-file <path>`: JSONL per baris + field `expect`
dan `match`, ringkasan stderr `BATCH_AUDIT total=N cocok=X beda=Y`, exit 0/1; `--round` kini juga
di batch; tes `tests/accept/T105.sh` (11 kelompok skenario). Kandidat siklus 5: indikator World
Bank baru (benchmark v11, 15 sumber), `--round` di HTTP `/v1/ask`, atau audit HTTP.

### Catatan

- Tidak ada angka klaim baru di dokumen ini; semua angka berasal dari sumber tertaut.
- Siklus berikutnya dijadwalkan paling lambat 5–8 turn lagi atau setelah gelombang B2 ke-11.

## Siklus 5 — 2026-12-30 (gelombang B2 ke-11, v0.60.0)

### Sumber nyata

1. **Tracking SDG7: The Energy Progress Report 2026** (IEA/IRENA/UNSD/World Bank/WHO, ESMAP)
   (https://trackingsdg7.esmap.org/downloads; PDF
   https://trackingsdg7.esmap.org/sites/default/files/download-documents/SDG7-Report2026-0623-V4-4Web.pdf).
   Laporan tahunan resmi kemajuan SDG7 — akses listrik, memasak bersih, energi terbarukan,
   efisiensi; data akses listrik berasal dari World Bank.
2. **World Bank Data — Access to electricity (% of population) `EG.ELC.ACCS.ZS`**
   (https://data.worldbank.org/indicator/EG.ELC.ACCS.ZS; metadata
   https://databank.worldbank.org/metadataglossary/world-development-indicators/series/EG.ELC.ACCS.ZS).
   Definisi: persentase populasi dengan akses listrik (SDG 7.1.1 Electrification Dataset).
   Indikator yang sama dipakai untuk dataset baru `data/worldbank_electricity_2019_2023.txt`
   (T106, v0.60.0).

### Kebutuhan pengguna

- Menghitung ulang indikator pembangunan resmi (akses listrik per negara/tahun) secara
  deterministik dan bisa diaudit — melengkapi kebutuhan reproducibility dari siklus 1 (WDR 2026).
- Pelaporan SDG/ESG: tren 2019–2023 per negara (selisih, persen perubahan, peringkat) dengan
  pembulatan eksplisit (`--round`) dan hasil yang bisa dicek ulang (`--expect`, audit batch).

### Status usulan sebelumnya

- P1 `--expect` (v0.56.0), P2 `--from-file` (v0.57.0), P3 `--round` (v0.58.0), P4 audit batch
  `--expect`/`--expect-file` (v0.59.0) — semuanya sudah terwujud dan teruji (T102–T105).

### Usulan (kandidat siklus 6)

| # | Usulan | Nilai |
|---|---|---|
| P6 | `--round` + `expect` di HTTP `POST /v1/ask` (field `round`, `expect`; respons `expect`/`match`) | Paritas audit CLI ↔ HTTP |
| P7 | `rb1 batch --csv` (keluaran CSV `instruksi,angka,harapan,hasil,status`) | Konsumsi spreadsheet |
| P8 | Ringkasan audit JSON (`BATCH_AUDIT_JSON`) di stderr untuk otomasi | Integrasi CI |
| P9 | Benchmark v12 dengan indikator World Bank lain (mis. inflasi/luas hutan) | Bukti B2 lebih luas |

**Pilihan siklus berikutnya: P6** (paritas audit HTTP) kecuali owner memutuskan lain.

## Siklus 6 — 2026-12-30 (v0.61.0, INSIGHTS P6: paritas audit HTTP)

### Sumber nyata

1. **IEEE Std 754-2019 — IEEE Standard for Floating-Point Arithmetic**
   (https://www-users.cse.umn.edu/~vinals/tspot_files/phys4041/2020/IEEE%20Standard%20754-2019.pdf;
   ringkasan mode: https://developer.arm.com/documentation/dui0475/k/floating-point-support/ieee-754-arithmetic-and-rounding).
   Mendefinisikan mode pembulatan `roundTiesToEven` (half-even), `roundTiesToAway` (half-up), dan
   `roundTowardZero` (trunc) — dasar eksplisit untuk `--round`/`round` di RB1: setiap keluaran
   desimal menyatakan mode yang dipakai, bukan default implisit.
2. **OpenAPI Specification v3.1.0** (https://spec.openapis.org/oas/v3.1.0.html; JSON Schema
   2026-11-05: https://spec.openapis.org/oas/3.1/schema/2026-11-05.html). Schema `requestBody`
   dengan `enum` + `default` untuk field opsional (`round`) dan `number` untuk `expect`, serta
   properti respons tambahan (`expect`, `match`) — kontrak HTTP yang bisa dibaca mesin.
3. **RFC 9457 — Problem Details for HTTP APIs** (https://www.rfc-editor.org/rfc/rfc9457.html).
   Standar pelaporan galat klien HTTP (400) untuk nilai field yang tidak valid — sejalan dengan
   respons 400 RB1 untuk `round`/`expect` invalid.

### Kebutuhan pengguna

- **Audit lewat API, bukan hanya CLI**: klien HTTP (dashboard, CI, layanan lain) perlu mengirim
  nilai harapan dan menerima `match` boolean — paritas dengan `rb1 ask --expect` / `rb1 batch --expect`.
- **Pembulatan eksplisit di kontrak API**: mode `half-up` (default), `half-even`, `trunc` harus
  bisa dipilih per request dan tercatat di OpenAPI.
- **Galat klien yang jelas**: nilai `round`/`expect` invalid → 400 dengan pesan yang menyebut
  nilai yang diharapkan, bukan 200 dengan hasil salah diam-diam.
- **Normalisasi angka**: `expect` 15.0 cocok dengan hasil `15`, `-1.20` cocok dengan `-1.2`
  (perbandingan numerik ter-normalisasi, sama seperti audit CLI).

### Status usulan sebelumnya

- P6 **diwujudkan (v0.61.0)**: `POST /v1/ask` menerima field opsional `round`
  (`half-up|half-even|trunc`) dan `expect` (angka); respons menambah `expect` dan `match`
  (boolean); `UNKNOWN` + `expect` → `known:false`, `match:false`; nilai invalid → 400;
  OpenAPI `/v1/ask` diperbarui (path tetap 16); tes `tests/accept/T107.sh` (10 kelompok skenario).
- P1–P4 selesai di v0.56.0–v0.59.0.

### Usulan (kandidat siklus 7)

| # | Usulan | Nilai |
|---|---|---|
| P7 | `rb1 batch --csv` (keluaran CSV `instruksi,angka,harapan,hasil,status`) | Konsumsi spreadsheet |
| P8 | Ringkasan audit JSON (`BATCH_AUDIT_JSON`) di stderr untuk otomasi | Integrasi CI |
| P9 | Benchmark v12 dengan indikator World Bank lain (mis. inflasi/luas hutan) | Bukti B2 lebih luas |
| P10 | `round` + `expect` di `POST /v1/vault/ask` (paritas audit vault HTTP) | Audit lintas vault |

**Pilihan siklus berikutnya: P7** (`rb1 batch --csv`) kecuali owner memutuskan lain.

## Siklus 7 — 2026-12-30 (v0.62.0, INSIGHTS P7: `rb1 batch --csv`)

### Sumber nyata

1. **RFC 4180 — Common Format and MIME Type for Comma-Separated Values (CSV) Files**
   (https://www.rfc-editor.org/rfc/rfc4180.html). Format CSV yang bisa dibaca spreadsheet dan
   alat lain: header opsional, field yang memuat koma/kutip/baris baru wajib dikutip dan kutip
   di dalamnya digandakan (`""`) — dasar implementasi `--csv`.
2. **OWASP — CSV Injection** (https://owasp.org/www-community/attacks/CSV_Injection). Sel yang
   dibuka spreadsheet dan dimulai `=`, `+`, `-`, `@` bisa dieksekusi sebagai formula; rekomendasi
   OWASP: kutip field dan/atau awali dengan tanda kutip tunggal. Konteks RB1: semua angka
   (termasuk negatif `-5`) adalah bilangan, instruksi berasal dari baris yang diketik pemanggil
   sendiri, dan tidak ada data pihak ketiga yang masuk ke CSV — risiko formula injection tetap
   dicatat sebagai batasan (buka dengan fitur impor teks spreadsheet).

### Kebutuhan pengguna

- **Hasil audit masuk langsung ke spreadsheet**: pengguna laporan/keuangan ingin membuka hasil
  `rb1 batch --expect` di Excel/Google Sheets tanpa mengubah JSONL — CSV berheader
  `instruksi,angka,harapan,hasil,status` dengan status `COCOK`/`BEDA`/`OK`/`UNKNOWN`/`ERROR: …`.
- **Format yang bisa dibaca mesin**: quoting RFC 4180 untuk koma/kutip di instruksi; header satu
  kali; ringkasan `BATCH_AUDIT` tetap di stderr dan exit code 0/1 tetap sama seperti mode JSONL.
- **Konsisten dengan fitur audit**: `--expect`, `--expect-file`, `--decimals`, `--round`,
  `--fuzzy`, `--synonyms` berlaku sama di mode `--csv`.

### Status usulan sebelumnya

- P7 **diwujudkan (v0.62.0)**: `rb1 batch <model> --csv` — header
  `instruksi,angka,harapan,hasil,status`; baris `OK`/`UNKNOWN` tanpa audit, `COCOK`/`BEDA` dengan
  `--expect`/`--expect-file`, `ERROR: <pesan>` untuk baris invalid (tetap dihitung beda);
  quoting RFC 4180; `BATCH_AUDIT` + exit 0/1 tetap; tes `tests/accept/T108.sh`.
- P1–P4, P6 selesai (v0.56.0–v0.61.0).

### Usulan (kandidat siklus 8)

| # | Usulan | Nilai |
|---|---|---|
| P8 | Ringkasan audit JSON (`BATCH_AUDIT_JSON`) di stderr untuk otomasi | Integrasi CI |
| P9 | Benchmark v12 dengan indikator World Bank lain (mis. inflasi/luas hutan) | Bukti B2 lebih luas |
| P10 | `round` + `expect` di `POST /v1/vault/ask` (paritas audit vault HTTP) | Audit lintas vault |
| P11 | `rb1 batch --csv --out <path>` menulis CSV ke berkas (tidak hanya stdout) | Otomasi laporan |

**Pilihan siklus berikutnya: P10** (`round` + `expect` di `/v1/vault/ask`, paritas audit vault HTTP) kecuali owner memutuskan lain.

**Status implementasi (30 Des 2026, v0.63.0):** adopsi LTC untuk klaster red-bean — salinan
LTC v0.2.1 di `ltc/`, workflow `.github/workflows/ltc-acceptance.yml`, gate pre-commit
`scripts/ltc_gate.py` (`profile="red-bean"`, freepi ditolak permanen), panduan
`docs/LTC_REDBEAN.md`, tes `tests/accept/T109.sh`. Ini langkah kepatuhan (bukan siklus riset
baru); siklus riset berikutnya (siklus 8) dijadwalkan setelah gelombang berikutnya.

## Siklus 8 — 2026-12-31 (v0.64.0, INSIGHTS P10: paritas audit vault HTTP)

### Sumber nyata

1. **RFC 9110 — HTTP Semantics** (https://www.rfc-editor.org/rfc/rfc9110.html, IETF 2022).
   Mendefinisikan semantik status 200 (permintaan berhasil diproses) vs 400 (galat klien,
   mis. isi permintaan tidak valid) — dasar perilaku RB1: nilai `round`/`expect` invalid → 400,
   sedangkan `expect` yang tidak cocok tetap 200 dengan `match:false` (jawaban valid, hasil
   audit disampaikan di payload).
2. **W3C PROV-O: The PROV Ontology** (https://www.w3.org/TR/prov-o/, rekomendasi W3C).
   Model provenance standar (entitas, aktivitas, agen, turunan) untuk mencatat asal data dan
   hasil turunan — sejalan dengan kebutuhan jejak audit: `source` berkas vault, `expert`,
   `result`, `expect`, `match` dapat direkam sebagai turunan yang bisa dicek ulang.

### Kebutuhan pengguna

- **Audit jawaban lintas vault lewat API**: klien `POST /v1/vault/ask` (gabungan `BASE` +
  `LINK`) perlu mengirim `round` dan `expect` serta menerima `match` boolean — paritas dengan
  `POST /v1/ask` (v0.61.0) dan CLI `rb1 ask --round/--expect`.
- **Pembulatan eksplisit per request**: `half-up` (default), `half-even`, `trunc` untuk hasil
  desimal vault (MEAN/MEDIAN/PRODUCT/SQUARE_SUM/PERCENT).
- **Galat klien jelas**: `round`/`expect` invalid → 400; `UNKNOWN` + `expect` → `known:false`,
  `match:false` (tetap 200).
- **Jejak asal**: respons tetap memuat `source` berkas model pemenang sehingga hasil audit bisa
  dilacak ke berkas vault-nya.

### Status usulan sebelumnya

- P10 **diwujudkan (v0.64.0)**: `POST /v1/vault/ask` menerima field opsional `round`
  (`half-up|half-even|trunc`) dan `expect` (angka); respons menambah `expect`/`match`;
  OpenAPI `/v1/vault/ask` diperbarui (path tetap 16); tes `tests/accept/T110.sh` (10 kelompok
  skenario).
- P1–P4, P6, P7 selesai (v0.56.0–v0.62.0).

### Usulan (kandidat siklus 9)

| # | Usulan | Nilai |
|---|---|---|
| P8 | Ringkasan audit JSON (`BATCH_AUDIT_JSON`) di stderr untuk otomasi | Integrasi CI |
| P9 | Benchmark v12 dengan indikator World Bank lain (mis. inflasi/luas hutan) | Bukti B2 lebih luas |
| P11 | `rb1 batch --csv --out <path>` menulis CSV ke berkas (tidak hanya stdout) | Otomasi laporan |
| P12 | `rb1 vault ask --round/--expect` di CLI (paritas penuh CLI ↔ HTTP vault) | Audit vault dari CLI |

**Pilihan siklus berikutnya: P12** (`rb1 vault ask --round/--expect` CLI, paritas penuh vault) kecuali owner memutuskan lain.

## Siklus 9 — 2026-12-31 (v0.65.0, INSIGHTS P12: paritas penuh CLI ↔ HTTP vault)

### Sumber nyata

1. **The Twelve-Factor App — X. Dev/prod parity** (https://12factor.net/dev-prod-parity).
   Prinsip paritas antar antarmuka/aplikasi: celah antara lingkungan yang dipakai pengembang
   dan jalur produksi (di sini: CLI dan HTTP) menimbulkan perilaku yang tidak konsisten —
   dasar P12: `rb1 vault ask` CLI harus menerima `--round`/`--expect` yang sama dengan
   `POST /v1/vault/ask`.
2. **POSIX.1-2024 (IEEE Std 1003.1-2024) — Utility Conventions, Exit Status**
   (https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap12.html). Konvensi status
   keluar: 0 = berhasil, >0 = gagal — dipakai RB1 untuk audit: `AUDIT=COCOK` exit 0,
   `AUDIT=BEDA`/`UNKNOWN` exit 1, sehingga skrip CI bisa bercabang tanpa parsing teks.

### Kebutuhan pengguna

- **Audit vault dari CLI**: pengguna skrip/CI ingin menjalankan `rb1 vault ask` dengan
  `--round` dan `--expect` tanpa berpindah ke HTTP; keluaran `AUDIT=COCOK`/`AUDIT=BEDA` dan
  exit 0/1 konsisten dengan `rb1 ask --expect`.
- **JSON yang sama**: `--json` menambah `expect`/`match` dan mempertahankan `source` berkas
  vault pemenang — paritas dengan `POST /v1/vault/ask` (v0.64.0).
- **Normalisasi harapan**: `15.0` cocok dengan `15`, `-1.20` cocok dengan `-1.2`.
- **Kombinasi aman**: `--record` + `--expect` tetap merekam fakta integer dan menjalankan audit.

### Status usulan sebelumnya

- P12 **diwujudkan (v0.65.0)**: `rb1 vault ask … --round half-up|half-even|trunc --expect <nilai>`
  — teks `AUDIT=COCOK`/`AUDIT=BEDA` + exit 0/1, JSON `expect`/`match`, `UNKNOWN` + `expect` →
  `AUDIT=BEDA` exit 1; tes `tests/accept/T111.sh` (10 kelompok skenario).
- P1–P4, P6, P7, P10 selesai (v0.56.0–v0.64.0).

### Usulan (kandidat siklus 10)

| # | Usulan | Nilai |
|---|---|---|
| P8 | Ringkasan audit JSON (`BATCH_AUDIT_JSON`) di stderr untuk otomasi | Integrasi CI |
| P9 | Benchmark v12 dengan indikator World Bank lain (mis. inflasi/luas hutan) | Bukti B2 lebih luas |
| P11 | `rb1 batch --csv --out <path>` menulis CSV ke berkas (tidak hanya stdout) | Otomasi laporan |
| P13 | `rb1 vault ask --from-file <path>` (angka dari berkas untuk jawaban vault) | Paritas input berkas |

**Pilihan siklus berikutnya: P8 + P11** (ringkasan audit JSON + `--csv --out`) kecuali owner memutuskan lain.

## Siklus 10 — 2026-12-31 (v0.66.0, INSIGHTS P8 + P11: ringkasan audit JSON + CSV ke berkas)

### Sumber nyata

1. **The Twelve-Factor App — XI. Logs** (https://12factor.net/logs). Aplikasi menulis log
   sebagai aliran event ke stdout/stderr tanpa buffering dan tanpa mengurus rotasi; pemisahan
   data (stdout) vs ringkasan/diagnostik (stderr) adalah kontrak yang dipakai RB1: CSV/JSONL
   jawaban di stdout, `BATCH_AUDIT`/`BATCH_AUDIT_JSON` di stderr.
2. **JSON Lines** (https://jsonlines.org/). Format satu objek JSON per baris (UTF-8, newline
   `\n`) yang mudah di-parse streaming dan dibaca mesin — dasar `BATCH_AUDIT_JSON {"total":…,
   "cocok":…,"beda":…}` satu baris di stderr untuk otomasi CI.

### Kebutuhan pengguna

- **Integrasi CI tanpa parsing teks**: ringkasan audit terstruktur (`BATCH_AUDIT_JSON`) agar
  pipeline bisa membaca `total`/`cocok`/`beda` langsung sebagai JSON; baris teks lama tetap ada.
- **Laporan ke berkas**: `rb1 batch --csv --out <path>` menulis CSV RFC 4180 langsung ke berkas
  (stdout tetap bersih) — cocok untuk cron/otomasi laporan; exit code dan ringkasan audit tetap.
- **Kompatibel**: `--expect`, `--expect-file`, `--decimals`, `--round`, `--fuzzy`, `--synonyms`
  berlaku sama; `--out` hanya untuk `--csv`; berkas lama ditimpa; galat path jelas.

### Status usulan sebelumnya

- P8 **diwujudkan (v0.66.0)**: `BATCH_AUDIT_JSON {"total":N,"cocok":X,"beda":Y}` di stderr
  setiap audit aktif (JSONL maupun `--csv`), bersama baris `BATCH_AUDIT total=… cocok=… beda=…`.
- P11 **diwujudkan (v0.66.0)**: `rb1 batch <model> --csv --out <path>` menulis CSV ke berkas;
  `--out` tanpa `--csv` ditolak (`--out requires --csv`); path hilang → `Missing out path`;
  gagal buka → `Cannot open out file: <path>`.
- P1–P4, P6, P7, P10, P12 selesai (v0.56.0–v0.65.0).

### Usulan (kandidat siklus 11)

| # | Usulan | Nilai |
|---|---|---|
| P9 | Benchmark v12 dengan indikator World Bank lain (mis. luas hutan `AG.LND.FRST.K2`) | Bukti B2 lebih luas (16 sumber) |
| P13 | `rb1 vault ask --from-file <path>` (angka dari berkas untuk jawaban vault) | Paritas input berkas |
| P14 | `rb1 batch --allow-beda N` (toleransi beda untuk CI) | Ambang audit fleksibel |

**Pilihan siklus berikutnya: P9** (B2 gelombang 12 — benchmark lintas sumber v12, 16 sumber) kecuali owner memutuskan lain.

## Siklus 11 — 2026-12-31 (v0.67.0, B2 gelombang 12 / INSIGHTS P9: benchmark lintas sumber v12 — luas hutan World Bank)

### Sumber nyata

1. **World Bank — Forest area (sq. km), indikator `AG.LND.FRST.K2`**
   (https://data.worldbank.org/indicator/AG.LND.FRST.K2). Seri luas hutan (km persegi) bersumber
   dari FAOSTAT (FAO), lisensi CC BY-4.0, cakupan 1990–2025; nilai 2019–2023 untuk 10 negara
   diambil lewat API (`lastupdated` 2026-12-16) dan disimpan di
   `data/worldbank_forest_2019_2023.txt`.
2. **FAO — Global Forest Resources Assessment 2025**
   (https://www.fao.org/forest-resources-assessment/en/). Penilaian hutan sedunia berbasis data
   nasional resmi dari 194 negara dan wilayah (dipublikasikan Okt 2025); mekanisme pelaporan
   SDG 15.1.1 (proporsi luas hutan terhadap luas daratan) dan 15.2.1 (kemajuan pengelolaan hutan
   lestari) — sumber resmi di balik seri luas hutan yang dipakai World Bank.

### Kebutuhan pengguna

- **Hitung ulang indikator resmi kehutanan secara deterministik**: luas hutan per negara
  2019–2023 (termasuk selisih, persen perubahan, median, dan peringkat 2023) dengan masukan
  fixed-point 1 desimal — tanpa spreadsheet dan tanpa pembulatan ke integer.
- **Bukti B2 lebih luas di domain berbeda**: satu indikator lingkungan/kehutanan resmi
  menambah keragaman sumber nyata menjadi 16 sumber dan 1657 tugas lintas sumber.
- **Audit & reproduksi**: dataset disimpan apa adanya dengan header indikator + URL + tanggal
  `lastupdated`; ekspektasi dihitung terpisah dengan awk (skala 10).

### Status usulan sebelumnya

- P9 **diwujudkan (v0.67.0)**: dataset `data/worldbank_forest_2019_2023.txt` (50 baris, 10
  negara × 5 tahun, 1 desimal) + `scripts/benchmark_worldbank_forest_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v12.sh` (16 sumber, 1657/1657) + `tests/accept/T113.sh`.
- P1–P4, P6–P8, P10–P12 selesai (v0.56.0–v0.66.0).

### Usulan (kandidat siklus 12)

| # | Usulan | Nilai |
|---|---|---|
| P13 | `rb1 vault ask --from-file <path>` (angka dari berkas untuk jawaban vault) | Paritas input berkas |
| P14 | `rb1 batch --allow-beda N` (toleransi beda untuk CI) | Ambang audit fleksibel |

**Pilihan siklus berikutnya: P13** (`rb1 vault ask --from-file`) kecuali owner memutuskan lain.

## Siklus 12 — 2026-12-31 (v0.68.0, INSIGHTS P13: `rb1 vault ask --from-file <path>`)

### Sumber nyata

1. **Python documentation — `argparse`: "Arguments read from a file"**
   (https://docs.python.org/3/library/argparse.html#fromfile-prefix-chars). Parameter
   `fromfile_prefix_chars` (sejak Python 3.2) membuat argumen dari berkas dibaca satu per
   baris dan diperlakukan seolah berada di posisi asli argumen berkas di command line
   (contoh `['-f', 'foo', '@args.txt']` setara `['-f', 'foo', '-f', 'bar']`). Pola CLI mapan:
   masukan panjang dari berkas teks bermakna sama dengan argumen posisi.
2. **curl man page — `-K, --config <file>`** (https://curl.se/docs/manpage.html#-K).
   "Specify a text file to read curl arguments from. The command line arguments found in the
   text file are used as if they were provided on the command line." Opsi dan parameter boleh
   dipisah whitespace, titik dua, atau tanda sama dengan — sejalan dengan pemisah longgar
   `load_numbers_file` RB1 (spasi/tab/koma/titik koma, komentar `#`).

### Kebutuhan pengguna

- **Berkas → vault**: menjawab `rb1 vault ask` atas angka yang tersimpan di berkas teks/CSV
  tanpa menyalin ulang ke command line — paritas dengan `rb1 ask --from-file` (P2, v0.57.0).
- **Kompatibel penuh**: `--decimals`, `--round`, `--expect`, `--json`, `--fuzzy`, `--synonyms`,
  dan `--record` (merekam fakta dari angka berkas) bekerja sama seperti argumen posisi;
  `--record` + `--decimals` tetap ditolak.
- **Galat jelas**: `Missing from-file path`, `Cannot combine numbers argument with
  --from-file`, `Cannot open numbers file: <path>`, `Empty numbers file: <path>`,
  `Missing numbers (or --from-file)`.

### Status usulan sebelumnya

- P13 **diwujudkan (v0.68.0)**: `rb1 vault ask <vault.idx> <instruction> [<numbers> |
  --from-file <path>] ...` + `tests/accept/T114.sh` (15 kelompok skenario).
- P1–P4, P6–P12 selesai (v0.56.0–v0.67.0).

### Usulan (kandidat siklus 13)

| # | Usulan | Nilai |
|---|---|---|
| P14 | `rb1 batch --allow-beda N` (toleransi beda untuk CI) | Ambang audit fleksibel |
| P15 | `rb1 batch --from-file <path>` (baris `instruksi \| angka` dari berkas) | Paritas input berkas untuk batch |

**Pilihan siklus berikutnya: P14** (`rb1 batch --allow-beda N`) kecuali owner memutuskan lain.

## Siklus 13 — 2026-12-31 (v0.69.0, INSIGHTS P14: `rb1 batch --allow-beda N`)

### Sumber nyata

1. **ESLint CLI documentation — `--max-warnings Int`**
   (https://eslint.org/docs/latest/use/command-line-interface#--max-warnings). "Number of
   warnings to trigger nonzero exit code - default: -1" — ambang jumlah temuan yang masih
   ditoleransi sebelum exit code non-nol; pola yang sama dengan `--allow-beda N` di `rb1 batch`.
2. **GitLab CI/CD YAML reference — `allow_failure:exit_codes`**
   (https://docs.gitlab.com/ci/yaml/#allow_failureexit_codes). "Use allow_failure:exit_codes
   to control when a job should be allowed to fail. The job is allow_failure: true for any of
   the listed exit codes, and allow_failure false for any other exit code." Exit code adalah
   kontrak utama pipeline CI; ambang eksplisit menjaga pipeline tetap hijau untuk beda yang
   masih diterima.

### Kebutuhan pengguna

- **Toleransi beda di CI**: audit batch dengan sedikit baris beda (mis. data eksternal
  berubah) tidak langsung menggagalkan pipeline — `--allow-beda N` memberi exit 0 bila
  `beda <= N`, exit 1 bila `beda > N`; default N=0 mempertahankan perilaku lama.
- **Ringkasan tidak berubah**: `BATCH_AUDIT total=… cocok=… beda=…` dan
  `BATCH_AUDIT_JSON {"total":…,"cocok":…,"beda":…}` tetap dicetak; hanya exit code berubah.
  Berlaku untuk JSONL, `--csv`, `--csv --out`, dan stdin; flag terakhir menang.
- **Kontrak jelas**: `--allow-beda` tanpa `--expect`/`--expect-file` ditolak
  (`--allow-beda requires --expect or --expect-file`); nilai invalid → `Missing allow-beda
  value`, `Invalid integer: …`, `Invalid allow-beda (0..1000000)`.

### Status usulan sebelumnya

- P14 **diwujudkan (v0.69.0)**: `rb1 batch … --allow-beda N` + `tests/accept/T115.sh`
  (12 kelompok skenario).
- P1–P4, P6–P13 selesai (v0.56.0–v0.68.0).

### Usulan (kandidat siklus 14)

| # | Usulan | Nilai |
|---|---|---|
| P15 | `rb1 batch --from-file <path>` (baris `instruksi \| angka` dari berkas) | Paritas input berkas untuk batch |
| P16 | B2 gelombang 13: indikator World Bank ke-16 + benchmark lintas sumber v13 (17 sumber) | Bukti B2 lebih luas |

**Pilihan siklus berikutnya: P15** (`rb1 batch --from-file <path>`) kecuali owner memutuskan lain.

## Siklus 14 — 2026-12-31 (v0.70.0, INSIGHTS P15: `rb1 batch --from-file <path>`)

### Sumber nyata

1. **Python documentation — `fileinput`: "Iterate over lines from multiple input streams"**
   (https://docs.python.org/3/library/fileinput.html). "This module implements a helper class
   and functions to quickly write a loop over standard input or a list of files... This
   iterates over the lines of all files listed in sys.argv[1:], defaulting to sys.stdin if the
   list is empty." Pola mapan: loop baris yang sama untuk stdin maupun berkas.
2. **xargs(1) manual page — `-a file, --arg-file=file`**
   (https://man7.org/linux/man-pages/man1/xargs.1.html). "Read items from file instead of
   standard input. If you use this option, standard input remains unchanged when commands are
   run." Sejalan dengan `rb1 batch --from-file`: item dibaca dari berkas dan stdin tidak
   disentuh.

### Kebutuhan pengguna

- **Batch dari berkas**: menjalankan `rb1 batch` atas berkas berisi baris `instruksi | angka`
  (atau `instruksi | angka | harapan` dengan `--expect`) tanpa redirect stdin — paritas input
  berkas untuk batch setelah `rb1 ask --from-file` (P2) dan `rb1 vault ask --from-file` (P13).
- **Kompatibel penuh**: `--expect`, `--allow-beda N`, `--csv`, `--csv --out`, `--decimals`,
  `--round`, `--fuzzy`, `--synonyms` bekerja sama; stdin diabaikan saat `--from-file`; flag
  terakhir menang; berkas kosong → tanpa output exit 0 (audit `total=0 cocok=0 beda=0`).
- **Kontrak jelas**: `--from-file` + `--expect-file` ditolak (`Cannot combine --from-file with
  --expect-file`); `Missing from-file path`; `Cannot open from-file: <path>`.

### Status usulan sebelumnya

- P15 **diwujudkan (v0.70.0)**: `rb1 batch … --from-file <path>` + `tests/accept/T116.sh`
  (12 kelompok skenario).
- P1–P4, P6–P14 selesai (v0.56.0–v0.69.0).

### Usulan (kandidat siklus 15)

| # | Usulan | Nilai |
|---|---|---|
| P16 | B2 gelombang 13: indikator World Bank ke-16 + benchmark lintas sumber v13 (17 sumber) | Bukti B2 lebih luas |
| P17 | `rb1 vault record --from-file <path>` (fakta batch dari berkas) | Paritas input berkas untuk vault record |

**Pilihan siklus berikutnya: P16** (B2 gelombang 13 — indikator World Bank ke-16, benchmark lintas sumber v13) kecuali owner memutuskan lain.

## Siklus 15 — 2026-12-31 (v0.71.0, B2 gelombang 13 / INSIGHTS P16: benchmark lintas sumber v13 — inflasi World Bank)

### Sumber nyata

1. **World Bank — Inflation, consumer prices (annual %), indikator `FP.CPI.TOTL.ZG`**
   (https://data.worldbank.org/indicator/FP.CPI.TOTL.ZG). Halaman indikator mencantumkan
   sumber *International Financial Statistics database, International Monetary Fund (IMF)*
   dengan lisensi CC BY-4.0; nilai 2019–2023 untuk 10 negara diambil lewat API
   (`lastupdated` 2026-12-16) dan disimpan di `data/worldbank_inflation_2019_2023.txt`
   (1 desimal, termasuk deflasi Jepang 2021 = -0,2 dan nol).
2. **World Bank Indicators API documentation**
   (https://datahelpdesk.worldbank.org/knowledgebase/articles/889392-about-the-indicators-api-documentation).
   API indikator resmi (metadata `lastupdated`, format JSON) yang dipakai untuk mengambil
   seri inflasi secara deterministik dan bisa direproduksi.

### Kebutuhan pengguna

- **Hitung ulang inflasi resmi lintas negara**: 110 tugas per dataset (7 agregat + DIFF,
  PERCENT, MODE, RANK 2023) dengan fixed-point 1 desimal — termasuk nilai negatif (deflasi)
  dan nol tanpa pembulatan ke integer.
- **Bukti B2 lebih luas**: indikator makroekonomi berbeda menambah keragaman sumber nyata
  menjadi 17 sumber dan 1767 tugas lintas sumber.
- **Audit & reproduksi**: dataset disimpan apa adanya dengan header indikator + URL + tanggal
  `lastupdated`; ekspektasi dihitung terpisah dengan awk (skala 10).

### Status usulan sebelumnya

- P16 **diwujudkan (v0.71.0)**: dataset `data/worldbank_inflation_2019_2023.txt` (50 baris,
  10 negara × 5 tahun, 1 desimal) + `scripts/benchmark_worldbank_inflation_tasks.sh`
  (110/110) + `scripts/benchmark_rb2_crosssource_v13.sh` (17 sumber, 1767/1767) +
  `tests/accept/T117.sh`.
- P1–P4, P6–P15 selesai (v0.56.0–v0.70.0).

### Usulan (kandidat siklus 16)

| # | Usulan | Nilai |
|---|---|---|
| P17 | `rb1 vault record --from-file <path>` (fakta batch dari berkas) | Paritas input berkas untuk vault record |
| P18 | B2 gelombang 14: indikator World Bank ke-17 + benchmark lintas sumber v14 (18 sumber) | Bukti B2 lebih luas |

**Pilihan siklus berikutnya: P17** (`rb1 vault record --from-file <path>`) kecuali owner memutuskan lain.

## Siklus 16 — 2026-12-31 (v0.72.0, INSIGHTS P17: `rb1 vault record --from-file <path>`)

### Sumber nyata

1. **PostgreSQL documentation — psql `-f filename, --file=filename`**
   (https://www.postgresql.org/docs/current/app-psql.html). "Read commands from the file
   filename, rather than standard input. ... When either -c or -f is specified, psql does not
   read commands from standard input; instead it terminates after processing all the -c and -f
   options in sequence." Pola yang sama dengan `vault record --from-file`: fakta dibaca dari
   berkas dan stdin tidak disentuh.
2. **SQLite CLI documentation — `.read FILE`** (https://sqlite.org/cli.html). "Read input from
   FILE or command output" — perintah batch SQL dari berkas sebagai alternatif input
   interaktif, sejalan dengan `vault record --from-file` sebagai alternatif `--batch` stdin.

### Kebutuhan pengguna

- **Rekam fakta vault dari berkas**: menjalankan `rb1 vault record` atas berkas berisi baris
  `instruksi | angka` tanpa redirect stdin — paritas input berkas untuk vault record setelah
  `rb1 ask --from-file` (P2), `rb1 vault ask --from-file` (P13), dan `rb1 batch --from-file`
  (P15).
- **Kompatibel penuh**: komentar `#` dan baris kosong dilewati, CRLF didukung, validasi
  atomik tetap (satu baris invalid/instruksi asing → seluruh batch ditolak tanpa menulis
  berkas), keluaran teks `RECORDED … APPENDED=0|1` dan JSONL sama dengan `--batch`, berkas
  kosong → tanpa output exit 0, idempoten.
- **Kontrak jelas**: `--from-file` + `--batch` ditolak dua arah (`Cannot combine --batch with
  --from-file`); `Missing from-file path`; `Cannot open from-file: <path>`.

### Status usulan sebelumnya

- P17 **diwujudkan (v0.72.0)**: `rb1 vault record … --from-file <path>` +
  `tests/accept/T118.sh` (13 kelompok skenario).
- P1–P4, P6–P16 selesai (v0.56.0–v0.71.0).

### Usulan (kandidat siklus 17)

| # | Usulan | Nilai |
|---|---|---|
| P18 | B2 gelombang 14: indikator World Bank ke-17 + benchmark lintas sumber v14 (18 sumber) | Bukti B2 lebih luas |
| P19 | Laporan validasi akhir bulan + dossier kesiapan RB1/RB2 (RB1_READINESS_V3) dengan bukti terkini | Bahan keputusan owner |

**Pilihan siklus berikutnya: P18** (B2 gelombang 14 — indikator World Bank ke-17, benchmark lintas sumber v14) kecuali owner memutuskan lain.

## Siklus 17 — 2026-12-31 (v0.73.0, INSIGHTS P18: B2 gelombang 14 — indikator World Bank ke-17 `SH.XPD.CHEX.GD.ZS`)

### Sumber nyata

1. **World Bank API — metadata indikator `SH.XPD.CHEX.GD.ZS`**
   (https://api.worldbank.org/v2/indicator/SH.XPD.CHEX.GD.ZS?format=json). Nama resmi
   "Current health expenditure (% of GDP)"; `sourceNote`: "Level of current health
   expenditure expressed as a percentage of GDP. Estimates of current health expenditures
   include healthcare goods and services consumed during each year. This indicator does not
   include capital health expenditures such as buildings, machinery, IT and stocks of
   vaccines for emergency or outbreaks."; `sourceOrganization`: "Global Health Expenditure
   Database, updated December 12th, 2025, World Health Organization (WHO), uri:
   https://apps.who.int/nha/database"; topik Health. Respons data 2019–2023 untuk 10 negara
   (IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA) lengkap 50/50 nilai, `lastupdated` 2026-12-16.
2. **WHO — Global Health Expenditure Database** (https://apps.who.int/nha/database). Halaman
   resmi berjudul "Global Health Expenditure Database" — basis data belanja kesehatan WHO
   yang menjadi sumber indikator `SH.XPD.CHEX.GD.ZS`; menyediakan data belanja kesehatan
   lintas negara untuk perbandingan kebijakan dan riset pasar.

### Kebutuhan pengguna

- **Bukti B2 lebih luas di domain kesehatan**: analis kebijakan, peneliti pasar, dan jurnalis
  data membandingkan porsi belanja kesehatan terhadap PDB antar negara dan antar tahun;
  indikator ini melengkapi 16 indikator World Bank sebelumnya (populasi, PDB, urban/rural,
  harapan hidup, ketenagakerjaan, internet, CO2, listrik, hutan, inflasi).
- **Rentang nilai berbeda**: nilai positif 1 desimal (2.7–18.5) menguji parsing fixed-point
  dan pembulatan pada rentang yang tidak memuat negatif/nol seperti inflasi, sehingga
  membuktikan generalisasi masukan desimal pada domain baru.
- **Benchmark deterministik**: 110 tugas per indikator (7 agregat + DIFF/PERCENT/MODE/RANK)
  dengan ekspektasi awk terpisah, lalu diagregasi lintas sumber v14 (18 sumber, 1877/1877).

### Status usulan sebelumnya

- P18 **diwujudkan (v0.73.0)**: dataset `data/worldbank_health_2019_2023.txt` (50 baris,
  10 negara × 5 tahun, 1 desimal) + `scripts/benchmark_worldbank_health_tasks.sh` (110/110)
  + `scripts/benchmark_rb2_crosssource_v14.sh` (18 sumber, 1877/1877) + `tests/accept/T119.sh`.
- P1–P4, P6–P17 selesai (v0.56.0–v0.72.0).

### Usulan (kandidat siklus 18)

| # | Usulan | Nilai |
|---|---|---|
| P19 | Laporan validasi akhir bulan + dossier kesiapan RB1/RB2 (RB1_READINESS_V3) dengan bukti terkini | Bahan keputusan owner |
| P20 | B2 gelombang 15: indikator World Bank ke-18 + benchmark lintas sumber v15 (19 sumber) | Bukti B2 lebih luas |

**Pilihan siklus berikutnya: P19** (validasi akhir bulan + dossier kesiapan RB1/RB2) kecuali owner memutuskan lain.

## Siklus 18 — 2026-12-31 (v0.74.0, INSIGHTS P19: validasi akhir bulan + dossier kesiapan RB1/RB2)

### Sumber nyata

1. **SLSA v1.0 specification** (https://slsa.dev/spec/v1.0/). Spesifikasi supply-chain levels
   untuk artefak perangkat lunak: menekankan provenance build, integritas artefak, dan bukti
   yang dapat diverifikasi ulang — sejalan dengan dossier kesiapan yang merangkum checksum
   rilis, audit validasi, dan smoke test arsip sebagai bukti yang dapat direproduksi.
2. **NIST SP 800-218 — Secure Software Development Framework (SSDF) Version 1.1**
   (https://csrc.nist.gov/pubs/sp/800/218/final). Rekomendasi mitigasi risiko kerentanan
   perangkat lunak melalui praktik pengembangan aman dan kriteria rilis yang terdokumentasi —
   sejalan dengan dossier kesiapan yang memisahkan klaim yang didukung bukti, keterbatasan,
   dan hal yang tidak diklaim sebelum keputusan clear.

### Kebutuhan pengguna

- **Bahan keputusan owner**: sebelum menutup tahap RB1/RB2 dan membuka seri Red Bean 2, owner
  membutuhkan satu dokumen ringkas berisi bukti terkini yang dapat diulang (tes, benchmark,
  audit, checksum, rilis biner, verifikasi silang) tanpa harus membaca seluruh ledger.
- **Pemisahan klaim vs bukti**: dossier v3 mencantumkan angka dari skrip (bukan manual), hal
  yang terbatas/bersyarat, hal yang tidak diklaim, kesenjangan tersisa (termasuk OPE-9 low
  historis), dan rekomendasi yang tetap menyerahkan keputusan clear kepada owner.
- **Perubahan sejak v2**: ringkasan v0.48.0 → v0.73.0 (INSIGHTS P1–P18, 8 → 18 sumber benchmark,
  73 rilis terchecksum, LTC gate/CI, CSTLR-CPM Sprint 0 sebagai repo paralel).

### Status usulan sebelumnya

- P19 **diwujudkan (v0.74.0)**: `reports/RB1_READINESS_V3.md` + `docs/INSIGHTS.md` siklus 18.
- P1–P4, P6–P18 selesai (v0.56.0–v0.73.0).

### Usulan (kandidat siklus 19)

| # | Usulan | Nilai |
|---|---|---|
| P20 | B2 gelombang 15: indikator World Bank ke-18 + benchmark lintas sumber v15 (19 sumber) | Bukti B2 lebih luas |
| P21 | Tindak lanjut OPE-9 (arsip historis v0.1.0) + laporan validasi berkala | Kebersihan arsip rilis |

**Pilihan siklus berikutnya: P20** (B2 gelombang 15 — indikator World Bank ke-18, benchmark lintas sumber v15) kecuali owner memutuskan lain.

## Siklus 19 — 2026-12-31 (v0.75.0, INSIGHTS P20: B2 gelombang 15 — indikator World Bank ke-18 `NY.GDP.MKTP.KD.ZG`)

### Sumber nyata

1. **World Bank API — metadata indikator `NY.GDP.MKTP.KD.ZG`**
   (https://api.worldbank.org/v2/indicator/NY.GDP.MKTP.KD.ZG?format=json). Nama resmi
   "GDP growth (annual %)"; `sourceNote`: "Gross domestic product is the total income earned
   through the production of goods and services in an economic territory during an accounting
   period. It can be measured in three different ways: using either the expenditure approach,
   the income approach, or the production approach. This indicator denotes the percentage
   change over each previous year of the constant price (base year 2015) series in U.S.
   dollars."; `sourceOrganization`: "Country official statistics, National Statistical
   Organizations and/or Central Banks; National Accounts data files, Organisation for Economic
   Co-operation and Development (OECD); Staff estimates, World Bank (WB)". Respons data
   2019–2023 untuk 10 negara (IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA) lengkap 50/50 nilai,
   `lastupdated` 2026-12-16, 11 nilai negatif.
2. **World Bank — WDI Economy** (https://datatopics.worldbank.org/world-development-indicators/themes/economy.html).
   Halaman resmi tema Economy World Development Indicators (judul "WDI - Economy") yang memuat
   indikator pertumbuhan PDB dan akun nasional; menjadi rujukan konteks indikator
   `NY.GDP.MKTP.KD.ZG`.

### Kebutuhan pengguna

- **Bukti B2 di domain makroekonomi**: analis kebijakan dan riset pasar membandingkan laju
  pertumbuhan PDB antar negara dan antar tahun (termasuk kontraksi 2020); melengkapi 17
  indikator World Bank sebelumnya (populasi, PDB per kapita, urban/rural, harapan hidup,
  ketenagakerjaan, internet, CO2, listrik, hutan, inflasi, belanja kesehatan).
- **Nilai negatif**: 11 baris negatif (mis. Germany -1.0 pada 2023, Japan -0.3 pada 2019)
  menguji SUM/DIFF/PERCENT/MODE/RANK dengan tanda negatif; `round_div` awk diperbaiki agar
  pembulatan PERCENT simetris untuk pembilang/pembagi negatif (Germany -91.0, Japan -233.0).
- **Benchmark deterministik**: 110 tugas per indikator (7 agregat + DIFF/PERCENT/MODE/RANK)
  dengan ekspektasi awk terpisah, lalu diagregasi lintas sumber v15 (19 sumber, 1987/1987).

### Status usulan sebelumnya

- P20 **diwujudkan (v0.75.0)**: dataset `data/worldbank_gdp_growth_2019_2023.txt` (50 baris,
  10 negara × 5 tahun, 1 desimal, 11 negatif) + `scripts/benchmark_worldbank_gdp_growth_tasks.sh`
  (110/110) + `scripts/benchmark_rb2_crosssource_v15.sh` (19 sumber, 1987/1987) +
  `tests/accept/T120.sh`.
- P1–P4, P6–P19 selesai (v0.56.0–v0.74.0).

### Usulan (kandidat siklus 20)

| # | Usulan | Nilai |
|---|---|---|
| P21 | Tindak lanjut OPE-9 (arsip historis v0.1.0) + laporan validasi berkala | Kebersihan arsip rilis |
| P22 | B2 gelombang 16: indikator World Bank ke-19 + benchmark lintas sumber v16 (20 sumber) | Bukti B2 lebih luas |

**Pilihan siklus berikutnya: P21** (tindak lanjut OPE-9 + laporan validasi berkala) kecuali owner memutuskan lain.

## Siklus 20 — 2026-12-31 (v0.76.0, INSIGHTS P21: perbaikan OPE-10 + OPE-9 + laporan validasi berkala)

### Sumber nyata

1. **GitHub Docs — About releases**
   (https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases).
   Dokumentasi resmi GitHub tentang rilis: rilis mengemas riwayat versi beserta aset yang
   diunggah (selain arsip source otomatis), sehingga integritas aset rilis — nama berkas,
   isi, dan checksum — menjadi bagian dari kontrak rilis. Menjadi dasar perbaikan OPE-9
   (aset v0.1.0 harus cocok dengan tag) dan OPE-10 (stabilitas verifikasi rilis).
2. **GNU Coreutils manual — sha2 utilities**
   (https://www.gnu.org/software/coreutils/manual/html_node/sha2-utilities.html). Manual
   resmi `sha256sum`: menghitung dan memverifikasi checksum SHA-2, termasuk mode `-c` untuk
   memeriksa daftar checksum. Menjadi dasar verifikasi `sha256sum -c SHA256SUMS` 5/5 OK
   pada aset v0.1.0 yang diselaraskan dan 7/7 OK pada rilis berjalan.

### Kebutuhan pengguna

- **Arsip rilis yang dapat diverifikasi ulang**: pengguna/verifikator yang mengunduh rilis
  historis v0.1.0 harus mendapat aset yang cocok dengan tag dan lolos `sha256sum -c`; OPE-9
  menutup ketidaksesuaian README/model card/SHA256SUMS lama.
- **Verifikasi rilis yang bebas flake**: flake `echo | grep -q` dengan `pipefail` (OPE-10)
  membuat `verify.sh` bisa gagal acak saat beban tinggi; 242 baris di 47 berkas tes kini
  memakai here-string.
- **Bukti berkala yang ringkas**: `reports/RB1_PERIODIC_VALIDATION_2026_12_31.md` merangkum
  bukti terverifikasi v0.75.0 dan status temuan sebagai pelengkap dossier kesiapan.

### Status usulan sebelumnya

- P21 **diwujudkan (v0.76.0)**: OPE-10 (PR #218, 242 baris here-string di 47 berkas), OPE-9
  (aset v0.1.0 selaras tag, `sha256sum -c` 5/5 OK), `reports/RB1_PERIODIC_VALIDATION_2026_12_31.md`.
- P1–P4, P6–P20 selesai (v0.56.0–v0.75.0).

### Usulan (kandidat siklus 21)

| # | Usulan | Nilai |
|---|---|---|
| P22 | B2 gelombang 16: indikator World Bank ke-19 + benchmark lintas sumber v16 (20 sumber) | Bukti B2 lebih luas |
| P23 | Sprint 1 CSTLR-CPM: evaluator Datalog semi-naive + negasi terstratifikasi di repo cstlr-cpm | Jalur arsitektur deterministik baru |

**Pilihan siklus berikutnya: P22** (B2 gelombang 16 — indikator World Bank ke-19, benchmark lintas sumber v16) kecuali owner memutuskan lain.

## Siklus 21 — 2026-12-31 (v0.77.0, INSIGHTS P22: indikator World Bank ke-19 — langganan seluler)

### Sumber nyata

1. **ITU — Measuring digital development: Facts and Figures 2026**
   (https://www.itu.int/en/ITU-D/Statistics/Pages/facts/default.aspx). Halaman resmi ITU
   (HTTP 200): "an estimated 6.3 billion people, or 76 per cent of the world's population,
   are using the Internet in 2026" dan "2 billion people remain offline"; juga "In most
   countries, mobile phone ownership is higher than Internet use." Menunjukkan kepemilikan
   perangkat seluler dan penggunaan internet adalah dua ukuran berbeda yang saling melengkapi.
2. **World Bank API — metadata indikator `IT.CEL.SETS.P2`**
   (https://api.worldbank.org/v2/indicator/IT.CEL.SETS.P2?format=json). Respons API (HTTP 200):
   nama "Mobile cellular subscriptions (per 100 people)", sumber "World Development Indicators",
   organisasi sumber "World Telecommunication/ICT Indicators Database, International
   Telecommunication Union (ITU)"; catatan sumber menjelaskan cakupan langganan pascabayar dan
   akun prabayar aktif (dipakai dalam 3 bulan terakhir) serta pengecualian kartu data/modem USB.
3. **World Bank — World Development Indicators (WDI)**
   (https://datatopics.worldbank.org/world-development-indicators/). Halaman resmi WDI
   (HTTP 200): "The database contains 1,400 time series indicators for 217 economies and more
   than 40 country groups, with data for many indicators going back more than 50 years."

### Kebutuhan pengguna

- **Membandingkan akses perangkat vs adopsi internet**: dataset pengguna internet
  (`IT.NET.USER.ZS`) sudah ada; indikator langganan seluler per 100 penduduk menambah sisi
  kepemilikan/akses perangkat (ITU: kepemilikan ponsel sering lebih tinggi daripada penggunaan
  internet) sehingga pengguna bisa menjalankan benchmark deterministik pada dua indikator
  konektivitas berdampingan.
- **Angka di atas 100 per 100 penduduk (multi-SIM)**: 50 nilai 80,6–178,4 (1 desimal) menguji
  aritmetika fixed-point dan pembulatan ROUND_HALF_UP tanpa overflow maupun asumsi nilai ≤100;
  PERCENT dan RANK lintas 10 negara tetap deterministik.
- **Integrasi tanpa regresi**: benchmark lintas sumber v16 (20 sumber, 2097/2097) dan T121
  memastikan dataset baru tidak menurunkan 19 sumber lama; audit validasi v16 memeriksa
  checksum 76 rilis dan 16 path OpenAPI.

### Status usulan sebelumnya

- P22 **diwujudkan (v0.77.0)**: `data/worldbank_mobile_2019_2023.txt` (indikator
  `IT.CEL.SETS.P2`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_mobile_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v16.sh` (20 sumber, 2097/2097) + `tests/accept/T121.sh`.
- P1–P4, P6–P21 selesai (v0.56.0–v0.76.0).

### Usulan (kandidat siklus 22)

| # | Usulan | Nilai |
|---|---|---|
| P23 | Sprint 1 CSTLR-CPM: evaluator Datalog semi-naive + negasi terstratifikasi di repo cstlr-cpm | Jalur arsitektur deterministik baru |
| P24 | B2 gelombang 17: indikator World Bank ke-20 (konektivitas/air/sanitasi) + benchmark lintas sumber v17 (21 sumber) | Bukti B2 lebih luas |
| P25 | Ketahanan `verify.sh`: TMPDIR otomatis ke `/data` bila `/tmp` hampir penuh | Verifikasi bebas timeout |

**Pilihan siklus berikutnya: P23** (Sprint 1 CSTLR-CPM — Datalog semi-naive + negasi terstratifikasi) kecuali owner memutuskan lain.

## Siklus 22 — 2026-12-31 (v0.78.0, INSIGHTS P24: indikator World Bank ke-20 — penggunaan energi)

### Sumber nyata

1. **IEA — Energy Statistics Data Browser**
   (https://www.iea.org/data-and-statistics/data-tools/energy-statistics-data-browser). Halaman
   resmi IEA (HTTP 200): "The most extensive selection of IEA statistics with charts and tables
   on 16 energy topics for over 170 countries and regions" (last updated 28 Sep 2026, lisensi
   CC BY 4.0). Menegaskan cakupan data energi IEA yang menjadi sumber indikator World Bank
   `EG.USE.PCAP.KG.OE`.
2. **IEA — World Energy Outlook 2026**
   (https://www.iea.org/reports/world-energy-outlook-2026). Halaman resmi WEO-2026 (HTTP 200,
   terbit 19 November 2026, lisensi CC BY 4.0): "draws on the latest energy data across all
   fuels and technologies, together with detailed modelling and analysis, to provide insights
   into potential pathways for the energy sector at a moment of extraordinary uncertainty."
3. **World Bank API — metadata indikator `EG.USE.PCAP.KG.OE`**
   (https://api.worldbank.org/v2/indicator/EG.USE.PCAP.KG.OE?format=json). Respons API
   (HTTP 200): nama "Energy use (kg of oil equivalent per capita)", sumber "World Development
   Indicators", organisasi sumber "IEA Energy Statistics Data Browser, International Energy
   Agency (IEA), uri: https://www.iea.org/data-and-statistics/data-tools/energy-statistics-data-browser,
   publisher: International Energy Agency (IEA), date accessed: 2025-03-25"; catatan sumber:
   "Energy use refers to use of primary energy before transformation to other end-use fuels,
   which is equal to indigenous production plus imports and stock changes, minus exports and
   fuels supplied to ships and aircraft engaged in international transport."

### Kebutuhan pengguna

- **Melengkapi sisi energi bersama emisi CO2 dan akses listrik**: dataset CO2 per kapita
  (`EN.GHG.CO2.PC.CE.AR5`) dan akses listrik (`EG.ELC.ACCS.ZS`) sudah ada; penggunaan energi
  per kapita menambah ukuran intensitas energi primer per orang (320,9–6700,9 kg setara minyak)
  sehingga pengguna dapat membandingkan konsumsi energi, akses, dan emisi secara deterministik.
- **Rentang nilai besar tetap fixed-point**: 50 nilai 320,9–6700,9 (1 desimal) menguji
  aritmetika skala 10 dan pembulatan ROUND_HALF_UP pada angka ribuan; SUM/MEAN/PERCENT/RANK
  lintas 10 negara lulus 110/110 tanpa overflow maupun pembulatan biner.
- **Integrasi tanpa regresi**: benchmark lintas sumber v17 (21 sumber, 2207/2207) dan T122
  memastikan dataset baru tidak menurunkan 20 sumber lama; audit validasi v17 memeriksa
  checksum 78 rilis dan 16 path OpenAPI.

### Status usulan sebelumnya

- P24 **diwujudkan (v0.78.0)**: `data/worldbank_energy_use_2019_2023.txt` (indikator
  `EG.USE.PCAP.KG.OE`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_energy_use_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v17.sh` (21 sumber, 2207/2207) + `tests/accept/T122.sh`.
- P23 **diwujudkan (CSTLR-CPM v0.2.0)**: Datalog semi-naive + negasi terstratifikasi, aturan
  TLR→KG, jembatan JSONL rb1/rb3, rilis biner Linux/Windows.
- P1–P4, P6–P22 selesai (v0.56.0–v0.77.0).

### Usulan (kandidat siklus 23)

| # | Usulan | Nilai |
|---|---|---|
| P25 | Ketahanan `verify.sh`: TMPDIR otomatis ke `/data` bila `/tmp` hampir penuh | Verifikasi bebas timeout |
| P26 | B2 gelombang 18: indikator World Bank ke-21 (broadband tetap `IT.NET.BBND.P2` atau fertilitas `SP.DYN.TFRT.IN`) + lintas sumber v18 (22 sumber) | Bukti B2 lebih luas |
| P27 | Sprint 2 CSTLR-CPM: CSP Z3/OR-Tools + CPM CFG/sintesis AV | Jalur arsitektur deterministik baru |

**Pilihan siklus berikutnya: P25** (ketahanan `verify.sh` — TMPDIR otomatis) kecuali owner memutuskan lain.

## Siklus 23 — 2027-01-01 (v0.79.0, INSIGHTS P25: ketahanan `verify.sh` — TMPDIR otomatis)

### Sumber nyata

1. **GNU Coreutils — `mktemp`: Create temporary file or directory**
   (https://www.gnu.org/software/coreutils/manual/html_node/mktemp-invocation.html). Manual
   resmi (HTTP 200): "`mktemp` manages the creation of temporary files and directories." dan
   "Safely create a temporary file or directory based on template, and print its name."
   Contoh resmi memakai `TMPDIR`: `dir=$(mktemp -p "${TMPDIR:-.}" -d dir-XXXX) || exit 1`.
   Menegaskan `TMPDIR` sebagai lokasi pilihan berkas sementara skrip.
2. **Linux kernel — Tmpfs**
   (https://www.kernel.org/doc/html/latest/filesystems/tmpfs.html). Dokumentasi resmi
   (HTTP 200): "Tmpfs is a file system which keeps all of its files in virtual memory." dan
   "Everything in tmpfs is temporary in the sense that no files will be created on your hard
   drive. If you unmount a tmpfs instance, everything stored therein is lost." Halaman tmpfs
   juga tampil sebagai "Shmem" di `/proc/meminfo` dan "Shared" di `free(1)` — menjelaskan
   mengapa `/tmp` pada device (tmpfs 2 GB) cepat penuh saat verifikasi besar.
3. **Python — `tempfile`: Generate temporary files and directories**
   (https://docs.python.org/3/library/tempfile.html). Dokumentasi resmi (HTTP 200): "This
   module creates temporary files and directories. It works on all supported platforms." dan
   "All the user-callable functions and constructors take additional arguments which allow
   direct control over the location and name of temporary files and directories."
4. **POSIX.1-2024 — Environment Variables**
   (https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap08.html). Spesifikasi
   (HTTP 200): `TMPDIR` tercantum dalam tabel variabel lingkungan standar (bersama `FC`,
   `LFLAGS`, `OPTARG`); "The value of an environment variable is an arbitrary sequence of
   bytes, except for the null byte."

### Kebutuhan pengguna

- **Verifikasi tidak boleh gagal karena `/tmp` sempit**: device memakai tmpfs `/tmp` 2 GB
  (bebas ~220–350 MB saat sesi sibuk, 83%); `verify.sh` penuh butuh ruang sementara besar untuk
  107+ tes penerimaan. Sebelumnya verifikasi timeout 2400 dtk di tengah T119 karena `/tmp` 86%
  (v0.76.0) dan harus dijalankan manual dengan `TMPDIR=/data/...`.
- **Otomatis, aman, tanpa mengubah perilaku CI**: bila `TMPDIR` kosong dan `/tmp` bebas < 1 GiB,
  `verify.sh` memilih `.rb1-verify-tmp` di direktori induk repo (disk kerja yang sama dengan
  build) dan menghapusnya lewat trap EXIT; bila `TMPDIR` sudah diset atau `/tmp` lega (≥ 1 GiB,
  seperti runner CI), perilaku lama dipertahankan.
- **Transparan di log**: baris `TMPDIR=... (bebas /tmp N KB < 1048576 KB)` memudahkan audit
  mengapa lokasi sementara berpindah.

### Status usulan sebelumnya

- P25 **diwujudkan (v0.79.0)**: `scripts/verify.sh` hardening TMPDIR otomatis (PR #230, commit
  111d360).
- P24 **diwujudkan (v0.78.0)**: dataset `EG.USE.PCAP.KG.OE` + benchmark 110/110 + lintas sumber
  v17 2207/2207 + T122.
- P23 **diwujudkan (CSTLR-CPM v0.2.0)**: Datalog + TLR→KG + jembatan JSONL + rilis biner.
- P1–P4, P6–P22 selesai (v0.56.0–v0.77.0).

### Usulan (kandidat siklus 24)

| # | Usulan | Nilai |
|---|---|---|
| P26 | B2 gelombang 18: indikator World Bank ke-21 (broadband tetap `IT.NET.BBND.P2` atau fertilitas `SP.DYN.TFRT.IN`) + lintas sumber v18 (22 sumber) | Bukti B2 lebih luas |
| P27 | Sprint 2 CSTLR-CPM: CSP Z3/OR-Tools + CPM CFG/sintesis AV | Jalur arsitektur deterministik baru |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) untuk audit lintas rilis | Observabilitas verifikasi |

**Pilihan siklus berikutnya: P26** (B2 gelombang 18) kecuali owner memutuskan lain.

## Siklus 24 — 2027-01-01 (v0.80.0, INSIGHTS P26: B2 gelombang 18 — tingkat fertilitas `SP.DYN.TFRT.IN`)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.DYN.TFRT.IN`**
   (https://api.worldbank.org/v2/indicator/SP.DYN.TFRT.IN?format=json). Respons API (HTTP 200):
   nama "Fertility rate, total (births per woman)"; catatan sumber: "Total fertility rate
   represents the number of children that would be born to a woman if she were to live to the
   end of her childbearing years and bear children in accordance with age-specific fertility
   rates of the specified year."; organisasi sumber: "World Population Prospects, United Nations
   (UN), publisher: UN Population Division; Statistical databases and publications from national
   statistical offices, National Statistical Offices (NSOs); Demographic Statistics, Eurostat
   (ESTAT)"; topik "Health" dan "Gender".
2. **UN DESA Population Division — World Population Prospects 2024**
   (https://population.un.org/wpp/). Halaman resmi (HTTP 200): "The 2024 Revision of World
   Population Prospects is the twenty-eighth edition of official United Nations population
   estimates and projections that have been prepared by the Population Division of the
   Department of Economic and Social Affairs of the United Nations Secretariat." dan "It
   presents population estimates from 1950 to the present for 237 countries or areas,
   underpinned by analyses of historical demographic trends."; disusun dari "1,910 national
   population censuses conducted between 1950 and 2023, as well as information from vital
   registration systems and from 3,189 nationally representative sample surveys", dengan
   proyeksi sampai tahun 2100.
3. **World Bank Data — Fertility rate, total (births per woman)**
   (https://data.worldbank.org/indicator/SP.DYN.TFRT.IN). Halaman indikator (HTTP 200): sumber
   "World Population Prospects, United Nations (UN), publisher: UN Population Division;
   Statistical databases and publications from national statistical offices, National
   Statistical Offices (NSOs); Demographic Statistics, Eurostat (ESTAT)", lisensi CC BY-4.0,
   rentang data 1960–2024; indikator terkait: birth rate crude, mortality rate infant,
   contraceptive prevalence.
4. **UNFPA — World Population Dashboard**
   (https://www.unfpa.org/data/world-population-dashboard). Halaman resmi (HTTP 200): "The
   World Population Dashboard showcases global population data, including fertility rate,
   gender parity in school enrolment, information on sexual and reproductive health, and much
   more." dan "The numbers here come from UNFPA and fellow UN agencies, and are updated
   annually."

### Kebutuhan pengguna

- **Melengkapi profil demografi**: populasi, urban/rural, dan harapan hidup sudah ada; tingkat
  fertilitas (1,0–4,9 kelahiran per perempuan) menambah ukuran demografi utama yang dapat
  dibandingkan deterministik lintas 10 negara 2019–2023.
- **Pembulatan 1 desimal di batas .x5**: 50 nilai 1,0–4,9 (ROUND_HALF_UP) termasuk kasus batas
  (Amerika Serikat 1,6415→1,6 dan 1,6565→1,7; Jerman 1,455→1,5; China 0,999→1,0) tanpa nol
  sehingga PERCENT aman (mis. Japan 1,2/1,4 → 86,0; China 1,0/1,5 → 67,0).
- **Kandidat broadband ditolak untuk 1 desimal**: `IT.NET.BBND.P2` lengkap 50 baris, tetapi
  Nigeria 2019–2022 dibulatkan 0,0 → PERCENT membagi nol; perlu varian 2 desimal (kandidat P29).
- **Integrasi tanpa regresi**: lintas sumber v18 (22 sumber, 2317/2317) dan T123 memastikan 21
  sumber lama tetap lulus; audit v18 memeriksa checksum 79 rilis dan 16 path OpenAPI; OPE-12
  menutup sisa flake SIGPIPE `| grep -q` di T109 dan 9 baris `--help`.

### Status usulan sebelumnya

- P26 **diwujudkan (v0.80.0)**: `data/worldbank_fertility_2019_2023.txt` (indikator
  `SP.DYN.TFRT.IN`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_fertility_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v18.sh` (22 sumber, 2317/2317) + `tests/accept/T123.sh` +
  OPE-12 (here-string T109/T102–T118).
- P25 **diwujudkan (v0.79.0)**: hardening `verify.sh` TMPDIR otomatis + OPE-11 (TMPDIR setelah
  flock).
- P24 **diwujudkan (v0.78.0)**, P23 **diwujudkan (CSTLR-CPM v0.2.0)**; P1–P4, P6–P22 selesai
  (v0.56.0–v0.77.0).

### Usulan (kandidat siklus 25)

| # | Usulan | Nilai |
|---|---|---|
| P27 | Sprint 2 CSTLR-CPM: CSP Z3/OR-Tools + CPM CFG/sintesis AV | Jalur arsitektur deterministik baru |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) untuk audit lintas rilis | Observabilitas verifikasi |
| P29 | B2 gelombang 19: broadband tetap `IT.NET.BBND.P2` dengan varian 2 desimal (`--decimals 2`) + lintas sumber v19 (23 sumber) | Melengkapi indikator digital |

**Pilihan siklus berikutnya: P27** (Sprint 2 CSTLR-CPM) kecuali owner memutuskan lain.

## Siklus 25 — 2027-01-01 (v0.81.0, INSIGHTS P29: B2 gelombang 19 — broadband tetap `IT.NET.BBND.P2` 2 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `IT.NET.BBND.P2`**
   (https://api.worldbank.org/v2/indicator/IT.NET.BBND.P2?format=json). Respons API (HTTP 200):
   nama "Fixed broadband subscriptions (per 100 people)"; catatan sumber: "Fixed broadband
   subscriptions refers to fixed subscriptions to high-speed access to the public Internet (a
   TCP/IP connection), at downstream speeds equal to, or greater than, 256 kbit/s. This
   includes cable modem, DSL, fiber-to-the-home/building, other fixed (wired)-broadband
   subscriptions, satellite broadband and terrestrial fixed wireless broadband. This total is
   measured irrespective of the method of payment. It excludes subscriptions that have access
   to data communications (including the Internet) via mobile-cellular networks. It should
   include fixed WiMAX and any other fixed wireless technologies. It includes both residential
   subscriptions and subscriptions for organizations."; organisasi sumber: "World
   Telecommunication/ICT Indicators Database, International Telecommunication Union (ITU)";
   topik "Infrastructure".
2. **World Bank Data — Fixed broadband subscriptions (per 100 people)**
   (https://data.worldbank.org/indicator/IT.NET.BBND.P2). Halaman indikator (HTTP 200): sumber
   "World Telecommunication/ICT Indicators Database, International Telecommunication Union
   (ITU)", lisensi CC BY-4.0, label 2006–2024; contoh nilai terbaru: Albania 26,45 (2025),
   Andorra 53,25 (2025), Angola 0,38 (2025), Argentina 28,33 (2025).
3. **ITU — Measuring digital development: Facts and Figures 2024**
   (https://www.itu.int/itu-d/reports/statistics/facts-figures-2024/). Halaman resmi (HTTP 200):
   "ITU's Measuring digital development: Facts and Figures 2024 offers a snapshot of the most
   important ICT indicators, including estimates for the current year. This year's edition
   shows that Internet use continues to grow, but universality remains elusive, especially in
   low-income regions. Furthermore, there is a lack of progress in bridging the urban-rural
   divide, except in the lowest income group."; laporan "tracks global connectivity with
   estimates of key indicators, including those related to Internet use, infrastructure,
   affordability, Internet traffic, gender, and location."
4. **ITU DataHub** (https://datahub.itu.int/). Halaman resmi (HTTP 200): "The world's richest
   source of ICT statistics and regulatory information" — "hundreds of ICT indicators on
   connectivity, markets, affordability, trust governance, and sustainability. Find, compare,
   and download data for nearly 200 economies."; contoh tampilan: Swiss fixed-broadband
   subscriptions 46,7 per 100 penduduk (2025), individuals using the Internet 97,3% (2025).

### Kebutuhan pengguna

- **Melengkapi indikator digital dengan presisi 2 desimal**: pengguna internet
  (`IT.NET.USER.ZS`) dan langganan seluler (`IT.CEL.SETS.P2`) sudah ada; broadband tetap
  menambah sisi akses jaringan tetap. Nilai Nigeria 0,03–0,05 hanya bermakna pada 2 desimal
  (1 desimal → 0,0 sehingga PERCENT membagi nol).
- **Pembulatan 2 desimal di batas .x5 dan nilai kecil**: 50 nilai 0,03–48,67 (ROUND_HALF_UP)
  menguji aritmetika skala 100, termasuk DIFF/PERCENT/RANK lintas 10 negara (Nigeria PERCENT
  125,00; Japan 115,00) tanpa kehilangan presisi.
- **Integrasi tanpa regresi**: lintas sumber v19 (23 sumber, 2427/2427) dan T124 memastikan 22
  sumber lama tetap lulus; audit v19 memeriksa checksum 80 rilis dan 16 path OpenAPI; OPE-13
  (here-string T116) dan T82 label 22 dataset ikut terbawa.

### Status usulan sebelumnya

- P29 **diwujudkan (v0.81.0)**: `data/worldbank_broadband_2019_2023_2dp.txt` (indikator
  `IT.NET.BBND.P2`, 50 baris, 10 negara × 5 tahun, 2 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_broadband_decimal_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v19.sh` (23 sumber, 2427/2427) + `tests/accept/T124.sh`.
- P27 **berjalan (Sprint 2 CSTLR-CPM)**: `cstlr-cs` (CSP solver deterministik, main 39279dd) +
  `cstlr-cpm` (CFG engine ber-seed, main 5c174ee); integrasi CSP+CFG+KG menyusul.
- P26 **diwujudkan (v0.80.0)**, P25 **diwujudkan (v0.79.0)**, P24 **diwujudkan (v0.78.0)**;
  P1–P4, P6–P22 selesai (v0.56.0–v0.77.0).

### Usulan (kandidat siklus 26)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P27 | Sprint 2 CSTLR-CPM lanjutan: integrasi CSP+CFG dengan fakta KG (provenance) + sintesis AV prosedural | Mesin deterministik utama | UTAMA |
| P30 | B2 gelombang 20: indikator World Bank ke-23 + lintas sumber v20 (24 sumber) | Bukti B2 lebih luas | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) untuk audit lintas rilis | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P27** (Sprint 2 CSTLR-CPM lanjutan — UTAMA) kecuali owner memutuskan lain.


## Siklus 26 — 2027-01-01 (P30: B2 gelombang 20 — lahan pertanian `AG.LND.AGRI.ZS` 2 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `AG.LND.AGRI.ZS`**
   (https://api.worldbank.org/v2/indicator/AG.LND.AGRI.ZS?format=json). Respons API (HTTP 200):
   nama "Agricultural land (% of land area)"; sumber "World Development Indicators"; catatan
   sumber: "Agricultural land refers to the share of land area that is arable, under permanent
   crops, and under permanent pastures."; organisasi sumber: "FAO electronic files and web site,
   Food and Agriculture Organization of the United Nations (FAO), publisher: Food and Agriculture
   Organization of the United Nations (FAO)".
2. **World Bank API — data indikator** (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/AG.LND.AGRI.ZS?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi (tanpa nilai kosong), rentang 12,64 (Japan 2023) – 77,08 (Nigeria 2023).
3. **World Bank Data — halaman indikator Agricultural land (% of land area)**
   (https://data.worldbank.org/indicator/AG.LND.AGRI.ZS). Halaman indikator (HTTP 200): lisensi
   "CC BY-4.0", label 1961–2024, sumber "FAO electronic files and web site, Food and Agriculture
   Organization of the United Nations (FAO)"; contoh nilai terbaru 2024: Indonesia 28,93;
   Japan 12,57; Brazil 28,37; France 52,77.

### Kebutuhan pengguna

- **Melengkapi profil sumber daya lahan**: indikator World Bank sebelumnya mencakup demografi,
  ekonomi, energi, digital, dan kesehatan; lahan pertanian menambah dimensi pangan/agri yang
  nilainya 12,64–77,08 (2 desimal) dan tersedia lengkap 50/50 untuk 10 negara 2019–2023.
- **Pembulatan 2 desimal pada nilai besar**: 50 nilai 12,64–77,08 (ROUND_HALF_UP) menguji
  aritmetika skala 100 untuk SUM (Nigeria 378,19), PERCENT (Japan 98,00; Nigeria 103,00), dan
  RANK 0-based (Japan 0,00; Indonesia 2,00; Nigeria 9,00) tanpa nilai nol.
- **Konsistensi lintas klaster**: cstlr-cpm Sprint 6 memakai indikator `IT.NET.USER.ZS` (2 desimal)
  untuk benchmark realdata #2; red-bean-1 melengkapinya dengan `AG.LND.AGRI.ZS` (2 desimal), dan
  lintas sumber v20 (24 sumber, 2537/2537) memastikan 23 sumber lama tetap lulus; audit validasi
  memakai v20; T124 (v19) tetap dipertahankan sebagai regresi.

### Status usulan sebelumnya

- P30 **diwujudkan (gelombang 20)**: `data/worldbank_agri_land_2019_2023_2dp.txt` (indikator
  `AG.LND.AGRI.ZS`, 50 baris, 10 negara × 5 tahun, 2 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_agri_land_decimal_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v20.sh` (24 sumber, 2537/2537) + `tests/accept/T126.sh`;
  rilis v0.82.0 menyusul di turn berikutnya.
- P27 **berjalan**: cstlr-cpm Sprint 6 realdata #2 `IT.NET.USER.ZS` (50 fakta, 11 assertion,
  main b446bfd) + docs QUALITY/INSIGHTS; sisa Sprint 6: `kg verify` roundtrip JSONL + rilis v0.7.0.
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER, ditunda sampai item UTAMA selesai).
- P29 **diwujudkan (v0.81.0)**, P26 **diwujudkan (v0.80.0)**; P1–P4, P6–P25 selesai
  (v0.56.0–v0.79.0).

### Usulan (kandidat siklus 27)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P30 | Rilis v0.82.0 (bump + RELEASE_NOTES + arsip Linux/Windows + smoke) untuk gelombang 20 | Menutup P30 di artefak rilis | UTAMA |
| P27 | cstlr-cpm: sisa Sprint 6 (`kg verify` roundtrip JSONL) + rilis v0.7.0 + `cstlr-manager`/ikon | Konsistensi klaster | UTAMA |
| P31 | B2 gelombang 21: indikator World Bank ke-24 + lintas sumber v21 (25 sumber) | Bukti B2 lebih luas | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P30** (rilis v0.82.0 gelombang 20 — UTAMA) kecuali owner memutuskan lain.

## Siklus 27 — 2027-01-02 (P31: B2 gelombang 21 — kematian balita `SH.DYN.MORT` 1 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SH.DYN.MORT`**
   (https://api.worldbank.org/v2/indicator/SH.DYN.MORT?format=json). Respons API (HTTP 200):
   nama "Mortality rate, under-5 (per 1,000 live births)"; sumber "World Development Indicators";
   catatan sumber: "Under-five mortality rate is the probability per 1,000 that a newborn baby
   will die before reaching age five, if subject to age-specific mortality rates of the
   specified year."; organisasi sumber: "UN Inter-agency Group for Child Mortality Estimation,
   UN Children's Fund (UNICEF), uri: www.childmortality.org, publisher: UNICEF, WHO, World Bank,
   United Nations Population Division".
2. **World Bank API — data indikator** (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SH.DYN.MORT?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang 2,4 (Japan 2023) – 117,6 (Nigeria 2021); Indonesia 2019 21,8 → 2023 18,4.
3. **UNICEF DATA — Under-five mortality** (https://data.unicef.org/topic/child-survival/under-five-mortality/).
   Halaman resmi (HTTP 200): "Last update: March 2026"; definisi "The under-five mortality rate
   refers to the probability a newborn would die before reaching exactly 5 years of age,
   expressed per 1,000 live births."; "The global under-five mortality rate declined by 60 per
   cent, from 93.5 deaths per 1,000 live births in 1990 to 37.4 in 2024."; disparitas: "the
   risk of dying before age 5 for a child born in the highest mortality country is about 57
   times higher than in the lowest mortality country"; Nigeria disebut dengan gap terkaya-termiskin
   terbesar (91) pada 2024.

### Kebutuhan pengguna

- **Melengkapi profil kesehatan/demografi**: indikator World Bank sebelumnya mencakup belanja
  kesehatan, harapan hidup, fertilitas, dan kematian ibu-anak belum ada; `SH.DYN.MORT` menambah
  ukuran hasil kesehatan (2,4–117,6 per 1.000 kelahiran hidup, 1 desimal, 50/50 terisi) dengan
  sumber resmi UN IGME (UNICEF/WHO/World Bank/UN PD).
- **Pembulatan 1 desimal pada nilai besar & kecil**: 50 nilai 1 desimal (ROUND_HALF_UP) menguji
  aritmetika skala 10 untuk SUM (Nigeria 586,7), PERCENT (Japan 96,0; Indonesia 84,0), dan RANK
  0-based (Japan 0,0; Indonesia 7,0; Nigeria 9,0) tanpa nilai nol.
- **Integrasi tanpa regresi**: lintas sumber v21 (25 sumber, 2647/2647) memastikan 24 sumber
  lama tetap lulus; audit validasi memakai v21; T124 (v19) dan T126 (v20) tetap dipertahankan
  sebagai regresi; T82 label 24 dataset.

### Status usulan sebelumnya

- P31 **diwujudkan (gelombang 21)**: `data/worldbank_under5_mortality_2019_2023.txt` (indikator
  `SH.DYN.MORT`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_under5_mortality_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v21.sh` (25 sumber, 2647/2647) + `tests/accept/T127.sh`;
  rilis v0.83.0 menyusul di turn berikutnya.
- P30 **diwujudkan (v0.82.0)**: rilis v0.82.0 terbit 187 aset (smoke Linux+Windows OK, HOME-4
  audit bagian (a) LULUS); P27 **diwujudkan**: cstlr-cpm v0.8.0 terbit (Q13 cstlr-manager +
  ikon/desktop + QUALITY/INSIGHTS di arsip rilis).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER, ditunda sampai item UTAMA selesai).
- P1–P4, P6–P26 selesai (v0.56.0–v0.81.0).

### Usulan (kandidat siklus 28)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P31 | Rilis v0.83.0 (bump + RELEASE_NOTES + aset Linux/Windows + smoke) untuk gelombang 21 | Menutup P31 di artefak rilis | UTAMA |
| P32 | B2 gelombang 22: indikator World Bank ke-25 + lintas sumber v22 (26 sumber) | Bukti B2 lebih luas | UTAMA |
| P33 | Pengalaman inti rb1: perintah interaktif `rb1 repl` (satu instruksi per baris, `--decimals`/`--fuzzy`/`--synonyms`, `keluar` untuk selesai) + tes | Q11 pengalaman coba-cepat | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P31** (rilis v0.83.0 gelombang 21 — UTAMA) kecuali owner memutuskan lain.

## Siklus 28 — 2027-01-02 (P32: B2 gelombang 22 — populasi usia 65+ `SP.POP.65UP.TO.ZS` 1 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.POP.65UP.TO.ZS`**
   (https://api.worldbank.org/v2/indicator/SP.POP.65UP.TO.ZS?format=json). Respons API (HTTP 200):
   nama "Population ages 65 and above (% of total population)"; sumber "World Development
   Indicators"; catatan sumber: "Population ages 65 and above as a percentage of the total
   population. Population is based on the de facto definition of population, which counts all
   residents regardless of legal status or citizenship."; organisasi sumber: "World Population
   Prospects, United Nations (UN), publisher: UN Population Division"; topik "Health ".
2. **World Bank API — data indikator** (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SP.POP.65UP.TO.ZS?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang 2,97488504235954 (Nigeria 2019) – 29,5618100807812 (Japan 2023); setelah
   pembulatan 1 desimal (ROUND_HALF_UP): 3,0–29,6. Indonesia 6,5 (2019) → 7,0 (2023); Japan
   28,6 → 29,6; Germany 21,6 → 22,8; United States 15,7 → 17,4; Nigeria 3,0 sepanjang 2019–2023.
3. **World Bank Data — halaman indikator** (https://data.worldbank.org/indicator/SP.POP.65UP.TO.ZS).
   Halaman resmi (HTTP 200): sumber "World Population Prospects, United Nations ( UN ), publisher:
   UN Population Division"; lisensi "CC BY-4.0"; rentang data "1960 - 2025"; nilai terbaru 2025
   antara lain Brazil 11.48, China 14.91, France 22.54, Germany 23.70.
4. **UN DESA Population Division — World Population Prospects 2024: Dataset**
   (https://www.un.org/development/desa/pd/content/world-population-prospects-2024). Halaman resmi
   (HTTP 200): "World Population Prospects 2024 adopts the analytical framework of the demographic
   transition—the historic shift towards longer lives and smaller families—approximated here by
   the timing at which populations peak in size, to explore differences in population trends that
   characterise countries and regions today and provide insight into their future trajectories.";
   "World Population Prospects 2024 is the twenty-eighth edition of the official United Nations
   population estimates and projections. It presents population estimates from the 1950s to the
   present for 237 countries or areas, underpinned by analyses of historical demographic trends.
   The 2024 revision also presents population projections to the year 2100 that reflect a range
   of plausible outcomes at the global, regional and national levels."

### Kebutuhan pengguna

- **Indikator demografi struktural**: 24 indikator World Bank sebelumnya mengukur populasi total,
  urban/rural, kelahiran, kematian, harapan hidup, fertilitas, dan tenaga kerja, tetapi belum ada
  porsi penduduk lanjut usia (65+); `SP.POP.65UP.TO.ZS` menambah dimensi penuaan populasi
  (3,0% Nigeria – 29,6% Japan, 1 desimal, 50/50 terisi) dengan sumber resmi UN Population Division.
- **Nilai kecil dan mode berulang**: dataset 1 desimal dengan rentang sempit (3,0–29,6) menguji
  MODE pada Nigeria (3.0 muncul 5 kali → unik) dan negara lain (MODE 0.0), PERCENT (Japan 103,0;
  Indonesia 108,0), serta RANK 0-based (Nigeria 0,0; India 1,0; Indonesia 2,0; Japan 9,0).
- **Integrasi tanpa regresi**: lintas sumber v22 (26 sumber, 2757/2757) memastikan 25 sumber lama
  tetap lulus; audit validasi memakai v22; T124 (v19), T126 (v20), T127 (v21), T128 (repl) tetap
  dipertahankan sebagai regresi; T82 label 25 dataset; artefak B4 diukur ulang (25 dataset).

### Status usulan sebelumnya

- P32 **diwujudkan (gelombang 22)**: `data/worldbank_population_65plus_2019_2023.txt` (indikator
  `SP.POP.65UP.TO.ZS`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_pop65_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v22.sh` (26 sumber, 2757/2757) + `tests/accept/T129.sh`;
  audit validasi v22; T84 diperbarui; rilis v0.85.0 menyusul di turn berikutnya.
- P31 **diwujudkan (v0.83.0)**, P33 **diwujudkan (v0.84.0)**: `rb1 repl` interaktif (T128) terbit
  di rilis v0.84.0 (189 aset, smoke arsip OK, HOME-4 audit bagian (a) LULUS).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER, ditunda sampai item UTAMA selesai).
- P1–P4, P6–P31 selesai (v0.56.0–v0.84.0).

### Usulan (kandidat siklus 29)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P34 | Rilis v0.85.0 (bump + RELEASE_NOTES + aset Linux/Windows + smoke) untuk gelombang 22 | Menutup P32 di artefak rilis | UTAMA |
| P35 | B2 gelombang 23: indikator World Bank ke-26 + lintas sumber v23 (27 sumber) | Bukti B2 lebih luas | UTAMA |
| P36 | INSIGHTS siklus 29 + penutupan item `docs/QUALITY.md` berikutnya | Pengalaman inti produk | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P34** (rilis v0.85.0 gelombang 22 — UTAMA) kecuali owner memutuskan lain.

## Siklus 29 — 2027-01-02 (P34: B2 gelombang 23 — PM2.5 polusi udara `EN.ATM.PM25.MC.M3` 1 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `EN.ATM.PM25.MC.M3`**
   (https://api.worldbank.org/v2/indicator/EN.ATM.PM25.MC.M3?format=json). Respons API (HTTP 200):
   nama "PM2.5 air pollution, mean annual exposure (micrograms per cubic meter)"; sumber "World
   Development Indicators"; catatan sumber: "Population-weighted exposure to ambient PM2.5
   pollution is defined as the average level of exposure of a nation's population to
   concentrations of suspended particles measuring less than 2.5 microns in aerodynamic diameter,
   which are capable of penetrating deep into the respiratory tract and causing severe health
   damage. Exposure is calculated by weighting mean annual concentrations of PM2.5 by population
   in both urban and rural areas."; organisasi sumber: "Global Burden of Disease Study 2023 (GBD
   2023) Air Pollution Exposure Estimates and Risk Curves 1990-2023, GBD Collaborator Network,
   publisher: Institute for Health Metrics and Evaluation (IHME), date published: 2026-01-23";
   topik Urban Development / Environment.
2. **World Bank API — data indikator** (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/EN.ATM.PM25.MC.M3?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang 6,968 (United States 2023) – 70,617 (Nigeria 2022); setelah pembulatan 1 desimal
   (ROUND_HALF_UP): 7,0–70,6. Indonesia 24,0 (2019) → 20,8 (2023); Japan 12,0 → 11,5; China 37,2 →
   32,0; India 53,6 → 54,1; Nigeria 56,2 → 65,7.
3. **World Bank Data — halaman indikator** (https://data.worldbank.org/indicator/EN.ATM.PM25.MC.M3).
   Halaman resmi (HTTP 200): sumber GBD 2023 Air Pollution Exposure Estimates and Risk Curves
   1990-2023 (IHME, dipublikasikan 2026-01-23), lisensi "CC BY-4.0", rentang data "1990 - 2023";
   nilai 2023 antara lain Indonesia 20.84, China 31.99, India 54.05, Japan 11.45, Bangladesh 69.25.
4. **WHO — Ambient (outdoor) air pollution fact sheet** (23 December 2026)
   (https://www.who.int/news-room/fact-sheets/detail/ambient-(outdoor)-air-quality-and-health).
   Halaman resmi (HTTP 200): "In 2023, 99% of the world's population was living in places where
   the WHO air quality guidelines levels were not met."; "Ambient (outdoor) air pollution is
   estimated to have caused 4.5 million premature deaths worldwide in 2023."; "Some 88% of those
   premature deaths occurred in low- and middle-income countries"; target interim PM2.5: 35 µg/m³
   (sekitar 220 000 kematian tercegah/tahun), 25 (520 000), 15 (1,2 juta), 10 (1,7 juta).

### Kebutuhan pengguna

- **Indikator lingkungan/kesehatan baru**: 25 indikator World Bank sebelumnya mencakup ekonomi,
  demografi, tenaga kerja, energi, kesehatan, dan pertanian, tetapi belum ada kualitas udara;
  `EN.ATM.PM25.MC.M3` menambah paparan PM2.5 berbobot populasi (7,0–70,6 µg/m³, 1 desimal,
  50/50 terisi) dengan sumber resmi GBD 2023 (IHME) dan ambang WHO.
- **Rentang lebar & mode**: nilai 1 desimal 7,0–70,6 menguji SUM (Nigeria 320,0), PERCENT
  (Nigeria 117,0; Japan 96,0; Indonesia 87,0), MODE unik (Japan 11,5) vs MODE 0,0 (Indonesia),
  dan RANK 0-based (United States 0,0; Japan 4,0; Indonesia 6,0; Nigeria 9,0).
- **Integrasi tanpa regresi**: lintas sumber v23 (27 sumber, 2867/2867) memastikan 26 sumber lama
  tetap lulus; audit validasi memakai v23; T124–T130 tetap dipertahankan; T82 label 26 dataset;
  artefak B4 diukur ulang (26 dataset).

### Status usulan sebelumnya

- P34 **diwujudkan (gelombang 23)**: `data/worldbank_pm25_air_pollution_2019_2023.txt` (indikator
  `EN.ATM.PM25.MC.M3`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_pm25_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v23.sh` (27 sumber, 2867/2867) + `tests/accept/T130.sh`;
  audit validasi v23; T84 diperbarui. Catatan Captain: kurangi churn rilis — increment ini
  dikumpulkan untuk rilis berikutnya bersama item material lain.
- P32 **diwujudkan (v0.85.0)**, P33 **diwujudkan (v0.84.0)**.
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P34 selesai (v0.56.0–v0.85.0).

### Usulan (kandidat siklus 30)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P35 | B2 gelombang 24: indikator World Bank ke-27 + lintas sumber v24 (28 sumber) | Bukti B2 lebih luas | UTAMA |
| P36 | Item pengalaman inti/QUALITY red-bean-1 berikutnya (mis. kualitas `rb1 repl`/pipeline) | Pengalaman inti produk | UTAMA |
| P37 | Rilis v0.86.0 yang mengumpulkan gelombang 23 + item material (sesuai catatan churn rilis) | Menutup increment di artefak rilis | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P36** (item pengalaman inti/QUALITY berikutnya — UTAMA) kecuali owner memutuskan lain.

## Siklus 30 — 2027-01-02 (P35: B2 gelombang 24 — kematian bayi `SP.DYN.IMRT.IN` 1 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.DYN.IMRT.IN`**
   (https://api.worldbank.org/v2/indicator/SP.DYN.IMRT.IN?format=json). Respons API (HTTP 200):
   nama "Mortality rate, infant (per 1,000 live births)"; sumber "World Development Indicators";
   catatan sumber: "Infant mortality rate is the number of infants dying before reaching one year
   of age, per 1,000 live births in a given year."; organisasi sumber: "UN Inter-agency Group for
   Child Mortality Estimation, UN Children's Fund (UNICEF), uri: www.childmortality.org; World
   Health Organization (WHO); World Bank (WB); United Nations (UN), publisher: UN Population
   Division"; topik Health.
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SP.DYN.IMRT.IN?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang 1,8 (Japan 2019–2023) – 70,2 (Nigeria 2022); nilai sudah 1 desimal
   (ROUND_HALF_UP tidak mengubah). Indonesia 18,5 (2019) → 15,7 (2023); Japan 1,8 konstan;
   China 6,0 → 4,4; India 29,8 → 24,5; Nigeria 69,1 → 70,1; United States 5,5 konstan.
3. **World Bank Data — halaman indikator**
   (https://data.worldbank.org/indicator/SP.DYN.IMRT.IN). Halaman resmi (HTTP 200): sumber UN
   Inter-agency Group for Child Mortality Estimation (UNICEF/WHO/World Bank/UN Population
   Division), lisensi "CC BY-4.0", rentang data "1960 - 2024".
4. **WHO — Child mortality (under 5 years) fact sheet** (1 May 2026)
   (https://www.who.int/news-room/fact-sheets/detail/child-mortality-under-5-years). Halaman
   resmi (HTTP 200): "In 2024, an estimated 4.9 million children under the age of 5 years died
   worldwide, equivalent to one death every 6 seconds."; "The global under-five mortality rate
   (U5MR) declined to 37.4 deaths per 1000 live births in 2024, less than half its level in
   2000."; "Progress in reducing under-five mortality has slowed markedly since 2015, with
   stagnation in the total number of under-five deaths between 2022 and 2024."
5. **UNICEF DATA — Under-five mortality** (last update March 2026)
   (https://data.unicef.org/topic/child-survival/under-five-mortality/). Halaman resmi (HTTP 200):
   "1 in 27 children died before reaching age five in 2024, compared to 1 in 11 in 1990"; "In
   2024, 4.9 million children died before reaching their fifth birthday — nearly half of them in
   fragile and conflict-affected settings."; "The global under-five mortality rate declined by 60
   per cent, from 93.5 deaths per 1,000 live births in 1990 to 37.4 in 2024."

### Kebutuhan pengguna

- **Indikator kesehatan ibu-anak baru**: 26 indikator World Bank sebelumnya mencakup kematian
  balita (`SH.DYN.MORT`) tetapi belum kematian bayi (`SP.DYN.IMRT.IN`, per 1.000 kelahiran hidup);
  indikator ini menambah 50 nilai nyata 1 desimal (1,8–70,2) dari UN IGME (UNICEF/WHO/World Bank/UN
  Population Division) dengan lisensi CC BY-4.0.
- **Rentang ekstrem & nilai konstan**: Japan 1,8 dan United States 5,5 konstan lima tahun (MODE
  unik 1,8 / 5,5); Indonesia 18,5 → 15,7 (PERCENT 85,0); India 29,8 → 24,5 (PERCENT 82,0);
  Nigeria 69,1 → 70,1 (PERCENT 101,0; SUM 348,8; RANK 9,0); Japan RANK 0,0.
- **Integrasi tanpa regresi**: lintas sumber v24 (28 sumber, 2977/2977) memastikan 27 sumber lama
  tetap lulus; audit validasi memakai v24; T124–T135 dipertahankan; T82 label 27 dataset;
  artefak B4 diukur ulang (27 dataset).

### Status usulan sebelumnya

- P35 **diwujudkan (gelombang 24)**: `data/worldbank_infant_mortality_2019_2023.txt` (indikator
  `SP.DYN.IMRT.IN`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_infant_mortality_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v24.sh` (28 sumber, 2977/2977) + `tests/accept/T135.sh`;
  audit validasi v24; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_INFANT_MORTALITY_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V24.md`.
- P34 **diwujudkan (v0.86.0)**, P36 (T1 ≤1 MB) **diwujudkan (v0.86.0)**, P37 (T3) **diwujudkan
  (v0.86.0)**, P38 (T2 kurasi textbook) **diwujudkan** (PR #259), OPE-20 **selesai** (PR #260).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P38 selesai/diimplementasikan (v0.56.0–v0.86.0 + [Unreleased]).

### Usulan (kandidat siklus 31)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P39 | T4 distilasi output reasoning (ala R1-Distill/BitDistill) — prototipe kecil terukur | Melengkapi rencana red-bean tiny model | UTAMA |
| P40 | Rilis v0.87.0 mengumpulkan T2 kurasi textbook + OPE-20 + gelombang 24 (3 item material) | Menutup increment di artefak rilis | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P40** (rilis v0.87.0 setelah 3 item material terkumpul) atau P39 (T4) bila owner ingin menambah item — UTAMA.

## Siklus 31 — 2027-01-02 (P36: B2 gelombang 25 — tingkat kelahiran kasar `SP.DYN.CBRT.IN` 1 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.DYN.CBRT.IN`**
   (https://api.worldbank.org/v2/indicator/SP.DYN.CBRT.IN?format=json). Respons API (HTTP 200):
   nama "Birth rate, crude (per 1,000 people)"; sumber "World Development Indicators"; catatan
   sumber: "Crude birth rate indicates the number of live births occurring during the year, per
   1,000 population estimated at midyear. Subtracting the crude death rate from the crude birth
   rate provides the rate of natural increase, which is equal to the rate of population change in
   the absence of migration."; organisasi sumber: "World Population Prospects, United Nations
   (UN), publisher: UN Population Division; Statistical databases and publications from national
   statistical offices, NSOs; Demographic Statistics, Eurostat (ESTAT); Population and Vital
   Statistics Report (various years), UN Statistical Division".
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SP.DYN.CBRT.IN?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang 6,0 (Japan 2023) – 34,685 (Nigeria 2019); setelah pembulatan 1 desimal
   (ROUND_HALF_UP): 6,0–34,7. Indonesia 16,909 (2019) → 15,941 (2023); India 17,368 → 16,146;
   Nigeria 34,685 → 32,954; Japan 7,0 → 6,0; Germany 9,4 → 8,3; United States 11,4 → 10,7.
3. **World Bank Data — halaman indikator**
   (https://data.worldbank.org/indicator/SP.DYN.CBRT.IN). Halaman resmi (HTTP 200): sumber World
   Population Prospects (UN Population Division), NSOs, Eurostat, UN Statistical Division;
   lisensi "CC BY-4.0"; rentang data "1960 - 2024".
4. **UN DESA — World Population Prospects 2024**
   (https://population.un.org/wpp/). Halaman resmi (HTTP 200): "The 2024 Revision of World
   Population Prospects is the twenty-eighth edition of official United Nations population
   estimates and projections ... presents population estimates from 1950 to the present for 237
   countries or areas, underpinned by analyses of historical demographic trends ... considers the
   results of 1,910 national population censuses conducted between 1950 and 2023 ... and from
   3,189 nationally representative sample surveys ... presents population projections to the year
   2100".

### Kebutuhan pengguna

- **Indikator demografi kelahiran baru**: 27 indikator World Bank sebelumnya mencakup fertilitas
  (`SP.DYN.TFRT.IN`) dan kematian, tetapi belum tingkat kelahiran kasar (`SP.DYN.CBRT.IN`, per
  1.000 penduduk); indikator ini menambah 50 nilai nyata 1 desimal (6,0–34,7) dari UN Population
  Division/WPP 2024 dengan lisensi CC BY-4.0.
- **Rentang lebar & nilai unik**: Nigeria 34,7 (2019) → 33,0 (2023) (SUM 168,1; PERCENT 95,0;
  RANK 9,0); Indonesia 16,9 → 15,9 (SUM 82,1; PERCENT 94,0); Japan 7,0 → 6,0 (SUM 32,7; PERCENT
  86,0; RANK 0,0); MODE 0,0 pada Indonesia/Japan/Nigeria (tidak ada nilai berulang).
- **Integrasi tanpa regresi**: lintas sumber v25 (29 sumber, 3087/3087) memastikan 28 sumber lama
  tetap lulus; audit validasi memakai v25; T124–T136 dipertahankan; T82 label 28 dataset;
  artefak B4 diukur ulang (28 dataset): 826.551 B lokal / 948.479 B biner arsip (headroom 51.521 B
  ≤1 MB).

### Status usulan sebelumnya

- P36 **diwujudkan (gelombang 25)**: `data/worldbank_crude_birth_rate_2019_2023.txt` (indikator
  `SP.DYN.CBRT.IN`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_crude_birth_rate_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v25.sh` (29 sumber, 3087/3087) + `tests/accept/T136.sh`;
  audit validasi v25; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_CRUDE_BIRTH_RATE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V25.md`.
- P39/P40 **diwujudkan (v0.87.0)**: T2 kurasi data textbook, OPE-20 penyelarasan angka biner,
  gelombang 24 `SP.DYN.IMRT.IN`; rilis v0.87.0 terbit 200 aset (smoke arsip OK).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P40 selesai/diimplementasikan (v0.56.0–v0.87.0 + [Unreleased]).

### Usulan (kandidat siklus 32)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P41 | T4 distilasi output reasoning (ala R1-Distill/BitDistill) — prototipe kecil terukur | Melengkapi rencana red-bean tiny model | UTAMA |
| P42 | Item material mesin referensi CSTLR-CPM (kumpulkan 2–3 item untuk rilis berikutnya) | Konsep CSTLR-CPM lintas projek | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P41 (T4)** atau P42 (CSTLR-CPM) — UTAMA.


## Siklus 32 — 2027-01-02 (P43: B2 gelombang 26 — populasi usia 0-14 tahun `SP.POP.0014.TO.ZS` 2 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.POP.0014.TO.ZS`**
   (https://api.worldbank.org/v2/indicator/SP.POP.0014.TO.ZS?format=json). Respons API (HTTP 200):
   nama "Population ages 0-14 (% of total population)"; sumber "World Development Indicators";
   catatan sumber: "Population between the ages 0 to 14 as a percentage of the total population.
   Population is based on the de facto definition of population."; organisasi sumber: "United
   Nations Population Division. World Population Prospects., United Nations Population Division,
   uri: https://population.un.org/wpp/, publisher: United Nations Population Division".
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SP.POP.0014.TO.ZS?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang mentah 11,6492906162775 (Japan 2023) – 43,2268011629494 (Nigeria 2019);
   setelah pembulatan 2 desimal (ROUND_HALF_UP): 11,65–43,23. Indonesia 26,0919538 (2019) →
   24,9346390 (2023); India 26,8323236 → 25,0570622; Nigeria 43,2268012 → 41,4922288; Japan
   12,3665590 → 11,6492906; Germany 13,6625971 → 13,9155703; United States 18,6084405 → 17,5946376.
3. **World Bank Data Catalog — dataset 0037652**
   (https://datacatalog.worldbank.org/search/dataset/0037652). Halaman katalog (HTTP 200): memuat
   seri `SP.POP.0014.TO.ZS` (tautan databank `dsid=16&series=SP.POP.0014.TO.ZS`) dengan definisi
   "Population between the ages 0 to 14. Population is based on the de facto definition of
   population".
4. **World Bank — Terms & Conditions for datasets**
   (https://www.worldbank.org/en/about/legal/terms-of-use-for-datasets). Halaman resmi (HTTP 200):
   lisensi terbatas dengan syarat atribusi — "providing proper attribution to The World Bank Group,
   including the relevant member institution(s), the individual author(s) of the work". Halaman
   `https://population.un.org/wpp/` (HTTP 200, judul "World Population Prospects") adalah sumber
   organisasi yang dirujuk metadata indikator.

### Kebutuhan pengguna

- **Indikator struktur umur baru**: 28 indikator World Bank sebelumnya belum mencakup proporsi
  penduduk usia 0-14 tahun (`SP.POP.0014.TO.ZS`, % total populasi); indikator ini menambah 50
  nilai nyata 2 desimal (11,65–43,23) dari UN Population Division/WPP, melengkapi pasangan usia
  65+ (`SP.POP.65UP.TO.ZS`) yang sudah ada.
- **Rentang lebar & nilai unik**: Indonesia 26,09 → 24,93 (SUM 127,70; PERCENT 96,00; RANK 7,00);
  Nigeria 43,23 → 41,49 (SUM 211,89; PERCENT 96,00; RANK 9,00); Japan 12,37 → 11,65 (SUM 60,15;
  PERCENT 94,00; RANK 0,00); MODE 0,00 pada ketiganya (tidak ada nilai berulang).
- **Integrasi tanpa regresi**: lintas sumber v26 (30 sumber, 3197/3197) memastikan 29 sumber lama
  tetap lulus; audit validasi memakai v26; T124–T138 dipertahankan; T82 label 29 dataset; artefak
  B4 diukur ulang (29 dataset): 828.174 B lokal / 950.102 B biner arsip (headroom 49.898 B ≤1 MB).

### Status usulan sebelumnya

- P43 **diwujudkan (gelombang 26)**: `data/worldbank_population_0_14_2019_2023_2dp.txt` (indikator
  `SP.POP.0014.TO.ZS`, 50 baris, 10 negara × 5 tahun, 2 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_population_0_14_decimal_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v26.sh` (30 sumber, 3197/3197) + `tests/accept/T138.sh`;
  audit validasi v26; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_POPULATION_0_14_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V26.md`.
- P41 T4 distilasi output reasoning **diwujudkan** (v0.88.0); P42 CSTLR-CPM v0.9.0 **terbit dan
  terverifikasi penuh** (realdata #3 + #4 + `kg digest`).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P43 selesai/diimplementasikan (v0.56.0–v0.88.0 + [Unreleased]).

### Usulan (kandidat siklus 33)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P44 | B2 gelombang 27: indikator World Bank ke-30 (mis. `SH.IMM.IDPT` imunisasi DPT atau `AG.LND.FRST.ZS` tutupan hutan %) | Menambah data nyata & ketahanan lintas sumber | UTAMA |
| P45 | Rilis red-bean-1 v0.89.0 setelah 2–3 item material terkumpul (churn note) | Menutup increment di artefak rilis | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P44 (gelombang 27)** atau P45 (rilis v0.89.0 setelah item cukup) — UTAMA.


## Siklus 33 — 2027-01-02 (P44: B2 gelombang 27 — pengeluaran kesehatan out-of-pocket `SH.XPD.OOPC.CH.ZS` 2 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SH.XPD.OOPC.CH.ZS`**
   (https://api.worldbank.org/v2/indicator/SH.XPD.OOPC.CH.ZS?format=json). Respons API (HTTP 200):
   nama "Out-of-pocket expenditure (% of current health expenditure)"; sumber "World Development
   Indicators"; catatan sumber: "Share of out-of-pocket payments of total current health
   expenditures. Out-of-pocket payments are spending on health directly out-of-pocket by
   households."; organisasi sumber: "Global Health Expenditure Database, updated December 12th,
   2025, World Health Organization (WHO), uri: http://apps.who.int/nha/database".
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SH.XPD.OOPC.CH.ZS?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang mentah 9,1691618 – 76,24337006; setelah pembulatan 2 desimal (ROUND_HALF_UP):
   9,17–76,24. Indonesia 34,55001068 (2019) → 31,0836544 (2023); India 52,00421143 → 43,88510513;
   Nigeria 71,49702454 → 71,90481567; Japan 12,9017725 → 12,23568153; United States 11,30872917 →
   10,92723846.
3. **WHO — Global Health Expenditure Database**
   (https://apps.who.int/nha/database/). Halaman resmi (HTTP 200, judul "Global Health Expenditure
   Database"): "The global health expenditure database that WHO has maintained for the past ten
   years, provides internationally comparable numbers on national health expenditures. WHO updates
   the data annually, taking, adjusting and estimating the numbers based on publicly available
   reports (national health account reports, reports fr…".
4. **WHO — Health Financing (GHO)**
   (https://www.who.int/data/gho/data/themes/topics/health-financing). Halaman resmi (HTTP 200,
   judul "Health Financing"): "The Global Health Expenditure Database (GHED) provides
   internationally comparable data on health spending for 195 countries and territories since 2000
   with open access to the public." dan "GHED is the source of the health expenditure data
   republished by the World Bank and the WHO Global Health Observatory."
5. **World Bank Data Catalog — dataset 0037652 (Health Nutrition and Population Statistics)**
   (https://datacatalog.worldbank.org/search/dataset/0037652). Halaman katalog (HTTP 200): memuat
   seri `SH.XPD.OOPC.CH.ZS` (tautan databank `dsid=16&series=SH.XPD.OOPC.CH.ZS`).

### Kebutuhan pengguna

- **Indikator pembiayaan kesehatan baru**: 29 indikator World Bank sebelumnya mencakup belanja
  kesehatan total (`SH.XPD.CHEX.GD.ZS`), tetapi belum porsi out-of-pocket (`SH.XPD.OOPC.CH.ZS`);
  indikator ini menambah 50 nilai nyata 2 desimal (9,17–76,24) dari WHO GHED.
- **Rentang lebar & nilai unik**: Indonesia 34,55 → 31,08 (SUM 156,96; PERCENT 90,00; RANK 6,00);
  Nigeria 71,50 → 71,90 (SUM 370,06; PERCENT 101,00; RANK 9,00; puncak 76,24 pada 2021); Japan
  12,90 → 12,24 (SUM 58,67; PERCENT 95,00; RANK 3,00); United States 11,31 → 10,93 (SUM 54,01;
  PERCENT 97,00; RANK 1,00); MODE 0,00 pada keempatnya (tidak ada nilai berulang).
- **Integrasi tanpa regresi**: lintas sumber v27 (31 sumber, 3307/3307) memastikan 30 sumber lama
  tetap lulus; audit validasi memakai v27; T124–T139 dipertahankan; T82 label 30 dataset; artefak
  B4 diukur ulang (30 dataset): 829.816 B lokal / 951.744 B biner arsip (headroom 48.256 B ≤1 MB).

### Status usulan sebelumnya

- P44 **diwujudkan (gelombang 27)**: `data/worldbank_oop_health_2019_2023_2dp.txt` (indikator
  `SH.XPD.OOPC.CH.ZS`, 50 baris, 10 negara × 5 tahun, 2 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_oop_health_decimal_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v27.sh` (31 sumber, 3307/3307) + `tests/accept/T139.sh`;
  audit validasi v27; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_OOP_HEALTH_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V27.md`.
- P43 gelombang 26 `SP.POP.0014.TO.ZS` **terverifikasi HOME-4 LULUS** (PR #266, 0 temuan).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P44 selesai/diimplementasikan (v0.56.0–v0.88.0 + [Unreleased]).

### Usulan (kandidat siklus 34)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P45 | Tiny model lanjutan T5 (mis. prototipe pemadatan/kuantisasi bobot router atau evaluasi hold-out baru) | Melanjutkan arah radikal red-bean tiny model | UTAMA |
| P46 | Rilis red-bean-1 v0.89.0 setelah 2–3 item material terkumpul (churn note) | Menutup increment di artefak rilis | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P45 (tiny model lanjutan T5)** atau P46 (rilis v0.89.0 setelah item cukup) — UTAMA.


## Siklus 34 — 2027-01-02 (P47: B2 gelombang 28 — harapan hidup perempuan `SP.DYN.LE00.FE.IN` 2 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.DYN.LE00.FE.IN`**
   (https://api.worldbank.org/v2/indicator/SP.DYN.LE00.FE.IN?format=json). Respons API (HTTP 200):
   nama "Life expectancy at birth, female (years)"; sumber "World Development Indicators"; catatan
   sumber: "Life expectancy at birth indicates the number of years a newborn infant would live if
   prevailing patterns of mortality at the time of its birth were to stay the same throughout its
   life."; organisasi sumber: "World Population Prospects, United Nations (UN), publisher: UN
   Population Division; Statistical databases and publications from national statistical offices,
   National Statistical Offices (NSOs); Demographic Statistics, Eurostat (ESTAT)".
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SP.DYN.LE00.FE.IN?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang 53,24 (Nigeria 2019) – 87,71 (Japan 2020); setelah pembulatan 2 desimal
   (ROUND_HALF_UP): 53,24–87,71. Indonesia 72,389 (2019) → 73,268 (2023); India 72,287 → 73,598;
   Nigeria 53,24 → 54,743; Japan 87,45 → 87,14; United States 81,4 → 81,1.
3. **World Bank Data Catalog — dataset 0037652 (Health Nutrition and Population Statistics)**
   (https://datacatalog.worldbank.org/search/dataset/0037652). Halaman katalog (HTTP 200): memuat
   seri "Life expectancy at birth, female (years)::Life expectancy at birth indicates the number of
   years a newborn infant would live if prevailing patterns of mortality at the time of its birth
   were to stay the same throughout its life.::…::https://databank.worldbank.org/data/reports.aspx?dsid=16&series=SP.DYN.LE00.FE.IN".
4. **UN DESA — World Population Prospects**
   (https://population.un.org/wpp/). Halaman resmi (HTTP 200, judul "World Population Prospects")
   adalah sumber yang dirujuk metadata indikator (UN Population Division); kutipan rinci WPP 2024
   tercatat di siklus 31.

### Kebutuhan pengguna

- **Indikator harapan hidup perempuan baru**: 30 indikator World Bank sebelumnya mencakup harapan
  hidup total (`SP.DYN.LE00.IN`) dan kematian, tetapi belum harapan hidup perempuan
  (`SP.DYN.LE00.FE.IN`); indikator ini menambah 50 nilai nyata 2 desimal (53,24–87,71) dari UN
  Population Division/WPP.
- **Rentang lebar & nilai unik**: Indonesia 72,39 → 73,27 (SUM 359,18; PERCENT 101,00; RANK 1,00);
  Nigeria 53,24 → 54,74 (SUM 269,53; PERCENT 103,00; RANK 0,00); Japan 87,45 → 87,14 (SUM 436,96;
  PERCENT 100,00; RANK 9,00); United States 81,40 → 81,10 (SUM 401,90; PERCENT 100,00; RANK 5,00).
- **Integrasi tanpa regresi**: lintas sumber v28 (32 sumber, 3417/3417) memastikan 31 sumber lama
  tetap lulus; audit validasi memakai v28; T124–T141 dipertahankan; T82 label 31 dataset; artefak
  B4 diukur ulang (31 dataset): 831.433 B lokal / 953.361 B biner arsip (headroom 46.639 B ≤1 MB).

### Status usulan sebelumnya

- P47 **diwujudkan (gelombang 28)**: `data/worldbank_life_expectancy_female_2019_2023_2dp.txt`
  (indikator `SP.DYN.LE00.FE.IN`, 50 baris, 10 negara × 5 tahun, 2 desimal, lastupdated
  2026-12-16) + `scripts/benchmark_worldbank_life_female_decimal_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v28.sh` (32 sumber, 3417/3417) + `tests/accept/T141.sh`;
  audit validasi v28; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_LIFE_FEMALE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V28.md`.
- P46 rilis v0.89.0 **terbit** (208 aset, smoke arsip OK, audit HOME-4 bagian (a) LULUS).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P47 selesai/diimplementasikan (v0.56.0–v0.89.0 + [Unreleased]).

### Usulan (kandidat siklus 35)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P48 | B2 gelombang 29: indikator World Bank ke-32 (mis. `SP.DYN.LE00.MA.IN` harapan hidup laki-laki 2 desimal atau `AG.LND.FRST.ZS` tutupan hutan 2 desimal) | Menambah data nyata & ketahanan lintas sumber | UTAMA |
| P49 | Rilis red-bean-1 v0.90.0 setelah 2–3 item material terkumpul (churn note) | Menutup increment di artefak rilis | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P48 (gelombang 29)** atau P49 (rilis v0.90.0 setelah item cukup) — UTAMA.


## Siklus 35 — 2027-01-02 (P48: B2 gelombang 29 — harapan hidup laki-laki `SP.DYN.LE00.MA.IN` 2 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.DYN.LE00.MA.IN`**
   (https://api.worldbank.org/v2/indicator/SP.DYN.LE00.MA.IN?format=json). Respons API (HTTP 200):
   nama "Life expectancy at birth, male (years)"; sumber "World Development Indicators"; catatan
   sumber: "Life expectancy at birth indicates the number of years a newborn infant would live if
   prevailing patterns of mortality at the time of its birth were to stay the same throughout its
   life."; organisasi sumber: "World Population Prospects, United Nations (UN), publisher: UN
   Population Division; Statistical databases and publications from national statistical offices,
   National Statistical Offices (NSOs); Demographic Statistics, Eurostat (ESTAT)".
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SP.DYN.LE00.MA.IN?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang mentah 52,707 (Nigeria 2020) – 81,56 (Japan 2020); setelah pembulatan 2 desimal
   (ROUND_HALF_UP): 52,71–81,56. Indonesia 68,325 (2019) → 69,036 (2023); India 69,312 → 70,522;
   Nigeria 52,769 → 54,176; Japan 81,41 → 81,09; United States 76,3 → 75,8.
3. **World Bank Data Catalog — dataset 0037652 (Health Nutrition and Population Statistics)**
   (https://datacatalog.worldbank.org/search/dataset/0037652). Halaman katalog (HTTP 200): memuat
   seri "Life expectancy at birth, male (years)::Life expectancy at birth indicates the number of
   years a newborn infant would live if prevailing patterns of mortality at the time of its birth
   were to stay the same throughout its life.::60e99f4f-eece-eb11-bacc-000d3a3b9510::https://databank.worldbank.org/dat…".
4. **UN DESA — World Population Prospects**
   (https://population.un.org/wpp/). Halaman resmi (HTTP 200, judul "World Population Prospects")
   adalah sumber yang dirujuk metadata indikator (UN Population Division); kutipan rinci WPP 2024
   tercatat di siklus 31.

### Kebutuhan pengguna

- **Indikator harapan hidup laki-laki baru**: 31 indikator World Bank sebelumnya sudah mencakup
  harapan hidup total (`SP.DYN.LE00.IN`) dan perempuan (`SP.DYN.LE00.FE.IN`), tetapi belum laki-laki
  (`SP.DYN.LE00.MA.IN`); indikator ini menambah 50 nilai nyata 2 desimal (52,71–81,56) dari UN
  Population Division/WPP dan melengkapi pasangan jenis kelamin.
- **Rentang lebar & nilai unik**: Indonesia 68,33 → 69,04 (SUM 338,43; PERCENT 101,00; RANK 1,00);
  Nigeria 52,77 → 54,18 (SUM 266,60; PERCENT 103,00; RANK 0,00); Japan 81,41 → 81,09 (SUM 406,58;
  PERCENT 100,00; RANK 9,00); United States 76,30 → 75,80 (SUM 374,60; PERCENT 99,00; RANK 5,00).
- **Integrasi tanpa regresi**: lintas sumber v29 (33 sumber, 3527/3527) memastikan 32 sumber lama
  tetap lulus; audit validasi memakai v29; T124–T142 dipertahankan; T82 label 32 dataset; artefak
  B4 diukur ulang (32 dataset): 833.050 B lokal / 954.978 B biner arsip (headroom 45.022 B ≤1 MB).
- **OPE-21 (low, HOME-4)**: komentar baris 12 T139/T141 yang menyalin label T138 dirapikan; assertion
  tidak berubah.

### Status usulan sebelumnya

- P48 **diwujudkan (gelombang 29)**: `data/worldbank_life_expectancy_male_2019_2023_2dp.txt`
  (indikator `SP.DYN.LE00.MA.IN`, 50 baris, 10 negara × 5 tahun, 2 desimal, lastupdated
  2026-12-16) + `scripts/benchmark_worldbank_life_male_decimal_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v29.sh` (33 sumber, 3527/3527) + `tests/accept/T142.sh`;
  audit validasi v29; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_LIFE_MALE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V29.md`.
- P47 gelombang 28 `SP.DYN.LE00.FE.IN` **terverifikasi HOME-4 LULUS** (PR #270, 0 temuan).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P48 selesai/diimplementasikan (v0.56.0–v0.89.0 + [Unreleased]).

### Usulan (kandidat siklus 36)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P50 | B2 gelombang 30: indikator World Bank ke-33 (mis. `AG.LND.FRST.ZS` tutupan hutan 2 desimal atau `SH.IMM.IDPT` imunisasi DPT) | Menambah data nyata & ketahanan lintas sumber | UTAMA |
| P49 | Rilis red-bean-1 v0.90.0 setelah 2–3 item material terkumpul (churn note) | Menutup increment di artefak rilis | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P50 (gelombang 30)** atau P49 (rilis v0.90.0 setelah item cukup) — UTAMA.


## Siklus 36 — 2027-01-02 (P50: B2 gelombang 30 — tutupan hutan `AG.LND.FRST.ZS` 2 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `AG.LND.FRST.ZS`**
   (https://api.worldbank.org/v2/indicator/AG.LND.FRST.ZS?format=json). Respons API (HTTP 200):
   nama "Forest area (% of land area)"; sumber "World Development Indicators"; catatan sumber:
   "Forest area (% of land area) is the share of total land area that is under natural or planted
   stands of trees of at least 5 meters in situ, whether productive or not, and excludes tree stands
   in agricultural production systems (for example, in fruit plantations and agroforestry systems)
   and trees in urban parks and gardens."; organisasi sumber: "FAOSTAT, Food and Agriculture
   Organization of the United Nations (FAO), uri: https://www.fao.org/faostat/en/#data/RL,
   publisher: Food and Agriculture Organization of the United Nations (FAO)".
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/AG.LND.FRST.ZS?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang mentah 13,2393668 (United Kingdom 2019) – 68,3786008 (Japan 2019); setelah
   pembulatan 2 desimal (ROUND_HALF_UP): 13,24–68,38. Indonesia 50,841 (2019) → 50,627 (2023);
   Nigeria 19,644 → 19,087; Japan 68,379 → 68,347; Brazil 60,420 → 58,936; United States 33,826 →
   33,784.
3. **FAO — Global Forest Resources Assessment**
   (https://www.fao.org/forest-resources-assessment/en/). Halaman resmi (HTTP 200, judul "Home |
   Global Forest Resources Assessments | Food and Agriculture Organization of the United Nations"):
   "indicators for which FAO is the custodian agency: 15.1.1 (Forest area as a proportion of…" dan
   "15.1.1 (forest area as a proportion of total land area)".
4. **FAOSTAT — Forest land (data RL)**
   (https://www.fao.org/faostat/en/#data/RL). Halaman resmi (HTTP 200, judul "FAOSTAT") adalah
   sumber yang dirujuk metadata (`uri: https://www.fao.org/faostat/en/#data/RL`).

### Kebutuhan pengguna

- **Indikator tutupan hutan persentase baru**: 32 indikator World Bank sebelumnya sudah mencakup
  luas hutan absolut (`AG.LND.FRST.K2`, km²), tetapi belum persentase tutupan hutan
  (`AG.LND.FRST.ZS`); indikator ini menambah 50 nilai nyata 2 desimal (13,24–68,38) dari FAOSTAT.
- **Rentang lebar & nilai unik**: Indonesia 50,84 → 50,63 (SUM 253,49; PERCENT 100,00; RANK 7,00);
  Nigeria 19,64 → 19,09 (SUM 96,83; PERCENT 97,00; RANK 1,00); Japan 68,38 → 68,35 (SUM 341,80;
  PERCENT 100,00; RANK 9,00); Brazil 60,42 → 58,94 (SUM 298,52; PERCENT 98,00; RANK 8,00); United
  States 33,83 → 33,78 (SUM 169,01; PERCENT 100,00; RANK 6,00).
- **Integrasi tanpa regresi**: lintas sumber v30 (34 sumber, 3637/3637) memastikan 33 sumber lama
  tetap lulus; audit validasi memakai v30; T124–T143 dipertahankan; T82 label 33 dataset; artefak
  B4 diukur ulang (33 dataset): 834.647 B lokal / 956.575 B biner arsip (headroom 43.425 B ≤1 MB).

### Status usulan sebelumnya

- P50 **diwujudkan (gelombang 30)**: `data/worldbank_forest_cover_2019_2023_2dp.txt` (indikator
  `AG.LND.FRST.ZS`, 50 baris, 10 negara × 5 tahun, 2 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_forest_cover_decimal_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v30.sh` (34 sumber, 3637/3637) + `tests/accept/T143.sh`;
  audit validasi v30; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_FOREST_COVER_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V30.md`.
- P48 gelombang 29 `SP.DYN.LE00.MA.IN` **terverifikasi HOME-4 LULUS** (PR #271, 0 temuan; OPE-21
  ditutup Done).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P50 selesai/diimplementasikan (v0.56.0–v0.89.0 + [Unreleased]).

### Usulan (kandidat siklus 37)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P51 | Rilis red-bean-1 v0.90.0 (gelombang 28 + 29 + 30 = 3 item material) | Menutup increment di artefak rilis | UTAMA |
| P52 | B2 gelombang 31: indikator World Bank ke-34 (mis. `SH.IMM.IDPT` imunisasi DPT atau `SP.DYN.CDRT.IN` kematian kasar) | Menambah data nyata & ketahanan lintas sumber | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P51 (rilis v0.90.0)** — UTAMA.

## Siklus 37 — 2027-01-03 (P52: B2 gelombang 31 — tingkat kematian kasar `SP.DYN.CDRT.IN` 1 desimal)

### Sumber nyata

1. **World Bank API — metadata indikator `SP.DYN.CDRT.IN`**
   (https://api.worldbank.org/v2/indicator/SP.DYN.CDRT.IN?format=json). Respons API (HTTP 200):
   nama "Death rate, crude (per 1,000 people)"; sumber "World Development Indicators"; catatan
   sumber: "Crude death rate indicates the number of deaths occurring during the year, per 1,000
   population estimated at midyear. Subtracting the crude death rate from the crude birth rate
   provides the rate of natural increase, which is equal to the rate of population change in the
   absence of migration."; organisasi sumber: "World Population Prospects, United Nations (UN),
   publisher: UN Population Division; Statistical databases and publications from national
   statistical offices, National Statistical Offices (NSOs); Demographic Statistics, Eurostat
   (ESTAT); Population and Vital Statistics Report (various years), United Nations (UN),
   publisher: UN Statistical Division".
2. **World Bank API — data indikator**
   (https://api.worldbank.org/v2/country/IDN;USA;IND;CHN;JPN;BRA;NGA;DEU;GBR;FRA/indicator/SP.DYN.CDRT.IN?date=2019:2023&format=json).
   Respons API (HTTP 200): `lastupdated 2026-12-16`, 50 baris (10 negara × 5 tahun), 50/50 nilai
   terisi, rentang mentah 6,452 (Brazil 2019) – 13,0 (Japan 2023); setelah pembulatan 1 desimal
   (ROUND_HALF_UP): 6,5–13,0. Indonesia 7,6 (2019) → 7,5 (2023); Nigeria 12,7 → 11,7; Japan
   11,2 → 13,0; India 6,7 → 6,6; United States 8,7 → 9,2; Germany 11,3 → 12,3.
3. **UN DESA — World Population Prospects**
   (https://population.un.org/wpp/). Halaman resmi (HTTP 200, judul "World Population Prospects")
   adalah sumber utama yang dirujuk metadata (`World Population Prospects, United Nations (UN),
   publisher: UN Population Division`).
4. **UNSD — Demographic and Social Statistics**
   (https://unstats.un.org/unsd/demographic-social/products/vitstats/). Halaman resmi (HTTP 200,
   judul "UNSD — Demographic and Social Statistics") memuat tautan "Civil registration and vital
   statistics" dan "Population and Vital Statistics Report", sesuai organisasi sumber metadata.

### Kebutuhan pengguna

- **Indikator kematian kasar baru**: 34 indikator World Bank sebelumnya sudah mencakup angka
  kematian bayi (`SP.DYN.IMRT.IN`) dan kematian balita (`SH.DYN.MORT`), tetapi belum tingkat
  kematian kasar penduduk (`SP.DYN.CDRT.IN`); indikator ini menambah 50 nilai nyata 1 desimal
  (6,5–13,0) dari UN Population Division / NSO.
- **Rentang lebar & nilai unik**: Indonesia 7,6 → 7,5 (SUM 41,4; PERCENT 99,0; RANK 2,0); Japan
  11,2 → 13,0 (SUM 59,9; PERCENT 116,0; RANK 9,0); Nigeria 12,7 → 11,7 (SUM 61,3; PERCENT 92,0;
  RANK 7,0); India 6,7 → 6,6 (SUM 36,4; PERCENT 99,0; RANK 0,0); United States 8,7 → 9,2 (SUM
  48,4; PERCENT 106,0; RANK 4,0).
- **Integrasi tanpa regresi**: lintas sumber v31 (35 sumber, 3747/3747) memastikan 34 sumber lama
  tetap lulus; audit validasi memakai v31; T124–T144 dipertahankan; T82 label 34 dataset; artefak
  B4 diukur ulang (34 dataset): 836.166 B lokal / 958.094 B biner arsip v0.90.0 (headroom 41.906 B
  ≤1 MB).

### Status usulan sebelumnya

- P52 **diwujudkan (gelombang 31)**: `data/worldbank_crude_death_rate_2019_2023.txt` (indikator
  `SP.DYN.CDRT.IN`, 50 baris, 10 negara × 5 tahun, 1 desimal, lastupdated 2026-12-16) +
  `scripts/benchmark_worldbank_crude_death_rate_tasks.sh` (110/110) +
  `scripts/benchmark_rb2_crosssource_v31.sh` (35 sumber, 3747/3747) + `tests/accept/T144.sh`;
  audit validasi v31; T84 diperbarui; laporan
  `reports/BENCHMARK_WORLDBANK_CRUDE_DEATH_RATE_V1.md`, `reports/RB2_CROSSSOURCE_BENCH_V31.md`.
- P51 rilis v0.90.0 **terbit 2027-01-02 19:06 UTC** (214 aset, audit bagian (a) LULUS; bagian (b)
  verify.sh penuh menyusul dari HOME-4).
- P28 **belum** (`verify.sh` ringkasan JSON — SEKUNDER).
- P1–P4, P6–P52 selesai/diimplementasikan (v0.56.0–v0.90.0 + [Unreleased]).

### Usulan (kandidat siklus 38)

| # | Usulan | Nilai | Klasifikasi |
|---|---|---|---|
| P53 | Lanjutan tiny model T6 (mis. evaluasi pemulihan/refresh atau perluasan bank) | Menutup item core red-bean tiny model | UTAMA |
| P54 | B2 gelombang 32: indikator World Bank ke-35 (mis. `SH.IMM.IDPT` imunisasi DPT) | Menambah data nyata & ketahanan lintas sumber | UTAMA |
| P55 | Rilis v0.91.0 setelah 2–3 item material terkumpul | Menutup increment di artefak rilis | UTAMA |
| P28 | `verify.sh` ringkasan JSON (`--json`/waktu per tes) | Observabilitas verifikasi | SEKUNDER |

**Pilihan siklus berikutnya: P54 (gelombang 32)** — UTAMA, agar v0.91.0 mengumpulkan 2–3 item
material sesuai arahan Captain.

