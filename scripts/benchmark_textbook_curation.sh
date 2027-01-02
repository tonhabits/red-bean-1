#!/usr/bin/env bash
# Benchmark prototipe kurasi data "textbook" (T2 "red-bean tiny model"): guru (RB1 hasil latih
# standar) memberi label pada instruksi kanonik; data terkurasi menambah varian parafrase;
# siswa (router hasil latih ulang) diuji pada parafrase hold-out yang TIDAK ada di data latih.
# Deterministik, tanpa API eksternal, tanpa gradient dari model lain.
# Pemakaian: bash scripts/benchmark_textbook_curation.sh
# Env opsional: RB1=<path biner> OUT=<path laporan> WORK=<folder kerja>
set -euo pipefail
cd "$(dirname "$0")/.."
RB1="${RB1:-build/rb1}"
OUT="${OUT:-reports/TEXTBOOK_CURATION_V1.md}"
WORK="${WORK:-reports/local/bench_textbook_curation}"
rm -rf "$WORK"
mkdir -p "$WORK" "$(dirname "$OUT")"
[[ -x "$RB1" ]] || { echo "GAGAL: biner tidak ada: $RB1" >&2; exit 1; }

# 1) Guru: model 15 expert hasil latih standar (data asli)
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$WORK/teacher.rbn" > "$WORK/teacher_train.log"
[[ -s "$WORK/teacher.rbn" ]] || { echo "GAGAL: guru tidak terbentuk" >&2; exit 1; }

# 2) Kurasi data textbook: 15 expert x 4 varian instruksi x 2 set angka = 120 baris latih,
#    label hasil dihitung oleh guru dari instruksi kanonik (bukan angka manual).
python3 - "$RB1" "$WORK" <<'PY'
import subprocess, sys
rb1, work = sys.argv[1], sys.argv[2]
teacher = f"{work}/teacher.rbn"
# expert: (kanonik, [varian latih], [angka set])
# Angka latih/validasi diambil dari dataset standar agar setiap pasangan input unik
# mengidentifikasi satu expert (syarat induksi expert RB1).
def load_sets(path):
    out = {}
    for line in open(path):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        parts = [x.strip() for x in line.split("|")]
        if len(parts) != 3:
            continue
        out.setdefault(parts[0], []).append(parts[1])
    return out
train_sets = load_sets("data/experts_v3_train.txt")
val_sets = load_sets("data/experts_v3_validation.txt")
spec = {
 "SUM": ("jumlahkan", ["jumlahkan", "tambahin", "totalin"]),
 "MAX": ("terbesar", ["terbesar", "maksimum", "tertinggi"]),
 "MIN": ("terkecil", ["terkecil", "minimum", "terendah"]),
 "COUNT": ("banyaknya", ["banyaknya", "count", "banyak"]),
 "RANGE": ("rentang", ["rentang", "range", "jangkauan"]),
 "MEAN": ("mean", ["mean", "rerata", "average"]),
 "MEDIAN": ("median", ["median", "tengah", "medianya"]),
 "DIFF": ("selisih", ["selisih", "difference", "kurang"]),
 "PERCENT": ("persen", ["persen", "percent", "persentase"]),
 "MODE": ("modus", ["modus", "mode", "frekuensi"]),
 "RANK": ("peringkat", ["peringkat", "rank", "urutan"]),
 "GCD": ("gcd", ["gcd", "fpb", "pembagi"]),
 "LCM": ("lcm", ["lcm", "kpk", "kelipatan"]),
 "PRODUCT": ("product", ["product", "perkalian", "produk"]),
 "SQUARE_SUM": ("energi", ["energi", "kuadrat", "square"]),
}
def ask(instruction, numbers):
    out = subprocess.run([rb1, "ask", teacher, instruction, numbers], capture_output=True, text=True)
    text = out.stdout + out.stderr
    for line in text.splitlines():
        if line.startswith("EXPERT=") and " RESULT=" in line:
            return line.split(" RESULT=")[1].split(" ")[0]
    raise SystemExit(f"GAGAL: guru tidak menjawab {instruction} {numbers}: {text}")
