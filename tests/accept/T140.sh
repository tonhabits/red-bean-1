#!/usr/bin/env bash
# Tes penerimaan T140: benchmark pemulihan perilaku & refresh (T5 red-bean tiny model) — T3/T2/T4 terpadu.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T140: $*"; fail=1; }

# 1) Benchmark: 3 prototipe, rasio pemulihan 1.000, biaya ASUMSI $0, waktu refresh terukur.
out=$(RB1="$RB1" OUT="$TMP/t5.md" WORK="$TMP/work" bash scripts/benchmark_behavior_recovery.sh 2>&1) || { fail_msg "benchmark gagal -> $out"; exit 1; }
grep -qE '^BEHAVIOR_RECOVERY_OK prototypes=3 mean_recovery=1\.000 total_refresh_s=[0-9]+\.[0-9][0-9] max_refresh_s=[0-9]+\.[0-9][0-9] cost_usd=0\.00$' <<<"$out" || fail_msg "ringkasan salah: $out"

# 2) Laporan memuat tabel 3 prototipe + catatan kejujuran.
[[ -s "$TMP/t5.md" ]] || fail_msg "laporan kosong"
grep -q '| T3 Artifact Distillation (bank artefak) | 20 | 4/20 (20.0%) | 20/20 (100.0%) | 20/20 | 1.00 |' "$TMP/t5.md" || fail_msg "baris T3 salah"
grep -q '| T2 Kurasi data textbook (latih 2 epoch) | 15 | 1/15 (6.7%) | 15/15 (100.0%) | 15/15 | 1.00 |' "$TMP/t5.md" || fail_msg "baris T2 salah"
grep -q '| T4 Distilasi output reasoning (latih 2 epoch) | 14 | 4/14 (28.6%) | 14/14 (100.0%) | 14/14 | 1.00 |' "$TMP/t5.md" || fail_msg "baris T4 salah"
grep -q 'Rata-rata rasio pemulihan perilaku (siswa/target): \*\*1.00\*\*' "$TMP/t5.md" || fail_msg "rata-rata pemulihan salah"
grep -q 'ASUMSI \$0' "$TMP/t5.md" || fail_msg "label ASUMSI biaya hilang"
grep -q 'target < 1 hari = 86.400 dtk: LULUS' "$TMP/t5.md" || fail_msg "batas refresh < 1 hari hilang"
grep -q 'SIMULASI' "$TMP/t5.md" || fail_msg "label SIMULASI guru hilang"
grep -q 'bukan klaim benchmark absolut' "$TMP/t5.md" || fail_msg "catatan kejujuran waktu hilang"
grep -q 'hold-out 15: base 1/15, siswa 1/15, bank 0/15' "$TMP/t5.md" || fail_msg "catatan hold-out T4 hilang"

# 3) Biner tidak ada -> exit non-zero.
if RB1="$TMP/tidak-ada-rb1" OUT="$TMP/x.md" WORK="$TMP/w2" bash scripts/benchmark_behavior_recovery.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat biner tidak ada"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T140 OK"
