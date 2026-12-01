# Read The Journal

`systemctl status` tells you that a service failed. It does not always tell you why. The program itself usually says why, in a line it prints just before it stops. This part shows where that line goes and how to find it.

## What the journal is

A log is a list of messages that programs write while they run, each with a time. On Ubuntu, most logs go to one place: the journal. The program `systemd-journald` collects them. It is a service of systemd, so it runs all the time.

The journal gets lines from many sources:

- everything a service prints to its output (standard output and standard error), because systemd connects that output to the journal;
- messages from systemd itself, such as `Started` and `Failed`;
- messages from the kernel and from other programs.

For each line, `systemd-journald` stores the time, the unit, the program name, the PID and a priority: how serious the message is, from `emerg` (the system cannot be used) down to `debug`. `journalctl` reads the journal and filters it.

![Diagram: services, systemd and the kernel write lines; systemd-journald stores them with unit, PID, priority and time; journalctl reads and filters them with -u, -n, -p, --since, -b and -f](images/journal-flow.svg)

## Read a service's lines with -u

Your playground has a service called `orbit-sync`, and it failed:

```sh
systemctl status orbit-sync --no-pager
```

```text
× orbit-sync.service - Orbit data sync for starport
     Loaded: loaded (/etc/systemd/system/orbit-sync.service; enabled; preset: enabled)
     Active: failed (Result: exit-code) since Tue 2026-12-01 12:18:27 UTC; 1s ago
   Duration: 2ms
    Process: 2791 ExecStart=/usr/local/bin/orbit-sync (code=exited, status=1/FAILURE)
   Main PID: 2791 (code=exited, status=1/FAILURE)
        CPU: 1ms
```

`status=1/FAILURE` means the program ended with exit code 1: it stopped itself because of an error. The reason is not here. `journalctl -u` (unit) shows the journal lines of one unit. Try it as `student` first:

```sh
journalctl -u orbit-sync --no-pager
```

```text
Hint: You are currently not seeing messages from other users and the system.
      Users in groups 'adm', 'systemd-journal' can see all messages.
      Pass -q to turn off this notice.
-- No entries --
```

`orbit-sync` is a system service, and a normal user sees only their own lines. Members of the groups `adm` and `systemd-journal` may read everything; `student` is not one of them, so use `sudo`:

```sh
sudo journalctl -u orbit-sync --no-pager
```

```text
Dec 01 12:18:27 starport systemd[1]: Started orbit-sync.service - Orbit data sync for starport.
Dec 01 12:18:27 starport orbit-sync[2791]: orbit-sync: cannot read /etc/orbit-sync.conf: No such file or directory
Dec 01 12:18:27 starport systemd[1]: orbit-sync.service: Main process exited, code=exited, status=1/FAILURE
Dec 01 12:18:27 starport systemd[1]: orbit-sync.service: Failed with result 'exit-code'.
```

Each line has the time, the host name (`starport`), the program and its PID in brackets, and the message. Lines from `systemd[1]` come from systemd; the line from `orbit-sync[2791]` comes from the service itself, and it gives the reason: the file `/etc/orbit-sync.conf` is missing.

`sudo systemctl status` also shows the last lines of the journal, below the state. Without `sudo` it leaves them out, as above.

`--no-pager` prints straight to the terminal. Without it, `journalctl` opens the long output in `less`: use the arrow keys and press `q` to quit, `G` to jump to the end.

## The last lines with -n

A busy service has thousands of lines. `-n` shows only the last ones:

```sh
sudo journalctl -u orbit-sync -n 1 --no-pager
```

```text
Dec 01 12:18:27 starport systemd[1]: orbit-sync.service: Failed with result 'exit-code'.
```

`-e` (end) opens the pager at the last line instead. `-x` adds help text from systemd to some lines. You see `journalctl -xeu <name>` in many error messages; it is `-x`, `-e` and `-u` together.

## A time range with --since and -b

`--since` shows lines from a time on. It takes a time such as `"2026-12-01 12:00"`, or words such as `today`, `yesterday` and `"10 minutes ago"`. `--until` sets the end:

```sh
sudo journalctl -u orbit-sync --since today --no-pager | head -2
```

```text
Dec 01 12:18:27 starport systemd[1]: Started orbit-sync.service - Orbit data sync for starport.
Dec 01 12:18:27 starport orbit-sync[2791]: orbit-sync: cannot read /etc/orbit-sync.conf: No such file or directory
```

`-b` (boot) shows only lines from the current boot. Each start of the machine is one boot, and `--list-boots` lists them:

```sh
sudo journalctl --list-boots --no-pager
```

```text
IDX BOOT ID                          FIRST ENTRY                 LAST ENTRY
  0 a159885874044757a751554baac8117b Tue 2026-12-01 12:18:26 UTC Tue 2026-12-01 12:18:29 UTC
```

`0` is this boot and `-1` the one before. `-b -1` shows the lines from before the last reboot, if the journal keeps them on disk. Ubuntu does that by default, in `/var/log/journal`.

## A priority with -p

`-p` (priority) shows lines of one priority and every more serious one. The names, from most to least serious, are `emerg`, `alert`, `crit`, `err`, `warning`, `notice`, `info` and `debug`:

```sh
sudo journalctl -u orbit-sync -p warning --no-pager
```

```text
Dec 01 12:18:27 starport systemd[1]: orbit-sync.service: Failed with result 'exit-code'.
```

The line from `orbit-sync` with the reason is missing. A service that just prints text gets the priority `info`, even when the text is an error message. Only programs that set a priority, such as systemd, show up in `-p err` or `-p warning`. Use `-p` to scan a whole machine for trouble, for example `sudo journalctl -p err -b`, and then read all lines of the unit you found.

## Follow new lines with -f

`-f` (follow) shows the last lines and then waits, printing each new line as it arrives, like `tail -f`. Run it in one terminal while you restart a service in another, and you watch the service start or fail. Press `Ctrl+C` to stop following.

```sh
sudo journalctl -u orbit-sync -f
```

## Undo

Reading the journal changes nothing, so there is nothing to undo.

> [!NOTE]
> **Fedora/RHEL:** `journalctl` and its options are the same. The group that may read the whole journal is `wheel` for administrators, besides `systemd-journal`; Ubuntu uses `adm`. When the folder `/var/log/journal` does not exist, the journal is kept only in memory and `-b -1` shows nothing after a reboot; some RHEL releases ship that way.

> [!TIP]
> **Why this matters for cloud native:** on a Kubernetes node, the kubelet and the container runtime are systemd services. When a node shows `NotReady`, `sudo journalctl -u kubelet -n 50` is one of the first commands to run. Inside the cluster, `kubectl logs` does the same job for a container: it shows what the program printed.

You can now read the lines of one service with `journalctl -u`, and narrow them down by count, time, boot and priority.

## Common pitfalls

> [!WARNING]
> - `journalctl -u <name>` without `sudo` prints `-- No entries --` for a system service. That does not mean the service wrote nothing. Use `sudo`.
> - `-p err` hides plain text that a service prints, even an error message, because it has the priority `info`. Read all lines of the unit.
> - Without `--no-pager`, the output opens in `less`. Press `q` to get back to the prompt.
