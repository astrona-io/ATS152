#!/usr/bin/env bash
# Checks that the playground is ready. Grades nothing.
set -euo pipefail
getent passwd student >/dev/null
systemctl cat orbit-sync.service >/dev/null
