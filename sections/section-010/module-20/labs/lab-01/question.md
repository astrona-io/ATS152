# Reload, Stop And Force-Stop Processes With Signals

Three programs run on `starport` as the user `student`: `orbit-logger`, `stuck-uplink` and `beacon-relay`. They write what they do to `~/signals-152-010-02-01/beacons.log`.

1. Make `orbit-logger` reload its configuration. It must keep running as the same process.
2. Stop `stuck-uplink`. Ask it to stop with SIGTERM first; force it only if it does not stop.
3. Stop `beacon-relay` so that it shuts down cleanly.

You are done when `astrona submit --watch` shows every check passing. Do not restart any of the programs.
