# Find The Process That Uses The Most CPU

The machine `starport` feels slow. Several `beacon-*` programs run on it as background services. Find the one process that uses the most CPU.

1. Save the PID of that process alone to `top-pid.txt`.
2. Save its full command name alone to `top-command.txt`.
3. Save the user it runs as alone to `top-user.txt`.

All three files go in `~/procs-152-010-01-01`. You are done when `astrona submit --watch` shows every check passing. Do not stop or change any process.
