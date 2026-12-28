# Autoloop Instabox RB1 v1 (2026-12-28)

Program perawatan otonom **self-hosted di Instabox** (bukan Capy automation) untuk menjaga RB1
tetap terverifikasi dan mesin tetap aktif. Berjalan sebagai systemd user timer di mesin
`instabox-tesoci`.

## Komponen

- `scripts/instabox-autoloop.sh` — loop utama:
  1. lock `flock` agar tidak tumpang tindih;
  2. `git fetch origin main`; bila checkout `main` bersih, `git pull --ff-only`;
  3. `bash scripts/verify.sh` (timeout 300 dtk) → `VERIFY_OK`/`VERIFY_FAIL`;
  4. bila verify lulus: `scripts/benchmark_fuzzy.sh` dan `scripts/benchmark_synonyms.sh`;
  5. memastikan `instabox-keepbusy.service` aktif;
  6. menulis `status.json` dan log ke `/data/home/.capy/autoloop/`.
- `scripts/install-instabox-autoloop.sh` — memasang symlink `~/.capy/bin/rb1-autoloop.sh`,
  unit `rb1-autoloop.service`, dan timer `rb1-autoloop.timer` (`OnCalendar=*:5/15`,
  offset 5 menit dari `instabox-heartbeat.timer` yang berjalan di `:00/:15/:30/:45`).

## Status dan log

- `/data/home/.capy/autoloop/status.json` — commit, `verify_rc`, `verify_duration_s`,
  `benchmark_fuzzy_rc`, `benchmark_synonyms_rc`, `runs_total`, `consecutive_ok`,
  `last_success_at`, `last_failure_at`, `updated_at`.
- `/data/home/.capy/autoloop/autoloop.log` — ringkasan tiap run.
- `/data/home/.capy/autoloop/verify.log`, `bench_fuzzy.log`, `bench_synonyms.log`.

## Pemasangan

```sh
bash scripts/install-instabox-autoloop.sh
systemctl --user list-timers rb1-autoloop.timer --no-pager
systemctl --user start rb1-autoloop.service
cat /data/home/.capy/autoloop/status.json
```

## Bukti

- `bash -n scripts/instabox-autoloop.sh scripts/install-instabox-autoloop.sh` → OK.
- Timer terpasang dan aktif di `instabox-tesoci` (`rb1-autoloop.timer`, jadwal `:05/:20/:35/:50`).
- Run uji `systemctl --user start rb1-autoloop.service` (2026-12-28T00:57:23Z, commit `5657c2c`):
  `VERIFY_OK`, `BENCH fuzzy_rc=0 synonyms_rc=0`, `status.json` → `verify_rc=0`,
  `benchmark_fuzzy_rc=0`, `benchmark_synonyms_rc=0`.
- Tidak memakai Capy automation official; tidak menyimpan kredensial di repo.

## Batasan

- Loop deterministik: verifikasi, benchmark, dan status — bukan penulis fitur otomatis.
- Hanya berjalan saat mesin Instabox hidup; `instabox-heartbeat.timer` tetap menjaga siklus
  hidup mesin.
