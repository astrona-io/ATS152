#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-152-lab-010-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/journal-152-010-04-01
student_bash 'cd ~/journal-152-010-04-01 && sudo journalctl -u telemetry-api -o cat --no-pager | grep "not a valid port" | head -n 1 > error.txt'
as_student sudo sed -i 's/^LISTEN_PORT=80800$/LISTEN_PORT=8080/' /etc/telemetry-api.conf
as_student sudo sed -i 's/^Restart=no$/Restart=on-failure/' /etc/systemd/system/telemetry-api.service
as_student sudo systemctl daemon-reload
as_student sudo systemctl restart telemetry-api
