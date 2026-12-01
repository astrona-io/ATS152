# Processes

A program on the disk does nothing until it runs. When it runs, the kernel creates a process for it. On a busy server, hundreds of processes run at the same time, and sooner or later one of them uses too much CPU or memory.

This module shows what a process is and how to look at the processes of a system. You learn to read the process ID, the parent process and the owner of each process, and to find the one that uses the most CPU.

## What you will learn

After this module, you can:

- explain the difference between a program and a process;
- read the process ID (PID), the parent process ID (PPID) and the owner of a process;
- list your own processes and every process of the system with `ps`;
- watch the processes live with `top`, and sort them by CPU or memory;
- find the process that uses the most CPU with `ps --sort`.

## How the module is laid out

**What A Process Is** explains processes, process IDs and parent processes, with `ps` as the tool. **Watch Processes With top** shows how to see CPU and memory use live and how to sort processes. A lab follows it, and a short summary and a knowledge check close the module.

## Before you start

You should know how to type a command with options and arguments, and how to start `bash` when the terminal opens in `sh`.

## Your playground

Your playground is an Ubuntu 24.04 virtual machine. A small program called `star-mapper` runs in the background and keeps the CPU busy, so you have something to find. You are logged in as the user `student`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
