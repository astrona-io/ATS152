# Starting Environment

The lab VM runs Ubuntu 24.04 with the web server `nginx` installed, stopped and disabled. Its home page in `/var/www/html/index.html` is ready. A small service, `old-beacon`, writes a ping to its log every 30 seconds; it runs and is enabled. Its unit file is `/etc/systemd/system/old-beacon.service`.

Change which services run now and which start at boot, with `systemctl`.
