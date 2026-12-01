# Find The Process That Uses The Most CPU — Solution

You solve this lab with `top` to see which process is busy, and with `ps` to print its PID, command name and user as plain text. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The PIDs below come from a test machine. Your PIDs are different; use the numbers your own commands print.

## Step 1: look at the busiest processes

Start `bash`, move into the workspace and start `top`:

```sh
bash
cd ~/procs-152-010-01-01
top
```

After a few seconds, the top of the process list looks like this:

```text
    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
    143 nova      20   0    7360   3064   2568 R  40.0   0.0   0:31.74 beacon-+
    174 root      20   0    7360   3056   2556 R   8.0   0.0   0:00.89 beacon-+
      1 root      20   0   21228  11792   8920 S   0.0   0.1   0:00.15 systemd
     14 root      20   0   33624  10960  10048 S   0.0   0.0   0:00.02 systemd+
     56 message+  20   0    9508   4416   3900 S   0.0   0.0   0:00.00 dbus-da+
```

Two processes use CPU, and both names are cut to `beacon-+`. Press `q` to leave `top`.

## Step 2: print the full names with ps

`ps` does not cut the short name. Sort every process by CPU, largest first:

```sh
ps -eo pid,user,%cpu,comm --sort=-%cpu | head -4
```

```text
    PID USER     %CPU COMMAND
    143 nova     40.0 beacon-encoder
    174 root      8.1 beacon-archiver
      1 root      0.0 systemd
```

The busiest process is `beacon-encoder`, PID 143, user `nova`.

## Step 3: save the PID (check `top-pid`)

The `=` after a column name in `-o` hides the header, so `ps` prints the bare value. Print the PID of the busiest process:

```sh
ps -eo pid= --sort=-%cpu | head -1
```

```text
    143
```

Save it. Leading spaces do not matter, but you can also type the number yourself:

```sh
echo 143 > top-pid.txt
```

## Step 4: save the command name (check `top-command`)

Use the PID from step 3 with `-p`:

```sh
ps -o comm= -p 143 > top-command.txt
cat top-command.txt
```

```text
beacon-encoder
```

## Step 5: save the user (check `top-user`)

```sh
ps -o user= -p 143 > top-user.txt
cat top-user.txt
```

```text
nova
```

## Step 6: submit

You only read the process list and wrote three files, so there is nothing to undo, and every process still runs. Check the lab:

```sh
astrona submit
```

Every check passes.
