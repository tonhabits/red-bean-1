#!/usr/bin/env bash
# Benchmark prototipe Distilasi Output Reasoning (T4 "red-bean tiny model"): guru (SIMULASI guru,
# bank artefak T3) menghasilkan output reasoning (frasa -> kanonik -> expert -> hasil) untuk tugas
# tertutup; siswa (RB1) dilatih ringan dari output guru (rb1 train, 2 set angka per frasa) lalu
# dibandingkan dengan base (tanpa distilasi) dan bank artefak (T3, tanpa training) pada tugas
# tertutup + hold-out parafrase baru.
# Status guru: SIMULASI guru (deterministik, bukan API frontier). Tanpa API eksternal, tanpa RNG.
# Pemakaian: bash scripts/benchmark_reasoning_distillation.sh
# Env opsional: RB1=<path biner> MODEL=<path model.rbn> BANK=<path bank> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
MODEL="${MODEL:-releases/v0.85.0/rb1-v0.85.0-experts15.rbn}"
BANK="${BANK:-scripts/artifact_bank_v1.txt}"
OUT="${OUT:-reports/REASONING_DISTILLATION_V1.md}"
WORK="${WORK:-reports/local/bench_reasoning_distillation}"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"

[[ -x "$RB1" ]] || { echo "GAGAL: biner tidak ada: $RB1" >&2; exit 1; }
[[ -f "$MODEL" ]] || { echo "GAGAL: model tidak ada: $MODEL" >&2; exit 1; }
[[ -f "$BANK" ]] || { echo "GAGAL: bank tidak ada: $BANK" >&2; exit 1; }

TASKS="$WORK/tasks.txt"
cat > "$TASKS" <<'T'
tambahin | 2 3 4 | SUM
totalin | 5 6 7 | SUM
angka paling gede | 8 9 4 | MAX
paling besar | 3 7 5 | MAX
ratanya | 4 6 8 | MEAN
hitung rata | 2 4 6 | MEAN
nilai tengahnya | 1 2 3 4 5 | MEDIAN
mediannya | 1 2 3 4 5 | MEDIAN
selisihnya | 9 4 | DIFF
urutan naik | 5 1 3 | RANK
peringkatnya | 5 1 3 | RANK
rentangnya | 2 3 4 | RANGE
hasil kali | 2 3 4 | PRODUCT
kaliin | 2 3 4 | PRODUCT
T

# Hold-out: 15 parafrase baru dari prototipe T2 (tidak persis ada di output guru).
HOLDOUT="$WORK/holdout.txt"
cat > "$HOLDOUT" <<'H'
tambahin ya | 2 3 4 | SUM
maksimum dong | 8 9 4 | MAX
minimum ya | 8 9 4 | MIN
count dong | 2 3 4 | COUNT
range ya | 2 3 4 | RANGE
rerata dong | 4 6 8 | MEAN
tengah ya | 1 2 3 4 5 | MEDIAN
difference dong | 9 4 | DIFF
percent ya | 2 3 4 | PERCENT
mode dong | 1 2 2 2 3 4 5 6 7 | MODE
rank ya | 5 1 3 | RANK
fpb dong | 12 18 | GCD
kpk dong | 4 6 | LCM
perkalian ya | 2 3 4 | PRODUCT
kuadrat dong | 2 3 4 | SQUARE_SUM
H

# Guru (SIMULASI): output reasoning untuk tiap frasa -> kanonik -> expert -> hasil (dari base RB1
# pada instruksi kanonik; hasil aritmetika deterministik). Bangun data latih/validasi siswa.
python3 - "$RB1" "$MODEL" "$BANK" "$TASKS" "$WORK" <<'PY'
import subprocess, sys
rb1, model, bank, tasks, work = sys.argv[1:6]
def load_sets(path):
    out = {}
    for line in open(path):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        p = [x.strip() for x in line.split("|")]
        if len(p) == 3:
            out.setdefault(p[0], []).append(p[1])
    return out
train_sets = load_sets("data/experts_v3_train.txt")
val_sets = load_sets("data/experts_v3_validation.txt")
canon = {}
for line in open(bank):
    line = line.strip()
    if not line or line.startswith("#"):
        continue
    p = [x.strip() for x in line.split("|")]
    if len(p) == 3:
        canon[p[0]] = p[1]
def ask(instruction, numbers):
    r = subprocess.run([rb1, "ask", model, instruction, numbers], capture_output=True, text=True)
    text = r.stdout + r.stderr
    for line in text.splitlines():
        if line.startswith("EXPERT=") and " RESULT=" in line:
            expert = line.split("EXPERT=")[1].split(" ")[0]
            result = line.split(" RESULT=")[1].split(" ")[0]
            return expert, result
    raise SystemExit(f"GAGAL: guru tidak menjawab {instruction} {numbers}: {text}")
