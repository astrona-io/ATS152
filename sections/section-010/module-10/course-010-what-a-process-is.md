# What A Process Is

When a server is slow, the first question is: what is running on it right now? To answer it, you need to know what the kernel runs and how it names each running program. This part explains processes and shows how to list them with `ps`.

## Programs and processes

A program is a file on the disk, for example `/usr/bin/sleep`. A process is one running copy of a program. The kernel (the core of the operating system, which controls the hardware and runs every other program) creates the process, gives it memory and CPU time, and removes it when it ends. When you start the same program twice, you get two processes.

The kernel gives every process a number, the process ID (PID). The PID names exactly one running process; when the process ends, the kernel can give the number to a new process later. Every process also has an owner, the user it runs as, and a parent process (the process that started it), whose number is the parent process ID (PPID).

## Your own processes with ps

The command `ps` (process status) lists processes. Start `bash` first, then run `ps` without options:

```sh
bash
ps
```

```text
    PID TTY          TIME CMD
    106 pts/0    00:00:00 sh
    107 pts/0    00:00:00 bash
    114 pts/0    00:00:00 ps
```

Without options, `ps` lists only the processes of your terminal. `TTY` is the terminal the process belongs to, `TIME` is the CPU time it has used, and `CMD` is the command. You see three processes: the `sh` shell that the terminal started, the `bash` you started from it, and `ps` itself. Your PIDs are different, because the kernel picks the numbers.

The shell variable `$$` holds the PID of the shell you type in:

```sh
echo $$
```

```text
107
```

## Parents and children

The option `-f` (full format) adds the owner (`UID`), the parent (`PPID`) and the start time (`STIME`):

```sh
ps -f
```

```text
UID          PID    PPID  C STIME TTY          TIME CMD
student      106     104  0 12:03 pts/0    00:00:00 sh
student      107     106  0 12:03 pts/0    00:00:00 bash
student      115     107  0 12:03 pts/0    00:00:00 ps -f
```

Read the PPID column: `bash` (107) has the parent 106, which is `sh`, and `ps -f` (115) has the parent 107, which is `bash`. Every command you type becomes a child process of your shell.

You can see this with a process that keeps running. The command `sleep 300` waits 300 seconds and then ends. The `&` at the end starts it in the background, so the prompt comes back at once:

```sh
sleep 300 &
```

```text
[1] 116
```

The shell prints the job number `[1]` and the PID `116`. Run `ps -f` again:

```sh
ps -f
```

```text
UID          PID    PPID  C STIME TTY          TIME CMD
student      106     104  0 12:03 pts/0    00:00:00 sh
student      107     106  0 12:03 pts/0    00:00:00 bash
student      116     107  0 12:03 pts/0    00:00:00 sleep 300
student      117     107  0 12:03 pts/0    00:00:00 ps -f
```

`sleep 300` is a child of `bash`. To clean up, stop the background job with `kill %1`; `%1` means job number 1 of this shell:

```sh
kill %1
```

The shell reports `Terminated` for the job the next time it prints a prompt.

![Diagram: systemd with PID 1 starts the services and the login; the terminal starts sh, sh starts bash, and bash starts ps and sleep](images/process-tree.svg)

The drawing shows how every process has a parent, back to PID 1.

## Every process of the system

Your terminal shows only a few processes. The option `-e` lists every process of the system, and `-f` adds the full columns. The list is long, so `head -4` keeps the first four lines:

```sh
ps -ef | head -4
```

```text
UID          PID    PPID  C STIME TTY          TIME CMD
root           1       0  0 12:02 ?        00:00:00 /sbin/init
root          14       1  0 12:02 ?        00:00:00 /usr/lib/systemd/systemd-journald
message+      56       1  0 12:02 ?        00:00:00 @dbus-daemon --system --address=systemd: --nofork --nopidfile --systemd-activation --syslog-only
```

PID 1 is the first process the kernel starts. On Ubuntu it is systemd, started as `/sbin/init`, and it starts all the other services. A `?` in the `TTY` column means the process has no terminal: it is a service that runs in the background. `message+` is the user `messagebus`, cut to fit the column. On your virtual machine the list is much longer.

You also meet the other common form, `ps aux`. It shows the same processes with other columns, among them `%CPU` and `%MEM`, the share of CPU and memory each process uses. Both forms are fine; `ps -ef` is the POSIX (Portable Operating System Interface) form and `ps aux` is the BSD form.

These commands only read information. The one process you started, `sleep 300`, is already stopped.

> [!TIP]
> **Why this matters for Cloud Native:** a container is a group of normal Linux processes that the kernel keeps apart from the rest. Inside a container, the main program often runs as PID 1. On the node, the same processes show up in `ps -ef` with other PIDs.

You now know that a process is a running copy of a program, with a PID, a parent and an owner. `ps` lists the processes of your terminal, `ps -f` adds the parent and the owner, and `ps -ef` or `ps aux` lists every process of the system.

## Common pitfalls

> [!WARNING]
> - A PID belongs to one process only while it runs. Do not write PIDs into notes or scripts and use them later; look them up again.
> - `ps` without options shows only the processes of your terminal. Services have no terminal, so use `ps -ef` or `ps aux` to see them.
> - The `CMD` and `USER` columns may be cut to fit. A `+` at the end of a user name means the name is longer.
