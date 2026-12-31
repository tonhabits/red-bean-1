# Pemeriksaan Kesiapan RB1/RB2 (v3) — 2026-12-31

Tujuan: merangkum bukti terkini yang dapat diulang di `origin/main` sebagai bahan keputusan owner
untuk menutup tahap RB1/RB2 dan membuka seri Red Bean 2. Dokumen ini **bukan klaim clear**;
keputusan clear tetap milik owner.

## Basis yang diuji

- `origin/main` = `951161f` (merge PR #210, rilis v0.73.0 "Benchmark lintas sumber v14 (P18:
  belanja kesehatan World Bank) + INSIGHTS siklus 17").
- Seluruh 73 rilis v0.1.0–v0.73.0 memiliki direktori `releases/v*/` dengan `SHA256SUMS` yang
  lolos `check_release_checksums.sh` (`RELEASE_CHECKSUMS_OK dirs=73`).
- Mesin: Instabox `tesoci` (Linux x86_64, g++ 14.2.0, CMake 3.31.6).
- Rilis terbaru: v0.73.0 — 149 aset GitHub Release (145 berkas rilis/laporan/dokumen + 4 biner
  Linux `.tar.gz` / Windows `.zip` + `.sha256` dari `release-binaries.yml` run 52913819412).
- Tes penerimaan: 104 berkas `tests/accept/T*.sh` (T07–T119) + `ctest` 1/1; 129 berkas
  `reports/*.md`; 17 dataset World Bank 2019–2023.

## Bukti yang lolos (angka dari skrip, bukan manual)

| Pemeriksaan | Hasil | Sumber |
|---|---|---|
| Tes penerimaan `verify.sh` | **T07–T119 LULUS** (104 baris `LULUS T…`), `VERIFIKASI LULUS`, 0 peringatan kompilasi | `scripts/verify.sh` |
| `ctest` | 1/1 passed | `ctest --test-dir build -C Release` |
| Benchmark v0.5–v0.7 | 1.320/1.320 benar per benchmark; hold-out & parafrase & frasa bebas | `scripts/benchmark_v05.sh`–`v07.sh` |
| Benchmark data repo nyata | 7/7 agregat | `scripts/benchmark_realdata.sh` |
| Benchmark lintas sumber v14 | **1877/1877 tugas dari 18 sumber data nyata** | `scripts/benchmark_rb2_crosssource_v14.sh`, `reports/RB2_CROSSSOURCE_BENCH_V14.md` |
| — World Bank `SP.POP.TOTL` | 110/110 | `benchmark_worldbank_tasks_v2.sh` |
| — World Bank `NY.GDP.PCAP.CD` integer | 110/110 | `benchmark_worldbank_gdp_tasks.sh` |
| — World Bank `NY.GDP.PCAP.CD` 2 desimal | 110/110 | `benchmark_worldbank_gdp_decimal_tasks.sh` |
| — World Bank `SP.URB.TOTL` | 110/110 | `benchmark_worldbank_urban_tasks.sh` |
| — World Bank `SP.RUR.TOTL` | 110/110 | `benchmark_worldbank_rural_tasks.sh` |
| — World Bank `SP.DYN.LE00.IN` 1 desimal | 110/110 | `benchmark_worldbank_life_decimal_tasks.sh` |
| — World Bank `SL.UEM.TOTL.ZS` 2 desimal | 110/110 | `benchmark_worldbank_unemployment_tasks.sh` |
| — World Bank `SL.TLF.CACT.ZS` 1 desimal | 110/110 | `benchmark_worldbank_labor_tasks.sh` |
| — World Bank `SL.TLF.CACT.FE.ZS` 1 desimal | 110/110 | `benchmark_worldbank_female_labor_tasks.sh` |
| — World Bank `SL.UEM.1524.ZS` 2 desimal | 110/110 | `benchmark_worldbank_youth_tasks.sh` |
| — World Bank `SL.TLF.CACT.MA.ZS` 1 desimal | 110/110 | `benchmark_worldbank_male_labor_tasks.sh` |
| — World Bank `IT.NET.USER.ZS` 1 desimal | 110/110 | `benchmark_worldbank_internet_tasks.sh` |
| — World Bank `EN.GHG.CO2.PC.CE.AR5` 1 desimal | 110/110 | `benchmark_worldbank_co2_tasks.sh` |
| — World Bank `EG.ELC.ACCS.ZS` 1 desimal | 110/110 | `benchmark_worldbank_electricity_tasks.sh` |
| — World Bank `AG.LND.FRST.K2` 1 desimal | 110/110 | `benchmark_worldbank_forest_tasks.sh` |
| — World Bank `FP.CPI.TOTL.ZG` 1 desimal | 110/110 | `benchmark_worldbank_inflation_tasks.sh` |
| — World Bank `SH.XPD.CHEX.GD.ZS` 1 desimal | 110/110 | `benchmark_worldbank_health_tasks.sh` |
| Ukuran artefak B4 | **850.026 B / 34.603.008 B (2,46%)**, sisa 33.752.982 B, 17 dataset World Bank | `scripts/benchmark_artifact_size.sh`, `reports/RB2_ARTIFACT_SIZE_V1.md` |
| Checksum rilis | 73 direktori `releases/v*/` OK | `scripts/check_release_checksums.sh` |
| Drift OpenAPI | `OPENAPI_OK paths=16 version=0.73.0` | `scripts/check_openapi.py` |
| Audit validasi | `RB2_AUDIT_OK cross=1877/1877 sources=18 artifact=850026/34603008 checksums=73 openapi=ok ctest=ok` | `scripts/audit_validation.sh`, `reports/RB2_AUDIT_V1.md` |
| Verifikasi silang HOME-4/REDB-14 | v0.72.0 dan v0.73.0 LULUS tanpa temuan (v0.73.0 diverifikasi 06:54 UTC: verify T07–T119, v14 1877/1877, audit checksums=73, 149 aset, smoke arsip lengkap OK); audit 72 rilis 71/72 bersih (OPE-9 low historis v0.1.0) | `~/.capy/drive/project-red-bean-1/ops/COORDINATION.md` |
| Biner Linux lokal | 513.232 B, `rb1 version` → Red Bean 1 v0.73.0 | `build/rb1` |
| Model | 471 B teks / 135 B `RB1W2`, byte-identik v0.2.0–v0.72.0 | `releases/v*/rb1-v*-experts15.rbn*` |
| Aset GitHub v0.73.0 | `sha256sum -c SHA256SUMS` 7/7 OK; arsip Linux & Windows + sidecar OK; smoke arsip Linux: biner CI 640.104 B, `--version` v0.73.0, `selftest` SELFTEST PASS, `tests/accept/T119.sh` → `T119 OK`; `rb1.exe` 417.280 B PE32+ x86-64 | aset GitHub Release v0.73.0 |

