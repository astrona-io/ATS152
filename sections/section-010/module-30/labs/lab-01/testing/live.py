# The lab's own checks. check.py runs this file with wants(), answer(),
# read(), stat(), student_shell() and the other helpers defined.
def lab_ready():
    require_workspace()
    assert exists('/etc/systemd/system/old-beacon.service'), 'The old-beacon unit file is missing; reset the lab'
    assert 'Starport mission control' in read('/var/www/html/index.html'), 'The home page was changed; reset the lab'

if wants('nginx-active'):
    lab_ready()
    assert unit_state('nginx', 'is-active') == 'active', 'nginx does not run'
    page = command(['curl', '-s', '--max-time', '5', 'http://localhost'], success=False).stdout
    assert 'Starport mission control' in page, 'http://localhost does not serve the home page'

if wants('nginx-enabled'):
    lab_ready()
    assert unit_state('nginx', 'is-enabled') == 'enabled', 'nginx does not start at boot'

if wants('old-beacon-disabled'):
    lab_ready()
    assert unit_state('old-beacon', 'is-active') != 'active', 'old-beacon still runs'
    assert unit_state('old-beacon', 'is-enabled') == 'disabled', 'old-beacon still starts at boot'
