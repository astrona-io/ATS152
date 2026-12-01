# Guided Practice: Logs With journalctl

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages.

## Starting state

The virtual machine runs Ubuntu 24.04 with a small service, `orbit-sync`. It is enabled, but it failed when it started: it needs the settings file `/etc/orbit-sync.conf`, which does not exist. You are logged in as the user `student`, who can use `sudo`.

The terminal starts in the small shell `sh`. Start `bash` first:

```sh
bash
```

## Things to try

1. Find the failed unit with `systemctl --failed`.
2. Compare `journalctl -u orbit-sync` with `sudo journalctl -u orbit-sync`.
3. Try `-n 1`, `--since today`, `-b`, `-p warning` and `-o cat`.
4. Create the settings file with `echo "SYNC_TARGET=ground-station" | sudo tee /etc/orbit-sync.conf`, restart the service and read the journal again.
5. Add `Restart=on-failure` to `/etc/systemd/system/orbit-sync.service`, run `sudo systemctl daemon-reload`, and check with `systemctl show -p Restart orbit-sync`.
6. Follow the journal with `sudo journalctl -u orbit-sync -f` in one terminal while you kill the main process in another.

## Clean up

Put `orbit-sync` back the way it started:

```sh
sudo sed -i "/^Restart=on-failure$/d" /etc/systemd/system/orbit-sync.service
sudo rm -f /etc/orbit-sync.conf
sudo systemctl daemon-reload
sudo systemctl restart orbit-sync
```

The playground is removed when you finish the module.
