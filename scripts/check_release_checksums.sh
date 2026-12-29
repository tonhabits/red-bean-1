#!/usr/bin/env bash
# Periksa konsistensi SHA256SUMS di semua direktori releases/v*/ (termasuk data/ bila ada).
# Pemakaian: bash scripts/check_release_checksums.sh
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
dirs=0
for dir in releases/v*/; do
    [[ -f "$dir/SHA256SUMS" ]] || continue
    dirs=$((dirs + 1))
    if (cd "$dir" && sha256sum -c SHA256SUMS >/dev/null 2>&1); then
        echo "OK ${dir%/}"
    else
        echo "GAGAL ${dir%/}"
        (cd "$dir" && sha256sum -c SHA256SUMS 2>&1 | grep -v ': OK' | sed 's/^/  /') || true
        fail=1
    fi
done
if [[ "$dirs" -eq 0 ]]; then
    echo "GAGAL tidak ada direktori rilis dengan SHA256SUMS"
    exit 1
fi
echo "RELEASE_CHECKSUMS_OK dirs=${dirs}"
if [[ "$fail" -ne 0 ]]; then exit 1; fi
