# The lab's own checks. check.py runs this file with wants(), answer(),
# read(), stat(), student_shell() and the other helpers defined.
def started_pid(name):
    """The PID the setup recorded for one program."""
    pid = read('/var/lib/astrona-lab-152/' + name + '.pid').strip()
    assert pid.isdigit(), 'The lab setup did not record ' + name
    return pid

def journal_of(name):
    """What one program run wrote to the journal."""
    return command(['sudo', 'journalctl', '--no-pager', '-o', 'cat',
                    '_SYSTEMD_UNIT=lab-' + name + '.service', '_PID=' + started_pid(name)], success=False).stdout

def running(name):
    return command(['pgrep', '-x', name], success=False).stdout.split()

if wants('reload'):
    require_workspace()
    pid = started_pid('orbit-logger')
    assert running('orbit-logger') == [pid], 'orbit-logger is not the same process any more; it must keep running'
    assert 'reloaded configuration' in journal_of('orbit-logger'), 'orbit-logger has not reloaded its configuration'

if wants('force-stop'):
    require_workspace()
    assert not running('stuck-uplink'), 'stuck-uplink still runs'
    assert 'ignored SIGTERM' in journal_of('stuck-uplink'), 'stuck-uplink was never asked to stop with SIGTERM first'

if wants('clean-stop'):
    require_workspace()
    assert not running('beacon-relay'), 'beacon-relay still runs'
    assert 'clean shutdown' in journal_of('beacon-relay'), 'beacon-relay did not shut down cleanly'
