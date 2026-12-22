#!/usr/bin/env bash
# Cetak tugas teratas yang belum dicentang dalam format GITHUB_OUTPUT.
set -euo pipefail
cd "$(dirname "$0")/.."
line=$(grep -m1 -E '^- \[ \] T[0-9]+ \((auto|agent)\)' PLAN_RB1.md || true)
echo "task=$(sed -nE 's/^- \[ \] (T[0-9]+) .*/\1/p' <<<"$line")"
echo "kind=$(sed -nE 's/^- \[ \] T[0-9]+ \((auto|agent)\).*/\1/p' <<<"$line")"
