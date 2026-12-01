# Processes And Services

Every program that runs on Linux is a process. A web server, a database, the shell you type in and every container on a Kubernetes node are processes that the kernel starts, schedules and stops. When a server is slow, a program hangs or a service does not come up, you need to see these processes and act on them.

The section starts with processes themselves. You learn what a process is, how the kernel numbers it with a process ID, and how `ps` and `top` show which processes run and how much CPU and memory each one uses.

Next, you learn how to tell a process what to do with a signal. A signal can ask a program to stop cleanly, force it to stop at once, or ask it to read its settings again. `kill`, `pgrep` and `pkill` send them.

Last, you meet systemd, the program that starts and watches the services of an Ubuntu system. You start, stop and enable services with `systemctl`, and you read their logs with `journalctl` to find out why a service fails.

## What you will learn

When you finish this section, you will be able to:

- Explain what a process, a process ID and a parent process are, and list processes with `ps`.
- Find the processes that use the most CPU or memory with `top` and `ps`.
- Send signals with `kill`, `pgrep` and `pkill`, and choose between SIGTERM, SIGKILL and SIGHUP.
- Start, stop, enable and disable a service with `systemctl`, and read its status.
- Read the system journal with `journalctl` and use it to fix a service that fails to start.
