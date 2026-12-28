"""Reconcile the final local v9 evidence, original assets and standalone ZIP.

Run after the two complete campaigns, native Windows tests, both benchmarks,
one-take verification and browser inspection. Does not boot the editor or game.
With --check-only the report and every other file are left untouched.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import math
from pathlib import Path
import re
import struct
import subprocess
import sys
from zipfile import ZipFile

from PIL import Image
from nine import runner, FULL

ROOT=runner.ROOT
OUT=runner.RESULTS
SRC=OUT/'full-nine'
sys.path.insert(0,str(ROOT/'tools'))
import pack_seven as pack
pack.target(9)
BASE=pack.BASE
PE=BASE/'mounted'
ORDER=['Harbor','Main','ForestTrail','Windward','Tidevault','Ridge']
digest=runner.digest
logs={}


def data(f):
    return json.loads(f.read_text('utf8'))


def relative(f):
    return f.relative_to(ROOT.parent).as_posix()


def git(*args):
    return subprocess.check_output(['git',*args],cwd=ROOT,encoding='utf8').rstrip('\n')


def repository():
    expected={'main':'da2feaeab861a7071451a774da92d3ba61699502',
              'feat/stage-7':'723d397da564232e9d54a4dd63ad5d715f0be9b7',
              'feat/stage-8':'3f622c186e357540f3cac972fc842affb6b53425'}
    if pack.VERSION==10:
        expected['feat/stage-9']='68affc2caec6100b30c9109c381768bf72e289fc'
    assert pack.VERSION in (9,10)
    branch=f'feat/stage-{pack.VERSION}'
    parent=expected[f'feat/stage-{pack.VERSION-1}']
    assert git('branch','--show-current')==branch
    heads={name:git('rev-parse',name) for name in expected}
    assert heads==expected
    assert git('merge-base',parent,'HEAD')==parent
    assert not git('status','--porcelain=v1','--untracked-files=all')
    assert not git('diff','--name-only',parent,'HEAD','--','assets/raw')
    git('diff','--check',parent,'HEAD')
    git('fsck','--connectivity-only','--no-dangling')
    original=data(runner.WORK/'originals.json')
    assert {f.relative_to(ROOT).as_posix():digest(f) for f in (ROOT/'assets/raw').rglob('*') if f.is_file()}==original
    tracked=set(git('ls-files','-z').split('\0'))-{''}
    added=git('diff','--diff-filter=A','--name-only','-z',parent,'HEAD').split('\0')
    assert not any(re.search(r'^(?:checks/[^/]+/|assets/raw/)|\.(?:mov|exe|mp4|avi|zip)$',p,re.I) for p in added)
    sizes={p:(ROOT/p).stat().st_size for p in tracked}
    assert max(sizes.values())<50_000_000
    assert not any(s.startswith('160000') for s in git('ls-files','--stage').splitlines())
    imports={f.relative_to(ROOT).as_posix() for f in (ROOT/'assets').rglob('*.import')}
    assert imports=={p for p in tracked if p.endswith('.import')}
    assert all(Path(str(ROOT/p)[:-7]).is_file() for p in imports)
    assert all(f.relative_to(ROOT).as_posix() in tracked for f in (ROOT/'scripts').rglob('*.uid'))
    png=runner.scan()
    assert png==sum(p.endswith('.png.import') for p in imports)
    return dict(branch=branch,commit=git('rev-parse','HEAD'),parents=heads,
        commits=int(git('rev-list','--count',parent+'..HEAD')),files=len(tracked),max_bytes=max(sizes.values()),
        clean=True,imports=len(imports),added_imports=len(imports.intersection(added)),
        lossless_png=png,originals=original)


def log(f,require=True):
    body=f.read_text('utf-8-sig',errors='replace').replace('\r','')
    assert not runner.BAD.search(body),f
    if require:
        assert '4.7.2.stable' in body and re.search(r' PASS\b|tests=[1-9]\d* failures=0\b',body),f
    logs[relative(f)]=digest(f)
    return body


def hike(row):
    assert not any(row[k] for k in ('fades','scene_changes','warps','rescues','fields'))
    assert [r[0] for r in row['stamps']]==ORDER
    assert len(row['labels'])==5 and row['air']>=2 and row['jumps']==11
    assert row['ticks']==row['end']-row['start']+1
    assert 530<row['metres']<550 and row['peak']['step']<.32
    assert all(row['coverage'].values()) and set(row['coverage'])==set(ORDER)
    assert [sample[0] for sample in row['samples']]==list(range(0,row['ticks'],3))
    return {k:v for k,v in row.items() if k!='samples'}


def campaign(packed):
    def item(case,name):
        return data((PE/case if packed else SRC)/(name+'.json'))
    for name in FULL:
        log(PE/name/'run.log' if packed else SRC/(name+'.log'))
    if not packed:log(SRC/'import.log',False)
    mat=item('matte','materials')['counts']
    assert mat['issues']==0 and mat['models']>=129 and mat['standard']>30000
    climb=item('nine_landings','climbs')
    assert not climb['misses'] and climb['rescues']==6 and len(climb['laps'])==6
    assert sum(climb['approaches'].values())==132 and len(climb['landings'])==182
    road=item('nine_paths','passes')
    assert not any(road[k] for k in ('cuts','fades','rescues'))
    assert len(road['roundtrips'])==12 and road['lights']==9 and road['crossings']>=24
    assert all(r[0]==r[-1] for r in road['roundtrips'])
    assert all(all(road[k].values()) for k in ['asleep','awake'])
    game=item('eight_journey','wayfarer')
    old=item('seven_trek','trek')
    assert len(game['sites'])==len(old['key_sites'])==60
    assert game['passed'] and not game['misses'] and not old['misses']
    assert len(game['laps'])==len(old['bells'])==6
    assert all(foe in {b['enemy'] for b in old['battles']} for foe in ['moth','stag','owl'])
    hero=game['profile']
    assert hero['xp']==7391 and hero['forge']['worn']==[5,5] and hero['ascents']>=1
    assert [f['turns'] for f in game['tower']]==hero['best_tower']==[3,3,4,7]
    assert len(item('nine_saves','saves'))==20 and len(item('nine_atlas','atlas'))==6
    assert len(item('nine_sights','lookouts'))==3
    rig=item('nine_rig','rig')
    assert rig['land']==45 and rig['crossing'][:4]==[0,0,0,True]
    return dict(cases=len(FULL),materials=mat,hike=hike(item('nine_walk','hike')),passes=road,
        platforms=climb['approaches'],landings=len(climb['landings']),deliberate_falls=climb['rescues'],
        migration=20,travel=6,discoveries=len(game['sites']),campaign_m=game['distance_m'],
        campaign_jumps=game['jumps'],battles=sum(len(game[k]) for k in ('legacy','new','tower')),
        xp=hero['xp'],gear=hero['forge']['worn'],tower=hero['best_tower'])


def package(extra_shots=()):
    meta=data(BASE/'package.json')
    build=data(BASE/'built.json')
    runtime=data(BASE/'runtime.json')
    assert build['runtime']==digest(BASE/'runtime.json')
    assert {p.relative_to(ROOT).as_posix():digest(p) for p in pack.files()}==runtime
    assert meta['architecture']=='x86_64' and meta['sha256']==build['sha256']
    for name in ('scan','reimport','export'):log(BASE/(name+'.log'),False)
    glyphs={9:1255,10:1557}[pack.VERSION]
    assert data(BASE/'fonts.json')['codepoints']==glyphs
    for font in ('sans','serif'):
        assert f'FONT {font} {glyphs} missing 0' in log(PE/'matte/run.log')
    z=pack.DELIVERY/meta['zip']
    assert digest(z)==meta['zip_sha'] and z.stat().st_size==meta['bytes']
    with ZipFile(z) as archive:
        assert archive.testzip() is None and len(archive.infolist())==len(meta['unpacked'])==7
        for key,want in meta['unpacked'].items():
            p=Path(pack.PACKAGE)/key
            assert digest(pack.DELIVERY/p)==digest(pack.WORK/'独立试玩'/p)==want
            with archive.open(p.as_posix()) as stream:
                assert hashlib.file_digest(stream,'sha256').hexdigest()==want
    exe=pack.DELIVERY/pack.PACKAGE/pack.GAME
    assert digest(exe)==meta['sha256'] and exe.stat().st_size==build['bytes']
    with exe.open('rb') as f:
        assert f.read(2)==b'MZ'
        f.seek(60)
        f.seek(struct.unpack('<I',f.read(4))[0])
        assert f.read(6)==b'PE\0\0\x64\x86'
    for line in (pack.DELIVERY/'SHA256SUMS.txt').read_text('utf8').splitlines():
        want,key=line.split('  ',1)
        assert digest(pack.DELIVERY/key)==want
    for name in ('title','nine_rig','nine_atlas','nine_sights','nine_walk')+tuple(extra_shots):
        log(PE/(name+'_render')/'run.log')
    return dict(runtime_files=len(runtime),font_glyphs=glyphs,exe_bytes=build['bytes'],**meta)


def native(stamp,exe,extra_cases=()):
    cases='fresh old5h old6 backup6 old7 backup7 old8 backup8 height run Harbor Ridge Summit hard relay'.split()
    cases+=list(extra_cases)
    runs=BASE/'native'
    if not stamp:
        stamp=next(d.name for d in sorted(runs.iterdir(),reverse=True) if (d/'result.json').exists()
                   and data(d/'result.json')['ok'] and data(d/'result.json')['cases']==cases)
    assert re.fullmatch(r'\d{4}_\d{6}',stamp)
    root=runs/stamp
    assert data(root/'result.json')==dict(cases=cases,exe=exe,ok=True)
    children=list(root.glob('*/actions.json'))
    assert len(children)>=len(cases)+6
    for f in children:
        a=data(f)
        assert a[-1][1:]==['close',0] and any(x[1]=='loaded' for x in a)
        assert any(x[1]=='capture' for x in a)
        for x in a:
            if x[1]=='capture':assert x[3]==[1280,720] and x[4]>15 and x[5]>12,(f,x)
    for folder in [root,pack.WORK/'native_profiles'/stamp]:
        for f in folder.rglob('*.log'):
            log(f,False)
    migrations={}
    for case in ['old7','backup7','old8','backup8','height','run']+(['old9','backup9'] if pack.VERSION==10 else []):
        d=data(root/case/'migration.json')
        assert d['unmodified'] and d['second_read']
        migrations[case]=d
    frames=data(root/'run/passage.json')
    assert len(frames)>=10 and all(b>25 and c>10 for t,b,c in frames)
    sound={}
    for case in ['fresh','Harbor','Ridge','Summit']:
        mix=data(root/case/'matched.json')
        assert mix['rms']>.00075 and not mix['clipping']
        for key,v in mix['assets'].items():
            assert v['correlation']>=v['minimum'],(case,key)
        sound[case]=mix['assets']
    return dict(stamp=stamp,cases=cases,children=len(children),migrations=migrations,
                screenshots=len(list(root.rglob('*.png'))),probe_frames=len(frames),audio=sound)


def performance(label,folder_prefix='timing-'):
    key='performance_'+label
    d=OUT/(folder_prefix+label)
    log(d/'nine_perf_render.log')
    metrics=data(d/(key+'.json'))
    with (d/(key+'.csv')).open(encoding='utf-8-sig') as f:
        rows=list(csv.DictReader(f))
    ms=sorted(float(r['ms']) for r in rows)
    assert len(ms)==metrics['frames'] and metrics['saves']==len(metrics['save_us'])==5
    assert all(t>0 for t in ms) and len(ms)>5000
    assert abs(len(ms)*1000/sum(ms)-metrics['fps'])<.001
    for percentile in [50,95,99,100]:
        field='ms_max' if percentile==100 else 'ms_p'+str(percentile)
        assert abs(ms[math.ceil(percentile*.01*len(ms))-1]-metrics[field])<.001
    assert metrics['ms_p95']<1000/60 and metrics['fps']>=60
    assert metrics['size']=='(1280, 720)' and metrics['ssao']==metrics['volumetric']==(label=='high')
    assert list(dict.fromkeys(r['region'] for r in rows))==ORDER
    for name in ORDER[1:]:
        trip=metrics['crossings'][name]
        window=sorted(float(r['ms']) for r in rows if abs(int(r['physics_step'])-trip['physics_tick'])<=60)
        assert len(window)==trip['frames'] and abs(window[-1]-trip['max'])<.001
        first=next(float(r['ms']) for r in rows if r['region']==name)
        assert abs(trip['first_ms']-first)<.001 and trip['max']<1000/30 and trip['p95']<1000/60
    metrics['over_60hz']=sum(t>1000/60 for t in ms)
    metrics['over_30hz']=sum(t>1000/30 for t in ms)
    metrics['trace_sha256']=digest(d/(key+'.csv'))
    return metrics


def training():
    out={}
    for label,key,total in [('wildlife-nine','regular',43),('merchant-nine','merchant',37)]:
        log(OUT/label/'eight_grind.log')
        trip=data(OUT/label/('grind_'+key+'.json'))
        assert trip['passed'] and len(trip['wins'])==trip['levels'][-1]==total
        assert trip['profile']['forge']['worn']==[4,4] and trip['profile']['xp']==7391
        assert set(trip['regions'])==set(ORDER) and sum(trip['regions'].values())==total
        out[key]=dict(wins=total,recalls=trip['recalls'],distance=trip['distance'])
    return out


def visuals():
    bundle=OUT/'showcase'
    proof=data(bundle/'proof.json')
    take=data(bundle/'capture.json')
    enc=data(bundle/'encoding.json')
    stream=data(bundle/'streams.json')['streams']
    log(bundle/'take.log')
    trace=hike(data(bundle/'hike.json'))
    assert trace['stamps']==hike(data(SRC/'hike.json'))['stamps']
    assert digest(ROOT/'checks/nine_walk.gd')==take['route']
    assert digest(ROOT/'assets/models/nine_land.glb')==take['land']
    assert digest(bundle/'one-take.mp4')==proof['sha256']
    assert not proof['issues'] and 60<=proof['seconds']<=90 and proof['rate']==60
    assert enc['frames']==proof['frames']==int(stream[0]['nb_frames'])
    assert abs(float(stream[1]['duration'])-proof['seconds'])<.035
    assert [v['codec_name'] for v in stream]==['h264','aac']
    assert proof['width']==1280 and proof['height']==720 and stream[1]['channels']==2
    songs='seven_amber meadow dusk six_meadowwind six_nocturne seven_polar'.split()
    seq=[proof['audio'][s]['offset'] for s in songs]
    assert seq==sorted(seq) and min(proof['audio'][s]['correlation'] for s in songs)>.105
    assert proof['audio']['seven_pulse']['correlation']>.06
    tidy=data(bundle/'cleanup.json')
    assert tidy['bytes']==take['bytes'] and tidy['frames']==take['frames'] and tidy['removed']
    folder=runner.WORK/'raw-showcase'
    assert not folder.exists() or not any(folder.iterdir())
    assert digest(bundle/'raw-frames.csv')==tidy['frame_list_sha256']
    assert tidy['verified_mp4']==proof['sha256']
    shots=data(OUT/'curated.json')
    path=ROOT/'docs/screenshots/v9'
    assert len(shots)>=14
    for name,(source,sha) in shots.items():
        assert digest(path/name)==digest(ROOT/source)==sha
        with Image.open(path/name) as pic:
            assert pic.size==(1280,720)
            pic.verify()
    with Image.open(path/'frame-time.png') as pic:
        assert pic.width>=1024 and pic.height>=460
        pic.verify()
    gallery=OUT/'showcase.html'
    html=gallery.read_text('utf8')
    assert 'showcase/one-take.mp4' in html
    for s in re.findall(r'(?:src|href)="([^"#]+)"',html):
        assert (gallery.parent/s).is_file(),s
    browser=data(OUT/'browser.json')
    assert browser['page']==digest(gallery) and browser['video']==proof['sha256']
    assert not browser['errors'] and not browser['remote'] and len(browser['layout'])>=12
    assert browser['graph']==digest(path/'frame-time.png')
    assert len(browser['playback']['chapters'])==6 and browser['playback']['seeks']==0
    original=data(OUT/'browser-original.json')
    for attempt in [original,browser]:
        assert attempt['video']==proof['sha256'] and attempt['page']==digest(gallery)
        assert attempt['playback']['rates']==[1] and attempt['playback']['frames']==proof['frames']
        assert not attempt['errors'] and not attempt['remote']
    browser['previous_playback']=original['playback']
    return dict(video=proof,cleaned=tidy,views=len(shots),graph=browser['graph'],
                gallery=browser['page'],browser=browser)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--native',default='')
    parser.add_argument('--check-only',action='store_true')
    args=parser.parse_args()
    if not __debug__:raise RuntimeError('Enable assertions')
    from nine_mesh import mesh
    git_info=repository()
    assert 'TERRAIN PASS' in log(OUT/'terrain.log',False)
    log(OUT/'launcher/prepare.log',False)
    assert 'ForestRPG smoke PASS' in log(OUT/'launcher/smoke.log',False)
    shortcut=data(OUT/'launcher/standalone.json')
    assert shortcut['ok'] and shortcut['exitCode']==0 and shortcut['title']==pack.TITLE
    assert Path(shortcut['path'])==pack.DELIVERY/pack.PACKAGE/pack.GAME
    log(runner.WORK/'launcher-standalone/LanternTraveler9/logs/godot.log',False)
    source=campaign(False)
    mounted=campaign(True)
    assert source['hike']['stamps']==mounted['hike']['stamps']
    assert source['materials']==mounted['materials']
    app=package()
    results=dict(git=git_info,launcher=shortcut,geometry=mesh(),source=source,mounted=mounted,training=training(),package=app,
                 windows=native(args.native,app['sha256']),
                 benchmark={q:performance(q) for q in ('high','standard')},presentation=visuals(),
                 warning_count=0,error_count=0,logs=logs)
    path=OUT/'acceptance.json'
    if args.check_only:
        assert json.loads(json.dumps(results))==data(path),'Records no longer match the final evidence'
    else:
        path.write_text(json.dumps(results,ensure_ascii=False,indent=2)+'\n','utf8',newline='\n')
    print('DELIVERY VERIFIED',git_info['commit'],len(logs),'logs',app['zip_sha'])


if __name__=='__main__':main()
