#!/usr/bin/env bash
# Laporan metrik dari keluaran nyata verify.sh. Tidak ada angka yang ditulis LLM.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=reports/local
M=$OUT/models
R=$OUT/RB1_REPORT.md
RB1=build/rb1
block() { echo; echo "### $1"; echo '```text'; cat "$2"; echo '```'; }
{
    echo "# Laporan Empiris RB1 v0.1.0"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Compiler: $(grep -m1 CMAKE_CXX_COMPILER: build/CMakeCache.txt | cut -d= -f2) $(c++ -dumpfullversion)"
    echo "- Ukuran biner rb1: $(stat -c %s $RB1) byte"
    echo "- Baris peringatan kompilasi: $(grep -c 'warning:' $OUT/build.log || true)"
    echo "- Model dasar: $(stat -c %s $M/base.rbn) byte"
    echo "- Model setelah upgrade: $(stat -c %s $M/upgraded.rbn) byte"
    echo
    echo "## Keluaran pengujian"
    block "Model dasar, hold-out" $OUT/eval_base.log
    block "Setelah upgrade, data upgrade_validation" $OUT/eval_upgraded.log
    block "Setelah upgrade, kemampuan lama (validation)" $OUT/eval_retention.log
    block "Upgrade yang sengaja bertentangan (harus ditolak)" $OUT/conflict.log
    echo
    echo "### Fitur dan bobot aktif"
    echo '```text'
    $RB1 inspect $M/base.rbn
    $RB1 inspect $M/upgraded.rbn
    echo '```'
    echo
    echo "## Perilaku yang teramati (input: 2 3 9)"
    echo
    echo "| Instruksi | Keluaran |"
    echo "|---|---|"
    for q in "jangan jumlahkan" "jumlahkan terbesar" "energi jumlahkan" "jumlah" "jumlahkanlah" "sum"; do
        echo "| $q | $($RB1 ask $M/upgraded.rbn "$q" "2 3 9") |"
    done
    echo
    echo "## Keterbatasan"
    echo
    echo "- Dataset sangat kecil. Akurasi di atas hanya smoke test, bukan bukti generalisasi."
    echo "- Router mencocokkan kata persis: tidak ada sinonim, imbuhan, atau tata bahasa."
    echo "- Kata baru pada data upgrade tidak tumpang tindih dengan kata lama, jadi retensi di atas belum menguji forgetting secara berat."
    echo "- Enam expert ditulis tangan; yang dipelajari hanya pemetaan kata ke expert."
    echo "- Format .rbn tanpa checksum atau tanda tangan."
    echo "- Belum diukur: RAM puncak, latensi, energi, Windows, macOS, perangkat kelas bawah."
    echo
    echo "## Handover ke RB2 dan RB3"
    echo
    echo "- Warisan: data/, tests/accept/, model .rbn (RB1_ROUTER_LAB_V1), laporan ini."
    echo "- RB2: komposisi beberapa operasi dan pemahaman instruksi di luar pencocokan kata."
    echo "- RB3: format header RBN3CORE belum diputuskan; model RB1 belum interoperabel."
} > "$R"
cat "$R"
