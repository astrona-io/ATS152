# Fix A Failing Service

The service `telemetry-api` on `starport` should answer on `http://127.0.0.1:8080/`. It is enabled, but it does not run.

1. Save the line in which `telemetry-api` itself reports why it fails, as it appears in the journal, to `~/journal-152-010-04-01/error.txt`.
2. Fix the cause, so that `telemetry-api` runs, stays enabled and answers on `http://127.0.0.1:8080/`.
3. Make systemd restart `telemetry-api` when it fails, and make sure systemd uses that setting now.

You are done when `astrona submit --watch` shows every check passing. Do not change the program `/usr/local/bin/telemetry-api` or the page it serves.
