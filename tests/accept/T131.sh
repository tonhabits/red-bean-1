#!/usr/bin/env bash
# Tes penerimaan T131: baseline efisiensi RB1 (T0 red-bean tiny model) — artefak, latih, inferensi, kemampuan.
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T131: $*"; fail=1; }

# 1) Mode cepat (tanpa lintas sumber penuh): benchmark PM2.5 110 tugas.
out=$(RB1="$RB1" OUT="$TMP/eff.md" WORK="$TMP/work" EFFICIENCY_SKIP_CROSSSOURCE=1 bash scripts/benchmark_efficiency_baseline.sh 2>&1) || { fail_msg "skrip gagal -> $out"; exit 1; }
grep -qE '^EFFICIENCY_BASELINE_OK total_bytes=[0-9]+ capability=110/110 sources=1 per_MB=[0-9.]+ model_per_MB=[0-9.]+ train_s=[0-9.]+ infer_ms=[0-9.]+ flop_est=[0-9]+$' <<<"$out" || fail_msg "ringkasan salah: $out"

python3 - "$TMP/eff.md" <<'PY' || fail_msg "laporan efisiensi tidak lengkap"
import re, sys
text = open(sys.argv[1]).read()
assert "# Baseline Efisiensi RB1 (T0" in text, text
assert "| Kemampuan / byte (artefak) |" in text
assert "| Kemampuan / byte (model .rbn + .rbn1) |" in text
assert "| Waktu latih model 15 expert |" in text
assert "| Latensi inferensi CLI |" in text
assert "ESTIMASI KASAR" in text
assert "RB1 bukan LLM" in text
assert re.search(r"^\| \*\*Total\*\* \| \*\*[0-9]+\*\* \|", text, re.M), text
PY

# 2) Biner tidak ada -> exit non-zero.
if RB1="$TMP/tidak-ada" OUT="$TMP/x.md" WORK="$TMP/w2" EFFICIENCY_SKIP_CROSSSOURCE=1 bash scripts/benchmark_efficiency_baseline.sh >/dev/null 2>&1; then
    fail_msg "skrip tidak gagal saat biner tidak ada"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T131 OK"
