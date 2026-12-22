#!/usr/bin/env bash
# Satu-satunya skrip yang menulis ke repo. Tidak mengompilasi atau menjalankan kode proyek.
# Env: KIND (auto|agent), TASK, PASSED (true|false), IN (folder artefak)
set -euo pipefail
cd "$(dirname "$0")/.."
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

tick() { sed -i -E "s/^- \[ \] ($1) /- [x] \1 /" PLAN_RB1.md; }

if [[ $KIND == auto ]]; then
    done_ids=()
    while read -r id kind; do
        [[ $kind == auto ]] || break
        tick "$id"
        done_ids+=("$id")
    done < <(sed -nE 's/^- \[ \] (T[0-9]+) \((auto|agent)\).*/\1 \2/p' PLAN_RB1.md)
    if [[ " ${done_ids[*]} " == *" T09 "* ]]; then
        mkdir -p reports
        cp "$IN/report/RB1_REPORT.md" reports/RB1_REPORT.md
    fi
    msg="ci(rb1): centang ${done_ids[*]} (verifikasi lulus)"
elif [[ $PASSED == true ]]; then
    git apply "$IN/patch/agent.patch"
    tick "$TASK"
    rm -f .agent/last_failure.log
    msg="agent(rb1): selesaikan $TASK"
else
    mkdir -p .agent
    tail -c 4000 "$IN/gate/gate.log" >.agent/last_failure.log 2>/dev/null \
        || echo "Patch gagal diterapkan atau gerbang tidak menghasilkan log." >.agent/last_failure.log
    msg="ci(rb1): $TASK belum lulus, simpan log kegagalan"
fi

git add -A
git diff --cached --quiet && { echo "Tidak ada perubahan."; exit 0; }
git commit -m "$msg"
git fetch origin "$BRANCH"
git rebase "origin/$BRANCH"
git push origin "HEAD:$BRANCH"
