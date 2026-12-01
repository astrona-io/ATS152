# Services With systemd

A web server has to run all the time, start again after a reboot, and be easy to stop for maintenance. You do not start it by hand in a terminal. On Ubuntu, systemd starts and watches it as a service.

This module shows what systemd and its units are, and how `systemctl` starts, stops, enables and disables a service. You practise with the web server `nginx`.

## What you will learn

After this module, you can:

- explain what systemd, a unit and a service are;
- read the state of a service with `systemctl status`, `is-active` and `is-enabled`;
- find the unit file of a service with `systemctl cat`;
- start, stop, restart and reload a service;
- enable a service so that it starts at boot, or disable it, and do both at once with `--now`.

## How the module is laid out

**Units And systemctl status** explains systemd, units and unit files, and how to read the state of a service. **Start, Stop And Enable Services** shows how to change that state now and at boot. A lab follows it, and a short summary and a knowledge check close the module.

## Before you start

You should know what a process and a signal are (modules Processes and Signals), and how `sudo` runs a command as `root`.

## Your playground

Your playground is an Ubuntu 24.04 virtual machine with the web server `nginx` installed but stopped and disabled. Its home page says `Welcome to starport`. You are logged in as `student`, who can use `sudo`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
