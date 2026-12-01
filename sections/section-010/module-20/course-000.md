# Signals

Sometimes a process has to stop: it hangs, it uses too much CPU, or you started it by mistake. Sometimes it has to read its settings again without stopping. Linux uses signals for both. A signal is a short message from the kernel to a process, such as "please stop" or "stop now".

This module shows the signals you meet every day, how a program reacts to them, and how to send them with `kill`, `pgrep` and `pkill`.

## What you will learn

After this module, you can:

- explain what a signal is and name SIGTERM, SIGKILL, SIGINT and SIGHUP;
- send a signal to one process by its PID with `kill`;
- choose SIGTERM first and SIGKILL only when a process does not stop;
- find processes by name with `pgrep`, and signal them by name with `pkill`;
- tell which processes you are allowed to signal.

## How the module is laid out

**Signals And kill** explains what signals are, which ones matter, and how `kill` sends them to a PID. **Find And Signal By Name** shows `pgrep` and `pkill`, which work with names instead of numbers, and how a program can catch a signal. A lab follows it, and a short summary and a knowledge check close the module.

## Before you start

You should know what a process and a PID are, and how to list processes with `ps` (module Processes).

## Your playground

Your playground is an Ubuntu 24.04 virtual machine. Two small programs run in the background as the user `student`: `orbit-logger`, which writes a line to a log when it gets SIGHUP, and `star-mapper`, which keeps the CPU busy. You are logged in as `student`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
