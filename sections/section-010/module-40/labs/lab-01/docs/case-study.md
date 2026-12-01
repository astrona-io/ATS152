# Starting Environment

The lab VM runs Ubuntu 24.04 with a small web service, `telemetry-api`. Its unit file is `/etc/systemd/system/telemetry-api.service`, and it runs `/usr/local/bin/telemetry-api` as the system user `telemetry`. The program reads its port from `/etc/telemetry-api.conf` and serves the page in `/srv/telemetry-api` on `127.0.0.1`.

The service is enabled. It was started once and failed, and systemd does not try again.

Find the reason in the journal, fix it, and change how systemd handles the next failure.
