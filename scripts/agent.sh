#!/usr/bin/env bash
# Jalankan aider untuk SATU tugas. Hasilnya patch yang hanya menyentuh src/.
# Perlu env: OPENAI_API_KEY, OPENAI_API_BASE, LLM_MODEL, AGENT_OUT
set -euo pipefail
cd "$(dirname "$0")/.."
TASK="$1"
: "${OPENAI_API_KEY:?}" "${OPENAI_API_BASE:?}" "${LLM_MODEL:?}" "${AGENT_OUT:?}"
mkdir -p "$AGENT_OUT"

# Cek awal: endpoint menjawab dan ID model terdaftar.
if curl -fsS --max-time 60 -H "Authorization: Bearer $OPENAI_API_KEY" \
        "$OPENAI_API_BASE/models" -o "$AGENT_OUT/models.json"; then
    python3 -I - "$AGENT_OUT/models.json" "$LLM_MODEL" <<'PY'
import json, sys
try:
    ids = [m["id"] for m in json.load(open(sys.argv[1]))["data"]]
except Exception:
    print("::warning::Daftar model tidak terbaca, lanjut tanpa cek.")
    sys.exit(0)
if sys.argv[2] not in ids:
    print("::error::Model %s tidak ada di endpoint." % sys.argv[2])
    print("Model gratis yang tersedia:", ", ".join(i for i in ids if i.endswith(":free")))
    sys.exit(1)
PY
else
    echo "::warning::GET /models gagal, lanjut mencoba."
fi

{
    echo "Kerjakan hanya tugas $TASK berikut. Ubah src/main.cpp dengan perubahan sekecil mungkin."
    echo "Jangan menambah dependensi. Tes penerimaan $TASK.sh harus lulus dan selftest tetap lulus."
    echo
    awk -v id="$TASK" '$0 ~ "^### " id "( |$)" {on=1; print; next} /^##/ {on=0} on' PLAN_RB1.md
} > "$AGENT_OUT/task.md"

extra=()
[[ -f .agent/last_failure.log ]] && extra=(--read .agent/last_failure.log)

aider --model "openai/$LLM_MODEL" --edit-format diff --map-tokens 0 \
    --no-auto-commits --no-dirty-commits --no-gitignore --no-check-update \
    --no-show-model-warnings --analytics-disable --no-detect-urls \
    --no-suggest-shell-commands --no-auto-lint --no-auto-test \
    --no-stream --no-pretty --yes-always --timeout 600 \
    --chat-history-file "$AGENT_OUT/chat.md" --input-history-file "$AGENT_OUT/input.txt" \
    --read "tests/accept/$TASK.sh" "${extra[@]}" \
    --message-file "$AGENT_OUT/task.md" src/main.cpp

git add -N src
git diff -- src >"$AGENT_OUT/agent.patch"
if [[ ! -s "$AGENT_OUT/agent.patch" ]]; then
    echo "::error::Agen tidak menghasilkan perubahan pada src/."
    exit 1
fi
if grep -qF -- "$OPENAI_API_KEY" "$AGENT_OUT/agent.patch"; then
    rm -f "$AGENT_OUT/agent.patch"
    echo "::error::Patch memuat kunci API, dibuang."
    exit 1
fi
