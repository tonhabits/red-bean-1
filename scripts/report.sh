#!/usr/bin/env bash
# Laporan metrik dari keluaran nyata verify.sh. Tidak ada angka yang ditulis LLM.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=reports/local
M=$OUT/models
R=$OUT/RB1_REPORT.md
RB1=build/rb1
block() { echo; echo "### $1"; echo '```text'; cat "$2"; echo '```'; }
mkdir -p "$M"
rm -f "$M/v3.rbn" "$M/v3.rbn1"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M/v3.rbn" >"$OUT/train_v3.log"
"$RB1" pack "$M/v3.rbn" "$M/v3.rbn1" >"$OUT/pack_v3.log"
"$RB1" eval "$M/v3.rbn" data/experts_v3_validation.txt >"$OUT/eval_v3.log"
"$RB1" eval "$M/v3.rbn1" data/experts_v3_validation.txt >"$OUT/eval_v3_packed.log"
{
    echo "# Laporan Empiris RB1 v0.41.0"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Compiler: $(grep -m1 CMAKE_CXX_COMPILER: build/CMakeCache.txt | cut -d= -f2) $(c++ -dumpfullversion)"
    echo "- Ukuran biner rb1: $(stat -c %s $RB1) byte"
    echo "- Baris peringatan kompilasi: $(grep -c 'warning:' $OUT/build.log || true)"
    echo "- Model dasar: $(stat -c %s $M/base.rbn) byte"
    echo "- Model setelah upgrade: $(stat -c %s $M/upgraded.rbn) byte"
    echo "- Model 15 expert (teks): $(stat -c %s $M/v3.rbn) byte"
    echo "- Model 15 expert (RB1W2): $(stat -c %s $M/v3.rbn1) byte"
    echo
    echo "## Keluaran pengujian"
    block "Model dasar, hold-out" $OUT/eval_base.log
    block "Setelah upgrade, data upgrade_validation" $OUT/eval_upgraded.log
    block "Setelah upgrade, kemampuan lama (validation)" $OUT/eval_retention.log
    block "Upgrade yang sengaja bertentangan (harus ditolak)" $OUT/conflict.log
    block "Model 15 expert, validasi (teks)" $OUT/eval_v3.log
    block "Model 15 expert, validasi (RB1W2)" $OUT/eval_v3_packed.log
    echo
    echo "### Fitur dan bobot aktif"
    echo '```text'
    $RB1 inspect $M/base.rbn
    $RB1 inspect $M/upgraded.rbn
    $RB1 inspect $M/v3.rbn
    $RB1 rbn $M/v3.rbn1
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
    echo "## Expert v3 dan format desimal (model 15 expert)"
    echo
    echo "| Perintah | Keluaran |"
    echo "|---|---|"
    echo "| modus 1 2 2 2 3 4 5 6 7 --sentence | $($RB1 ask $M/v3.rbn modus "1 2 2 2 3 4 5 6 7" --sentence | tr '\n' ' ') |"
    echo "| selisih 4 9 --sentence | $($RB1 ask $M/v3.rbn selisih "4 9" --sentence | tr '\n' ' ') |"
    echo "| persen 1 4 --sentence | $($RB1 ask $M/v3.rbn persen "1 4" --sentence | tr '\n' ' ') |"
    echo "| peringkat 30 10 20 40 --sentence | $($RB1 ask $M/v3.rbn peringkat "30 10 20 40" --sentence | tr '\n' ' ') |"
    echo "| mean 1 2 --decimals 2 --sentence | $($RB1 ask $M/v3.rbn mean "1 2" --decimals 2 --sentence | tr '\n' ' ') |"
    echo "| median 1 2 --decimals 1 --sentence | $($RB1 ask $M/v3.rbn median "1 2" --decimals 1 --sentence | tr '\n' ' ') |"
    echo "| mean 1.5 2.5 --decimals 2 --sentence | $($RB1 ask $M/v3.rbn mean "1.5 2.5" --decimals 2 --sentence | tr '\n' ' ') |"
    echo "| product 1.5 2.5 --decimals 2 | $($RB1 ask $M/v3.rbn product "1.5 2.5" --decimals 2 | tr '\n' ' ') |"
    echo "| jumlahan 2 3 9 --fuzzy | $($RB1 ask $M/v3.rbn jumlahan "2 3 9" --fuzzy | tr '\n' ' ') |"
    echo "| terbesarr 2 3 9 --fuzzy | $($RB1 ask $M/v3.rbn terbesarr "2 3 9" --fuzzy | tr '\n' ' ') |"
    echo "| jumlahan 2 3 9 (tanpa --fuzzy) | $($RB1 ask $M/v3.rbn jumlahan "2 3 9" | tr '\n' ' ') |"
    echo "| tambah 2 3 9 --synonyms | $($RB1 ask $M/v3.rbn tambah "2 3 9" --synonyms | tr '\n' ' ') |"
    echo "| tambah 2 3 9 (tanpa --synonyms) | $($RB1 ask $M/v3.rbn tambah "2 3 9" | tr '\n' ' ') |"
    echo "| explain tambah --synonyms | $($RB1 explain $M/v3.rbn tambah --synonyms | tr '\n' ' ') |"
    echo "| batch tambah --synonyms | $(printf 'tambah | 2 3 9\n' | $RB1 batch $M/v3.rbn --synonyms | tr '\n' ' ') |"
    echo
    echo "## Keterbatasan"
    echo
    echo "- Dataset sangat kecil. Akurasi di atas hanya smoke test, bukan bukti generalisasi."
    echo "- Kosakata instruksi tertutup: kata baru di luar alias/imbuhan ditolak UNKNOWN (C05)."
    echo "- Kata baru pada data upgrade tidak tumpang tindih dengan kata lama, jadi retensi di atas belum menguji forgetting secara berat."
    echo "- 15 expert ditulis tangan; yang dipelajari hanya pemetaan kata ke expert."
    echo "- MODE mengembalikan 0 bila tidak ada modus tunggal; RANK 0-based; PERCENT memakai dua nilai pertama."
    echo "- Masukan desimal fixed-point didukung dengan --decimals 1..6; batas |v| <= 10^12/10^N; eval tetap integer."
    echo "- Pencocokan fuzzy opt-in (--fuzzy) hanya mengoreksi typo (Levenshtein >= 0,75, tunggal); default tetap kosakata tertutup dan sinonim tetap UNKNOWN."
    echo "- Sinonim terkurasi opt-in (--synonyms) memakai data/synonyms.txt; default tetap kosakata tertutup dan bukan generalisasi semantik statistik."
    echo "- Format .rbn tanpa checksum atau tanda tangan."
    echo "- Belum diukur: RAM puncak, latensi, energi, Windows, macOS, perangkat kelas bawah."
    echo
    echo "## Handover ke RB2 dan RB3"
    echo
    echo "- Warisan: data/, tests/accept/, model .rbn (RB1_ROUTER_LAB_V1 / RB1W2), laporan ini."
    echo "- RB2: komposisi beberapa operasi dan pemahaman instruksi di luar pencocokan kata."
    echo "- RB3: format header RBN3CORE belum diputuskan; model RB1 belum interoperabel."
} > "$R"
cat "$R"
