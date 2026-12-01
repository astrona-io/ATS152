# Welcome To The Course

Welcome, and thank you for joining. This course shows what runs on a Linux machine and how to control it: the processes you start yourself, the signals that stop or reload them, the services that systemd keeps running, and the journal that tells you why one of them failed. You will run every command yourself on a practice machine, and you will see the real output of each one.

This page tells you who the course is for, what you will be able to do, and how the course works. Read it once before you start. It takes about five minutes.

## Who this course is for

This course is for people who are new to Linux. You do not need to be a programmer or a system administrator. You only need to know how to use a web browser and a keyboard. The course explains every Linux term the first time it appears.

The course is part of the Linux Fundamentals track. At the end of the whole track, you can work in a Linux shell, manage files, users and permissions, read logs, control processes and services, install software and log in to other machines. These are the skills you need before you learn containers and Kubernetes.

## What you will be able to do

When you finish this course, you will be able to:

- Explain what a process, a PID and a parent process are, and find the process that uses the most CPU with `ps` and `top`.
- Send signals with `kill`, `pgrep` and `pkill`: reload a process with SIGHUP, stop it with SIGTERM and force it with SIGKILL.
- Read the state of a service with `systemctl`, and start, stop, enable and disable it.
- Read the journal with `journalctl`, find why a service fails, fix it and make systemd restart it when it crashes.

## Words you will see

A few words come back on almost every page. The course uses the real Linux terms, because these are the words you meet in command output, in the manual pages and in other people's guides.

- **Process:** a program that runs. Each process has a number, its PID, and belongs to a user.
- **Signal:** a short message the kernel delivers to a process, such as "stop" or "read your settings again".
- **Service:** a program that runs in the background, without a terminal, such as a web server. On Ubuntu, systemd starts and watches it.
- **Journal:** the place where systemd keeps the log lines of every service, with their time.

Each module defines the other terms it needs when they first appear.

## The examples

The examples use a practice machine whose host name is `starport`, logged in as the user `student`. The processes and services have short, made-up names such as `star-mapper`, `orbit-logger` and `orbit-sync`, and a second user, `nova`, owns some of them. The names have no technical meaning. They are just easy to tell apart in a command or in its output.

In a lab, the work folder gets a number at the end, for example `procs-152-010-01-01`, so that each lab has its own folder.

## How the course is laid out

The course has one section with a short introduction and a few modules. Each module covers one topic. A module has four kinds of pages. The landing page lists the goals, what you should know first and the order of the parts. The parts do the real teaching, one idea per part. A graded lab comes right after the part it practises. The summary page closes the module and repeats the key ideas.

Each module comes with a playground. A playground is a private, ungraded practice machine that runs on your computer. It is a small Linux virtual machine (a complete computer simulated by a program on your real computer) running Ubuntu 24.04. You use it to follow the hands-on steps in the parts. Labs run in their own separate machine, so you can try things in the playground without any risk to your lab score.

## How to read a page

Each part reads like a short chapter of a book. It opens with the problem it solves, explains how Linux handles it, and then shows it on the playground. You run each command yourself and compare your output with the output on the page. Allow about 15 minutes per part, including the hands-on steps.

The commands on the pages are for Ubuntu, which belongs to the Debian family of distributions. Where Fedora or Red Hat Enterprise Linux (RHEL) work differently, a short note shows the command for them.

Each part ends with a "Common pitfalls" box. It lists the mistakes people make most often with that topic. Read it carefully, because the labs check exactly these details.

When you reach a lab, try to solve the task on your own first. The task says what you start with, what to do and how you know you are done. The platform checks your work when you submit. Open the solution only when you are done or truly stuck.

Ready? The next page shows you how to set up your machine for the course.
