#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-152-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/procs-152-010-01-01
quiet_login_message
new_workspace "$workspace"
# The busy process and three decoys, each started by systemd as its own unit.
id nova >/dev/null 2>&1 || sudo useradd --create-home --shell /bin/bash nova
for unit in beacon-encoder beacon-archiver beacon-listener orbit-logger; do
  sudo systemctl stop "$unit" 2>/dev/null || true
  sudo systemctl reset-failed "$unit" 2>/dev/null || true
done
sudo install -m 0755 /usr/bin/sha256sum /usr/local/bin/beacon-encoder
sudo install -m 0755 /usr/bin/sha256sum /usr/local/bin/beacon-archiver
sudo install -m 0755 /usr/bin/sleep /usr/local/bin/beacon-listener
sudo install -m 0755 /usr/bin/sleep /usr/local/bin/orbit-logger
sudo systemd-run --quiet --unit=beacon-encoder --uid=nova --gid=nova -p CPUQuota=40% \
  /usr/local/bin/beacon-encoder /dev/zero
sudo systemd-run --quiet --unit=beacon-archiver -p CPUQuota=8% /usr/local/bin/beacon-archiver /dev/zero
sudo systemd-run --quiet --unit=beacon-listener --uid=nova --gid=nova /usr/local/bin/beacon-listener infinity
sudo systemd-run --quiet --unit=orbit-logger --uid=student --gid=student /usr/local/bin/orbit-logger infinity
