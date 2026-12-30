#!/usr/bin/env bash
# Tes penerimaan T109: gate & CI LTC untuk klaster red-bean (profil red-bean, freepi dilarang permanen).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
SERVER_PID=""
cleanup() {
    if [[ -n "${SERVER_PID:-}" ]] && kill -0 "$SERVER_PID" 2>/dev/null; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
    fi
    rm -rf "$TMP"
}
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T109: $*"; fail=1; }

# 1) Acceptance standalone LTC (tanpa sudo/systemd): unit, server + egress guard, (a)-(e),
#    load test, demo thread, demo red-bean, tes red-bean, healthcheck, audit verify.
out=$(bash ltc/tests/ci_acceptance.sh 2>&1) || { fail_msg "ci_acceptance gagal -> $(printf '%s\n' "$out" | tail -20)"; }
echo "$out" | grep -q '^LTC CI ACCEPTANCE: PASS$' || fail_msg "ringkasan ci_acceptance salah: $(printf '%s\n' "$out" | tail -5)"
for step in "unit tests" "standalone server health + egress guard" "acceptance (a)-(e) + token rotation" "red-bean flow demo (profile red-bean, freepi forbidden)" "red-bean flow tests" "audit hash chain verify"; do
    echo "$out" | grep -q "^PASS  $step\$" || fail_msg "langkah LTC tidak PASS: $step"
done

# 2) Berkas integrasi LTC ada dan workflow CI memanggil ci_acceptance.sh.
[[ -f ltc/VERSION ]] || fail_msg "ltc/VERSION tidak ada"
[[ -f ltc/ltc_core.py && -f ltc/ltc_client.py && -f ltc/ltc_server.py && -f ltc/ltc_cli.py ]] || fail_msg "berkas inti LTC tidak lengkap"
[[ -f .github/workflows/ltc-acceptance.yml ]] || fail_msg "workflow ltc-acceptance.yml tidak ada"
grep -q 'ltc/tests/ci_acceptance.sh' .github/workflows/ltc-acceptance.yml || fail_msg "workflow tidak memanggil ltc/tests/ci_acceptance.sh"
python3 -m py_compile scripts/ltc_gate.py || fail_msg "scripts/ltc_gate.py tidak bisa dikompilasi"

# 3) Server standalone terisolasi untuk menguji gate pre-commit dan policy.
LTC_HOME_DIR="$TMP/ltc-home"
mkdir -p "$LTC_HOME_DIR/data/audit"
chmod 700 "$LTC_HOME_DIR" "$LTC_HOME_DIR/data" "$LTC_HOME_DIR/data/audit"
python3 -c 'import secrets; print(secrets.token_hex(32))' > "$LTC_HOME_DIR/data/token"
chmod 600 "$LTC_HOME_DIR/data/token"
: > "$LTC_HOME_DIR/data/audit/audit.log"
chmod 600 "$LTC_HOME_DIR/data/audit/audit.log"
PORT=$(python3 - <<'PY'
import socket
s = socket.socket()
s.bind(("127.0.0.1", 0))
print(s.getsockname()[1])
s.close()
PY
)
LTC_HOME="$LTC_HOME_DIR" LTC_LISTEN="127.0.0.1:$PORT" LTC_TEST_STANDALONE=1 LTC_SERVER_LOG="$TMP/server.log" \
    python3 ltc/ltc_server.py >"$TMP/server.out" 2>"$TMP/server.err" &
SERVER_PID=$!
UP=0
for _ in $(seq 1 100); do
    if python3 - "http://127.0.0.1:$PORT" >/dev/null 2>&1 <<'PY'
import json, sys, urllib.request
d = json.load(urllib.request.urlopen(sys.argv[1] + "/healthz", timeout=1))
sys.exit(0 if d.get("ok") and d.get("egress_guard", {}).get("active") else 1)
PY
    then
        UP=1
        break
    fi
    kill -0 "$SERVER_PID" 2>/dev/null || { fail_msg "server LTC berhenti sebelum siap"; break; }
    sleep 0.1