## Yang bertambah sejak kesiapan v2 (v0.48.0 → v0.73.0)

- **INSIGHTS P1–P18 diwujudkan** (siklus 1–17 di `docs/INSIGHTS.md`): audit hasil `--expect`
  (CLI/HTTP/vault), angka dari berkas `--from-file` (ask, vault ask, batch, vault record),
  mode pembulatan `--round`, audit batch `--expect`/`--expect-file`/`BATCH_AUDIT_JSON`/`--allow-beda`,
  CSV RFC 4180 + `--csv --out`, sinonim opt-in, `vault facts`/`compact`/`compact --check`/`--out`
  + HTTP, LTC gate + CI `ltc-acceptance.yml`.
- **B2 melebar dari 8 → 18 sumber**: 17 indikator World Bank nyata × 110 tugas (termasuk inflasi
  dengan nilai negatif/nol dan belanja kesehatan 1 desimal) + agregat repo, total 1877/1877.
- **Integritas & tata kelola**: 73 rilis terchecksum, audit validasi menyeluruh (ctest +
  benchmark lintas sumber + ukuran + checksum + OpenAPI), LTC profile red-bean (freepi dilarang),
  smoke test arsip rilis Linux/Windows tiap rilis, `rb1 vault record --from-file`.
- **Saudara arsitektur baru**: Sprint 0 CSTLR-CPM selesai di repo publik terpisah
  `tonhabits/cstlr-cpm` (Rust std-only, proof-trace hash chain, KG SQLite, TLR Kleinberg/z-score/
  anti-slop, CLI `cstlr`, 42 cek acceptance, LTC gate + CI hijau; verifikasi silang HOME-4 LULUS
  dengan 3 catatan non-blocking). Additive — tidak mengubah arsitektur RB1/RB3.

## Klaim vs bukti

**Didukung bukti**

- Router perceptron 1-bit + 15 expert deterministik (SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM,
  PRODUCT, MEAN, MEDIAN, GCD, LCM, MODE, DIFF, PERCENT, RANK) dengan format `.rbn` teks dan
  `.rbn1` (`RB1W2`, 4 bit/sisi, 6–15 expert).
- Kosakata instruksi tertutup dengan penolakan `UNKNOWN` untuk kata asing, negasi, dan konflik
  (T07/T08/T15/T23); normalisasi imbuhan/alias Indonesia + sinonim opt-in `--synonyms`.