train_rows, val_rows = [], []
for exp, (canon, variants) in spec.items():
    for numbers in train_sets[canon]:
        res = ask(canon, numbers)
        for v in variants:
            train_rows.append(f"{v} | {numbers} | {res}")
    # validasi textbook: instruksi kanonik dengan angka validasi standar
    for numbers in val_sets[canon]:
        res = ask(canon, numbers)
        val_rows.append(f"{canon} | {numbers} | {res}")
open(f"{work}/curated_train.txt", "w").write("# Kurasi textbook T2 — label dari guru RB1 kanonik\n" + "\n".join(train_rows) + "\n")
open(f"{work}/curated_val.txt", "w").write("# Validasi kurasi textbook T2\n" + "\n".join(val_rows) + "\n")
# Holdout: parafrase baru yang tidak ada persis di data latih, tetapi berbagi token dengan varian.
holdout = [
 ("tambahin ya", "2 3 4", "SUM"), ("maksimum dong", "8 9 4", "MAX"),
 ("minimum ya", "8 9 4", "MIN"), ("count dong", "2 3 4", "COUNT"),
 ("range ya", "2 3 4", "RANGE"), ("rerata dong", "4 6 8", "MEAN"),
 ("tengah ya", "1 2 3 4 5", "MEDIAN"), ("difference dong", "9 4", "DIFF"),
 ("percent ya", "2 3 4", "PERCENT"), ("mode dong", "1 2 2 2 3 4 5 6 7", "MODE"),
 ("rank ya", "5 1 3", "RANK"), ("fpb dong", "12 18", "GCD"),
 ("kpk dong", "4 6", "LCM"), ("perkalian ya", "2 3 4", "PRODUCT"),
 ("kuadrat dong", "2 3 4", "SQUARE_SUM"),
]
with open(f"{work}/holdout.txt", "w") as f:
    for phrase, numbers, exp in holdout:
        f.write(f"{phrase}|{numbers}|{exp}\n")
open(f"{work}/counts.txt","w").write(f"{len(train_rows)} {len(val_rows)} {len(holdout)}\n")
print(f"CURATED train_rows={len(train_rows)} val_rows={len(val_rows)} holdout={len(holdout)}")
PY

# 3) Siswa: latih router pada data terkurasi
"$RB1" train "$WORK/curated_train.txt" "$WORK/curated_val.txt" "$WORK/student.rbn" > "$WORK/student_train.log" || { echo "GAGAL: latih siswa"; tail -5 "$WORK/student_train.log" >&2; exit 1; }
[[ -s "$WORK/student.rbn" ]] || { echo "GAGAL: siswa tidak terbentuk" >&2; exit 1; }
student_epochs=$(sed -nE 's/^TRAINING_CONVERGED ([0-9]+) epochs$/\1/p' "$WORK/student_train.log" | head -n1)
student_epochs="${student_epochs:-0}"
read -r TRAIN_ROWS VAL_ROWS HOLDOUT_ROWS < "$WORK/counts.txt"

# 4) Evaluasi hold-out: base (guru) vs siswa
TOTAL=0; BASE_OK=0; STUDENT_OK=0; ROWS=""
while IFS='|' read -r phrase numbers expected; do
    TOTAL=$((TOTAL + 1))
    base_out=$("$RB1" ask "$WORK/teacher.rbn" "$phrase" "$numbers" 2>&1 || true)
    base_exp=$(sed -nE 's/^EXPERT=([A-Z_]+) .*/\1/p' <<<"$base_out" | head -n1); base_exp="${base_exp:-UNKNOWN}"
    stu_out=$("$RB1" ask "$WORK/student.rbn" "$phrase" "$numbers" 2>&1 || true)
    stu_exp=$(sed -nE 's/^EXPERT=([A-Z_]+) .*/\1/p' <<<"$stu_out" | head -n1); stu_exp="${stu_exp:-UNKNOWN}"
    bs="SALAH"; ss="SALAH"
    [[ "$base_exp" == "$expected" ]] && { bs="BENAR"; BASE_OK=$((BASE_OK + 1)); }
    [[ "$stu_exp" == "$expected" ]] && { ss="BENAR"; STUDENT_OK=$((STUDENT_OK + 1)); }
    ROWS+="| $phrase | $expected | $base_exp ($bs) | $stu_exp ($ss) |"$'\n'