done
[[ "$UP" == "1" ]] || fail_msg "server LTC standalone gagal siap"
LTC_URL_LOCAL="http://127.0.0.1:$PORT"
LTC_AUTHVAL_LOCAL="$(cat "$LTC_HOME_DIR/data/token")"

# 4) Gate: berkas publik bersih -> OK exit 0.
printf '# Dokumen publik\nRB1 v0.63.0: jumlahkan 2 3 9 = 14.\n' > "$TMP/clean.md"
rc=0; out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 scripts/ltc_gate.py --files "$TMP/clean.md" 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "gate berkas bersih exit $rc: $out"
echo "$out" | grep -q '^LTC gate: OK (profile red-bean, freepi dilarang, 1 berkas dipindai)$' || fail_msg "pesan gate bersih salah: $out"

# 5) Gate: berkas dengan pola rahasia/PII sintetis -> tolak (exit 1) dengan alasan pola.
printf 'Dokumen proprietary red-bean (belum publik): email %s@%s token ghp_%s pass''word: %s\n' \
    "rb-canary" "example-secret.test" "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" "RbCanaryPassxxx" > "$TMP/bad.txt"
rc=0; out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 scripts/ltc_gate.py --files "$TMP/bad.txt" 2>&1) || rc=$?
[[ "$rc" == "1" ]] || fail_msg "gate tidak menolak berkas K3 (exit $rc): $out"
echo "$out" | grep -q 'LTC gate: tolak commit' || fail_msg "pesan tolak gate salah: $out"
echo "$out" | grep -q 'pattern:email' || fail_msg "alasan email tidak muncul: $out"
echo "$out" | grep -q 'pattern:github_token' || fail_msg "alasan token tidak muncul: $out"
echo "$out" | grep -q 'pattern:password_assignment' || fail_msg "alasan password tidak muncul: $out"

# 6) Policy: K3 mentah ke Zona B ditolak; turunan K3 boleh; freepi selalu ditolak untuk semua kelas.
rc=0; out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 ltc/ltc_cli.py policy check --class K3 --zone B --profile red-bean 2>&1) || rc=$?
[[ "$rc" == "3" ]] || fail_msg "K3 raw -> B harus exit 3, dapat $rc: $out"
echo "$out" | grep -q '"code": "K3_ONLY_ZONE_A"' || fail_msg "kode K3 raw -> B salah: $out"
rc=0; out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 ltc/ltc_cli.py policy check --class K3 --zone B --profile red-bean --derivative 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "turunan K3 -> B harus exit 0, dapat $rc: $out"
echo "$out" | grep -q '"code": "K3_DERIVATIVE_ONLY"' || fail_msg "kode turunan K3 salah: $out"
for cls in K1 K2 K3; do
    rc=0; out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 ltc/ltc_cli.py policy check --class "$cls" --zone freepi --profile red-bean 2>&1) || rc=$?
    [[ "$rc" == "3" ]] || fail_msg "freepi $cls harus exit 3, dapat $rc: $out"
    echo "$out" | grep -q '"code": "REDBEAN_FREEPI_FORBIDDEN"' || fail_msg "kode freepi $cls salah: $out"
done
rc=0; out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 ltc/ltc_cli.py policy check --class K3 --zone A --profile red-bean 2>&1) || rc=$?
[[ "$rc" == "0" ]] || fail_msg "K3 -> Zona A harus exit 0, dapat $rc: $out"

# 7) Audit hash chain valid setelah semua pemrosesan.
out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 ltc/ltc_cli.py audit verify 2>&1) || fail_msg "audit verify gagal: $out"
echo "$out" | grep -q '"ok": true' || fail_msg "audit chain tidak ok: $out"
out=$(LTC_URL="$LTC_URL_LOCAL" LTC_TOKEN="$LTC_AUTHVAL_LOCAL" python3 ltc/ltc_cli.py audit tail --limit 5 2>&1) || fail_msg "audit tail gagal: $out"
printf '%s' "$out" | grep -q 'input_sha256' || fail_msg "audit tail tidak memuat metadata hash: $out"
printf '%s' "$out" | grep -q 'rb-canary' && fail_msg "audit log memuat data mentah!"

if [[ "$fail" -eq 0 ]]; then echo "T109 OK"; else exit 1; fi
