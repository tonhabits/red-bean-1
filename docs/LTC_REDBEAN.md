# LTC untuk Red Bean 1 (klaster red-bean, profil `red-bean`)

**Status:** arahan owner 30 Des 2026 19:38 WIB — klaster red-bean (red-bean-1, red-bean-3,
red-bean-2..5) menjadi **proprietary** (pilot mulai sekarang, proprietary penuh awal
Februari 2027). Standar **Local Trusted Core (LTC)** wajib; **freepi dilarang permanen**
untuk klaster red-bean (semua kelas, termasuk K1). Jalur model tetap Capy free-with-ads
(Zona B); Zona C (ZDR berbayar) belum dipakai.

Panduan sumber: `~/.capy/ltc/INTEGRATION-REDBEAN.md` dan
`~/.capy/drive/captain-mr-albertisno/plans/standar-local-trusted-core.md` (Zona A).

## Aturan keras

1. **Jangan pernah menaruh raw K3 di prompt, commit, issue, PR, log, atau snapshot** —
   termasuk kode proprietary yang belum publik, kredensial/kunci, data pribadi, isi
   email/surat, kontrak, dan data bisnis belum publik.
2. **K3 hanya diproses di Zona A (LTC).** Yang boleh keluar ke Zona B hanya turunan:
   label kelas, alasan (nama pola/keyword), teks teredaksi `[REDACTED:…]`, hash sha256,
   agregat tanpa data mentah.
3. **Freepi dilarang permanen.** Semua panggilan policy memakai `profile="red-bean"`:
   `policy_check(cls, "freepi", profile="red-bean")` selalu `allowed: false`
   (`REDBEAN_FREEPI_FORBIDDEN`).
4. **Rahasia tidak pernah di repo/log** — simpan di Zona A (`~/.capy/ltc/data` 0700/0600)
   atau environment variable.
5. **Setiap pemrosesan K3 tercatat di audit log LTC** (`ltc audit verify`).

## Isi folder `ltc/` di repo ini

Salinan LTC v0.2.1 (lihat `ltc/VERSION`) yang dibutuhkan untuk CI standalone dan gate:

- `ltc/ltc_core.py`, `ltc/ltc_client.py`, `ltc/ltc_server.py`, `ltc/ltc_cli.py` — inti,
  client, service HTTP localhost, CLI (`classify`, `redact`, `hash`, `audit`,
  `policy check`, `process`, `token rotate`).
- `ltc/tests/ci_acceptance.sh` — acceptance standalone (tanpa sudo/systemd): unit test,
  server health + egress guard, acceptance (a)–(e) + rotasi token, load test, demo alur
  thread, demo alur red-bean, tes red-bean, healthcheck, audit verify.
- `ltc/examples/redbean_flow_demo.py`, `ltc/tests/test_redbean_flow.py` — contoh dan tes
  alur red-bean (classify → redact → policy check → process; freepi ditolak).
- `ltc/scripts/healthcheck.sh` — healthcheck service.

## CI

`.github/workflows/ltc-acceptance.yml` menjalankan `bash ltc/tests/ci_acceptance.sh`
di setiap push/PR (tanpa sudo, tanpa systemd; server standalone di port localhost bebas
dengan `LTC_HOME` terisolasi 0700/0600). `tests/accept/T109.sh` menjalankan acceptance
yang sama dari `scripts/verify.sh` dan menguji gate pre-commit.

## Gate pre-commit

`scripts/ltc_gate.py` memindai perubahan staged — baris yang ditambahkan pada berkas yang
diubah + seluruh isi berkas baru — atau daftar `--files` (isi penuh) lewat service LTC di
`127.0.0.1:8795` (`LTC_URL`/`LTC_TOKEN` bisa menimpa) dengan
`process(zone="B", profile="red-bean")`:

- K3 dengan redaksi > 0 (rahasia/PII mentah yang cocok pola) → commit ditolak;
- policy freepi untuk K1/K2/K3 harus `false` (`REDBEAN_FREEPI_FORBIDDEN`);
- folder `ltc/` (vendored LTC + fixture sintetis) dilewati.

```sh
git add <berkas>
python3 scripts/ltc_gate.py
# LTC gate: OK (profile red-bean, freepi dilarang, N berkas dipindai)
```

## Perintah LTC berguna

```sh
python3 ltc/ltc_cli.py policy check --class K3 --zone B --profile red-bean                 # exit 3 (K3_ONLY_ZONE_A)
python3 ltc/ltc_cli.py policy check --class K3 --zone B --profile red-bean --derivative    # exit 0 (K3_DERIVATIVE_ONLY)
python3 ltc/ltc_cli.py policy check --class K1 --zone freepi --profile red-bean            # exit 3 (REDBEAN_FREEPI_FORBIDDEN)
python3 ltc/ltc_cli.py process --zone B --profile red-bean --file dokumen.txt
python3 ltc/ltc_cli.py audit tail --limit 20
python3 ltc/ltc_cli.py audit verify
bash ltc/tests/ci_acceptance.sh
```

## Batas jujur

- LTC bukan isolasi kriptografis terhadap agent ber-`sudo`/`docker` di instabox; ini
  "aman secara default" setara kolom secret Capy.
- Klasifikasi/redaksi adalah heuristik regex + keyword deterministik (bisa false
  positive/negative). Kode/dokumen proprietary tanpa pola harus ditandai
  `proprietary`/`rahasia`/`belum publik` atau diperlakukan K3 secara eksplisit.
- Gate hanya menolak K3 yang terdeteksi pola (`total_redactions > 0`); kepatuhan untuk
  tidak menyalin data mentah tetap tanggung jawab pemanggil.
- `profile="red-bean"` menolak freepi hanya untuk pemanggil yang menyertakan profil itu;
  thread/repo red-bean wajib selalu menyertakannya dan tidak memanggil freepi di luar LTC.
- Repo `tonhabits/red-bean-1` saat ini masih PUBLIC dengan berkas `LICENSE` Apache-2.0;
  konversi visibilitas/lisensi proprietary adalah keputusan owner/Captain.
