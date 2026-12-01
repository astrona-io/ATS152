#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-152-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/services-152-010-03-01
quiet_login_message
new_workspace "$workspace"
ensure_packages nginx curl
# Ubuntu starts and enables nginx when it installs it; the lab starts with it off.
sudo systemctl disable --now nginx >/dev/null 2>&1
root_file /var/www/html/index.html <<'FILE'
<h1>Starport mission control</h1>
FILE
# The old service the web server replaces: enabled and running.
root_file /etc/systemd/system/old-beacon.service <<'FILE'
[Unit]
Description=Old beacon that sends a ping every 30 seconds

[Service]
ExecStart=/bin/bash -c "while true; do echo old-beacon: ping; sleep 30; done"

[Install]
WantedBy=multi-user.target
FILE
sudo systemctl daemon-reload
sudo systemctl enable --now old-beacon >/dev/null 2>&1