- Keluaran desimal fixed-point `--decimals N` (0–6) untuk CLI/HTTP/SSE + mode `--round`
  `half-up|half-even|trunc`; audit `--expect` numerik ter-normalisasi.
- Server HTTP: 16 path OpenAPI 3.0 tanpa drift (`/health`, `/v1/models`, `/v1/experts`,
  `/v1/version`, `/v1/stats`, `/v1/stats/reset`, `/v1/ask`, `/v1/explain`,
  `/v1/chat/completions`, `/v1/completions`, `/v1/lut`, `/v1/vault`, `/v1/vault/ask`,
  `/v1/vault/facts`, `/v1/vault/record`, `/v1/vault/compact`) + SSE + API key + log/rotasi + batas.
- RB2 B1–B4: vault relatif, penguatan data B3 lengkap (add, derive, ask, ask HTTP, record,
  record batch, record HTTP, serve record, ask --record, ask HTTP `record_facts`, facts,
  facts HTTP, compact, --check, --out, compact HTTP, record `--from-file`), benchmark lintas
  sumber 18 sumber 1877/1877, ukuran artefak B4 2,46% dari plafon 33 MB.
- Integritas rilis: `SHA256SUMS` per rilis, `check_release_checksums.sh` 73 direktori, audit
  validasi menyeluruh, workflow biner Linux+Windows + smoke arsip tiap rilis.
- Tata kelola LTC: gate pre-commit profil red-bean (K3 ditolak, freepi dilarang) + CI
  `ltc-acceptance.yml` standalone PASS.

**Terbatas / bersyarat**

- Semua benchmark adalah aritmetika deterministik atas dataset yang disertakan (sintetis kecil +
  World Bank 2019–2023, 10 negara); tidak ada benchmark penalaran/bahasa umum AA/Epoch-style.
- Data World Bank dibulatkan (integer, 1 desimal, atau 2 desimal) dan disimpan apa adanya;
  hasil hanya berlaku untuk dataset tersebut.
- `MEAN`/`MEDIAN` pada mode integer memotong ke nol (perilaku terdokumentasi).
- Perekaman fakta (`vault record`, `ask --record`, `record_facts`) hanya untuk jawaban integer
  (`--decimals 0`).
- Model tidak belajar hal baru di runtime; yang dipelajari hanya pemetaan kata instruksi → expert.
- Satu temuan historis low OPE-9 di rilis v0.1.0 (README tidak terunggah + model card aset beda
  dari `SHA256SUMS`); tidak memengaruhi rilis berjalan.

**Tidak diklaim**

- Bukan LLM, bukan bahasa umum, bukan aplikasi desktop; tidak ada installer.
- Tidak ada klaim generalisasi di luar 18 sumber benchmark yang disertakan.
- Tidak ada klaim interoperabilitas format `RBN3CORE` (RB3).

## Kesenjangan yang tersisa

- Tidak ada benchmark pihak ketiga independen (AA/Epoch-style) — di luar cakupan RB1.
- Kosakata instruksi tertutup (C05) adalah batasan yang diwarisi; ekspansi kosakata butuh
  representasi berbeda (kandidat untuk seri Red Bean 2).
- Dua issue `owner-decision` masih terbuka: #151 dan #142.
- OPE-9 historis v0.1.0 (low, opsional).

## Rekomendasi

1. **Tutup tahap RB1/RB2**: bukti T07–T119, 1877/1877 dari 18 sumber, artefak 850.026 B (2,46%),
   73 rilis terchecksum, OpenAPI 16 path tanpa drift, biner Linux+Windows terverifikasi dengan
   smoke arsip, LTC gate/CI hijau, dan verifikasi silang HOME-4 tanpa temuan blocker sudah memadai
   untuk menyatakan RB1/RB2 selesai.
2. **Buka seri Red Bean 2** (repo `tonhabits/red-bean-2`, thread builder + verifikator, automation
   sendiri) sesuai rencana owner 30 Des: mulai dari slice indeks vault + penguatan data dengan
   rilis Linux + Windows sendiri.
3. **Jalur CSTLR-CPM berjalan paralel sebagai repo terpisah** (`tonhabits/cstlr-cpm`, Sprint 0
   selesai); Sprint 1 (Datalog + ekspor/impor JSONL RB1/RB3 + rilis biner) dijadwalkan terpisah
   tanpa mengubah arsitektur RB1/RB3.
4. Keputusan clear dan pembukaan seri Red Bean 2 tetap milik owner.
