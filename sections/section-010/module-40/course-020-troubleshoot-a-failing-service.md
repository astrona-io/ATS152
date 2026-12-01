# Troubleshoot A Failing Service

A service that does not start always leaves the same trail: systemd marks it `failed`, and the program writes the reason to the journal just before it stops. Following that trail in a fixed order is faster than guessing. This part walks through it on `orbit-sync`, and then shows how to make systemd restart a service by itself.

## Step 1: find what failed

`systemctl --failed` lists every unit in the state `failed`:

```sh
systemctl --failed --no-pager
```

```text
  UNIT               LOAD   ACTIVE SUB    DESCRIPTION
● orbit-sync.service loaded failed failed Orbit data sync for starport

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

1 loaded units listed.
```

`systemctl is-failed orbit-sync` prints `failed` for one unit. The state `failed` means systemd tried to start the service and the program stopped with an error.

## Step 2: read the reason

`sudo systemctl status` shows the state and the last journal lines; `sudo journalctl -u` shows all of them:

```sh
sudo journalctl -u orbit-sync --no-pager
```

```text
Dec 01 12:18:27 starport systemd[1]: Started orbit-sync.service - Orbit data sync for starport.
Dec 01 12:18:27 starport orbit-sync[2791]: orbit-sync: cannot read /etc/orbit-sync.conf: No such file or directory
Dec 01 12:18:27 starport systemd[1]: orbit-sync.service: Main process exited, code=exited, status=1/FAILURE
Dec 01 12:18:27 starport systemd[1]: orbit-sync.service: Failed with result 'exit-code'.
```

Read the line from the service itself, not only the systemd lines around it. `Failed with result 'exit-code'` only says that the program stopped with an error. The line before it says which error.

## Step 3: check the cause

The message names a file. Check it:

```sh
ls -l /etc/orbit-sync.conf
```

```text
ls: cannot access '/etc/orbit-sync.conf': No such file or directory
```

The journal was right. To see which program the service runs and with which settings, print the unit file with `systemctl cat orbit-sync`.

## Step 4: fix it and start again

Create the settings file. `sudo tee` writes what it reads to a file as `root`, because a plain `>` would run as `student`:

```sh
echo "SYNC_TARGET=ground-station" | sudo tee /etc/orbit-sync.conf
```

```text
SYNC_TARGET=ground-station
```

Restart the service and check it:

```sh
sudo systemctl restart orbit-sync
systemctl status orbit-sync --no-pager
```

```text
● orbit-sync.service - Orbit data sync for starport
     Loaded: loaded (/etc/systemd/system/orbit-sync.service; enabled; preset: enabled)
     Active: active (running) since Tue 2026-12-01 12:18:36 UTC; 15ms ago
   Main PID: 2824 (orbit-sync)
      Tasks: 2 (limit: 26765)
     Memory: 880.0K (peak: 1008.0K)
        CPU: 8ms
     CGroup: /system.slice/orbit-sync.service
             ├─2824 /bin/bash /usr/local/bin/orbit-sync
             └─2825 sleep 60
```

Confirm in the journal that the program is happy, not only that it runs:

```sh
sudo journalctl -u orbit-sync -n 2 --no-pager
```

```text
Dec 01 12:18:36 starport systemd[1]: Started orbit-sync.service - Orbit data sync for starport.
Dec 01 12:18:36 starport orbit-sync[2824]: orbit-sync: settings read from /etc/orbit-sync.conf, syncing every 60 seconds
```

## Restart a service when it fails

By default systemd does not start a service again when it stops. `systemctl show -p` prints one setting of a unit as systemd has loaded it:

```sh
systemctl show -p Restart orbit-sync
```

```text
Restart=no
```

The setting `Restart=` in the `[Service]` section changes that. `Restart=on-failure` restarts the service when it ends with an error or is killed by a signal such as SIGKILL, but not when it stops cleanly or when you stop it with `systemctl stop`. `Restart=always` restarts it in every case except `systemctl stop`.

### Change the unit file

The unit file is `/etc/systemd/system/orbit-sync.service`. Add `Restart=on-failure` below `ExecStart=`, with an editor such as `sudo nano`, or with `sed`. `sed -i` changes a file in place; the command `/^ExecStart=/a ...` adds a line after the line that starts with `ExecStart=`:

```sh
sudo sed -i "/^ExecStart=/a Restart=on-failure" /etc/systemd/system/orbit-sync.service
```

### Load it with daemon-reload

