# Checkpoint Validasi Akhir Bulan RB2 — 30 Desember 2026

Audit menyeluruh hari validasi (28–31 Des): bukti diukur ulang dari repo dan biner yang dibangun
dari source pada commit ini.

## Ringkasan

| Pemeriksaan | Hasil | Status |
|---|---|---|
| Tes penerimaan (`verify.sh`) | T07–T89 LULUS (`T89 OK`) | OK |
| `ctest` | 1/1 passed | OK |
| Peringatan kompilasi | 0 | OK |
| Benchmark lintas sumber v3 | 667/667 dari 7 sumber data nyata | OK |
| Benchmark lintas sumber v1 / v2 | 447/447 (5 sumber) / 557/557 (6 sumber) | OK |
| Ukuran artefak B4 | 761.397 B dari plafon 34.603.008 B (2,20%), sisa 33.841.611 B | OK |
| Checksum rilis (`check_release_checksums.sh`) | semua direktori `releases/v*/` OK | OK |
| Drift OpenAPI (`check_openapi.py`) | `OPENAPI_OK paths=15 version=0.42.0` | OK |
| Biner Linux Release | 477.232 B, `rb1 version` → Red Bean 1 v0.42.0 | OK |
| Bobot model | 471 B teks / 135 B `RB1W2`, byte-identik v0.2.0–v0.41.0 | OK |
| Proses `rb1 serve` tertinggal | 0 | OK |
| Verifikasi silang HOME-4/REDB-14 | v0.41.0 LULUS, tanpa temuan; OPE-7 ditutup | OK |

## Cakupan fitur RB2 (Desember)

- **B1 vault relatif**: `rb1 vault`, `serve --vault`, `GET /v1/vault` (T69–T70).
- **B2 benchmark lintas sumber**: v1 447/447 (5 sumber, T77), v2 557/557 (+rural, T81), v3 667/667
  (+harapan hidup 1 desimal, T83); dataset World Bank `SP.POP.TOTL`, `NY.GDP.PCAP.CD` integer &
  2 desimal, `SP.URB.TOTL`, `SP.RUR.TOTL`, `SP.DYN.LE00.IN`.
- **B3 penguatan data**: `rb1 vault add` (T71), `rb1 vault derive` (T72), benchmark vault (T73),
  `rb1 vault ask` (T74), `POST /v1/vault/ask` (T75), `rb1 vault record` (T76), `record --batch`
  (T78), `POST /v1/vault/record` (T79), `serve --record-facts` (T80), `rb1 vault facts` (T85),
  `GET /v1/vault/facts` (T86), `rb1 vault compact` (T87), `--check` (T88), `--out` (T89).
- **B4 ukuran artefak**: `scripts/benchmark_artifact_size.sh` (T82) — 761.397 B (2,20%) dari 33 MB.
- **Integritas rilis & CI**: `scripts/check_release_checksums.sh` + OPE-7 (T82), audit validasi
  menyeluruh `scripts/audit_validation.sh` (T84), workflow biner Linux+Windows `release-binaries.yml`
  (PR #161), `CHANGELOG.md` lengkap, rilis v0.24.0–v0.42.0 dengan aset Linux `.tar.gz` + Windows
  `.zip` + `.sha256`.

## Perintah reproduksi

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
bash scripts/verify.sh
bash scripts/audit_validation.sh
bash scripts/check_release_checksums.sh
python3 scripts/check_openapi.py
```

## Catatan

- Seluruh angka di atas berasal dari keluaran skrip (`verify.sh`, `audit_validation.sh`,
  `benchmark_rb2_crosssource_v3.sh`, `benchmark_artifact_size.sh`, `check_release_checksums.sh`,
  `check_openapi.py`), tanpa angka manual.
- Tidak ada issue `verification-finding` terbuka; tidak ada blocker untuk lanjut ke paket RB2
  berikutnya atau seri Red Bean 2 setelah owner menyatakan RB1 selesai.
