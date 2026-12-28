#!/usr/bin/env bash
# Pasang systemd user timer autoloop RB1 di Instabox.
set -euo pipefail

REPO_DIR="${REPO_DIR:-/data/workspace/red-bean-1}"
BIN_DIR="${BIN_DIR:-$HOME/.capy/bin}"
UNIT_DIR="${UNIT_DIR:-$HOME/.config/systemd/user}"

mkdir -p "$BIN_DIR" "$UNIT_DIR"
chmod +x "$REPO_DIR/scripts/instabox-autoloop.sh"
ln -sf "$REPO_DIR/scripts/instabox-autoloop.sh" "$BIN_DIR/rb1-autoloop.sh"

cat >"$UNIT_DIR/rb1-autoloop.service" <<EOF
[Unit]
Description=RB1 Instabox autonomous maintenance loop

[Service]
Type=oneshot
ExecStart=$BIN_DIR/rb1-autoloop.sh
EOF

cat >"$UNIT_DIR/rb1-autoloop.timer" <<'EOF'
[Unit]
Description=Run RB1 Instabox autoloop every 15 minutes

[Timer]
OnCalendar=*:5/15
Persistent=true

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now rb1-autoloop.timer
systemctl --user list-timers rb1-autoloop.timer --no-pager
