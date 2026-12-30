#!/usr/bin/env bash
# Tes penerimaan T108: rb1 batch --csv (INSIGHTS P7: keluaran CSV RFC 4180 untuk spreadsheet).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T108: $*"; fail=1; }

M="$TMP/v3.rbn"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$M" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }

# 1) CSV biasa (tanpa audit): header + baris OK/UNKNOWN, tanpa BATCH_AUDIT, exit 0.
printf 'jumlahkan | 7 8\nhalo | 1 2\n' > "$TMP/plain.txt"
rc=0; out=$("$RB1" batch "$M" --csv < "$TMP/plain.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv biasa exit $rc: $out"
[[ ! -s "$TMP/err.txt" ]] || fail_msg "csv biasa menulis stderr: $(cat "$TMP/err.txt")"
python3 - "$out" <<'PY' || fail_msg "csv biasa salah: $out"
import csv, io, sys
rows = list(csv.reader(io.StringIO(sys.argv[1])))
assert rows[0] == ["instruksi", "angka", "harapan", "hasil", "status"], rows[0]
assert rows[1] == ["jumlahkan", "7 8", "", "15", "OK"], rows[1]
assert rows[2] == ["halo", "1 2", "", "", "UNKNOWN"], rows[2]
assert len(rows) == 3, rows
PY

# 2) Audit CSV via stdin: campuran COCOK/BEDA, ringkasan stderr, exit 1.
printf 'jumlahkan | 7 8 | 15\njumlahkan | 7 8 | 16\nselisih | 4 9 | -5\n' > "$TMP/audit.txt"
rc=0; out=$("$RB1" batch "$M" --csv --expect < "$TMP/audit.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "audit csv campuran exit $rc (harus 1): $out"
grep -q '^BATCH_AUDIT total=3 cocok=2 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan audit csv salah: $(cat "$TMP/err.txt")"
python3 - "$out" <<'PY' || fail_msg "audit csv campuran salah: $out"
import csv, io, sys
rows = list(csv.reader(io.StringIO(sys.argv[1])))
assert rows[0] == ["instruksi", "angka", "harapan", "hasil", "status"], rows[0]
assert rows[1] == ["jumlahkan", "7 8", "15", "15", "COCOK"], rows[1]
assert rows[2] == ["jumlahkan", "7 8", "16", "15", "BEDA"], rows[2]
assert rows[3] == ["selisih", "4 9", "-5", "-5", "COCOK"], rows[3]
assert len(rows) == 4, rows
PY

# 3) --expect-file + --csv: semua cocok exit 0, header sekali, 3 baris.
printf 'jumlahkan | 7 8 | 15\nselisih | 4 9 | -5\nmean | 2 4 10 | 5\n' > "$TMP/ok.txt"
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/ok.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv expect-file exit $rc: $out"
[[ $(printf '%s\n' "$out" | wc -l) -eq 4 ]] || fail_msg "jumlah baris csv expect-file salah: $out"
grep -q '^BATCH_AUDIT total=3 cocok=3 beda=0$' "$TMP/err.txt" || fail_msg "ringkasan expect-file csv salah"
python3 - "$out" <<'PY' || fail_msg "csv expect-file salah: $out"
import csv, io, sys
rows = list(csv.reader(io.StringIO(sys.argv[1])))
assert [r[4] for r in rows[1:]] == ["COCOK", "COCOK", "COCOK"], rows
assert rows[0].count("instruksi") == 1, rows[0]
PY

# 4) Normalisasi harapan: 15.0, +015, ' 15 ' cocok; harapan mentah dipertahankan.
printf 'jumlahkan | 7 8 | 15.0\njumlahkan | 7 8 | +015\njumlahkan | 7 8 |  15 \n' > "$TMP/norm.txt"
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/norm.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "normalisasi csv exit $rc: $out"
python3 - "$out" <<'PY' || fail_msg "normalisasi csv salah: $out"
import csv, io, sys
rows = list(csv.reader(io.StringIO(sys.argv[1])))
assert [r[2] for r in rows[1:]] == ["15.0", "+015", "15"], rows
assert [r[4] for r in rows[1:]] == ["COCOK", "COCOK", "COCOK"], rows
PY

# 5) --decimals + --round: mean 1 1 1 2 desimal 1 -> half-even 1.2 COCOK, default half-up 1.3 BEDA.
printf 'mean | 1 1 1 2 | 1.2\n' > "$TMP/round.txt"
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/round.txt" --decimals 1 --round half-even 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "round half-even csv exit $rc: $out"
echo "$out" | grep -q '^mean,1 1 1 2,1.2,1.2,COCOK$' || fail_msg "baris half-even salah: $out"
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/round.txt" --decimals 1 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "default half-up harus beda (exit 1), dapat $rc: $out"
echo "$out" | grep -q '^mean,1 1 1 2,1.2,1.3,BEDA$' || fail_msg "baris default salah: $out"

# 6) UNKNOWN + expect: BEDA, hasil kosong, dihitung beda.
printf 'halo | 1 2 | 1\n' > "$TMP/unknown.txt"
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/unknown.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "unknown csv exit $rc (harus 1): $out"
echo "$out" | grep -q '^halo,1 2,1,,BEDA$' || fail_msg "baris unknown salah: $out"
grep -q '^BATCH_AUDIT total=1 cocok=0 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan unknown csv salah"

# 7) Baris error: status ERROR: <pesan>, dihitung beda, exit 1.
printf 'jumlahkan | 7 8\n' > "$TMP/missing.txt"
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/missing.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "missing expect csv exit $rc: $out"
echo "$out" | grep -q '^jumlahkan,7 8,,,ERROR: Missing expect value$' || fail_msg "baris missing salah: $out"
printf 'jumlahkan | 7 8 | abc\n' > "$TMP/bad.txt"
rc=0; out=$("$RB1" batch "$M" --csv --expect-file "$TMP/bad.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "1" ]] || fail_msg "expect invalid csv exit $rc: $out"
echo "$out" | grep -q '^jumlahkan,7 8,abc,,ERROR: Invalid expect value: abc$' || fail_msg "baris expect invalid salah: $out"
grep -q '^BATCH_AUDIT total=1 cocok=0 beda=1$' "$TMP/err.txt" || fail_msg "ringkasan error csv salah"

# 8) Quoting RFC 4180: koma dan kutip ganda di instruksi.
printf '"jumlahkan, cepat" | 7 8\njum"lahkan | 7 8\n' > "$TMP/quote.txt"
rc=0; out=$("$RB1" batch "$M" --csv < "$TMP/quote.txt" 2>"$TMP/err.txt") || rc=$?
[[ "$rc" == "0" ]] || fail_msg "csv quoting exit $rc: $out"
echo "$out" | grep -q '^"""jumlahkan, cepat""",7 8,,15,OK$' || fail_msg "quoting koma salah: $out"
echo "$out" | grep -q '^"jum""lahkan",7 8,,,UNKNOWN$' || fail_msg "quoting kutip salah: $out"
python3 - "$out" <<'PY' || fail_msg "parse ulang csv quoting salah: $out"
import csv, io, sys
rows = list(csv.reader(io.StringIO(sys.argv[1])))
assert rows[1][0] == '"jumlahkan, cepat"' and rows[1][3] == "15", rows[1]
assert rows[2][0] == 'jum"lahkan' and rows[2][4] == "UNKNOWN", rows[2]
PY

# 9) --csv dengan --json tidak ada; opsi asing tetap ditolak.
rc=0; out=$("$RB1" batch "$M" --csv --bogus < "$TMP/plain.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "opsi asing tidak ditolak: $out"
echo "$out" | grep -q 'Unknown batch option: --bogus' || fail_msg "pesan opsi asing salah: $out"

if [[ "$fail" -eq 0 ]]; then echo "T108 OK"; else exit 1; fi
