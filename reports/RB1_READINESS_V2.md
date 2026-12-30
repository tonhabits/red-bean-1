# Pemeriksaan Kesiapan RB1/RB2 (v2) — 2026-12-30

Tujuan: merangkum bukti terkini yang dapat diulang di `origin/main` sebagai bahan keputusan owner
untuk menutup tahap RB1/RB2 dan membuka seri Red Bean 2. Dokumen ini **bukan klaim clear**;
keputusan clear tetap milik owner.

## Basis yang diuji

- `origin/main` = `6b8d16f` (merge PR #183, rilis v0.47.0) + rilis ini v0.48.0. Seluruh 48 rilis v0.1.0–v0.48.0
  memiliki direktori `releases/v*/` dengan `SHA256SUMS` yang lolos `check_release_checksums.sh`.
- Mesin: Instabox `tesoci` (Linux x86_64, g++ 14.2.0, CMake 3.31.6).
- Rilis terbaru: v0.47.0 "Cross-Source Benchmark v4 (RB2 B2)" — 123 aset GitHub Release
  (119 berkas rilis/laporan/dokumen + 4 biner Linux `.tar.gz` / Windows `.zip` + `.sha256`).

## Bukti yang lolos (angka dari skrip, bukan manual)

| Pemeriksaan | Hasil | Sumber |
|---|---|---|
| Tes penerimaan `verify.sh` | **T07–T94 LULUS** (79 baris `LULUS T…`), `VERIFIKASI LULUS`, 0 peringatan kompilasi | `scripts/verify.sh` |
| `ctest` | 1/1 passed | `ctest --test-dir build -C Release` |
| Benchmark v0.5–v0.7 | 1.320/1.320 benar per benchmark; hold-out & parafrase & frasa bebas | `scripts/benchmark_v05.sh`–`v07.sh` |
| Benchmark data repo nyata | 7/7 agregat | `scripts/benchmark_realdata.sh` |
| Benchmark lintas sumber v4 | **777/777 tugas dari 8 sumber data nyata** | `scripts/benchmark_rb2_crosssource_v4.sh`, `reports/RB2_CROSSSOURCE_BENCH_V4.md` |
| — World Bank `SP.POP.TOTL` | 110/110 | `benchmark_worldbank_tasks_v2.sh` |
| — World Bank `NY.GDP.PCAP.CD` integer | 110/110 | `benchmark_worldbank_gdp_tasks.sh` |
| — World Bank `NY.GDP.PCAP.CD` 2 desimal | 110/110 | `benchmark_worldbank_gdp_decimal_tasks.sh` |
| — World Bank `SP.URB.TOTL` | 110/110 | `benchmark_worldbank_urban_tasks.sh` |
| — World Bank `SP.RUR.TOTL` | 110/110 | `benchmark_worldbank_rural_tasks.sh` |
| — World Bank `SP.DYN.LE00.IN` 1 desimal | 110/110 | `benchmark_worldbank_life_decimal_tasks.sh` |
| — World Bank `SL.UEM.TOTL.ZS` 2 desimal | 110/110 | `benchmark_worldbank_unemployment_tasks.sh` |
| Ukuran artefak B4 | **772.326 B / 34.603.008 B (2,23%)**, sisa 33.830.682 B | `scripts/benchmark_artifact_size.sh`, `reports/RB2_ARTIFACT_SIZE_V1.md` |
| Checksum rilis | 48 direktori `releases/v*/` OK | `scripts/check_release_checksums.sh` |
| Drift OpenAPI | `OPENAPI_OK paths=16 version=0.47.0` | `scripts/check_openapi.py` |
| Audit validasi | `RB2_AUDIT_OK cross=777/777 sources=8 artifact=772326/34603008 checksums=48 openapi=ok ctest=ok` | `scripts/audit_validation.sh`, `reports/RB2_AUDIT_V1.md` |
| Verifikasi silang HOME-4/REDB-14 | v0.46.0 LULUS tanpa temuan; v0.47.0 menunggu verifikasi silang | `~/.capy/drive/project-red-bean-1/ops/COORDINATION.md` |
| Biner Linux Release | 482.064 B, `rb1 version` → Red Bean 1 v0.47.0 | `build/rb1` |
| Model | 471 B teks / 135 B `RB1W2`, byte-identik v0.2.0–v0.46.0 | `releases/v*/rb1-v*-experts15.rbn*` |
| Aset GitHub v0.47.0 | `sha256sum -c SHA256SUMS` 7/7 OK; arsip Linux & Windows OK; `rb1 version` v0.47.0; `rb1.exe` 390.144 B PE32+ `MZ` | aset GitHub Release v0.47.0 |

## Klaim vs bukti

**Didukung bukti**

- Router perceptron 1-bit + 15 expert deterministik (SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM,
  PRODUCT, MEAN, MEDIAN, GCD, LCM, MODE, DIFF, PERCENT, RANK) dengan format `.rbn` teks dan
  `.rbn1` (`RB1W2`, 4 bit/sisi, 6–15 expert).
- Kosakata instruksi tertutup dengan penolakan `UNKNOWN` untuk kata asing, negasi, dan konflik
  (T07/T08/T15/T23); normalisasi imbuhan/alias Indonesia + sinonim opt-in `--synonyms`.
- Keluaran desimal fixed-point `--decimals N` (0–6) untuk CLI/HTTP/SSE.
- Server HTTP: `/health`, `/v1/models`, `/v1/experts`, `/v1/version`, `/v1/stats`,
  `/v1/stats/reset`, `/v1/ask`, `/v1/explain`, `/v1/chat/completions`, `/v1/completions`,
  `/v1/lut`, `/v1/vault`, `/v1/vault/ask`, `/v1/vault/facts`, `/v1/vault/record`,
  `/v1/vault/compact` (16 path, OpenAPI 3.0 tanpa drift) + SSE + API key + log/rotasi + batas.
- RB2 B1–B4: vault relatif (`vault`, `serve --vault`), benchmark lintas sumber 8 sumber 777/777,
  penguatan data B3 lengkap (add, derive, ask, ask HTTP, record, record batch, record HTTP,
  serve record, ask --record, ask HTTP `record_facts`, facts, facts HTTP, compact, --check,
  --out, compact HTTP), ukuran artefak B4 terukur 2,23% dari plafon 33 MB.
- Integritas rilis: `SHA256SUMS` per rilis, `check_release_checksums.sh`, audit validasi
  menyeluruh, workflow biner Linux+Windows yang meng-upload 4 aset ke setiap GitHub Release.

**Terbatas / bersyarat**

- Semua benchmark adalah aritmetika deterministik atas dataset yang disertakan (sintetis kecil +
  World Bank 2019–2023, 10 negara); tidak ada benchmark penalaran/bahasa umum AA/Epoch-style.
- Data World Bank dibulatkan (integer, 1 desimal, atau 2 desimal) dan disimpan apa adanya;
  hasil hanya berlaku untuk dataset tersebut.
- `MEAN`/`MEDIAN` pada mode integer memotong ke nol (perilaku terdokumentasi).
- Perekaman fakta (`vault record`, `ask --record`, `record_facts`) hanya untuk jawaban integer
  (`--decimals 0`).
- Model tidak belajar hal baru di runtime; yang dipelajari hanya pemetaan kata instruksi → expert.

**Tidak diklaim**

- Bukan LLM, bukan bahasa umum, bukan aplikasi desktop; tidak ada installer.
- Tidak ada klaim generalisasi di luar 8 sumber benchmark yang disertakan.
- Tidak ada klaim interoperabilitas format `RBN3CORE` (RB3).

## Kesenjangan yang tersisa

- Tidak ada benchmark pihak ketiga independen (AA/Epoch-style) — di luar cakupan RB1.
- Kosakata instruksi tertutup (C05) adalah batasan yang diwarisi; ekspansi kosakata butuh
  representasi berbeda (kandidat untuk seri Red Bean 2).
- Dua issue `owner-decision` masih terbuka: #151 dan #142.

## Rekomendasi

1. **Tutup tahap RB1/RB2**: bukti T07–T94, 777/777 dari 8 sumber, artefak 772.326 B (2,23%),
   48 rilis terchecksum, OpenAPI 16 path tanpa drift, biner Linux+Windows terverifikasi, dan
   verifikasi silang HOME-4 tanpa temuan sudah memadai untuk menyatakan RB1/RB2 selesai.
2. **Buka seri Red Bean 2** (repo `tonhabits/red-bean-2`, thread builder + verifikator, automation
   sendiri) sesuai rencana owner 30 Des: mulai dari slice indeks vault + penguatan data dengan
   rilis Linux + Windows sendiri.
3. Keputusan clear dan pembukaan seri Red Bean 2 tetap milik owner.
