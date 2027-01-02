#!/usr/bin/env bash
# Tes penerimaan T133: prototipe Artifact Distillation (T3 red-bean tiny model) — base vs bank artefak, tanpa gradient.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T133: $*"; fail=1; }

# 1) Bank artefak: 22 entri, format 3 kolom, status SIMULASI guru.
entries=$(grep -vc '^#' scripts/artifact_bank_v1.txt || true)
[[ "$entries" == "22" ]] || fail_msg "jumlah entri bank bukan 22 ($entries)"
grep -q 'SIMULASI guru' scripts/artifact_bank_v1.txt || fail_msg "bank tanpa label SIMULASI guru"
bad=$(grep -v '^#' scripts/artifact_bank_v1.txt | awk -F'|' 'NF != 3 { c++ } END { print c + 0 }')
[[ "$bad" == "0" ]] || fail_msg "ada entri bank bukan 3 kolom: $bad"

# 2) Benchmark: base 4/20, dengan bank 20/20, recovery 1.00.
out=$(RB1="$RB1" OUT="$TMP/distill.md" WORK="$TMP/work" bash scripts/benchmark_artifact_distillation.sh 2>&1) || { fail_msg "benchmark gagal -> $out"; exit 1; }
grep -qE '^ARTIFACT_DISTILLATION_OK tasks=20 base=4 bank=20 recovery=1\.00 bank_entries=22$' <<<"$out" || fail_msg "ringkasan salah: $out"
grep -q 'RB1 tanpa bank (base): 4/20 benar (20.0%)' "$TMP/distill.md" || fail_msg "baris base salah"
grep -q 'RB1 dengan bank artefak: 20/20 benar (100.0%)' "$TMP/distill.md" || fail_msg "baris bank salah"
grep -q 'Gradient update: 0' "$TMP/distill.md" || fail_msg "catatan gradient hilang"
grep -q 'SIMULASI guru' "$TMP/distill.md" || fail_msg "label SIMULASI guru hilang di laporan"
grep -q '| tambahin | SUM | UNKNOWN (SALAH) | jumlahkan → SUM (BENAR) |' "$TMP/distill.md" || fail_msg "baris tambahin salah"
grep -q '| mediannya | MEDIAN | MEDIAN (BENAR) | median → MEDIAN (BENAR) |' "$TMP/distill.md" || fail_msg "baris mediannya salah"

# 3) Model tidak ada -> exit non-zero.
if RB1="$RB1" MODEL="$TMP/tidak-ada.rbn" OUT="$TMP/x.md" WORK="$TMP/w2" bash scripts/benchmark_artifact_distillation.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat model tidak ada"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T133 OK"
