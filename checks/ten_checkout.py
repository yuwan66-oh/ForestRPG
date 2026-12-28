"""Optional cold boot from the exact committed Git files, on Windows.

Run with a new evidence label after committing on your local branch. The
checkout and Godot import cache are temporary. All output logs, reports
and private test profiles are outside the temporary project.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from ten import runner


def git(*args):
    return subprocess.check_output(['git', *args], cwd=runner.ROOT).decode('utf8').strip('\r\n')


def snapshot(project, files):
    return {f: runner.digest(project / f) for f in files}


def probe(project, out, home, name, command):
    profile=home/name
    (profile/'Local').mkdir(parents=True)
    env=dict(os.environ, APPDATA=str(profile), LOCALAPPDATA=str(profile/'Local'),
             GODOT_CONSOLE=str(runner.GODOT))
    trace=out/(name+'.log')
    with trace.open('xb') as stream:
        test=subprocess.run(command, cwd=project, env=env, stdin=subprocess.DEVNULL,
                            stdout=stream, stderr=subprocess.STDOUT,
                            creationflags=runner.NO_WINDOW, timeout=3600)
    text=trace.read_text('utf-8-sig',errors='replace')
    if test.returncode or runner.BAD.search(text):
        raise RuntimeError(f'{name} failed, see {trace}')
    return text


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    label=parser.parse_args().label
    if os.name!='nt' or not __debug__ or not re.fullmatch('[a-z0-9-]+',label):
        parser.error('Run on Windows with assertions enabled and a new lowercase label')
    if git('status','--porcelain','--untracked-files=all'):
        parser.error('The index and working tree must match the commit being tested')
    head=git('rev-parse','HEAD')
    names=git('ls-tree','--name-only','-rz',head).rstrip('\0').split('\0')
    assert names and not any(p.startswith('.godot/') for p in names)
    runner.protect()
    out=runner.RESULTS/label
    home=runner.WORK/'cold-users'/label
    assert runner.WORK.resolve()==runner.WORK and not home.exists()
    out.mkdir(exist_ok=False,parents=True)
    print('Verifying',head,len(names),'files',flush=True)
    expected=snapshot(runner.ROOT,names)
    with tempfile.TemporaryDirectory(dir=runner.WORK,prefix='checkout-') as sandbox:
        project=Path(sandbox)/'提灯旅人 10'
        assert project.resolve().parent.parent==runner.WORK and not project.exists()
        git('checkout-index','--all','--prefix='+project.as_posix()+'/')
        assert not (project/'.godot').exists()
        assert {p.relative_to(project).as_posix() for p in project.rglob('*') if p.is_file()}==set(names)
        assert snapshot(project,names)==expected
        try:
            prepared=probe(project,out,home,'prepare',[os.environ['COMSPEC'],'/d','/c','Play.cmd','--prepare'])
            assert '4.7.2.stable' in prepared and (project/'.godot/uid_cache.bin').is_file()
            print('Clean import OK',flush=True)
            smoke=probe(project,out,home,'smoke',['pwsh','-NoProfile','-NonInteractive',
                       '-File',str(project/'checks/smoke.ps1'),'-Engine',str(runner.GODOT)])
            assert 'ForestRPG smoke PASS' in smoke and 'MATTE PASS' in smoke
            receipts=[line for line in smoke.splitlines() if line!='ForestRPG smoke PASS'
                      and re.search(r' PASS$|tests=[1-9]\d* failures=0\b',line)]
            assert len(receipts)==len(set(receipts))==39
        finally:
            for folder in (project/'checks').iterdir():
                if folder.is_dir():
                    shutil.copytree(folder,out/'reports'/folder.name)
        extra=[f.relative_to(project).as_posix() for f in project.rglob('*')
               if f.is_file() and f.relative_to(project).parts[0] not in ('.godot','checks')
               and f.relative_to(project).as_posix() not in expected]
        changes=[f for f in names if not (project/f).is_file() or runner.digest(project/f)!=expected[f]]
        print('Additional project files',extra[:8],'modified tracked files',changes[:8],flush=True)
        assert not changes and not extra
    assert not Path(sandbox).exists()
    assert git('rev-parse','HEAD')==head and not git('status','--porcelain','--untracked-files=all')
    assert expected==snapshot(runner.ROOT,names)
    result=dict(commit=head,files=len(expected),imports=sum(n.endswith('.import') for n in names),
                smoke=len(receipts),changed=changes,added=extra,removed_temporary_checkout=True,
                prepare_sha256=runner.digest(out/'prepare.log'),smoke_sha256=runner.digest(out/'smoke.log'))
    (out/'checkout.json').write_text(json.dumps(result,indent=2)+'\n','utf8')
    print('COLD START PASS',result,flush=True)


if __name__=='__main__':
    main()
