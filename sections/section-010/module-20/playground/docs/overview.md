# Guided Practice: Signals

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages.

## Starting state

The virtual machine runs Ubuntu 24.04. Two programs run in the background as the user `student`:

- `orbit-logger` catches SIGHUP and writes `reloaded configuration` to `~/orbit.log`.
- `star-mapper` keeps about 30% of one CPU core busy.

You are logged in as the user `student`. The terminal starts in the small shell `sh`. Start `bash` first:

```sh
bash
```

## Things to try

1. Print the signals with `kill -l`, then `kill -l 15` and `kill -l TERM`.
2. Start `sleep 300 &` and stop it with `kill $!`. Start another one and stop it with `kill -KILL $!`. Compare the messages.
3. Try `kill 1` and read the error.
4. Find your processes with `pgrep -l -u student` and `pgrep -x orbit-logger`.
5. Send `kill -HUP $(pgrep -x orbit-logger)` and read `tail -1 ~/orbit.log`. Check that the PID did not change.
6. Start `sleep 302 &` and `sleep 303 &`, find them with `pgrep -a -f "sleep 30"`, and stop them with `pkill -f "sleep 30"`.
7. Stop `star-mapper` with `pkill -x star-mapper` and check with `top` that the CPU is idle.

## Clean up

Stop any `sleep` you started with `pkill -f "sleep 30"`. `orbit-logger` can keep running. The playground is removed when you finish the module.