systemd reads unit files when it starts and keeps them in memory. After you change one, it still uses the old version and warns you:

```sh
systemctl cat orbit-sync
```

```text
# Warning: orbit-sync.service changed on disk, the version systemd has loaded is outdated.
# This output shows the current version of the unit's original fragment and drop-in files.
# If fragments or drop-ins were added or removed, they are not properly reflected in this output.
# Run 'systemctl daemon-reload' to reload units.
# /etc/systemd/system/orbit-sync.service
[Unit]
Description=Orbit data sync for starport

[Service]
ExecStart=/usr/local/bin/orbit-sync
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

`systemctl daemon-reload` makes systemd read every unit file again. It does not restart any service:

```sh
sudo systemctl daemon-reload
systemctl show -p Restart orbit-sync
```

```text
Restart=on-failure
```

### Watch it work

Kill the main process with SIGKILL, as a crash would, and read the journal:

```sh
sudo kill -KILL $(systemctl show -p MainPID --value orbit-sync)
sudo journalctl -u orbit-sync -n 4 --no-pager
```

```text
Dec 01 12:18:37 starport systemd[1]: orbit-sync.service: Failed with result 'signal'.
Dec 01 12:18:37 starport systemd[1]: orbit-sync.service: Scheduled restart job, restart counter is at 1.
Dec 01 12:18:37 starport systemd[1]: Started orbit-sync.service - Orbit data sync for starport.
Dec 01 12:18:37 starport orbit-sync[2854]: orbit-sync: settings read from /etc/orbit-sync.conf, syncing every 60 seconds
```

`--value` prints only the value, without `MainPID=`. systemd saw the signal, scheduled a restart and started the service again with a new PID.

### Restarts have a limit

A restart does not fix a broken setting. If the settings file is missing again, the service fails, restarts, fails again, and systemd gives up after five starts in ten seconds:

```text
Dec 01 12:18:39 starport systemd[1]: orbit-sync.service: Scheduled restart job, restart counter is at 4.
Dec 01 12:18:39 starport systemd[1]: orbit-sync.service: Start request repeated too quickly.
Dec 01 12:18:39 starport systemd[1]: orbit-sync.service: Failed with result 'exit-code'.
Dec 01 12:18:39 starport systemd[1]: Failed to start orbit-sync.service - Orbit data sync for starport.
```

After `Start request repeated too quickly`, systemd refuses to start the service for a short time even when you fix the cause, and `systemctl restart` prints `Job for orbit-sync.service failed`. `systemctl reset-failed` clears the failed state and the counter, so the next start works:

```sh
sudo systemctl reset-failed orbit-sync
sudo systemctl restart orbit-sync
systemctl is-active orbit-sync
```

```text
active
```

## Undo

Put the playground back the way it started: remove the restart line and the settings file, load the unit again and restart the service, which fails again:

```sh
sudo sed -i "/^Restart=on-failure$/d" /etc/systemd/system/orbit-sync.service
sudo rm /etc/orbit-sync.conf
sudo systemctl daemon-reload
sudo systemctl restart orbit-sync
```

> [!NOTE]
> **Fedora/RHEL:** the steps and commands are the same. To change a unit that a package installed, do not edit the file in `/usr/lib/systemd/system/` on either system; `sudo systemctl edit <name>` writes your changes to a separate file in `/etc/systemd/system/<name>.service.d/` and runs `daemon-reload` for you.

> [!TIP]
> **Why this matters for cloud native:** a Kubernetes node is debugged the same way: `systemctl status kubelet`, then `journalctl -u kubelet`, fix the cause, restart. `Restart=on-failure` is how systemd keeps the kubelet running, and the limit on fast restarts is the same idea as `CrashLoopBackOff` for a pod: restarting a program with a broken setting does not help.

You can now find a failed service, read why it failed, fix the cause and start it again, and make systemd restart a service that crashes.

## Common pitfalls

> [!WARNING]
> - Reading only `Failed with result 'exit-code'`. That line only says the program stopped with an error; the line from the program just before it says why.
> - Changing a unit file without `sudo systemctl daemon-reload`. systemd keeps using the old version, and `systemctl cat` and `systemctl status` warn that the file `changed on disk`.
> - `echo "..." > /etc/orbit-sync.conf` with `sudo` in front of `echo` still fails with `Permission denied`, because the shell opens the file as `student`. Use `| sudo tee <file>`.
> - After `Start request repeated too quickly`, a restart fails until you run `sudo systemctl reset-failed <name>`.
