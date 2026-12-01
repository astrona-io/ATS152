# Enable A Web Server

`starport` gets a new home page, served by the web server `nginx`. `nginx` is installed but does not run. The service `old-beacon` that it replaces still runs.

1. Make `nginx` run now, so that `http://localhost` serves the home page.
2. Make `nginx` start at every boot.
3. Stop `old-beacon` and make sure it does not start at boot.

You are done when `astrona submit --watch` shows every check passing. Do not change the home page or the unit files.
