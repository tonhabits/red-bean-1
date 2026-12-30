#!/usr/bin/env bash
# LTC CI acceptance — standalone, no sudo, no systemd required.
# Starts ltc_server.py directly on a free localhost port with an isolated LTC_HOME,
# runs unit tests, acceptance (a)-(e) + token rotation, load test, thread-flow demo,
# healthcheck script, and audit verify. Exit 0 = PASS, 1 = FAIL.
set -uo pipefail

LTC_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PY="${PYTHON:-python3}"
CI_HOME="$(mktemp -d "${TMPDIR:-/tmp}/ltc-ci.XXXXXX")"
chmod 700 "$CI_HOME"
mkdir -p "$CI_HOME/data/audit" "$CI_HOME/results"
chmod 700 "$CI_HOME/data" "$CI_HOME/data/audit" "$CI_HOME/results"

PORT="$("$PY" - <<'EOF'
import socket
s = socket.socket()
s.bind(("127.0.0.1", 0))
print(s.getsockname()[1])
s.close()
EOF
)"

umask 077
"$PY" -c 'import secrets; print(secrets.token_hex(32))' > "$CI_HOME/data/token"
chmod 600 "$CI_HOME/data/token"
: > "$CI_HOME/data/audit/audit.log"
chmod 600 "$CI_HOME/data/audit/audit.log"

export LTC_HOME="$CI_HOME"
export LTC_LISTEN="127.0.0.1:$PORT"
export LTC_URL="http://127.0.0.1:$PORT"
export LTC_HOST="127.0.0.1"
export LTC_PORT="$PORT"
export LTC_TEST_STANDALONE=1
export LTC_SERVER_LOG="$CI_HOME/results/server.log"
export PYTHONDONTWRITEBYTECODE=1

SERVER_PID=""
cleanup() {
  if [ -n "$SERVER_PID" ] && kill -0 "$SERVER_PID" 2>/dev/null; then
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
  if [ "${KEEP_CI_HOME:-0}" = "1" ]; then
    echo "ci home kept: $CI_HOME"
  else
    rm -rf "$CI_HOME"
  fi
}
trap cleanup EXIT

FAIL=0
record() {
  local name="$1" rc="$2" log="${3:-}"
  if [ "$rc" -eq 0 ]; then
    echo "PASS  $name"
  else
    echo "FAIL  $name"
    FAIL=1
    if [ -n "$log" ] && [ -f "$log" ]; then
      echo "--- tail $log ---"
      tail -25 "$log"
      echo "--- end ---"
    fi
  fi
}

echo "== LTC CI acceptance v$(cat "$LTC_SRC/VERSION") (standalone, port $PORT) =="

"$PY" -m unittest discover -s "$LTC_SRC/tests" -p 'test_unit.py' > "$CI_HOME/results/unit.log" 2>&1
record "unit tests" $? "$CI_HOME/results/unit.log"

umask 077
"$PY" "$LTC_SRC/ltc_server.py" > "$LTC_SERVER_LOG" 2>&1 &
SERVER_PID=$!

UP=0
for _i in $(seq 1 50); do
  if "$PY" - "$LTC_URL" >/dev/null 2>&1 <<'EOF'
import json, sys, urllib.request
d = json.load(urllib.request.urlopen(sys.argv[1] + "/healthz", timeout=1))
sys.exit(0 if d.get("ok") and d.get("egress_guard", {}).get("active") else 1)
EOF
  then
    UP=1
    break
  fi
  sleep 0.2
done
if [ "$UP" -eq 1 ]; then
  echo "PASS  standalone server health + egress guard"
else
  echo "FAIL  standalone server health + egress guard"
  FAIL=1
  tail -25 "$LTC_SERVER_LOG" 2>/dev/null || true
fi

"$PY" "$LTC_SRC/tests/test_acceptance.py" -v > "$CI_HOME/results/acceptance.log" 2>&1
record "acceptance (a)-(e) + token rotation" $? "$CI_HOME/results/acceptance.log"

"$PY" "$LTC_SRC/tests/load_test.py" > "$CI_HOME/results/load.log" 2>&1
record "load test (100 req < 5s, RSS < 100MB)" $? "$CI_HOME/results/load.log"

"$PY" "$LTC_SRC/examples/thread_flow_demo.py" > "$CI_HOME/results/demo.log" 2>&1
record "thread flow demo (K1/K3 -> Zone B derivative)" $? "$CI_HOME/results/demo.log"

"$PY" "$LTC_SRC/examples/redbean_flow_demo.py" > "$CI_HOME/results/redbean-demo.log" 2>&1
record "red-bean flow demo (profile red-bean, freepi forbidden)" $? "$CI_HOME/results/redbean-demo.log"

"$PY" -m unittest "$LTC_SRC/tests/test_redbean_flow.py" -v > "$CI_HOME/results/redbean-test.log" 2>&1
record "red-bean flow tests" $? "$CI_HOME/results/redbean-test.log"

bash "$LTC_SRC/scripts/healthcheck.sh" > "$CI_HOME/results/healthcheck.log" 2>&1
record "healthcheck script" $? "$CI_HOME/results/healthcheck.log"

"$PY" "$LTC_SRC/ltc_cli.py" audit verify > "$CI_HOME/results/audit-verify.log" 2>&1
record "audit hash chain verify" $? "$CI_HOME/results/audit-verify.log"

if [ "$FAIL" -eq 0 ]; then
  echo "LTC CI ACCEPTANCE: PASS"
  exit 0
fi
echo "LTC CI ACCEPTANCE: FAIL"
exit 1
