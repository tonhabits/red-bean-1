#!/usr/bin/env bash
# Healthcheck watchdog untuk LTC.
# Usage: healthcheck.sh [--restart] [--quiet]
#   exit 0 = sehat (ok, audit_chain_ok, egress_guard active)
#   exit 1 = tidak sehat; dengan --restart coba `systemctl --user restart ltc.service` sekali
#            lalu cek ulang (hanya bila unit systemd user tersedia).
set -uo pipefail

LTC_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="$LTC_SRC/ltc_cli.py"
RESTART=0
QUIET=0
for arg in "$@"; do
  case "$arg" in
    --restart) RESTART=1 ;;
    --quiet) QUIET=1 ;;
    *) echo "usage: healthcheck.sh [--restart] [--quiet]" >&2; exit 2 ;;
  esac
done

check() {
  python3 "$CLI" health 2>/dev/null | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
except Exception as e:
    print("UNHEALTHY: no/invalid healthz response (%s)" % e.__class__.__name__)
    sys.exit(1)
eg = d.get("egress_guard", {}) or {}
problems = []
if not d.get("ok"):
    problems.append("ok=false")
if not d.get("audit_chain_ok"):
    problems.append("audit_chain_ok=false")
if not eg.get("active"):
    problems.append("egress_guard inactive")
if problems:
    print("UNHEALTHY: " + ", ".join(problems))
    sys.exit(1)
print("OK pid=%s version=%s rss_kb=%s audit_entries=%s chain_ok=true egress_guard=active" % (
    d.get("pid"), d.get("version"), d.get("rss_kb"), d.get("audit_entries")))
sys.exit(0)
'
}

OUT=$(check)
RC=$?
if [ "$RC" -eq 0 ]; then
  [ "$QUIET" -eq 1 ] || echo "ltc healthcheck: $OUT"
  exit 0
fi

if [ "$RESTART" -eq 1 ] && command -v systemctl >/dev/null 2>&1 && systemctl --user cat ltc.service >/dev/null 2>&1; then
  [ "$QUIET" -eq 1 ] || echo "ltc healthcheck: $OUT — restarting ltc.service"
  systemctl --user restart ltc.service
  for _i in $(seq 1 30); do
    sleep 0.3
    OUT=$(check)
    RC=$?
    if [ "$RC" -eq 0 ]; then
      [ "$QUIET" -eq 1 ] || echo "ltc healthcheck: recovered after restart: $OUT"
      exit 0
    fi
  done
fi
[ "$QUIET" -eq 1 ] || echo "ltc healthcheck: $OUT"
exit 1
