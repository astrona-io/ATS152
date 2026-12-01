# Summary

A program is a file on the disk; a process is one running copy of it. The kernel gives every process a process ID (PID), an owner and a parent process, whose number is the PPID. systemd runs as PID 1 and is the parent of the services; every command you type is a child of your shell.

`ps` takes one photo of the processes. Without options it shows your terminal only; `ps -f` adds the owner and the parent, and `ps -ef` or `ps aux` lists every process of the system. `-o` picks the columns, and a `=` after a column name hides the header.

`top` watches the processes live and puts the busiest first. `P` and `M` sort by CPU and memory, `c` shows the full command line and `q` quits. `top` cuts long names with `+`, so use `ps` when you need the exact name or a value to copy.

- `ps`, `ps -f`, `ps -ef`, `ps aux`: list processes.
- `ps -eo pid,user,%cpu,comm --sort=-%cpu`: the busiest process first.
- `ps -o user= -p <PID>`: one value of one process.
- `top`, `nproc`, `uptime`: live view, CPU cores and load.

<!-- astrona:playground:destroy -->
