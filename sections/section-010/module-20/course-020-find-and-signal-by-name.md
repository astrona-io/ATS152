# Find And Signal By Name

Looking up a PID with `ps` and typing it into `kill` takes two steps, and the PID changes every time the program starts again. `pgrep` and `pkill` work with the name of the process instead. This part shows both, and how a program reacts when it catches a signal.

## Find processes with pgrep

`pgrep <name>` prints the PIDs of every process whose name matches. `-l` adds the name, `-u` keeps only one user's processes, and `-x` (exact) matches the whole name only. In your playground:

```sh
pgrep -l -u student
```

```text
649 orbit-logger
651 star-mapper
657 sleep
```

Your PIDs differ. `sleep` here is the `sleep 1` that `orbit-logger` runs in a loop, so its PID changes every second. Ask for one name:

```sh
pgrep -x orbit-logger
```

```text
649
```

Without `-x`, `pgrep logger` would also match every other name that contains `logger`. `-f` (full) matches the whole command line, with its arguments, instead of the name. `-a` prints that command line. Start two `sleep` processes and find them by their arguments:

```sh
sleep 302 &
sleep 303 &
pgrep -a -f "sleep 30"
```

```text
[3] 587
[4] 588
587 sleep 302
588 sleep 303
```

## Signal processes with pkill

`pkill` takes the same options as `pgrep`, but sends a signal to every process it matches. Without a signal, it sends SIGTERM:

```sh
pkill -f "sleep 30"
```

```text
[3]-  Terminated              sleep 302
[4]+  Terminated              sleep 303
```

Check that they are gone. `pgrep` finds nothing and returns the exit status 1:

```sh
pgrep -a -f "sleep 30"
echo $?
```

```text
1
```

Always run `pgrep` with the same pattern before `pkill`. It shows exactly which processes `pkill` would hit.

## A program that catches a signal

`orbit-logger` is a small `bash` script that catches SIGHUP. Instead of ending, it writes `reloaded configuration` to its log and keeps running. This is how many real services, such as `nginx`, reload their settings. The log is `~/orbit.log`.

Send SIGHUP with `kill` and the PID from `pgrep`. `$( )` runs the command inside and puts its output in the command line:

```sh
kill -HUP $(pgrep -x orbit-logger)
tail -1 ~/orbit.log
```

```text
12:11:12 orbit-logger: reloaded configuration
```

The process is still there, with the same PID:

```sh
pgrep -x orbit-logger
```

```text
649
```

A program can also catch SIGTERM and decide to keep running. That is why SIGKILL exists: the kernel does not ask the program. Only SIGKILL and SIGSTOP (pause) cannot be caught.

## killall

Many systems also have `killall <name>`, from the `psmisc` package, which signals every process with that exact name. `pkill -x <name>` does the same and is on every Ubuntu system, so this course uses `pkill`.

`orbit-logger` and `star-mapper` keep running for the lab and the next modules. The two `sleep` processes are already gone.

> [!NOTE]
> **Fedora/RHEL:** `pgrep` and `pkill` come from `procps-ng` and take the same options.

> [!TIP]
> **Why this matters for cloud native:** a container's main process runs as PID 1 inside the container. The kernel gives PID 1 special treatment: signals it does not catch are ignored. A program that never handles SIGTERM then does not stop until Kubernetes sends SIGKILL after the grace period. That is why container images often start a small init program, such as `tini`, as PID 1.

You can now find processes by name with `pgrep` and signal them by name with `pkill`, and you have seen a program that reloads on SIGHUP.

## Common pitfalls

> [!WARNING]
> - `pkill sleep` without `-x` also matches names such as `sleepy-job`. Use `-x`, and run `pgrep` with the same options first.
> - `pkill -f` matches anywhere in the command line, so a pattern that is too short can hit your own shell or editor.
> - A process that catches SIGHUP keeps running. A process that does not catch it usually ends, so do not send SIGHUP to a program you do not know.
