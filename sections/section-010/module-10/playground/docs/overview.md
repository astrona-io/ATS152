# Guided Practice: Processes

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages.

## Starting state

The virtual machine runs Ubuntu 24.04. A program called `star-mapper` runs in the background as the user `student` and keeps about 30% of one CPU core busy. You are logged in as the user `student`.

The terminal starts in the small shell `sh`. Start `bash` first:

```sh
bash
```

## Things to try

1. Run `ps`, `echo $$` and `ps -f`, and find the parent of your `bash`.
2. Start `sleep 300 &`, find it with `ps -f`, then stop it with `kill %1`.
3. List every process with `ps -ef | head` and with `ps aux | head`.
4. Start `top`, find `star-mapper`, press `M`, `P` and `c`, then `q`.
5. Print the busiest processes with `ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -4`.
6. Run `nproc` and `uptime`.

## Clean up

Stop any `sleep` you started with `kill %1`. Leave `star-mapper` running; the next module stops a process with a signal. The playground is removed when you finish the module.
