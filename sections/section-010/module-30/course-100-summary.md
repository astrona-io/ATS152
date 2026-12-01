# Summary

systemd is PID 1 on Ubuntu. It manages units, each described in a unit file; a `.service` unit is a program that runs in the background. Packages put their unit files in `/usr/lib/systemd/system/`; your own units and changes go in `/etc/systemd/system/`.

A service has two independent states. Active is about now: does it run? Enabled is about boot: does systemd start it when the machine starts? `systemctl status` shows both, with the main PID, the processes and, with `sudo`, the last log lines. `is-active` and `is-enabled` print one word each.

`start`, `stop`, `restart` and `reload` change the state now. `enable` and `disable` change the state at boot by adding or removing a link in `multi-user.target.wants`. `--now` does both at once. Changes need `sudo`.

- `systemctl status <name>`, `is-active`, `is-enabled`, `cat`: read a service.
- `sudo systemctl start|stop|restart|reload <name>`: change it now.
- `sudo systemctl enable|disable <name>`: change it at boot.
- `sudo systemctl enable --now <name>`, `disable --now`: both.

<!-- astrona:playground:destroy -->
