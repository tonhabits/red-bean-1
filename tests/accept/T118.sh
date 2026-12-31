#!/usr/bin/env bash
# Tes penerimaan T118: rb1 vault record --from-file <path> (INSIGHTS P17: fakta batch dari berkas).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T118: $*"; fail=1; }

V="$TMP/vault"
mkdir -p "$V"
"$RB1" train data/experts_v3_train.txt data/experts_v3_validation.txt "$V/base.rbn" >/dev/null 2>&1 || { fail_msg "train gagal"; exit 1; }
printf 'VERSION 1\nBASE base.rbn\n' > "$V/vault.idx"

printf '# komentar\n\njumlahkan | 7 8\nselisih | 4 9\njumlahkan | 7 8\n' > "$TMP/facts1.txt"
printf 'jumlahkan | 1 2\n' > "$TMP/facts2.txt"
printf 'tanpa pemisah\n' > "$TMP/bad.txt"
printf 'jumlahkan | 5 6\nhalo | 1 2\n' > "$TMP/unknown.txt"
printf 'jumlahkan | 5 6\n' > "$TMP/empty_like.txt"
: > "$TMP/empty.txt"

# 1) --from-file teks: 3 baris fakta (duplikat ketiga appended=0), berkas fakta tertulis.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/facts1.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file teks exit $rc: $out"
echo "$out" | grep -q '^RECORDED jumlahkan | 7 8 | 15 EXPERT=SUM SOURCE=base.rbn APPENDED=1$' || fail_msg "baris pertama salah: $out"
echo "$out" | grep -q '^RECORDED selisih | 4 9 | -5 EXPERT=DIFF SOURCE=base.rbn APPENDED=1$' || fail_msg "baris kedua salah: $out"
echo "$out" | grep -q '^RECORDED jumlahkan | 7 8 | 15 EXPERT=SUM SOURCE=base.rbn APPENDED=0$' || fail_msg "baris duplikat salah: $out"
[[ $(wc -l < "$V/facts.txt") -eq 2 ]] || fail_msg "facts.txt bukan 2 baris: $(cat "$V/facts.txt")"
grep -q '^jumlahkan | 7 8 | 15$' "$V/facts.txt" || fail_msg "fakta jumlahkan tidak ada"
grep -q '^selisih | 4 9 | -5$' "$V/facts.txt" || fail_msg "fakta selisih tidak ada"

# 2) Keluaran sama dengan mode --batch stdin untuk isi berkas yang sama.
"$RB1" vault record "$V/vault.idx" "$V/facts_stdin.txt" --batch < "$TMP/facts1.txt" > "$TMP/out_stdin.txt" 2>&1 || fail_msg "batch stdin gagal"
"$RB1" vault record "$V/vault.idx" "$V/facts_file.txt" --from-file "$TMP/facts1.txt" > "$TMP/out_file.txt" 2>&1 || fail_msg "batch from-file gagal"
sed 's/facts_stdin.txt/FACTS/g' "$TMP/out_stdin.txt" > "$TMP/a.txt"
sed 's/facts_file.txt/FACTS/g' "$TMP/out_file.txt" > "$TMP/b.txt"
cmp -s "$TMP/a.txt" "$TMP/b.txt" || fail_msg "keluaran from-file beda dengan stdin"
cmp -s "$V/facts_stdin.txt" "$V/facts_file.txt" || fail_msg "isi fakta from-file beda dengan stdin"

