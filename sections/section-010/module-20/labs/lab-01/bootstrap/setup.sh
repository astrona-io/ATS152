#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-152-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/signals-152-010-02-01
quiet_login_message
new_workspace "$workspace"
state=/var/lib/astrona-lab-152
sudo mkdir -p "$state"
sudo chmod 0700 "$state"
for name in orbit-logger stuck-uplink beacon-relay; do
  sudo systemctl stop "lab-$name" 2>/dev/null || true
  sudo systemctl reset-failed "lab-$name" 2>/dev/null || true
done
# Three small bash programs. Each writes to the journal and to beacons.log.
write_program() {
  root_file "/usr/local/bin/$1" 0755 <<FILE
#!/bin/bash
log=$workspace/beacons.log
say() { echo "$1: \$1"; echo "\$(date +%T) $1: \$1" >> "\$log"; }
$2
say "started as PID \$\$"
while true; do sleep 1; done
FILE
}
write_program orbit-logger 'trap "say \"reloaded configuration\"" HUP'
write_program stuck-uplink 'trap "say \"ignored SIGTERM, still sending\"" TERM'
write_program beacon-relay 'trap "say \"clean shutdown\"; exit 0" TERM'
for name in orbit-logger stuck-uplink beacon-relay; do
  sudo systemd-run --quiet --unit="lab-$name" --uid=student --gid=student "/usr/local/bin/$name"
done
for name in orbit-logger stuck-uplink beacon-relay; do
  pid=""
  for _ in $(seq 1 20); do
    pid="$(systemctl show --property=MainPID --value "lab-$name")"
    [[ "$pid" != 0 && -n "$pid" ]] && break
    sleep 0.5
  done
  echo "$pid" | sudo tee "$state/$name.pid" >/dev/null
done