done < "$WORK/holdout.txt"

BASE_PCT=$(python3 -c "print(f'{${BASE_OK}*100/${TOTAL}:.1f}')")
STU_PCT=$(python3 -c "print(f'{${STUDENT_OK}*100/${TOTAL}:.1f}')")
GAIN=$(python3 -c "print(f'{(${STUDENT_OK}-${BASE_OK})*100/${TOTAL}:+.1f}')")

{
    echo "# Prototipe Kurasi Data Textbook RB1 v1 (T2 — red-bean tiny model)"
    echo
    echo "- Waktu (UTC): $(date -u +%FT%TZ)"
    echo "- Commit: $(git rev-parse --short HEAD 2>/dev/null || echo 'tidak tersedia')"
    echo "- Sistem: $(uname -sm)"
    echo "- Sumber angka: \`scripts/benchmark_textbook_curation.sh\` (tanpa angka manual)"
    echo
    echo "## Ringkasan"
    echo
    echo "- Data latih terkurasi: 15 expert × 3 varian instruksi × 2 set angka = ${TRAIN_ROWS} baris; label hasil dari guru RB1 kanonik (deterministik)."
    echo "- Validasi textbook: ${VAL_ROWS} baris (instruksi kanonik, angka validasi standar)."
    echo "- Hold-out: $TOTAL parafrase baru (tidak ada persis di data latih; berbagi token dengan varian)."
    echo "- Base (guru, latih standar): $BASE_OK/$TOTAL benar (${BASE_PCT}%)"
    echo "- Siswa (latih data textbook, ${student_epochs} epoch): $STUDENT_OK/$TOTAL benar (${STU_PCT}%)"
    echo "- Selisih siswa − base: ${GAIN} poin persen"
    echo
    echo "## Rincian hold-out"
    echo
    echo "| Frasa hold-out | Expert diharapkan | Base | Siswa |"
    echo "|---|---|---|---|"
    printf '%s' "$ROWS"
    echo
    echo "## Metode & kejujuran"
    echo
    echo "- Mekanisme yang diuji: kurasi data \"textbook\" (varian parafrase terkontrol + label guru"
    echo "  deterministik) untuk meningkatkan ketahanan router RB1 pada parafrase baru, analog Phi-1/"
    echo "  TinyStories pada skala RB1 (lihat \`docs/INSIGHTS-AI.md\` §3, §5 T2)."
    echo "- Catatan iterasi: varian parafrase yang berbagi token generik (mis. \"paling\", \"hitung\","
    echo "  \"nilai\") gagal pada konsistensi latih (\`Training consistency failure\`); versi final"
    echo "  memakai token pembeda unik per expert."
    echo "- Guru = model RB1 15 expert hasil latih standar (bukan LLM frontier); tidak ada API eksternal,"
    echo "  tidak ada RNG; hold-out tidak dipakai saat latih maupun validasi."
    echo "- Hold-out kecil ($TOTAL tugas) dan berbagi token dengan data latih; hasil tidak mengklaim"
    echo "  generalisasi bahasa umum. Bila siswa tidak meningkat, angka itu dilaporkan apa adanya."
} >"$OUT"

echo "TEXTBOOK_CURATION_OK train_rows=${TRAIN_ROWS} val_rows=${VAL_ROWS} holdout=${TOTAL} base=${BASE_OK} student=${STUDENT_OK} gain=${GAIN} student_epochs=${student_epochs}"