# 3) --from-file + --json: JSONL valid, appended true/false, file & source.
rc=0; j=$("$RB1" vault record "$V/vault.idx" "$V/json.txt" --from-file "$TMP/facts1.txt" --json 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file json exit $rc: $j"
python3 - "$j" <<'PY' || fail_msg "JSONL from-file tidak valid: $j"
import json, sys
lines = [l for l in sys.argv[1].splitlines() if l.strip()]
assert len(lines) == 3, lines
objs = [json.loads(l) for l in lines]
assert [o["instruction"] for o in objs] == ["jumlahkan", "selisih", "jumlahkan"], objs
assert [o["result"] for o in objs] == ["15", "-5", "15"], objs
assert [o["appended"] for o in objs] == [True, True, False], objs
assert objs[0]["file"] == "json.txt", objs[0]
assert objs[0]["source"] == "base.rbn", objs[0]
PY

# 4) Berkas dengan CRLF + baris kosong + komentar dilewati.
printf '# komentar\r\n\r\njumlahkan | 2 3\r\n' > "$TMP/crlf.txt"
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/crlf.txt" --from-file "$TMP/crlf.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file crlf exit $rc: $out"
echo "$out" | grep -q '^RECORDED jumlahkan | 2 3 | 5 EXPERT=SUM SOURCE=base.rbn APPENDED=1$' || fail_msg "baris crlf salah: $out"

# 5) Baris invalid ditolak dan atomik (berkas fakta tidak berubah).
before=$(cat "$V/facts.txt")
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/bad.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "baris tanpa pemisah tidak ditolak: $out"
echo "$out" | grep -q "Invalid batch line (expected 'instruction | numbers'): tanpa pemisah" || fail_msg "pesan baris invalid salah: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "facts.txt berubah setelah baris invalid"

# 6) Batch dengan instruksi asing ditolak atomik.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/unknown.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "instruksi asing diterima: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "facts.txt berubah setelah instruksi asing"

# 7) Berkas kosong: tanpa output, exit 0, berkas fakta tidak berubah.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/empty.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "berkas kosong exit $rc: $out"
[[ -z "$out" ]] || fail_msg "berkas kosong menghasilkan output: $out"
[[ "$(cat "$V/facts.txt")" == "$before" ]] || fail_msg "facts.txt berubah setelah berkas kosong"

# 8) --from-file tanpa path / path kosong / berkas tidak ada ditolak jelas.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "from-file tanpa path tidak ditolak: $out"
echo "$out" | grep -q 'Missing from-file path' || fail_msg "pesan tanpa path salah: $out"
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "from-file path kosong tidak ditolak: $out"
echo "$out" | grep -q 'Missing from-file path' || fail_msg "pesan path kosong salah: $out"
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/tidak-ada.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "berkas hilang tidak ditolak: $out"
echo "$out" | grep -q 'Cannot open from-file:' || fail_msg "pesan berkas hilang salah: $out"

# 9) Kombinasi --batch dengan --from-file ditolak dua arah.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --batch --from-file "$TMP/facts2.txt" 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "batch + from-file tidak ditolak: $out"
echo "$out" | grep -q 'Cannot combine --batch with --from-file' || fail_msg "pesan kombinasi (batch dulu) salah: $out"
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/facts2.txt" --batch 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "from-file + batch tidak ditolak: $out"
echo "$out" | grep -q 'Cannot combine --batch with --from-file' || fail_msg "pesan kombinasi (from-file dulu) salah: $out"

# 10) Opsi asing setelah --from-file ditolak.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/facts2.txt" --bogus 2>&1) || rc=$?
[[ "$rc" != "0" ]] || fail_msg "opsi asing tidak ditolak: $out"
echo "$out" | grep -q 'Unknown vault option: --bogus' || fail_msg "pesan opsi asing salah: $out"

# 11) Idempoten: from-file kedua menandai APPENDED=0 dan berkas tidak berubah.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/facts2.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file pertama exit $rc: $out"
echo "$out" | grep -q 'APPENDED=1$' || fail_msg "from-file pertama bukan APPENDED=1: $out"
mid=$(cat "$V/facts.txt")
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/facts.txt" --from-file "$TMP/facts2.txt" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "from-file kedua exit $rc: $out"
echo "$out" | grep -q 'APPENDED=0$' || fail_msg "from-file kedua bukan APPENDED=0: $out"
[[ "$(cat "$V/facts.txt")" == "$mid" ]] || fail_msg "facts.txt berubah saat idempoten"

# 12) Mode posisional lama tetap: single record + --json.
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/pos.txt" jumlahkan "7 8" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "posisional lama exit $rc: $out"
echo "$out" | grep -q '^RECORD_EXPERT=SUM$' || fail_msg "posisional lama expert salah: $out"
echo "$out" | grep -q '^RECORD_RESULT=15$' || fail_msg "posisional lama result salah: $out"
echo "$out" | grep -q '^RECORD_SOURCE=base.rbn$' || fail_msg "posisional lama source salah: $out"
echo "$out" | grep -q '^RECORD_FILE=pos.txt$' || fail_msg "posisional lama file salah: $out"
echo "$out" | grep -q '^RECORD_APPENDED=1$' || fail_msg "posisional lama appended salah: $out"
rc=0; out=$("$RB1" vault record "$V/vault.idx" "$V/pos.jsonl" jumlahkan "7 8" --json 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "posisional json exit $rc: $out"
python3 - "$out" <<'PY' || fail_msg "JSON posisional lama salah: $out"
import json, sys
obj = json.loads(sys.argv[1])
assert obj["instruction"] == "jumlahkan" and obj["result"] == "15" and obj["appended"] is True, obj
PY

# 13) Bantuan menyebut --from-file <path> untuk vault record.
"$RB1" --help 2>&1 | grep -q 'rb1 vault record <vault.idx> <facts.txt> --from-file <path> \[--json\]' || fail_msg "usage vault record tidak menyebut --from-file"

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "T118 OK"
