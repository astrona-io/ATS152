# The lab's own checks. check.py runs this file with wants(), answer(),
# read(), stat(), student_shell() and the other helpers defined.
import time

def lab_ready():
    require_workspace()
    assert exists('/etc/systemd/system/telemetry-api.service'), 'The telemetry-api unit file is missing; reset the lab'
    assert 'not a valid port number' in read('/usr/local/bin/telemetry-api'), 'The telemetry-api program was changed; reset the lab'
    assert 'telemetry ok' in read('/srv/telemetry-api/index.html'), 'The telemetry page was changed; reset the lab'

if wants('error-line'):
    lab_ready()
    text = answer('error.txt')
    assert 'LISTEN_PORT=80800 is not a valid port number' in text, 'error.txt does not hold the error line from the journal'

if wants('running'):
    lab_ready()
    assert unit_state('telemetry-api', 'is-active') == 'active', 'telemetry-api does not run'
    assert unit_state('telemetry-api', 'is-enabled') == 'enabled', 'telemetry-api no longer starts at boot'
    page = ''
    for attempt in range(5):
        page = command(['curl', '-s', '--max-time', '3', 'http://127.0.0.1:8080/'], success=False).stdout
        if 'telemetry ok' in page:
            break
        time.sleep(1)
    assert 'telemetry ok' in page, 'http://127.0.0.1:8080/ does not answer'

if wants('restart-policy'):
    lab_ready()
    value = command(['systemctl', 'show', '-p', 'Restart', '--value', 'telemetry-api'], success=False).stdout.strip()
    assert value == 'on-failure', 'systemd does not restart telemetry-api when it fails'
