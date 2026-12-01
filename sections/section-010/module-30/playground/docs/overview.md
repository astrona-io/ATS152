# Guided Practice: Services With systemd

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages.

## Starting state

The virtual machine runs Ubuntu 24.04 with the web server `nginx` installed but stopped and disabled. Its home page says `Welcome to starport`. You are logged in as the user `student`, who can use `sudo`.

The terminal starts in the small shell `sh`. Start `bash` first:

```sh
bash
```

## Things to try

1. Read `systemctl status nginx`, `systemctl is-active nginx` and `systemctl is-enabled nginx`.
2. Print the unit file with `systemctl cat nginx` and find `ExecStart=` and `WantedBy=`.
3. List the running services with `systemctl list-units --type=service --state=running`.
4. Start `nginx` with `sudo systemctl start nginx`, fetch the page with `curl -s http://localhost`, and stop it again.
5. Enable and disable it, and watch the `Created symlink` and `Removed` lines.
6. Use `sudo systemctl enable --now nginx`, then `sudo systemctl status nginx`.

## Clean up

Put `nginx` back the way it started:

```sh
sudo systemctl disable --now nginx
```

The playground is removed when you finish the module.
