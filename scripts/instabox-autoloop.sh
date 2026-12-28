#!/usr/bin/env bash
# Loop perawatan otonom RB1 di Instabox: update main, verify, benchmark, status.
# Dipasang lewat scripts/install-instabox-autoloop.sh (systemd user timer).
set -uo pipefail

REPO_DIR="${REPO_DIR:-/data/workspace/red-bean-1}"
STATE_DIR="${STATE_DIR:-/data/home/.capy/autoloop}"
LOCK_FILE="${LOCK_FILE:-/tmp/rb1-autoloop.lock}"
VERIFY_TIMEOUT="${VERIFY_TIMEOUT:-300}"
RUN_BENCHMARKS="${RUN_BENCHMARKS:-1}"

mkdir -p "$STATE_DIR"
exec 9>"$LOCK_FILE"
if ! flock -n 9; then
    echo "SKIP lock held" >&2
    exit 0
fi

log() {
    local line
    line="$(date -u +%FT%TZ) $*"
    printf '%s\n' "$line"
    printf '%s\n' "$line" >>"$STATE_DIR/autoloop.log"
}

log "START repo=$REPO_DIR"

cd "$REPO_DIR" || { log "FAIL cd $REPO_DIR"; exit 1; }

git fetch origin main --quiet 2>>"$STATE_DIR/autoloop.log" || log "WARN fetch failed"
branch=$(git branch --show-current 2>/dev/null || echo "")
dirty=$(git status --porcelain 2>/dev/null | head -n 1)
if [[ "$branch" == "main" && -z "$dirty" ]]; then
    if git pull --ff-only origin main --quiet 2>>"$STATE_DIR/autoloop.log"; then
        log "PULL ok"
    else
        log "WARN pull failed"
    fi
else
    log "SKIP pull branch=$branch dirty=${dirty:+yes}"
fi

commit=$(git rev-parse --short HEAD 2>/dev/null || echo unknown)
log "COMMIT $commit"

verify_rc=0
verify_start=$(date +%s)
timeout "$VERIFY_TIMEOUT" bash scripts/verify.sh >"$STATE_DIR/verify.log" 2>&1 || verify_rc=$?
verify_duration=$(( $(date +%s) - verify_start ))
if [[ $verify_rc -eq 0 ]]; then
    log "VERIFY_OK commit=$commit duration=${verify_duration}s"
else
    log "VERIFY_FAIL rc=$verify_rc commit=$commit duration=${verify_duration}s"
fi

fuzzy_rc="skip"
synonyms_rc="skip"
if [[ $verify_rc -eq 0 && "$RUN_BENCHMARKS" == "1" ]]; then
    fuzzy_rc=0
    timeout 120 bash scripts/benchmark_fuzzy.sh >"$STATE_DIR/bench_fuzzy.log" 2>&1 || fuzzy_rc=$?
    synonyms_rc=0
    timeout 120 bash scripts/benchmark_synonyms.sh >"$STATE_DIR/bench_synonyms.log" 2>&1 || synonyms_rc=$?
    log "BENCH fuzzy_rc=$fuzzy_rc synonyms_rc=$synonyms_rc"
fi

if command -v systemctl >/dev/null 2>&1; then
    systemctl --user start instabox-keepbusy.service >/dev/null 2>&1 || true
fi

status_line=$(python3 - "$STATE_DIR/status.json" "$commit" "$verify_rc" "$fuzzy_rc" "$synonyms_rc" "$verify_duration" <<'PY'
import datetime
import json
import os
import sys

path, commit, verify_rc, fuzzy_rc, synonyms_rc, verify_duration = sys.argv[1:7]
now = datetime.datetime.now(datetime.timezone.utc).isoformat().replace("+00:00", "Z")
previous = {}
if os.path.exists(path):
    try:
        with open(path) as handle:
            previous = json.load(handle)
    except Exception:
        previous = {}

ok = (
    int(verify_rc) == 0
    and (fuzzy_rc == "skip" or int(fuzzy_rc) == 0)
    and (synonyms_rc == "skip" or int(synonyms_rc) == 0)
)
runs_total = int(previous.get("runs_total", 0)) + 1
consecutive_ok = int(previous.get("consecutive_ok", 0)) + 1 if ok else 0
data = {
    "updated_at": now,
    "last_run_at": now,
    "commit": commit,
    "verify_rc": int(verify_rc),
    "verify_duration_s": int(verify_duration),
    "benchmark_fuzzy_rc": None if fuzzy_rc == "skip" else int(fuzzy_rc),
    "benchmark_synonyms_rc": None if synonyms_rc == "skip" else int(synonyms_rc),
    "runs_total": runs_total,
    "consecutive_ok": consecutive_ok,
    "last_success_at": now if ok else previous.get("last_success_at"),
    "last_failure_at": previous.get("last_failure_at") if ok else now,
}
with open(path, "w") as handle:
    json.dump(data, handle, indent=2)
    handle.write("\n")
print(f"runs_total={runs_total} consecutive_ok={consecutive_ok}")
PY
)
log "STATUS $status_line"
log "DONE verify_rc=$verify_rc fuzzy_rc=$fuzzy_rc synonyms_rc=$synonyms_rc"
exit 0
