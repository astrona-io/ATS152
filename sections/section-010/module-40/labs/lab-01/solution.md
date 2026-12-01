# Fix A Failing Service — Solution

You solve this lab with `systemctl` and `journalctl`: find the reason in the journal, fix the settings file, then change the unit file and load it with `daemon-reload`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The times and PIDs below come from a test machine. Yours are different.

## Step 1: find what failed

Start `bash` and go to the workspace. List the failed units:

```sh
bash
cd ~/journal-152-010-04-01
systemctl --failed --no-pager
```

```text
  UNIT                  LOAD   ACTIVE SUB    DESCRIPTION
● telemetry-api.service loaded failed failed Telemetry API for starport

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

1 loaded units listed.
```

## Step 2: read the reason and save it (check `error-line`)

Read the journal lines of the service with `sudo`; without it you see `-- No entries --`:

```sh
sudo journalctl -u telemetry-api --no-pager
```

```text
Dec 01 12:18:05 starport systemd[1]: Started telemetry-api.service - Telemetry API for starport.
Dec 01 12:18:05 starport telemetry-api[2669]: telemetry-api: LISTEN_PORT=80800 is not a valid port number (1-65535)
Dec 01 12:18:05 starport systemd[1]: telemetry-api.service: Main process exited, code=exited, status=1/FAILURE
Dec 01 12:18:05 starport systemd[1]: telemetry-api.service: Failed with result 'exit-code'.
```

The second line comes from `telemetry-api[2669]` itself and gives the reason. Save it. `-o cat` prints only the message, without time and host; `grep` picks the line:

```sh
sudo journalctl -u telemetry-api -o cat --no-pager | grep "not a valid port" > error.txt
cat error.txt
```

```text
telemetry-api: LISTEN_PORT=80800 is not a valid port number (1-65535)
```

Copying the whole line with the time into `error.txt` also works.

## Step 3: fix the port (check `running`)

The program reads its port from `/etc/telemetry-api.conf`. `systemctl cat telemetry-api` shows the program it runs, and the program shows the file name. Look at the file:

```sh
cat /etc/telemetry-api.conf
```

```text
# Settings of the telemetry API. The API answers on port 8080.
LISTEN_PORT=80800
```

The port has one zero too many. Fix it with `sudo nano /etc/telemetry-api.conf`, or with `sed`:

```sh
sudo sed -i "s/^LISTEN_PORT=80800$/LISTEN_PORT=8080/" /etc/telemetry-api.conf
cat /etc/telemetry-api.conf
```

```text
# Settings of the telemetry API. The API answers on port 8080.
LISTEN_PORT=8080
```

Restart the service and check it:

```sh
sudo systemctl restart telemetry-api
systemctl is-active telemetry-api
sudo journalctl -u telemetry-api -n 2 --no-pager
curl -s http://127.0.0.1:8080/
```

```text
active
Dec 01 12:18:09 starport systemd[1]: Started telemetry-api.service - Telemetry API for starport.
Dec 01 12:18:09 starport telemetry-api[2688]: telemetry-api: listening on 127.0.0.1:8080
telemetry ok
```

## Step 4: restart on failure (check `restart-policy`)

Look at the current setting:

```sh
systemctl show -p Restart telemetry-api
```

```text
Restart=no
```

Change `Restart=no` to `Restart=on-failure` in the unit file, with `sudo nano /etc/systemd/system/telemetry-api.service` or with `sed`:

```sh
sudo sed -i "s/^Restart=no$/Restart=on-failure/" /etc/systemd/system/telemetry-api.service
systemctl cat telemetry-api
```

```text
# Warning: telemetry-api.service changed on disk, the version systemd has loaded is outdated.
# This output shows the current version of the unit's original fragment and drop-in files.
# If fragments or drop-ins were added or removed, they are not properly reflected in this output.
# Run 'systemctl daemon-reload' to reload units.
# /etc/systemd/system/telemetry-api.service
[Unit]
Description=Telemetry API for starport
After=network.target

[Service]
User=telemetry
ExecStart=/usr/local/bin/telemetry-api
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

The warning says systemd still uses the old version. Load the new one:

```sh
sudo systemctl daemon-reload
systemctl show -p Restart telemetry-api
```

```text
Restart=on-failure
```

## Step 5: check and submit

```sh
systemctl is-active telemetry-api
systemctl is-enabled telemetry-api
```

```text
active
enabled
```

This is the state the lab asks for, so there is nothing to undo. Check the lab:

```sh
astrona submit
```

Every check passes.
