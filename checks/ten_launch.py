"""Test both player-facing shortcuts and the documented smoke command.

Runs only on Windows. Source imports and all save directories are private
to this run. --windows needs psutil to identify this run's two child windows.
"""
import argparse
import ctypes
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import time

from ten import runner as r

OUT = r.RESULTS / 'launcher'
LAUNCH = 'Play.cmd'
GUI = Path(os.environ.get('GODOT', str(r.GODOT).replace('_console.exe', '.exe')))
TITLE = '提灯旅人 · 第七封信'
APP = '提灯旅人 10'
PORTABLE = r.ROOT.parent / 'ForestRPG-Win64-10/release' / APP / (APP + '.exe')


def run(cwd, label, args):
    unique = secrets.token_hex(12)
    home = r.WORK / ('launch-' + label) / unique
    (home / 'Local').mkdir(parents=True)
    env = dict(os.environ, APPDATA=str(home), LOCALAPPDATA=str(home / 'Local'),
               GODOT=str(GUI), GODOT_CONSOLE=str(r.GODOT), LANTERN_TEST_ID=unique)
    path = OUT / (label + '.log')
    print('>', label, flush=True)
    # START inherits a console handle, so keep this independent of any pipe.
    with path.open('xb') as f:
        task = subprocess.run(args, cwd=cwd, env=env, stdin=subprocess.DEVNULL,
                              stdout=f, stderr=subprocess.STDOUT, timeout=3600,
                              creationflags=subprocess.CREATE_NO_WINDOW)
    trace = path.read_text('utf8', errors='replace')
    if task.returncode or r.BAD.search(trace):
        raise RuntimeError(trace[-1200:])
    return unique, home


def launch(label, cwd, program, expected, options):
    import psutil

    assert program.is_file()
    birth = time.time()
    unique, home = run(cwd, label, [os.environ['COMSPEC'], '/d', '/c', LAUNCH, *options])
    end = time.monotonic() + 100
    proc = None
    while time.monotonic() < end and proc is None:
        for p in psutil.process_iter(['name']):
            try:
                if (p.info['name'] == program.name and p.create_time() >= birth - .05
                        and Path(p.exe()).samefile(program)
                        and p.environ().get('LANTERN_TEST_ID') == unique):
                    proc = p
                    break
            except (psutil.AccessDenied, psutil.NoSuchProcess):
                pass
        time.sleep(.16)
    assert proc is not None, label
    from ctypes import wintypes as wt
    user = ctypes.windll.user32
    callback = ctypes.WINFUNCTYPE(wt.BOOL, wt.HWND, wt.LPARAM)
    user.EnumWindows.argtypes = [callback, wt.LPARAM]
    user.GetWindowThreadProcessId.argtypes = [wt.HWND, ctypes.POINTER(wt.DWORD)]
    user.IsWindowVisible.argtypes = [wt.HWND]
    user.GetWindowTextW.argtypes = [wt.HWND, wt.LPWSTR, ctypes.c_int]
    user.PostMessageW.argtypes = [wt.HWND, wt.UINT, wt.WPARAM, wt.LPARAM]
    candidates = []

    def owner(hwnd):
        pid = wt.DWORD()
        user.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
        return pid.value == proc.pid and proc.is_running()

    @callback
    def lookup(hwnd, _):
        if user.IsWindowVisible(hwnd) and owner(hwnd):
            title = ctypes.create_unicode_buffer(256)
            user.GetWindowTextW(hwnd, title, len(title))
            if title.value.startswith(expected):
                candidates.append((hwnd, title.value))
        return True

    while time.monotonic() < end and not candidates:
        user.EnumWindows(lookup, 0)
        time.sleep(.16)
    assert candidates, label
    time.sleep(6.5)
    hwnd, name = candidates[0]
    assert owner(hwnd) and user.PostMessageW(hwnd, 0x0010, 0, 0)  # WM_CLOSE
    code = proc.wait(timeout=45)
    assert code == 0, code
    logs = list(home.rglob('godot.log'))
    assert len(logs) == 1 and not r.BAD.search(logs[0].read_text('utf8'))
    summary = dict(title=name, path=str(program), exit=code, pid=proc.pid,
                   log=logs[0].relative_to(r.WORK).as_posix(), sha256=r.digest(logs[0]))
    print(label, summary, flush=True)
    return summary


def main():
    global OUT
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--windows', action='store_true', help='Exercise both actual launchers')
    parser.add_argument('--label',default='launcher',help='Unique log folder. Both modes can share the same label.')
    args = parser.parse_args()
    if not re.fullmatch(r'[a-z0-9-]+',args.label):parser.error('Choose a lowercase label')
    OUT=r.RESULTS / args.label
    assert os.name == 'nt' and __debug__
    r.protect()
    OUT.mkdir(parents=True, exist_ok=True)
    names=['source.log','standalone.log','shortcuts.json'] if args.windows else ['prepare.log','smoke.log']
    if OUT.resolve()!=OUT or any((OUT/n).exists() for n in names):
        parser.error('Use a fresh --label to preserve earlier logs')
    r.mirror()
    for key in [LAUNCH, 'checks/smoke.ps1']:
        shutil.copy2(r.ROOT / key, r.QA / key)
        assert r.digest(r.ROOT / key) == r.digest(r.QA / key)
    if args.windows:
        result = dict(launcher=r.digest(r.ROOT / LAUNCH),
                      source=launch('source', r.QA, GUI, 'ForestRPG', []),
                      standalone=launch('standalone', r.ROOT, PORTABLE, TITLE, ['--standalone']))
        (OUT / 'shortcuts.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), 'utf8')
    else:
        run(r.QA, 'prepare', [os.environ['COMSPEC'], '/d', '/c', LAUNCH, '--prepare'])
        run(r.QA, 'smoke', ['pwsh', '-NoProfile', '-NonInteractive', '-File',
                            str(r.QA / 'checks/smoke.ps1'), '-Engine', str(r.GODOT)])
        assert 'ForestRPG smoke PASS' in (OUT / 'smoke.log').read_text('utf8')
    r.protect()
    print('Launcher PASS')


if __name__ == '__main__':
    main()
