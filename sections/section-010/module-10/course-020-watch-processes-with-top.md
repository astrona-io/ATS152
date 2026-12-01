# Watch Processes With top

`ps` takes one photo of the processes. When a server is slow, you want to watch: which process uses the CPU right now, and does it keep using it? This part shows `top`, which updates the list every few seconds, and how to sort `ps` so that the busiest process comes first.

## CPU and memory use

Two numbers tell you how hard a process works:

- **%CPU** is the share of one CPU core the process used in the last moments. A process that keeps one core busy shows about 100. On a machine with two cores, the total can reach 200.
- **%MEM** is the share of the main memory (RAM) the process uses. `RSS` (resident set size) is the same amount in kilobytes.

Your playground runs a program called `star-mapper` that keeps reading data and so keeps the CPU busy. It has a limit of 30% of one core, so it does not slow the machine down for you.

## top

`top` (table of processes) shows the busiest processes first and updates the screen every three seconds. Start it:

```sh
top
```

The screen has two parts. In this guide, `top -b -n 1` prints the same screen once, as text (`-b` is batch mode, `-n 1` is one update):

```text
top - 12:02:56 up 3 days, 12:30,  0 user,  load average: 1.80, 3.02, 3.43
Tasks:   7 total,   2 running,   5 sleeping,   0 stopped,   0 zombie
%Cpu(s):  4.9 us,  3.3 sy,  0.0 ni, 91.8 id,  0.0 wa,  0.0 hi,  0.0 si,  0.0 st 
MiB Mem :  22306.3 total,   5335.2 free,   8133.7 used,   9306.9 buff/cache     
MiB Swap:      0.0 total,      0.0 free,      0.0 used.  14172.6 avail Mem 

    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
     87 student   20   0    7360   3068   2568 R  30.0   0.0   0:01.01 star-ma+
      1 root      20   0   21228  11712   8920 S   0.0   0.1   0:00.11 systemd
     14 root      20   0   33624  10932  10036 S   0.0   0.0   0:00.01 systemd+
     56 message+  20   0    9508   4416   3900 S   0.0   0.0   0:00.00 dbus-da+
     89 student   20   0    4044   3032   2788 S   0.0   0.0   0:00.00 bash
```

This output comes from a test container on a large machine, so the memory, the uptime and the process list on your virtual machine are different. Your VM has about 2 GB of memory and many more processes.

The top part is the summary:

- `load average` is how many processes wanted the CPU, on average over the last 1, 5 and 15 minutes.
- `Tasks` counts the processes and their states. `running` means the process uses or waits for the CPU; `sleeping` means it waits for something else, such as input or a timer.
- `%Cpu(s)` splits the CPU time: `us` is user programs, `sy` is the kernel, `id` is idle.
- `MiB Mem` is the memory in mebibytes (1 MiB is 1,048,576 bytes).

The bottom part is the process list, sorted by `%CPU`, the busiest first. `S` is the state: `R` for running, `S` for sleeping. `star-mapper` is at the top with 30% CPU. A `+` at the end of a name means `top` cut the name to fit the column.

While `top` runs, it reacts to single keys:

- `M` sorts by memory, `P` sorts by CPU again.
- `c` shows the full command line instead of the short name.
- `u` asks for a user name and shows only that user's processes.
- `q` quits `top` and brings the prompt back.

Press `q` now.

> [!NOTE]
> **Fedora/RHEL:** `top` and `ps` come from the same `procps-ng` package and work the same way. Many systems also have `htop`, a colourful `top` that you install as a package; it is not on every server, so learn `top` first.

## Sort ps by CPU

`top` is good for watching, but you cannot easily copy a value out of a screen that keeps changing. `ps` can sort too. The option `-o` picks the columns, and `--sort=-%cpu` sorts by CPU, largest first (the `-` means descending):

```sh
ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -4
```

```text
    PID USER     %CPU %MEM COMMAND
     87 student  29.9  0.0 star-mapper
      1 root      0.2  0.0 systemd
     14 root      0.0  0.0 systemd-journal
```

`-e` selects every process, and `comm` is the short command name, without arguments. The first line after the header is the busiest process. `ps` shows the full name `star-mapper`, without the `+`.

The same works for memory with `--sort=-%mem`. To see only the processes of one user, use `-u`:

```sh
ps -u student -o pid,comm
```

```text
    PID COMMAND
     87 star-mapper
    119 bash
    124 ps
```

## How many CPUs and how busy

`nproc` prints the number of CPU cores, and `uptime` prints the same load average as the first line of `top`:

```sh
nproc
uptime
```

```text
6
 12:03:16 up 3 days, 12:31,  0 user,  load average: 1.35, 2.84, 3.36
```

Your VM has 2 cores, so `nproc` prints `2`. A load average near the number of cores means the CPU is fully used; well above it means processes wait for their turn.

![Diagram: the top screen has a summary at the top, with load average, tasks, CPU and memory, and a process list below, sorted by CPU; ps --sort=-%cpu prints the same order once](images/top-screen.svg)

These commands only read information, so there is nothing to undo. `star-mapper` keeps running in the playground; you learn how to stop a process with a signal in the next module.

> [!TIP]
> **Why this matters for Cloud Native:** Kubernetes measures CPU in cores and memory in bytes, the same way `top` does. A container that keeps a core busy shows up on the node as a process near 100% CPU, and `kubectl top` reports the same kind of numbers as `top`.

You can now watch processes live with `top`, sort them with `P` and `M`, and print a sorted list with `ps --sort=-%cpu` that you can copy from.

## Common pitfalls

> [!WARNING]
> - `top` cuts long names and adds `+`. Two names such as `telemetry-reader` and `telemetry-writer` both show as `telemet+`. Press `c` in `top`, or use `ps -o comm`, to see the full name.
> - `%CPU` in `top` is measured over the last update, so it jumps up and down. Look at it a few times before you decide.
> - `ps --sort=%cpu` without the `-` sorts the busiest process last.
