#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-152-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/procs-152-010-01-01
pid="$(pgrep -x beacon-encoder)"
student_bash "cd '$workspace' && echo $pid > top-pid.txt"
student_bash "cd '$workspace' && ps -o comm= -p $pid > top-command.txt"
student_bash "cd '$workspace' && ps -o user= -p $pid > top-user.txt"
