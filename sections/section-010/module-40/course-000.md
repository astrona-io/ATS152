# Logs With journalctl

A service that fails at boot does not open a terminal to tell you why. It writes the reason to its output, and systemd keeps that output in the journal. When `systemctl status` says `failed`, the journal is where you find out what went wrong.

This module shows how to read the journal with `journalctl`, and how to use it with `systemctl` to find and fix a service that does not start.

## What you will learn

After this module, you can:

- explain what the journal is and what `systemd-journald` stores in it;
- read the log lines of one service with `journalctl -u`;
- narrow the journal down with `-n`, `-p`, `--since` and `-b`, and follow it live with `-f`;
- find failed services with `systemctl --failed`;
- find the reason a service fails, fix it and start the service again;
- change a unit file, load it with `daemon-reload`, and make systemd restart a service that fails.

## How the module is laid out

**Read The Journal** explains the journal and the `journalctl` options you use most. **Troubleshoot A Failing Service** walks through finding and fixing a service that does not start. A lab follows it, and a short summary and a knowledge check close the module.

## Before you start

You should know how to read and change the state of a service with `systemctl` (module Services With systemd), and how `sudo` runs a command as `root`.

## Your playground

Your playground is an Ubuntu 24.04 virtual machine with a small service called `orbit-sync`. It is enabled, but it fails when it starts. You are logged in as `student`, who can use `sudo`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
