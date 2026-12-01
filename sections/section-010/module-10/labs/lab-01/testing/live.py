# The lab's own checks. check.py runs this file with wants(), answer(),
# read(), stat(), student_shell() and the other helpers defined.
def busy_pid():
    """The PID of the busy process; fails the check when it no longer runs."""
    result = command(['pgrep', '-x', 'beacon-encoder'], success=False)
    assert result.returncode == 0, 'beacon-encoder no longer runs; do not stop any process'
    for name in ('beacon-archiver', 'beacon-listener', 'orbit-logger'):
        assert command(['pgrep', '-x', name], success=False).returncode == 0, \
            name + ' no longer runs; do not stop any process'
    return result.stdout.split()[0]

if wants('top-pid'):
    require_workspace()
    pid = busy_pid()
    assert answer('top-pid.txt') == pid, 'top-pid.txt does not hold the PID of the process that uses the most CPU'

if wants('top-command'):
    require_workspace()
    busy_pid()
    assert answer('top-command.txt') == 'beacon-encoder', \
        'top-command.txt does not hold the full command name of the process that uses the most CPU'

if wants('top-user'):
    require_workspace()
    busy_pid()
    assert answer('top-user.txt') == 'nova', 'top-user.txt does not hold the user the busiest process runs as'
