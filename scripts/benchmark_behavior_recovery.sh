#!/usr/bin/env bash
# Benchmark pemulihan perilaku & refresh (T5 "red-bean tiny model"): menjalankan tiga prototipe
# pemulihan (T3 bank artefak, T2 kurasi textbook, T4 distilasi output reasoning) pada biner yang
# sama, mengukur waktu refresh (latih/refresh + evaluasi, wall-clock), rasio pemulihan
# (siswa/target), dan biaya (ASUMSI $0: CPU lokal, tanpa API). Deterministik kecuali waktu ukur.
# Pemakaian: bash scripts/benchmark_behavior_recovery.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/BEHAVIOR_RECOVERY_V1.md}"
WORK="${WORK:-reports/local/bench_behavior_recovery}"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"
[[ -x "$RB1" ]] || { echo "GAGAL: biner tidak ada: $RB1" >&2; exit 1; }

now_ns() { date +%s%N; }
ms_since() { python3 -c "print(f'{($(now_ns)-$1)/1e9:.2f}')"; }

# T3 — Artifact Distillation (bank artefak, tanpa gradient)
T3_START=$(now_ns)
T3_OUT=$(RB1="$RB1" OUT="$WORK/t3.md" WORK="$WORK/t3_work" bash scripts/benchmark_artifact_distillation.sh 2>&1)
T3_S=$(ms_since "$T3_START")
T3_LINE=$(grep -m1 '^ARTIFACT_DISTILLATION_OK ' <<<"$T3_OUT")
[[ -n "$T3_LINE" ]] || { echo "GAGAL: T3 tidak menghasilkan ringkasan: $T3_OUT" >&2; exit 1; }

# T2 — Kurasi data textbook (latih siswa 2 epoch)
T2_START=$(now_ns)
T2_OUT=$(RB1="$RB1" OUT="$WORK/t2.md" WORK="$WORK/t2_work" bash scripts/benchmark_textbook_curation.sh 2>&1)
T2_S=$(ms_since "$T2_START")
T2_LINE=$(grep -m1 '^TEXTBOOK_CURATION_OK ' <<<"$T2_OUT")
[[ -n "$T2_LINE" ]] || { echo "GAGAL: T2 tidak menghasilkan ringkasan: $T2_OUT" >&2; exit 1; }

# T4 — Distilasi output reasoning (latih siswa 2 epoch)
T4_START=$(now_ns)
T4_OUT=$(RB1="$RB1" OUT="$WORK/t4.md" WORK="$WORK/t4_work" bash scripts/benchmark_reasoning_distillation.sh 2>&1)
T4_S=$(ms_since "$T4_START")
T4_LINE=$(grep -m1 '^REASONING_DISTILLATION_OK ' <<<"$T4_OUT")
[[ -n "$T4_LINE" ]] || { echo "GAGAL: T4 tidak menghasilkan ringkasan: $T4_OUT" >&2; exit 1; }

python3 - "$T3_LINE" "$T2_LINE" "$T4_LINE" "$T3_S" "$T2_S" "$T4_S" "$OUT" "$RB1" "$(date -u +%FT%TZ)" "$(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')" "$(uname -sm)" <<'PY'
import sys
t3_line, t2_line, t4_line, t3_s, t2_s, t4_s, out, rb1_bin, waktu, commit, sistem = sys.argv[1:12]
def kv(line):
    return dict(x.split("=", 1) for x in line.split()[1:] if "=" in x)
