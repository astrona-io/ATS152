#!/usr/bin/env bash
# Checks that the playground is ready. Grades nothing.
set -euo pipefail
getent passwd student >/dev/null
pgrep -x star-mapper >/dev/null
