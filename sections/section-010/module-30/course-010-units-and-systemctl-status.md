# Units And systemctl status

Before you change a service, you look at it: is it running, does it start at boot, and where are its settings? This part explains how systemd describes services and how `systemctl status` answers those questions.

## systemd, units and services

systemd is the init system of Ubuntu: the first process (PID 1) that the kernel starts. It starts everything else, watches it, and stops it at shutdown. You met it in the module Processes.

systemd manages units. A unit is one thing systemd knows how to handle, described in a small text file, the unit file. The name ends with the unit type:

- `.service`: a program that runs in the background, such as `nginx.service`. This module is about services.
- `.target`: a group of units that belong together, such as `multi-user.target`, the normal running state of a server.
- `.timer`, `.socket`, `.mount` and others, which you meet later.

A service is often called a daemon: a program that runs in the background without a terminal. `systemctl` (system control) is the command that talks to systemd. You can leave out `.service`: `systemctl status nginx` means `nginx.service`.

## Read the state with systemctl status

Start `bash` and look at `nginx`:

```sh
bash
systemctl status nginx
```

```text
○ nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; disabled; preset: enabled)
     Active: inactive (dead)
       Docs: man:nginx(8)
```

When the output is longer than the screen, `systemctl` opens it in the pager `less`; press `q` to leave. The lines tell you:

- The circle `○` means not running; a filled `●` in green means running.
- `Loaded` shows where the unit file is, and `disabled`: the service does not start at boot. `preset: enabled` is the default that Ubuntu suggests for new packages.
- `Active: inactive (dead)` means it does not run now.

Two words are easy to mix up. **Active** is about now: does the service run at this moment? **Enabled** is about boot: does systemd start it when the machine starts? The two are independent. A service can be active but disabled (runs now, gone after a reboot), or enabled but inactive (stopped now, back after a reboot).

![Diagram: active is about now and enabled is about boot; start and stop change active, enable and disable change enabled, and enable --now and disable --now change both](images/active-and-enabled.svg)

Here is the same service when it runs. You learn to start it in the next part:

```text
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; disabled; preset: enabled)
     Active: active (running) since Tue 2026-12-01 12:13:22 UTC; 112ms ago
       Docs: man:nginx(8)
    Process: 1119 ExecStartPre=/usr/sbin/nginx -t -q -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
    Process: 1120 ExecStart=/usr/sbin/nginx -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
   Main PID: 1122 (nginx)
      Tasks: 7 (limit: 26765)
     Memory: 5.0M (peak: 5.9M)
        CPU: 12ms
     CGroup: /system.slice/nginx.service
             ├─1122 "nginx: master process /usr/sbin/nginx -g daemon on; master_process on;"
             ├─1123 "nginx: worker process"
             ...
```

`Main PID` is the main process of the service. `CGroup` (control group) lists every process that belongs to it; systemd keeps them together, so it can stop all of them at once. With `sudo`, the status also shows the last lines of the service's log. The number of worker processes and the PIDs on your VM differ.

## Short answers for scripts

`systemctl is-active` and `systemctl is-enabled` print one word, which is easy to check in a script:

```sh
systemctl is-active nginx
systemctl is-enabled nginx
```

```text
inactive
disabled
```

Both also return exit status 0 only when the answer is yes (`active`, `enabled`).

## The unit file

`systemctl cat` prints the unit file, with its path on the first line. The top of the nginx file is a long comment; here are the parts that matter:

```sh
systemctl cat nginx
```

```text
# /usr/lib/systemd/system/nginx.service
...
[Unit]
Description=A high performance web server and a reverse proxy server
Documentation=man:nginx(8)
After=network-online.target remote-fs.target nss-lookup.target
Wants=network-online.target
ConditionFileIsExecutable=/usr/sbin/nginx

[Service]
Type=forking
PIDFile=/run/nginx.pid
ExecStartPre=/usr/sbin/nginx -t -q -g 'daemon on; master_process on;'
ExecStart=/usr/sbin/nginx -g 'daemon on; master_process on;'
ExecReload=/usr/sbin/nginx -g 'daemon on; master_process on;' -s reload
ExecStop=-/sbin/start-stop-daemon --quiet --stop --retry QUIT/5 --pidfile /run/nginx.pid
TimeoutStopSec=5
KillMode=mixed

[Install]
WantedBy=multi-user.target
```

A unit file has sections in square brackets:

- `[Unit]` describes the unit and its order: `After=` starts it after the network.
- `[Service]` says how to run it: `ExecStart=` is the command, `ExecReload=` the reload command.
- `[Install]` says what `enable` does: `WantedBy=multi-user.target` starts it with the normal running state.

Unit files live in two places. Packages put theirs in `/usr/lib/systemd/system/`. Your own units and your changes go in `/etc/systemd/system/`, which wins when the same name is in both. Never edit the files in `/usr/lib`; a package update replaces them.

## List the services

`systemctl list-units --type=service` lists the loaded services; `--state=running` keeps the running ones. On your VM the list is longer than this one from a test container:

```sh
systemctl list-units --type=service --state=running
```

```text
  UNIT                     LOAD   ACTIVE SUB     DESCRIPTION
  dbus.service             loaded active running D-Bus System Message Bus
  nginx.service            loaded active running A high performance web server and a reverse proxy server
  systemd-journald.service loaded active running Journal Service
...
3 loaded units listed.
```

`systemctl --failed` lists the units that failed. These commands only read information, so there is nothing to undo.

> [!NOTE]
> **Fedora/RHEL:** systemd and `systemctl` work the same. Package unit files are in `/usr/lib/systemd/system/` there too. A difference: Fedora installs new services disabled and stopped, while Ubuntu usually starts and enables a service when you install its package.

> [!TIP]
> **Why this matters for Cloud Native:** on every Kubernetes node, the `kubelet` and the container runtime (such as `containerd`) run as systemd services. When a node is `NotReady`, `systemctl status kubelet` is one of the first commands an administrator runs.

You can now read whether a service is active and enabled, find its unit file, and list the services of a machine.

## Common pitfalls

> [!WARNING]
> - Active and enabled are different. `enable` alone does not start a service now, and `start` alone does not make it start at boot.
> - `systemctl status` opens a pager when the output is long. Press `q` to get the prompt back.
> - Without `sudo`, `systemctl status` may leave out the log lines. Run `sudo systemctl status <name>` to see them.