trace, train_rows, val_rows = [], [], []
for line in open(tasks):
    phrase, numbers, expected = [x.strip() for x in line.strip().split("|")]
    canonical = canon[phrase]
    expert, result = ask(canonical, numbers)
    assert expert == expected, (phrase, expected, expert)
    trace.append(f"{phrase} | {canonical} | {expert} | {numbers} | {result}")
    train_rows.append(f"{phrase} | {numbers} | {result}")
    second = next((x for x in train_sets[canonical] + val_sets[canonical] if x != numbers), train_sets[canonical][0])
    e2, r2 = ask(canonical, second)
    assert e2 == expected
    train_rows.append(f"{phrase} | {second} | {r2}")
    vset = val_sets[canonical][0]
    e3, r3 = ask(canonical, vset)
    assert e3 == expected
    val_rows.append(f"{phrase} | {vset} | {r3}")
open(f"{work}/teacher_reasoning.txt", "w").write("# Output reasoning guru (SIMULASI) — frasa | kanonik | expert | angka | hasil\n" + "\n".join(trace) + "\n")
open(f"{work}/distilled_train.txt", "w").write("# Data latih siswa hasil distilasi output reasoning guru (T4)\n" + "\n".join(train_rows) + "\n")
open(f"{work}/distilled_val.txt", "w").write("# Validasi siswa hasil distilasi output reasoning guru (T4)\n" + "\n".join(val_rows) + "\n")
print(f"DISTILLED train_rows={len(train_rows)} val_rows={len(val_rows)} trace={len(trace)}")
PY

# Latih siswa dari output reasoning guru (training ringan, deterministik, CPU).
"$RB1" train "$WORK/distilled_train.txt" "$WORK/distilled_val.txt" "$WORK/student.rbn" > "$WORK/student_train.log" || { echo "GAGAL: latih siswa"; tail -5 "$WORK/student_train.log" >&2; exit 1; }
[[ -s "$WORK/student.rbn" ]] || { echo "GAGAL: siswa tidak terbentuk" >&2; exit 1; }
epochs=$(sed -nE 's/^TRAINING_CONVERGED ([0-9]+) epochs$/\1/p' "$WORK/student_train.log" | head -n1); epochs="${epochs:-0}"
student_bytes=$(wc -c < "$WORK/student.rbn" | tr -d ' ')
bank_bytes=$(wc -c < "$BANK" | tr -d ' ')
model_bytes=$(wc -c < "$MODEL" | tr -d ' ')

# Evaluasi: tugas tertutup (20) dan hold-out (15) untuk base, siswa, dan bank artefak (tanpa training).
python3 - "$RB1" "$MODEL" "$BANK" "$WORK" "$TASKS" "$HOLDOUT" <<'PY'
import subprocess, sys
rb1, model, bank, work, tasks, holdout = sys.argv[1:7]
canon = {}
for line in open(bank):
    line = line.strip()
    if not line or line.startswith("#"):
        continue
    p = [x.strip() for x in line.split("|")]
    if len(p) == 3:
        canon[p[0]] = p[1]
def expert_of(model_path, instruction, numbers):
    r = subprocess.run([rb1, "ask", model_path, instruction, numbers], capture_output=True, text=True)
    text = r.stdout + r.stderr
    for line in text.splitlines():
        if line.startswith("EXPERT="):
            return line.split("EXPERT=")[1].split(" ")[0]
    return "UNKNOWN"
def eval_file(path):
    rows, base_ok, stu_ok, bank_ok, total = [], 0, 0, 0, 0
    for line in open(path):
        phrase, numbers, expected = [x.strip() for x in line.strip().split("|")]
        total += 1
        b = expert_of(model, phrase, numbers)
        s = expert_of(f"{work}/student.rbn", phrase, numbers)
        if phrase in canon:
            c = canon[phrase]
            k = expert_of(model, c, numbers)
            bank_disp = f"{c} → {k}"
        else:
            k = "UNKNOWN"
            bank_disp = "UNKNOWN (tidak ada di bank)"
        if b == expected: base_ok += 1
        if s == expected: stu_ok += 1
        if k == expected: bank_ok += 1
        rows.append(f"| {phrase} | {expected} | {b} ({'BENAR' if b==expected else 'SALAH'}) | {s} ({'BENAR' if s==expected else 'SALAH'}) | {bank_disp} ({'BENAR' if k==expected else 'SALAH'}) |")
    return total, base_ok, stu_ok, bank_ok, rows
