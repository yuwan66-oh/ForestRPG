"""Isolated Godot integration tests. python checks/seven.py smoke --suite --display title"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT.parent / 'ForestRPG-7-work'
QA = WORK / ('clean' if os.getenv('SEVEN_CLEAN') == '1' else 'live')
RESULTS = ROOT / 'checks/seven'
GODOT = Path(os.getenv('GODOT_CONSOLE', r'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'))
SUITE = 'title frontier routes through battle_rules advanced_rules matte'.split()
FULL = SUITE + (
    'journey reunion stag seven_art seven_maps seven_views seven_leaps seven_pulse seven_rivers '
    'seven_ledger seven_fishing seven_build seven_scouts seven_hunt seven_owl seven_relay '
    'seven_chart seven_night seven_trek').split()
BAD = re.compile(r'ERROR:|SCRIPT ERROR|WARNING:|FAILED|leaked at exit|FATAL:')
NO_WINDOW = getattr(subprocess, 'CREATE_NO_WINDOW', 0)


def digest(file):
    with file.open('rb') as handle:
        return hashlib.file_digest(handle, 'sha256').hexdigest()


def protect():
    WORK.mkdir(parents=True, exist_ok=True)
    baseline = WORK / 'originals.json'
    raw = {p.relative_to(ROOT).as_posix(): digest(p)
           for p in (ROOT/'assets/raw').rglob('*') if p.is_file()}
    if not baseline.exists():
        baseline.write_text(json.dumps(raw, indent=2), 'utf8')
    if raw != json.loads(baseline.read_text('utf8')):
        raise RuntimeError('Original artwork changed. Check assets/raw')
    images = sum(name.lower().endswith(('.jpg', '.jpeg', '.png')) for name in raw)
    print('Protected assets/raw', images, 'images,', len(raw) - images, 'other files', flush=True)
    return raw


def mirror():
    QA.mkdir(parents=True, exist_ok=True)
    if QA.resolve() != QA or QA == ROOT:
        raise RuntimeError('Use a separate test directory')
    changed_assets = False
    files = [ROOT/'project.godot', ROOT/'main.tscn', ROOT/'checks/.gdignore']
    files.extend((ROOT/'checks').glob('*.gd'))
    for folder in ['assets', 'scripts', 'scenes']:
        files.extend(p for p in (ROOT/folder).rglob('*') if p.is_file())
    for src in files:
        target = QA/src.relative_to(ROOT)
        target.parent.mkdir(exist_ok=True, parents=True)
        if target.exists() and (target.stat().st_size, target.stat().st_mtime_ns) == (
                src.stat().st_size, src.stat().st_mtime_ns):
            continue
        if src.suffix == '.import' and target.exists():
            # An editor re-save can change harmless trailing blank lines. Avoid
            # re-marking the same embedded GLB texture for concurrent import.
            if target.read_bytes().rstrip() == src.read_bytes().rstrip():
                continue
        if src.relative_to(ROOT).parts[0] == 'assets':
            changed_assets = True
        shutil.copy2(src, target)
    for name in ('journey', 'stag', 'arena', 'seven', 'eight', 'nine', 'ten'):
        (QA/'checks'/name).mkdir(parents=True, exist_ok=True)
    return changed_assets


def env():
    home = WORK/('userdata-clean' if QA.name == 'clean' else 'userdata')
    home.mkdir(parents=True, exist_ok=True)
    return dict(os.environ, APPDATA=str(home), LOCALAPPDATA=str(home))


def invoke(name, args, dest, require=True, cwd=None, timeout=450):
    cwd = cwd or QA
    start = time.monotonic()
    log = dest / (name+'.log')
    print('>', name, flush=True)
    with log.open('wb') as handle:
        result = subprocess.run([str(GODOT), '--path', str(cwd), *args],
                                env=env(), cwd=cwd, stdout=handle, stderr=subprocess.STDOUT,
                                timeout=timeout, creationflags=NO_WINDOW)
    text = log.read_text('utf8', errors='replace').replace('\r', '')
    bad = BAD.search(text)
    passed = re.search(r' PASS\b|tests=[1-9]\d* failures=0\b', text)
    print(name, round(time.monotonic()-start, 2), 's',
          text.strip().splitlines()[-1][:130] if text.strip() else result.returncode, flush=True)
    if result.returncode or bad or (require and not passed):
        print(text[max(0, bad.start()-160):bad.start()+1300] if bad else text[-1300:])
        raise RuntimeError(name+' failed, see '+str(log))
    return text


STAGE = 'seven'


def accept_imports():
    """Collect only generated current-stage sidecars, extracted GLB textures and new script UIDs."""
    for folder in ['assets', 'scripts']:
        for src in (QA/folder).rglob('*'):
            if not src.is_file():
                continue
            target = ROOT/src.relative_to(QA)
            if src.suffix == '.uid' and target.with_suffix('').exists() and not target.exists():
                shutil.copy2(src, target)
            if folder != 'assets' or 'raw' in src.parts:
                continue
            if not (src.name.startswith(STAGE+'_') or STAGE in src.parts):
                continue
            if src.suffix == '.png' and not target.exists() and folder == 'assets' and 'models' in src.parts:
                shutil.copy2(src, target)
            if src.suffix != '.import' or not target.with_suffix('').exists():
                continue
            pairs = {'.png': {'compress/mode':'0', 'mipmaps/generate':'false',
                              'detect_3d/compress_to':'0'},
                     '.glb': {'import_script/path':'"res://scripts/cottage_import.gd"',
                              'meshes/generate_lods':'false'},
                     '.ogg': {'loop':'true'}}.get(src.with_suffix('').suffix, {})
            current = src.read_text('utf8')
            for key, value in pairs.items():
                current, count = re.subn('^'+re.escape(key)+'=.*$', key+'='+value, current, flags=re.M)
                if count != 1:
                    raise ValueError((src, key))
            if not target.exists() or target.read_text('utf8') != current:
                target.write_text(current, 'utf8', newline='\n')


def scan():
    total = 0
    for f in (ROOT/'assets').rglob('*.png.import'):
        cfg = f.read_text('utf8')
        if 'compress/mode=0' not in cfg or 'mipmaps/generate=false' not in cfg:
            raise RuntimeError(str(f))
        total += 1
    print('Lossless textures without mipmaps', total)
    return total


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--prepare', action='store_true')
    parser.add_argument('--assets', action='store_true', help='Collect new import files from test project')
    parser.add_argument('--suite', action='store_true')
    parser.add_argument('--full', action='store_true', help='Run all campaign, combat, art and compatibility checks')
    parser.add_argument('--headless', nargs='*', default=[])
    parser.add_argument('--display', nargs='*', default=[])
    parser.add_argument('--real-time', action='store_true')
    parser.add_argument('--disable-vsync', action='store_true',
                        help='pass the Godot flag for a real-time windowed benchmark only')
    parser.add_argument('--opts', nargs='*', default=[])
    args = parser.parse_args()
    if args.disable_vsync and (not args.real_time or not args.display or
                               any(t not in ('seven_perf', 'eight_perf', 'nine_perf', 'ten_hotspots') for t in args.display)):
        parser.error('--disable-vsync requires --real-time --display seven_perf, eight_perf, nine_perf or ten_hotspots')
    if not re.fullmatch(r'[\w-]+', args.label):
        parser.error('Use a short test label')
    dest = RESULTS/args.label
    dest.mkdir(exist_ok=True, parents=True)
    protect()
    changed_assets = mirror()
    if args.prepare or args.assets or changed_assets or not (QA/'.godot/uid_cache.bin').exists():
        invoke('import', ['--headless', '--import'], dest, False)
    if args.assets:
        accept_imports()
        mirror()
        invoke('locked', ['--headless', '--import'], dest, False)
        accept_imports()
    if args.full and args.opts:
        parser.error('The full run must start from a clean title without a debug checkpoint')
    defaults = FULL if args.full else (SUITE if args.suite else [])
    checks = list(dict.fromkeys(defaults + args.headless))
    for displayed, cases in [(False, checks), (True, args.display)]:
        for test in cases:
            options = [] if displayed else ['--headless']
            if args.disable_vsync and displayed:
                options.append('--disable-vsync')
            if not args.real_time:
                options += ['--fixed-fps', '60']
            options += ['--script', 'res://checks/'+test+'.gd']
            if args.opts:
                options += ['--'] + args.opts
            label = test + ('_render' if displayed else '')
            begin = time.time()
            try:
                invoke(label, options, dest, timeout=2800 if test.endswith(('_trek', '_movie', '_journey')) else 540)
            finally:
                for path in (QA/'checks').rglob('*'):
                    if path.is_file() and path.suffix in ('.png', '.json', '.csv') and path.stat().st_mtime >= begin-.1:
                        shutil.copy2(path, dest/path.name)
    scan()
    print('SUITE PASS', args.label, flush=True)


if __name__ == '__main__':
    main()
