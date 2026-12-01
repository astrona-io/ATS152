# Starting Environment

The lab VM runs Ubuntu 24.04. Three small programs run as the user `student`, each as its own systemd service: `orbit-logger`, `stuck-uplink` and `beacon-relay`. Each one writes a line to the system journal and to `~/signals-152-010-02-01/beacons.log` when it starts and when it reacts to a signal. The programs react to signals in different ways.

Send each program the signal that does what the task asks, and check the log after each one.