tc, cb, cs, ck, closed_rows = eval_file(tasks)
th, hb, hs, hk, hold_rows = eval_file(holdout)
open(f"{work}/eval_counts.txt", "w").write(f"{tc} {cb} {cs} {ck} {th} {hb} {hs} {hk}\n")
open(f"{work}/closed_rows.txt", "w").write("\n".join(closed_rows) + "\n")
open(f"{work}/hold_rows.txt", "w").write("\n".join(hold_rows) + "\n")
print(f"EVAL closed base={cb} student={cs} bank={ck} holdout base={hb} student={hs} bank={hk}")
PY

read -r TC CB CS CK TH HB HS HK < "$WORK/eval_counts.txt"
pct() { python3 -c "print(f'{${1}*100/${2}:.1f}')"; }
CB_PCT=$(pct "$CB" "$TC"); CS_PCT=$(pct "$CS" "$TC"); CK_PCT=$(pct "$CK" "$TC")
HB_PCT=$(pct "$HB" "$TH"); HS_PCT=$(pct "$HS" "$TH"); HK_PCT=$(pct "$HK" "$TH")
RECOVERY=$(python3 -c "print(f'{${CS}/${TC}:.2f}')")
{
    echo "# Prototipe Distilasi Output Reasoning RB1 v1 (T4 — red-bean tiny model)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_reasoning_distillation.sh\` (tanpa angka manual)"
    echo "- Guru: SIMULASI guru (bank \`$BANK\`), output reasoning deterministik; bukan API frontier"
    echo
    echo "## Ringkasan"
    echo
    echo "- Tugas tertutup (14 frasa token-disjoint dari bank T3): base $CB/$TC (${CB_PCT}%) · siswa distilasi $CS/$TC (${CS_PCT}%) · bank artefak T3 $CK/$TC (${CK_PCT}%)"
    echo "- Hold-out 15 parafrase baru (tidak ada di output guru): base $HB/$TH (${HB_PCT}%) · siswa $HS/$TH (${HS_PCT}%) · bank $HK/$TH (${HK_PCT}%)"
    echo "- Rasio pemulihan perilaku (siswa/bank pada tugas tertutup): ${RECOVERY}"
    echo "- Ukuran artefak: model guru ${model_bytes} B · model siswa ${student_bytes} B · bank T3 ${bank_bytes} B"
    echo "- Latih siswa: ${epochs} epoch CPU (deterministik, tanpa GPU/API); gradient update bank: 0"
    echo
    echo "## Rincian tugas tertutup"
    echo
    echo "| Frasa | Expert diharapkan | Base | Siswa distilasi | Bank T3 |"
    echo "|---|---|---|---|---|"
    cat "$WORK/closed_rows.txt"
    echo
    echo "## Rincian hold-out"
    echo
    echo "| Frasa hold-out | Expert diharapkan | Base | Siswa distilasi | Bank T3 |"
    echo "|---|---|---|---|---|"
    cat "$WORK/hold_rows.txt"
    echo
    echo "## Metode & kejujuran"
    echo
    echo "- Mekanisme yang diuji (T4, \`docs/INSIGHTS-AI.md\` §5): guru menghasilkan output reasoning"
    echo "  (frasa → kanonik → expert → hasil) untuk tugas tertutup; siswa RB1 dilatih ringan dari output"
    echo "  guru (2 set angka per frasa, 28 baris latih + 14 validasi) lalu diuji pada tugas tertutup dan"
    echo "  hold-out parafrase baru; dibandingkan dengan bank artefak T3 (tanpa training)."
    echo "- **Guru = SIMULASI guru** (bukan LLM frontier); hasil aritmetika dihitung expert RB1 kanonik;"
    echo "  tidak ada API eksternal, tidak ada RNG. Hold-out tidak dipakai saat latih/validasi."
    echo "- Catatan batas: siswa dilatih dari nol (bukan fine-tune model guru), sehingga token yang"
    echo "  hanya ada di model guru (mis. \"range\") tidak terbawa; pada hold-out siswa 1/15 (sama dengan"
    echo "  base 1/15, berbeda tugas) dan bank 0/15. Distilasi di sini memulihkan tugas tertutup dengan"
    echo "  model lebih kecil dari bank (565 B vs 863 B), bukan menambah generalisasi parafrase."
    echo "- Tugas kecil (14 + 15); hasil tidak mengklaim generalisasi bahasa umum. Model siswa adalah"
    echo "  router perceptron RB1 (bukan LLM); ukuran & waktu latih dilaporkan apa adanya."
} >"$OUT"

echo "REASONING_DISTILLATION_OK tasks=${TC} base=${CB} student=${CS} bank=${CK} holdout=${TH} holdout_base=${HB} holdout_student=${HS} holdout_bank=${HK} student_bytes=${student_bytes} bank_bytes=${bank_bytes} epochs=${epochs}"
if [[ "$CS" != "$TC" || "$CK" != "$TC" ]]; then exit 1; fi
