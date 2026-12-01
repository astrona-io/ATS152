# Enable A Web Server — Solution

You solve this lab with `systemctl`: `enable --now` for the new service, `disable --now` for the old one. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The times and PIDs below come from a test machine. Yours are different.

## Step 1: look at the starting state

Start `bash`. `systemctl is-active` and `is-enabled` take several units and print one line for each, in order:

```sh
bash
systemctl is-active nginx old-beacon
systemctl is-enabled nginx old-beacon
```

```text
inactive
active
disabled
enabled
```

`nginx` is stopped and disabled; `old-beacon` runs and is enabled. Look at `old-beacon` with `sudo`, so that you also see its log lines:

```sh
sudo systemctl status old-beacon --no-pager
```

```text
● old-beacon.service - Old beacon that sends a ping every 30 seconds
     Loaded: loaded (/etc/systemd/system/old-beacon.service; enabled; preset: enabled)
     Active: active (running) since Tue 2026-12-01 12:15:10 UTC; 1s ago
   Main PID: 1829 (bash)
      Tasks: 2 (limit: 26765)
     Memory: 524.0K (peak: 972.0K)
        CPU: 2ms
     CGroup: /system.slice/old-beacon.service
             ├─1829 /bin/bash -c "while true; do echo old-beacon: ping; sleep 30; done"
             └─1830 sleep 30

Dec 01 12:15:10 starport systemd[1]: Started old-beacon.service - Old beacon that sends a ping every 30 seconds.
Dec 01 12:15:10 starport bash[1829]: old-beacon: ping
```

`--no-pager` prints the status straight to the terminal instead of opening `less`.

## Step 2: start and enable nginx (checks `nginx-active` and `nginx-enabled`)

`enable --now` makes `nginx` start at boot and starts it now:

```sh
sudo systemctl enable --now nginx
```

```text
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service → /usr/lib/systemd/system/nginx.service.
```

Fetch the home page:

```sh
curl -s http://localhost
```

```text
<h1>Starport mission control</h1>
```

## Step 3: stop and disable old-beacon (check `old-beacon-disabled`)

`disable --now` removes the boot link and stops the service:

```sh
sudo systemctl disable --now old-beacon
```

```text
Removed "/etc/systemd/system/multi-user.target.wants/old-beacon.service".
```

## Step 4: check and submit

```sh
systemctl is-active nginx old-beacon
systemctl is-enabled nginx old-beacon
```

```text
active
inactive
enabled
disabled
```

This is the state the lab asks for, so there is nothing to undo. Check the lab:

```sh
astrona submit
```

Every check passes.