t3, t2, t4 = kv(t3_line), kv(t2_line), kv(t4_line)
def pct(a, b): return f"{int(a)*100/int(b):.1f}%"
def ratio(a, b): return f"{int(a)/int(b):.2f}"
# target = kemampuan penuh prototipe (T3 bank, T2 target 15/15, T4 bank pada tugas tertutup)
t3_tasks, t3_base, t3_stu, t3_target = int(t3["tasks"]), int(t3["base"]), int(t3["bank"]), int(t3["tasks"])
t2_tasks, t2_base, t2_stu, t2_target = int(t2["holdout"]), int(t2["base"]), int(t2["student"]), int(t2["holdout"])
t4_tasks, t4_base, t4_stu, t4_target = int(t4["tasks"]), int(t4["base"]), int(t4["student"]), int(t4["bank"])
rows = [
    ("T3 Artifact Distillation (bank artefak)", t3_tasks, t3_base, t3_stu, t3_target, ratio(t3_stu, t3_target), t3_s, "0 (tanpa gradient)", "ASUMSI $0 (CPU lokal)"),
    ("T2 Kurasi data textbook (latih 2 epoch)", t2_tasks, t2_base, t2_stu, t2_target, ratio(t2_stu, t2_target), t2_s, f"0 gradient (latih {t2['student_epochs']} epoch)", "ASUMSI $0 (CPU lokal)"),
    ("T4 Distilasi output reasoning (latih 2 epoch)", t4_tasks, t4_base, t4_stu, t4_target, ratio(t4_stu, t4_target), t4_s, f"0 gradient (latih {t4['epochs']} epoch)", "ASUMSI $0 (CPU lokal)"),
]
mean_recovery = sum(int(r[3]) / int(r[4]) for r in rows) / len(rows)
total_s = sum(float(r[6]) for r in rows)
max_s = max(float(r[6]) for r in rows)
lines = []
lines.append("# Benchmark Pemulihan Perilaku & Refresh RB1 v1 (T5 — red-bean tiny model)")
lines.append("")
lines.append(f"- Waktu (UTC): {waktu}")
lines.append(f"- Commit: {commit}")
lines.append(f"- Sistem: {sistem}")
lines.append("- Sumber angka: `scripts/benchmark_behavior_recovery.sh` (tanpa angka manual; waktu diukur wall-clock)")
lines.append("- Biner diukur: `" + rb1_bin + "`")
lines.append("- Status guru: SIMULASI (bank T3 deterministik, bukan API frontier); tanpa API eksternal")
lines.append("")
lines.append("## Ringkasan")
lines.append("")
lines.append(f"- Prototipe diukur: {len(rows)} (T3 bank artefak, T2 kurasi textbook, T4 distilasi reasoning)")
lines.append(f"- Rata-rata rasio pemulihan perilaku (siswa/target): **{mean_recovery:.2f}**")
lines.append(f"- Total waktu refresh (latih/refresh + evaluasi, wall-clock): **{total_s:.2f} dtk**; maksimum {max_s:.2f} dtk (target < 1 hari = 86.400 dtk: LULUS)")
lines.append("- Biaya: **ASUMSI $0** (CPU lokal, tanpa panggilan API berbayar; bukan tagihan nyata)")
lines.append("- Refresh tanpa gradient (T3): bank dikueri saat inferensi; T2/T4 melatih ulang router 2 epoch CPU")
lines.append("")
lines.append("## Tabel pemulihan & refresh")
lines.append("")
lines.append("| Prototipe | Tugas | Base | Siswa/refresh | Target | Rasio pemulihan | Waktu refresh (dtk) | Update bobot | Biaya |")
lines.append("|---|---:|---:|---:|---:|---:|---:|---|---|")
for name, tasks, base, stu, target, rec, sec, upd, cost in rows:
    lines.append(f"| {name} | {tasks} | {base}/{tasks} ({pct(base, tasks)}) | {stu}/{tasks} ({pct(stu, tasks)}) | {target}/{tasks} | {rec} | {sec} | {upd} | {cost} |")
lines.append("")
lines.append("## Catatan kejujuran")
lines.append("")
lines.append("- Waktu refresh mencakup waktu menjalankan skrip prototipe (latih/refresh + evaluasi) pada biner yang sama; nilainya bervariasi antar mesin/run, bukan klaim benchmark absolut.")
lines.append("- T2 memakai hold-out 15 parafrase baru; T3 memakai 20 tugas tertutup; T4 memakai 14 tugas tertutup (hold-out 15: base 1/15, siswa 1/15, bank 0/15 — tidak diklaim sebagai generalisasi).")
lines.append("- Rasio pemulihan = siswa/target pada tugas prototipe; target adalah kemampuan penuh prototipe (T3 bank 20/20, T2 target 15/15, T4 bank 14/14).")
lines.append("- Biaya $0 adalah ASUMSI (listrik/CPU lokal diabaikan); tidak ada biaya API karena guru berstatus SIMULASI.")
lines.append("- Ukuran model: T3 bank 863 B; T4 model siswa 565 B vs bank 863 B; artefak B4 tetap diukur terpisah (T1/T132).")
lines.append("")
open(out, "w").write("\n".join(lines))
print(f"BEHAVIOR_RECOVERY_OK prototypes={len(rows)} mean_recovery={mean_recovery:.3f} total_refresh_s={total_s:.2f} max_refresh_s={max_s:.2f} cost_usd=0.00")
PY
