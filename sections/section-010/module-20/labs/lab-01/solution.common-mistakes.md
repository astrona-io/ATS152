---
title: Common Mistakes
order: 1
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red.

## reload says orbit-logger is not the same process any more

You sent SIGTERM or SIGKILL to `orbit-logger` instead of SIGHUP, or it was restarted. The lab cannot bring the same process back; reset the lab and send `kill -HUP $(pgrep -x orbit-logger)`.

## force-stop says stuck-uplink was never asked to stop with SIGTERM

You sent SIGKILL first. The task asks for SIGTERM first. Reset the lab, then send `kill <PID>`, read the log, and only then `kill -KILL <PID>`.

## force-stop says stuck-uplink still runs

`stuck-uplink` catches SIGTERM. Check the log, then send SIGKILL: `kill -KILL $(pgrep -x stuck-uplink)`.

## clean-stop says beacon-relay did not shut down cleanly

SIGKILL ends a program before it can clean up. Reset the lab and stop `beacon-relay` with SIGTERM: `pkill -x beacon-relay`.

## kill says "Operation not permitted"

You typed the PID of a process that belongs to another user. Copy the PID from `pgrep -x <name>` again.
