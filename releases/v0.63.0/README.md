# Red Bean 1 v0.63.0 — Gate & CI LTC untuk klaster red-bean (profil `red-bean`) + status proprietary (Research Artifact)

**Bukan LLM dan bukan aplikasi desktop.** RB1 adalah artefak riset C++20: router perceptron
kecil (bobot integer, fitur unigram + normalisasi imbuhan/alias Indonesia) + **15 expert
deterministik**. Yang dipelajari hanya pemetaan kata instruksi → expert.

**Status proprietary (pilot):** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean
(red-bean-1, red-bean-3, red-bean-2..5) menjadi proprietary (pilot mulai sekarang, proprietary
penuh awal Februari 2027). Standar Local Trusted Core (LTC) wajib; freepi dilarang permanen.
Lihat `docs/LTC_REDBEAN.md` di repo.

Rilis ini mengikuti pola *open-weight*: **source code + bobot model (`.rbn` / `.rbn1`) +
model card + laporan**. Tidak ada installer desktop; biner dibangun dari source.

## Isi rilis

| Berkas | Ukuran | Keterangan |
|---|---:|---|
| `rb1-v0.63.0-experts15.rbn` | 471 B | Model teks `RB1_ROUTER_LAB_V1`: 15 fitur, 30 bobot nonzero, 15 expert |
| `rb1-v0.63.0-experts15.rbn1` | 135 B | Model biner `RB1W2` (4 bit/sisi, 15 expert) |
| `data/aliases.txt` | 340 B | Tabel alias default (dibaca relatif dari direktori kerja) |
| `data/synonyms.txt` | 870 B | Tabel sinonim opt-in `--synonyms` |
| `RB1_MODEL_CARD.md` | — | Model card v0.63.0 |
| `RB1_REPORT.md` | — | Laporan empiris dari `scripts/report.sh` |
| `SHA256SUMS` | — | Checksum SHA-256 berkas rilis |
| `README.md` | — | Berkas ini |

Bobot model **identik byte-per-byte** dengan v0.2.0–v0.62.0 (pelatihan deterministik).

## Yang baru di v0.63.0

- **Gate & CI LTC (profil `red-bean`)** — kepatuhan standar Local Trusted Core untuk klaster
  red-bean:
  - Salinan LTC v0.2.1 di `ltc/`: `ltc_core.py`, `ltc_client.py`, `ltc_server.py`,
    `ltc_cli.py`, `VERSION`, `tests/ci_acceptance.sh`, `tests/test_unit.py`,
    `tests/test_acceptance.py`, `tests/load_test.py`, `tests/test_redbean_flow.py`,
    `examples/thread_flow_demo.py`, `examples/redbean_flow_demo.py`, `scripts/healthcheck.sh`.
  - `.github/workflows/ltc-acceptance.yml`: menjalankan `bash ltc/tests/ci_acceptance.sh`
    di setiap push/PR (standalone, tanpa sudo/systemd, `LTC_HOME` terisolasi 0700/0600) →
    `LTC CI ACCEPTANCE: PASS` (9 langkah PASS).
  - `scripts/ltc_gate.py`: gate pre-commit — memindai berkas staged (atau `--files`) lewat
    `process(zone="B", profile="red-bean")`; K3 dengan redaksi > 0 ditolak; policy freepi untuk
    K1/K2/K3 harus `false` (`REDBEAN_FREEPI_FORBIDDEN`); folder `ltc/` dilewati.
  - `docs/LTC_REDBEAN.md`: aturan keras (raw K3 hanya Zona A, turunan teredaksi/hash ke
    Zona B, freepi dilarang permanen, audit log), cara pakai CI/gate/CLI, batas jujur.
- **Tes baru T109** (`tests/accept/T109.sh`): `ci_acceptance.sh` PASS, berkas integrasi +
  workflow, gate berkas bersih (OK) vs berkas K3 sintetis (tolak), policy K3 mentah → B
  (`K3_ONLY_ZONE_A`), turunan K3 → B (`K3_DERIVATIVE_ONLY`), freepi K1/K2/K3 ditolak
  (`REDBEAN_FREEPI_FORBIDDEN`), K3 → Zona A boleh, audit hash chain valid tanpa data mentah.
- **Dokumen**: catatan status proprietary (pilot) di README; `docs/INSIGHTS.md` siklus 7
  catatan implementasi v0.63.0 (adopsi LTC, bukan siklus riset baru); dua frasa publik dihaluskan ("peta arah"; "berjalan di browser") menghindari false
  positive pola `address_street` LTC.
- Fitur sebelumnya tetap: `rb1 batch --csv` + INSIGHTS siklus 7 (v0.62.0), audit HTTP
  `POST /v1/ask` `round` + `expect` + INSIGHTS siklus 6 (v0.61.0), benchmark lintas sumber v11
  1547/1547 dari 15 sumber + INSIGHTS siklus 5 (v0.60.0), `rb1 batch --expect` /
  `--expect-file` + `--round` di batch (v0.59.0), `rb1 ask --round` (v0.58.0), `rb1 ask
  --from-file` (v0.57.0), audit hasil `rb1 ask --expect` + smoke test rilis dari arsip
  (v0.56.0); OpenAPI 16 path; model card `Benchmark Version` = `verify.sh` T07–T109.
- **Tes penerimaan T07–T109**; `verify.sh` → `VERIFIKASI LULUS`.

## Cara pakai

```sh
# Build dari source (CMake 3.20+, compiler C++20)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --parallel 2
ctest --test-dir build -C Release --output-on-failure

bash scripts/verify.sh
bash scripts/audit_validation.sh
# RB2_AUDIT_OK cross=1547/1547 sources=15 artifact=825388/34603008 checksums=63 openapi=ok ctest=ok

# LTC: acceptance standalone + gate pre-commit (service LTC di 127.0.0.1:8795)
bash ltc/tests/ci_acceptance.sh
python3 scripts/ltc_gate.py
```

## Kompatibilitas

- Format model: `.rbn` (teks) dan `.rbn1` (`RB1W2`) tetap kompatibel dengan v0.2.0–v0.62.0.
- Bobot: 471 B teks / 135 B `RB1W2`, byte-identik dengan semua rilis sebelumnya.
- Biner Linux v0.63.0: **504.704 B** (tidak berubah dari v0.62.0; 0 peringatan kompilasi).
- Ukuran artefak B4: 825.388 B (2,39%) dari plafon 33 MB, sisa 33.777.620 B.

## Batasan

- LTC bukan isolasi kriptografis terhadap agent ber-`sudo`/`docker` di instabox; klasifikasi/
  redaksi adalah heuristik regex + keyword deterministik (bisa false positive/negative). Gate
  hanya menolak K3 yang terdeteksi pola (`total_redactions > 0`).
- Repo `tonhabits/red-bean-1` saat ini masih PUBLIC dengan berkas `LICENSE` Apache-2.0;
  konversi visibilitas/lisensi proprietary adalah keputusan owner/Captain.
- Benchmark tetap aritmetika deterministik atas dataset yang disertakan; tidak mengklaim
  generalisasi di luar 15 sumber ini.
