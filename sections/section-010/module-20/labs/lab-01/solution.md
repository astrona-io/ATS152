# Reload, Stop And Force-Stop Processes With Signals — Solution

You solve this lab with `pgrep` to find each program, and `kill` and `pkill` to send it the right signal. The log `beacons.log` shows how each program reacts. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The PIDs and times below come from a test machine. Yours are different.

## Step 1: look at the starting state

Start `bash`, move into the workspace and read the log:

```sh
bash
cd ~/signals-152-010-02-01
cat beacons.log
```

```text
12:09:36 orbit-logger: started as PID 427
12:09:36 stuck-uplink: started as PID 430
12:09:36 beacon-relay: started as PID 437
```

List your processes by name:

```sh
pgrep -l -u student
```

```text
427 orbit-logger
430 stuck-uplink
437 beacon-relay
443 sleep
444 sleep
445 sleep
```

Each program runs `sleep 1` in a loop, so you also see three short `sleep` processes. Your list also shows your own `sh` and `bash`.

## Step 2: reload orbit-logger (check `reload`)

SIGHUP asks a service to read its settings again. Send it to `orbit-logger`:

```sh
kill -HUP $(pgrep -x orbit-logger)
tail -1 beacons.log
```

```text
12:09:40 orbit-logger: reloaded configuration
```

The program caught the signal and still runs with the same PID:

```sh
pgrep -x orbit-logger
```

```text
427
```

## Step 3: stop stuck-uplink (check `force-stop`)

Ask it to stop with SIGTERM, the default of `kill`, and read the log:

```sh
kill $(pgrep -x stuck-uplink)
tail -1 beacons.log
```

```text
12:09:42 stuck-uplink: ignored SIGTERM, still sending
```

The program caught SIGTERM and kept running:

```sh
pgrep -x stuck-uplink
```

```text
430
```

SIGKILL cannot be caught. Send it:

```sh
kill -KILL $(pgrep -x stuck-uplink)
pgrep -x stuck-uplink
echo $?
```

```text
1
```

`pgrep` finds nothing, and the exit status 1 means "no match".

## Step 4: stop beacon-relay cleanly (check `clean-stop`)

`pkill` sends SIGTERM by name:

```sh
pkill -x beacon-relay
tail -1 beacons.log
```

```text
12:09:52 beacon-relay: clean shutdown
```

Only `orbit-logger` is left:

```sh
pgrep -l -u student
```

```text
427 orbit-logger
520 sleep
```

The programs also write to the system journal. With `sudo` you see them together with the messages of systemd:

```sh
sudo journalctl -u lab-beacon-relay --no-pager
```

```text
Dec 01 12:09:36 starport systemd[1]: Started lab-beacon-relay.service - /usr/local/bin/beacon-relay.
Dec 01 12:09:36 starport beacon-relay[437]: beacon-relay: started as PID 437
Dec 01 12:09:52 starport beacon-relay[437]: beacon-relay: clean shutdown
Dec 01 12:09:52 starport systemd[1]: lab-beacon-relay.service: Deactivated successfully.
```

## Step 5: submit

The lab asked you to stop two programs, so there is nothing to undo. Check the lab:

```sh
astrona submit
```

Every check passes.
