# Starting Environment

The lab VM runs Ubuntu 24.04. systemd runs four background programs as their own services: `beacon-encoder` and `beacon-listener` as the user `nova`, `beacon-archiver` as `root`, and `orbit-logger` as `student`. Two of them keep the CPU busy, one more than the other; the other two only wait. The workspace `~/procs-152-010-01-01` is empty.

Find the process that uses the most CPU and write down its PID, its full command name and its user.
