#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-152-lab-010-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/journal-152-010-04-01
quiet_login_message
new_workspace "$workspace"
ensure_packages python3 curl
# The service runs as its own system user, not as root.
getent passwd telemetry >/dev/null ||
  sudo useradd --system --no-create-home --shell /usr/sbin/nologin telemetry
root_file /srv/telemetry-api/index.html <<'FILE'
telemetry ok
FILE
root_file /usr/local/bin/telemetry-api 0755 <<'FILE'
#!/bin/bash
# Serves /srv/telemetry-api on the port set in /etc/telemetry-api.conf.
conf=/etc/telemetry-api.conf
port="$(sed -n "s/^LISTEN_PORT=//p" "$conf")"
if [[ ! "$port" =~ ^[0-9]+$ ]] || (( port < 1 || port > 65535 )); then
  echo "telemetry-api: LISTEN_PORT=$port is not a valid port number (1-65535)" >&2
  exit 1
fi
echo "telemetry-api: listening on 127.0.0.1:$port"
exec python3 -m http.server "$port" --bind 127.0.0.1 --directory /srv/telemetry-api
FILE
# The mistake: one zero too many.
root_file /etc/telemetry-api.conf <<'FILE'
# Settings of the telemetry API. The API answers on port 8080.
LISTEN_PORT=80800
FILE
root_file /etc/systemd/system/telemetry-api.service <<'FILE'
[Unit]
Description=Telemetry API for starport
After=network.target

[Service]
User=telemetry
ExecStart=/usr/local/bin/telemetry-api
Restart=no

[Install]
WantedBy=multi-user.target
FILE
sudo systemctl daemon-reload
sudo systemctl stop telemetry-api >/dev/null 2>&1 || true
sudo systemctl reset-failed telemetry-api >/dev/null 2>&1 || true
sudo systemctl enable telemetry-api >/dev/null 2>&1
# The start fails and leaves the reason in the journal.
sudo systemctl start telemetry-api >/dev/null 2>&1 || true
