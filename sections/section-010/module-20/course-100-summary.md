# Summary

A signal is a short numbered message that the kernel delivers to a process. The program can do the default action, catch the signal and run its own code, or ignore it. Four signals cover daily work: SIGTERM (15) asks a process to stop and lets it clean up, SIGKILL (9) ends it at once and cannot be caught, SIGINT (2) is Ctrl+C, and SIGHUP (1) often tells a service to read its settings again.

`kill` sends a signal to a PID; without a signal it sends SIGTERM. Send SIGTERM first and SIGKILL only when the process is still there. A normal user can signal only their own processes.

`pgrep` finds processes by name and `pkill` signals them by name. `-x` matches the exact name, `-u` one user, and `-f` the whole command line. Run `pgrep` with the same pattern before `pkill`, so you know what it hits.

- `kill -l`: list the signals.
- `kill <PID>`, `kill -KILL <PID>`, `kill -HUP <PID>`: signal one process.
- `pgrep -l -u <user>`, `pgrep -x <name>`, `pgrep -a -f <pattern>`: find processes.
- `pkill -x <name>`: signal processes by name.

<!-- astrona:playground:destroy -->
