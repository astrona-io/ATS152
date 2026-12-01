---
title: Common Mistakes
order: 1
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is one or two commands.

## journalctl shows "-- No entries --"

`telemetry-api` is a system service, and `student` may not read its lines. Run `sudo journalctl -u telemetry-api`.

## error-line says error.txt does not hold the error line

`error.txt` holds a line from systemd, such as `Failed with result 'exit-code'`, or it is empty because `journalctl` ran without `sudo`. Save the line from `telemetry-api` itself, the one with `is not a valid port number`.

## running says telemetry-api does not run

You fixed the settings file but did not start the service again. Run `sudo systemctl restart telemetry-api`, then read the journal: a new error line means the port is still wrong.

## restart-policy says systemd does not restart telemetry-api

You changed the unit file but systemd still uses the old version. Run `sudo systemctl daemon-reload`, then `systemctl show -p Restart telemetry-api` prints `Restart=on-failure`.

## Permission denied when you change a file

The settings file and the unit file belong to `root`. Use `sudo nano`, `sudo sed -i` or `| sudo tee`; `sudo echo ... > file` does not work, because the shell opens the file as `student`.
