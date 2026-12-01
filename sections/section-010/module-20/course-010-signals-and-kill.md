# Signals And kill

A process that hangs does not read your keyboard, so you cannot ask it to quit the normal way. The kernel can still reach it. This part explains signals and shows how `kill` sends them.

## What a signal is

A signal is a small numbered message that the kernel delivers to a process. The process does not have to read anything: the kernel interrupts it and the process reacts at once. For most signals, the program decides how to react. It can do the default action (often: end), run its own code instead (this is called catching or trapping the signal), or ignore the signal.

`kill -l` (list) prints every signal with its number. The first ones are the important ones:

```sh
bash
kill -l
```

```text
 1) SIGHUP	 2) SIGINT	 3) SIGQUIT	 4) SIGILL	 5) SIGTRAP
 6) SIGABRT	 7) SIGBUS	 8) SIGFPE	 9) SIGKILL	10) SIGUSR1
11) SIGSEGV	12) SIGUSR2	13) SIGPIPE	14) SIGALRM	15) SIGTERM
16) SIGSTKFLT	17) SIGCHLD	18) SIGCONT	19) SIGSTOP	20) SIGTSTP
...
```

The list goes on to 64. You need only four of them:

- **SIGTERM (15)**, terminate: "please stop". The program can clean up first, for example save its data and close its files. This is the default of `kill`.
- **SIGKILL (9)**, kill: "stop now". The kernel ends the process at once. The program cannot catch or ignore it, so it gets no chance to clean up.
- **SIGINT (2)**, interrupt: what Ctrl+C in the terminal sends to the program in front.
- **SIGHUP (1)**, hang up: first meant "the terminal is gone". Many services read it as "read your settings again" and keep running.

`kill -l` also turns a number into a name and back:

```sh
kill -l 15
kill -l TERM
```

```text
TERM
15
```

## Send a signal with kill

Despite its name, `kill` sends any signal. The form is `kill -<SIGNAL> <PID>`. Without a signal, it sends SIGTERM.

Start a process to practise on. `$!` is a shell variable that holds the PID of the last background process:

```sh
sleep 300 &
```

```text
[1] 585
```

Send it SIGTERM. `kill 585` would do the same as `kill $!`; use your own PID:

```sh
kill $!
```

`kill` prints nothing when it succeeds. The shell reports the end of the job at the next prompt:

```text
[1]   Terminated              sleep 300
```

Now SIGKILL. You can write the signal as a name (`-KILL` or `-SIGKILL`) or as a number (`-9`); the name is easier to read:

```sh
sleep 301 &
kill -KILL $!
```

```text
[2] 586
[2]   Killed                  sleep 301
```

The shell says `Killed` instead of `Terminated`, so you can tell which signal ended the job.

![Diagram: SIGTERM reaches the program, which can clean up and exit, or catch it; SIGKILL never reaches the program, the kernel ends the process; SIGHUP is caught by a service that reloads its settings and keeps running](images/signals.svg)

## Which processes you can signal

A normal user can signal only their own processes. `root` can signal every process. Try PID 1, which belongs to `root`:

```sh
kill 1
```

```text
bash: kill: (1) - Operation not permitted
```

Nothing happens to PID 1. To stop a process of another user, an administrator uses `sudo kill <PID>`.

## SIGTERM first, SIGKILL last

Always send SIGTERM first and give the program a few seconds. A database that gets SIGTERM finishes its writes; one that gets SIGKILL can leave broken files behind. Use SIGKILL only when the process is still there after SIGTERM.

Both `sleep` processes are gone, so there is nothing to undo.

> [!NOTE]
> **Fedora/RHEL:** signals, `kill` and `kill -l` are the same on every Linux distribution, because they come from the kernel and from `bash`.

> [!TIP]
> **Why this matters for cloud native:** when Kubernetes stops a pod, it sends SIGTERM to the main process of each container, waits for the grace period (30 seconds by default), and then sends SIGKILL. A program that handles SIGTERM shuts down cleanly; one that ignores it is killed hard. `docker stop` and `podman stop` work the same way.

You can now name the common signals and send them with `kill`. SIGTERM asks a process to stop, SIGKILL forces it, SIGINT is Ctrl+C and SIGHUP often means "reload".

## Common pitfalls

> [!WARNING]
> - Do not start with `kill -9`. The program loses the chance to save its work.
> - Check the PID before you press Enter. `kill` acts on any process you own, and a wrong number stops the wrong program.
> - `kill` prints nothing on success. Run `ps -p <PID>` or `pgrep` afterwards to see whether the process is gone.
