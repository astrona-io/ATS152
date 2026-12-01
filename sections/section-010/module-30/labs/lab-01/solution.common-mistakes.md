---
title: Common Mistakes
order: 1
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is one command.

## nginx-enabled says nginx does not start at boot

`sudo systemctl start nginx` starts it now only. Run `sudo systemctl enable nginx`, or `enable --now` next time.

## nginx-active says nginx does not run

`sudo systemctl enable nginx` without `--now` only prepares the next boot. Run `sudo systemctl start nginx`.

## old-beacon-disabled says old-beacon still starts at boot

`systemctl stop` does not remove the boot link. Run `sudo systemctl disable old-beacon`.

## old-beacon-disabled says old-beacon still runs

`disable` without `--now` leaves the service running. Run `sudo systemctl stop old-beacon`.

## systemctl says "Access denied"

Starting, stopping, enabling and disabling change the system. Put `sudo` in front of the command.
