# Summary

systemd connects the output of every service to the journal, and `systemd-journald` stores each line with its time, unit, PID and priority. `journalctl` reads it. A system service's lines need `sudo`, or membership of the group `adm` or `systemd-journal`.

To fix a service that does not start, follow the trail: `systemctl --failed` finds it, `sudo journalctl -u <name>` shows the line in which the program says why, you fix the cause and run `sudo systemctl restart <name>`. The systemd lines around it, such as `Failed with result 'exit-code'`, only say that it stopped.

After you change a unit file, `sudo systemctl daemon-reload` makes systemd use the new version. `Restart=on-failure` in `[Service]` makes systemd start a service again when it crashes, up to a limit; after `Start request repeated too quickly`, run `sudo systemctl reset-failed <name>`.

- `sudo journalctl -u <name>`: the lines of one unit; `-n 20` the last 20; `-f` follow.
- `--since today`, `--since "10 minutes ago"`, `-b`, `-b -1`: a time range or a boot.
- `-p err`: only lines with that priority or worse; plain program output is `info`.
- `-o cat`: only the messages.
- `systemctl --failed`, `systemctl is-failed <name>`: failed units.
- `systemctl show -p Restart <name>`: a setting as systemd has loaded it.
- `sudo systemctl daemon-reload`: read changed unit files.

<!-- astrona:playground:destroy -->
