#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-152-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/signals-152-010-02-01
as_student kill -HUP "$(pgrep -x orbit-logger)"
as_student kill "$(pgrep -x stuck-uplink)"
sleep 3
as_student kill -KILL "$(pgrep -x stuck-uplink)"
as_student pkill -x beacon-relay
sleep 3
