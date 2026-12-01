# Start, Stop And Enable Services

A new web server has to serve pages now and again after every reboot. An old service you no longer need has to stop now and stay stopped. This part shows the `systemctl` commands that do both. Changing a service changes the whole system, so these commands need `sudo`.

## Start and stop

`systemctl start` starts a service now. It prints nothing when it works:

```sh
sudo systemctl start nginx
systemctl is-active nginx
```

```text
active
```

The web server answers. `curl` fetches a web page and prints it; `-s` (silent) hides the progress bar:

```sh
curl -s http://localhost
```

```text
<h1>Welcome to starport</h1>
```

`systemctl stop` stops it. systemd sends the stop signal to every process of the service, as you saw with `kill` in the module Signals:

```sh
sudo systemctl stop nginx
systemctl is-active nginx
```

```text
inactive
```

Nothing listens on port 80 any more:

```sh
curl -sS http://localhost
```

```text
curl: (7) Failed to connect to localhost port 80 after 0 ms: Couldn't connect to server
```

`-S` shows the error that `-s` would hide.

## Restart and reload

After you change the settings of a service, it has to read them again. There are two ways:

- `sudo systemctl restart nginx` stops the service and starts it again. Open connections break.
- `sudo systemctl reload nginx` asks the running service to read its settings again, without stopping. It runs the `ExecReload=` line of the unit file; for many services that sends SIGHUP. Not every service supports it.

`sudo systemctl reload-or-restart nginx` reloads when the service can, and restarts otherwise.

## Enable and disable

Starting a service does not make it start at boot. Check:

```sh
systemctl is-enabled nginx
```

```text
disabled
```

`systemctl enable` makes it start at boot:

```sh
sudo systemctl enable nginx
```

```text
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service → /usr/lib/systemd/system/nginx.service.
```

The last line shows what `enable` really does. It reads `WantedBy=multi-user.target` from the `[Install]` section and creates a symbolic link (a file that points to another file) in the folder `multi-user.target.wants`. At boot, systemd starts everything that `multi-user.target` wants. The first two lines come from an older start system that Ubuntu keeps for compatibility; you can ignore them.

`systemctl disable` removes the link:

```sh
sudo systemctl disable nginx
```

```text
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable nginx
Removed "/etc/systemd/system/multi-user.target.wants/nginx.service".
```

Neither `enable` nor `disable` changes whether the service runs now.

## Both at once with --now

Most of the time you want both: start now and at boot, or stop now and not at boot. `--now` adds the `start` or `stop`:

```sh
sudo systemctl enable --now nginx
systemctl is-active nginx
systemctl is-enabled nginx
```

```text
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service → /usr/lib/systemd/system/nginx.service.
active
enabled
```

`sudo systemctl disable --now <name>` stops a service and disables it. Here it is on a small service called `old-beacon`, from a test machine:

```sh
sudo systemctl disable --now old-beacon
systemctl is-active old-beacon
systemctl is-enabled old-beacon
```

```text
Removed "/etc/systemd/system/multi-user.target.wants/old-beacon.service".
inactive
disabled
```

## Undo

Put the playground back the way it started, with `nginx` stopped and disabled:

```sh
sudo systemctl disable --now nginx
```

> [!NOTE]
> **Fedora/RHEL:** the commands are the same. Fedora has no `systemd-sysv-install` lines, so `enable` prints only the `Created symlink` line. The web server package is also `nginx`, but Fedora uses the folder `/usr/share/nginx/html` for the home page.

> [!TIP]
> **Why this matters for cloud native:** when you set up a Kubernetes node by hand, one step is `sudo systemctl enable --now kubelet`, and the container runtime gets the same treatment. Inside Kubernetes, the cluster does this job for your containers: it starts them, restarts them when they fail, and starts them again after a node reboots.

You can now start, stop, restart and reload a service, and decide with `enable` and `disable` whether it starts at boot. `--now` does both in one command.

## Common pitfalls

> [!WARNING]
> - `sudo systemctl enable nginx` without `--now` leaves it stopped until the next boot.
> - `systemctl stop` without `disable` lets the service come back after a reboot.
> - Without `sudo`, `systemctl start` fails with `Failed to start nginx.service: Access denied` or asks for a password. Put `sudo` in front.
