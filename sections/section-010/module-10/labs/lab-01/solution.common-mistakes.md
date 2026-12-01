---
title: Common Mistakes
order: 1
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is one command.

## top-command.txt says beacon-+

`top` cuts long names and adds `+`. Print the full name with `ps -o comm= -p <PID> > top-command.txt`.

## top-command.txt names beacon-archiver

`beacon-archiver` also uses CPU, but less. Sort with `ps -eo pid,user,%cpu,comm --sort=-%cpu` and take the first line after the header.

## top-pid.txt holds the wrong number

PIDs differ on every machine, so a number from a page or a screenshot does not work. Print your own with `ps -eo pid= --sort=-%cpu | head -1`.

## top-user.txt says root

The busiest process does not run as root. Print the owner of that PID with `ps -o user= -p <PID>`.

## Every check says a process no longer runs

You stopped one of the `beacon-*` or `orbit-*` processes. Reset the lab to start them again; this lab only asks you to find the process.
