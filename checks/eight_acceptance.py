"""Cross-check the final campaign, performance, Windows ZIP and captured media.

Run from the delivery machine. This optional audit reads local proof files,
never a player's profile. It writes only checks/eight/acceptance.{md,json}.
Generate and test the companion via checks/eight_benchbook.py --delivery --test
before running this again with --check-only.
"""
from collections import Counter
from copy import deepcopy
import hashlib
import json
import re
import statistics
import subprocess
import sys
import zipfile
from pathlib import Path
import eight as qa
from eight_gallery import SELECTION, BONUS, ALBUM, DOCS, source

if not __debug__:
    raise RuntimeError('Run without -O')
ROOT, HERE = qa.ROOT, qa.RESULTS
sys.path.insert(0, str(ROOT/'tools'))
import pack_seven as pack
pack.target(8)
W = pack.BASE
M = W/'mounted'
H = HERE/'final_source'
REEL = HERE/'cinema'
CANDIDATE = pack.DEST/'candidates/purse'
PRIMARY = HERE/'purse_src'
FINAL = CANDIDATE/'evidence'
MOUNT = FINAL/'mounted'
EARLY = [k for k in qa.FULL if k!='eight_receipts']
INITIAL = 'c3bd439c0e23c6fe3d82f992f4f5f56b000ccb82'
CLOCKS = ('purse_raw', 'purse_sync')
OUTLIERS = ('purse_speed', 'purse_clock', 'purse_primary', 'purse_final', 'purse_idle')
VIEWS = 'eight_growth eight_tree eight_skills eight_forge eight_hunts eight_tower eight_guides eight_bank eight_arrivals'.split()
PLACES = set('Main ForestTrail Windward Tidevault Harbor Ridge'.split())
LOGS = {}
sha = qa.digest


def read(f):
    return json.loads(f.read_text('utf8'))


def verify_log(path, tag=True):
    text = path.read_text('utf8', errors='replace')
    assert not qa.BAD.search(text), path
    if tag:
        assert re.search(r' PASS\b|tests=[1-9]\d* failures=0\b', text), path
    LOGS[path.relative_to(ROOT.parent).as_posix()] = sha(path)
    return text


def campaign(d, movie=False):
    assert d['passed'] and not d['rehearsal']
    assert d['percent']==100 and len(d['sites'])==len(set(d['sites']))==60
    assert len(d['laps'])==6 and d['jumps']==len(d['landings'])==134 and not d['misses']
    assert set(d['visits'])==PLACES|set('Title BossArena HearthInn Bakehouse SnowInn Watchroom'.split())
    assert d['gates']==72 and d['distance_m']>2900
    assert len(d['album']['album'])==10 and sorted(d['album']['places'].values())==[6]*4
    assert d['album']['level']==4 and d['album']['slots']==['cinder','amber']
    assert all(d['flags'][key] for key in ('guardian','regatta','moth','cleared','owl','warden','zenith'))
    assert {b['enemy'] for b in d['legacy']}==set('spirit acorn bee crab fox moth stag owl'.split())
    assert len(d['legacy'])==8 and len(d['new'])==9 and len(d['tower'])==4
    chiefs={b['enemy']:b for b in d['legacy'] if b['enemy'] in ['stag','moth','owl']}
    assert len(chiefs)==3 and all(b['phase']==2 and b['breaks']>=1 for b in chiefs.values())
    assert chiefs['stag']['actions']==[0,4,1,2,6]
    assert d['payments']==735 and d['mines']==['Mainore_0']
    assert {tuple(step) for step in d['forged']}=={(s,t) for s in range(2) for t in range(2,6)}
    hero=d['profile']
    assert hero['ascents']==1 and hero['xp']==7391 and hero['wins']==17
    assert hero['forge']=={'made':[5,5],'worn':[5,5]}
    assert hero['sentinels']=={x:1+int(x=='Main') for x in PLACES}
    assert hero['best_tower']==[f['turns'] for f in d['tower']]==[3,3,4,7]
    assert {10,11}<={m[6] for stage in d['tower'] for m in stage['moves']}
    assert all(t['breaks']>0 for t in d['tower']) and d['tower'][-1]['phase']==2
    a=d['milestones']
    assert (a[0]['sheet']['hp'],a[0]['sheet']['mp'],a[0]['xp'])==(220,60,0)
    assert a[1]['points']==1 and a[1]['sheet']['hp']==236 and a[1]['xp']==84
    assert a[5]['sheet']['rank']==6 and a[5]['event']=='town exploration'
    assert any(p['event']=='reset at inn' and p['points']==19 for p in a)
    assert a[-1]['event']=='resumed' and a[-1]['sheet']==a[-2]['sheet']
    assert a[-1]['points']==0 and a[-1]['sheet']['rank']==20
    assert d['title']=='星穹守灯人'
    if not movie:
        assert d['ticks']==60444
    # The treasure passive can add exactly one extra family ingredient on
    # each hunt after it is learned. Account for each roll across the wallet.
    extra=Counter()
    bases=[('shell',5),('shell',5),('honey',2),('shell',2),('carapace',5),('fur',2),('fur',5)]
    fixed=deepcopy(d)
    del fixed['seconds']
    for j,(kind,qty) in enumerate(bases):
        loot=fixed['new'][2+j]['drops']
        assert loot['prism']==(1 if j==1 else 2)
        assert loot[kind]-qty in (0,1)
        if loot[kind]>qty:
            extra[kind]+=1
            loot[kind]-=1
            for rec in fixed['milestones'][11+j:]:
                rec['items'][kind]-=1
            fixed['profile']['stock'][kind]-=1
    return fixed


def performance(bench):
    verify_log(bench/'eight_perf_render.log')
    p=read(bench/'performance.json')
    assert len(p['rows'])==52 and p['warmup']==96 and p['duration']==4
    assert p['renderer']=='forward_plus' and p['version'].startswith('4.7.2')
    expected=set(('square mill bridge wind overlook cave shop inn market port lamps ice tower keeper lodge '
                  'crab owl moth stag foundry star_dial mantle crown sentinel meteor starburst').split())
    samples={}
    for k in (2,1):
        rows=[r for r in p['rows'] if r['quality']==k]
        assert len(rows)==26 and {r['site'] for r in rows}==expected
        assert all((r['fps']>=50 and r['p95']<=26. and r['over50']<=2 and r['ms']>=4000) for r in rows)
        assert all((bench/f"bench_{r['site']}{k}.png").is_file() for r in rows)
        rates=[r['fps'] for r in rows]
        frames=sum(r['frames'] for r in rows)
        samples[str(k)]=dict(mean=round(statistics.mean(rates),2),minimum=min(rates),maximum=max(rates),
            frames=frames,overall=round(1000*frames/sum(r['ms'] for r in rows),2),
            slowest=min(rows,key=lambda r:r['fps'])['site'],worst_p95=max(r['p95'] for r in rows),
            longest_ms=max(r['max_ms'] for r in rows),over_50ms=sum(r['over50'] for r in rows))
    return dict(device=p['hardware'],engine=p['version'],renderer=p['renderer'],vsync=p['vsync'],samples=samples)


def windows(base, work, delivery, expected):
    W=base
    M=base/'mounted'
    import numpy as np
    import soundfile as sf
    pkg=read(W/'package.json')
    built=read(W/'built.json')
    fonts=read(W/'fonts.json')
    assert all(not face['missing'] for face in fonts['faces'].values())
    runtime=read(W/'runtime.json')
    assert built['runtime']==sha(W/'runtime.json')
    assert runtime==expected
    assert pkg['sha256']==built['sha256']==sha(delivery/pack.PACKAGE/pack.GAME)
    z=delivery/pkg['zip']
    assert pkg['zip_sha']==sha(z) and pkg['bytes']==z.stat().st_size
    assert pkg['unsigned'] and pkg['architecture']=='x86_64'
    assert sha(work/'独立试玩'/pack.PACKAGE/pack.GAME)==pkg['sha256']
    check_manifest(delivery,pkg)
    with zipfile.ZipFile(z) as arc:
        assert arc.testzip() is None
        assert {f.filename for f in arc.infolist()}=={pack.PACKAGE+'/'+name for name in pkg['unpacked']}
        for name,h in pkg['unpacked'].items():
            member=pack.PACKAGE+'/'+name
            with arc.open(member) as f:
                assert h==sha(delivery/member)==hashlib.file_digest(f,'sha256').hexdigest()
    cases=set()
    matches={}
    process_audio={}
    for path in sorted((W/'native').glob('*/result.json')):
        probe=read(path)
        if probe.get('exe')!=pkg['sha256'] or not probe['ok']:continue
        cases.update(probe['cases'])
        for log in path.parent.rglob('*.log'):verify_log(log,False)
        for sample in path.parent.rglob('pid.json'):
            if sample.parent.name=='fourfold':continue
            pid=read(sample)
            assert pid['method']=='Windows WASAPI Process Loopback, game PID only'
            track=sample.with_suffix('.flac')
            signal,rate=sf.read(track,dtype='float32',always_2d=True)
            assert rate==pid['rate']==48000 and signal.shape==(pid['samples'],2)
            assert not pid['discontinuities'] and np.isfinite(signal).all()
            peak=float(np.abs(signal).max())
            active=float((np.abs(signal).max(axis=1)>.0001).mean())
            assert active>.8 and peak<.99996 and round(peak*32768)==pid['peak']
            process_audio[sample.parent.name]=dict(method=pid['method'],rate=rate,samples=len(signal),
                peak=peak,active_fraction=active,digest=sha(track))
        for sample in path.parent.rglob('matched.json'):
            m=read(sample)
            if sample.parent.name=='fourfold':
                # The first preflight lost audio when Windows muted the
                # test process. Keep that raw trace, count no preflight audio.
                if not (sample.parent/'events.json').is_file():continue
                if not (sample.parent/'offsets.json').is_file():continue
            else:
                assert sample.parent.name in process_audio
            assert not m['clipping']
            for key,r in m['assets'].items():
                assert r['correlation']>=r['minimum']
                matches[sample.parent.name+'/'+key]=r['correlation']
    assert set('fresh old5h old6 backup6 old7 backup7 Harbor Ridge Summit hard relay growth ascent fourfold'.split())<=cases
    assert {k.split('/')[-1] for k in matches}>=set(
        'meadow leap land_slate seven_amber seven_polar seven_hours seven_pulse eight_node eight_forge'.split())
    assert set('fresh Harbor Ridge Summit growth ascent'.split())<=set(process_audio)
    assert {'eight_summon','eight_rise'}<={k.split('/')[-1] for k in matches}
    proof=sorted(path for path in (W/'native').glob('*/fourfold/repeat.json')
                 if (path.parents[1]/'result.json').is_file() and (path.parent/'events.json').exists())
    assert proof
    repeat=read(proof[-1])
    assert repeat['source']==sha(work/'mounted/eight_journey/LanternTraveler8/route8_ascended.cfg')
    assert repeat['reward']==dict(coins=160,stars=8,prism=2) and repeat['ascents']==2
    assert repeat['turns']==[3,3,4,7] and len(repeat['moves'])==17
    turns=[(level,turn) for level,n in enumerate(repeat['turns'],1) for turn in range(1,n+1)]
    assert turns==[(r['floor'],r['turn']) for r in repeat['moves']]
    for image in [*(f'floor_{n}_turn_{t}' for n,t in turns),*(f'win_{n}' for n in range(1,5))]:
        assert (proof[-1].parent/(image+'.png')).is_file()
    images=proof[-1].parents[1]/'fourfold_again'
    def panel(source):
        from PIL import Image
        with Image.open(source) as im:
            assert im.size==(1280,720)
            return np.array(im.convert('RGB'),dtype=np.int16)
    screens={name:panel(images/(name+'.png')) for name in (
        'opening','continued','twice','back_in_town','restored_pack','title_saved')}
    opening=screens['opening']
    title=screens['title_saved']
    assert np.abs(opening-title)[160:266,127:431].mean()<=8
    assert np.abs(screens['continued']-screens['back_in_town'])[26:67,30:275].mean()<=8
    assert np.abs(screens['twice']-panel(M/'eight_tower_render/tower_rank.png'))[460:607,550:746].mean()<=8
    assert np.abs(screens['restored_pack']-panel(M/'eight_tower_render/keeper.png'))[94:127,144:510].mean()<=8
    assert np.abs(screens['twice']-title).mean()>28.
    assert np.abs(screens['restored_pack']-screens['twice']).mean()>12.
    trace=read(M/'eight_journey/wayfarer.json')
    for row,command in zip(repeat['moves'],[m for floor in trace['tower'] for m in floor['moves']]):
        assert row['key']=={0:'1',1:'2',10:'9',11:'0'}[command[6]]
        assert row['boost']==command[5]
        assert row['expected']==[round(command[2]*128/738),round(command[3]*128/132)]
        assert max(abs(x-y) for x,y in zip(row['expected'],row['bars']))<=1
    ref=proof[-1].relative_to(ROOT.parent).as_posix()
    follow=proof[-1].parent
    sound=read(follow/'pid.json')
    assert sound['method'].startswith('Windows x64 embedded Movie Maker')
    assert not sound['discontinuities'] and sound['samples']==(sound['last']-sound['first'])*1600
    assert sha(follow/'pid.flac')==sound['audio']
    sequence=read(follow/'events.json')
    assert min(sequence['rms_1s'])>.00075 and not sequence['drops']
    cues=sequence['events']
    assert len(cues)==8 and {r['trigger'] for r in cues}=={
        s for k in range(1,5) for s in (f'floor_{k}_turn_1',f'won_{k}')}
    for r in cues:
        assert r['correlation']>=.19 and r['cue']==sound['cues'][r['trigger']]
        delay=r['onset']-r['cue']
        if r['trigger'].startswith('won_'):
            assert r['sound']=='eight_rise' and -2.0<=delay<=-.5
        else:
            assert r['sound']=='eight_summon' and -.14<=delay<=.52
    assert not (work/'native_profiles'/proof[-1].parents[1].name/'fourfold/fourfold.avi').exists()
    repeat.update(removed_bytes=sound['intermediate_size'],directory=ref,events=cues,method=sound['method'],seconds=sound['samples']/48000)
    return dict(repeat=repeat,process_audio=process_audio,release=pkg,runtime_files=len(runtime),glyphs=fonts['codepoints'],han=fonts['han'],
                native=sorted(cases),sound=matches)


def companion():
    from eight_planner import OUT, build
    side=HERE/'companion'
    grid=HERE/'tables'
    pictures=HERE/'companion_view'
    results='advanced_rules battle_rules eight_balance eight_forge eight_guides eight_hunts eight_movie '\
            'eight_pace eight_skills eight_tables eight_tower eight_tree frontier matte routes through title'
    for key in results.split():
        verify_log(side/(key+'.log'))
    assert read(side/'materials.json')['counts']==read(H/'materials.json')['counts']
    plan=read(side/'feature.json')
    assert plan==read(HERE/'rehearsal/feature.json')
    assert len(plan['cues'])==780 and plan['ticks']==66587 and plan['full']
    campaign(read(side/'wayfarer.json'),movie=True)
    photos=verify_log(pictures/'eight_guides_render.log')
    for k in 'title8 bag8 sources8 pin8 legend8 continue8'.split():
        assert 'Captured '+k in photos and (pictures/(k+'.png')).stat().st_size>100000
    verify_log(grid/'eight_tables.log')
    assert sha(grid/'planner.json')==sha(side/'planner.json')
    assert OUT==HERE/'planner.html' and OUT.read_bytes()==build().encode('utf8')
    browser=read(HERE/'output/playwright/planner.json')
    assert browser['sha256']==sha(OUT) and browser['file']==OUT.name
    assert not browser['issues'] and browser['tabs']==27 and browser['network_requests']==0
    assert browser['codes']==dict(valid=2245,duet=12,over=499)
    assert browser['duet']=='LT8-2055436-02345689AB7' and browser['links']==5
    return dict(companion_tests=results.split(),planner=browser,recording_cues=len(plan['cues']))


def media():
    index=read(HERE/'screens.json')
    assert index['sha256']==sha(ALBUM) and index['count']==len(SELECTION)+len(BONUS)
    with zipfile.ZipFile(ALBUM) as arc:
        assert not arc.testzip() and len(arc.namelist())==len(index['captures'])
        assert len({r['sha256'] for r in index['captures']})==index['count']
        for i,r in enumerate(index['captures']):
            key,title,group,frame=(SELECTION+BONUS)[i]
            assert r['title']==title and r['slug']==key
            assert hashlib.sha256(arc.read(r['filename'])).hexdigest()==r['sha256']==sha(source(group,frame))
            if i<len(SELECTION):assert r['sha256']==sha(DOCS/(key+'.png'))
    program=(HERE/'showcase.html').read_text('utf8')
    assert '%%' not in program and program.count('class="still"')==len(SELECTION)
    assert 'src="Lantern-Traveler-8.mp4"' in program
    for script_hint in ('[738, 132, 310, 317, 127, 57]', '星辉重铸', '四层星穹深渊'):
        assert script_hint in program
    for slug,*_ in SELECTION:
        assert f'../../docs/screenshots/v8/{slug}.png' in program
    for dest in re.findall(r'(?:src|href)="([^"]+)"',program):
        dest=dest.split('#',1)[0]
        if dest and dest!='acceptance.md':
            assert (HERE/dest).resolve().is_file(),dest
    verify_log(REEL/'record.log')
    capture=read(REEL/'capture.json')
    mix=read(REEL/'mix.json')
    video=read(REEL/'quality.json')
    assert not video['alerts'] and 60<=video['seconds']<=90 and video['sha256']==sha(HERE/video['name'])
    assert not capture['dropped_samples'] and not capture['cue_offsets']
    fidelity=read(REEL/'fidelity.json')
    rows=(REEL/'frames.log').read_text('utf8').splitlines()
    assert fidelity['sha256']==video['sha256'] and fidelity['frames']==video['frames']==len(rows)
    assert all(row.startswith(f'n:{i} ') for i,row in enumerate(rows,1))
    scores=[float(re.search(r'\bAll:([0-9.]+)',row)[1]) for row in rows]
    assert min(scores)==fidelity['minimum']>.95 and sum(scores)/len(scores)==fidelity['mean']>.98
    assert scores.index(min(scores))==fidelity['weakest_frame']
    for key in ['frames.log','fidelity.json','decode.log','capture.json','quality.json']:
        file=REEL/key
        LOGS[file.relative_to(ROOT.parent).as_posix()]=sha(file)
    reference=read(HERE/'rehearsal/feature.json')
    actual=read(REEL/'feature.json')
    assert actual['cues']==reference['cues'] and len(actual['cues'])==780
    assert actual['ticks']==capture['ticks']==reference['ticks']
    assert capture['kept']==sum(b-a for a,b in read(REEL/'intervals.json'))
    assert abs(capture['draws']-capture['reference_frames'])<=2
    assert len(mix['calibration_samples'])>=100 and set(mix['calibration_samples'])=={mix['latency_samples']}
    assert video['frames']==mix['frames'] and mix['median_reconstruction_error']<.025
    dynamic=video['ebur128']
    integrated=float(re.search(r'\bI:\s*([-\d.]+) LUFS',dynamic)[1])
    true_peak=float(re.search(r'Peak:\s*([-\d.]+) dBFS',dynamic)[1])
    assert -22<integrated<-11 and true_peak<0
    spans=read(REEL/'chapters.json')
    assert len(spans)==30 and spans[0]['first']==0
    assert all(l['first']+l['length']==r['first'] for l,r in zip(spans,spans[1:]))
    assert sum(s['length'] for s in spans)==video['frames']
    for s in spans:
        g=scores[s['first']:s['first']+s['length']]
        assert fidelity['by_shot'][s['label']]==dict(mean=sum(g)/len(g),minimum=min(g))
    import eight_chapters as guide
    info=guide.probe(HERE/video['name'],'-show_streams')
    native_marks=guide.inspect(HERE/video['name'],info,spans,video['frames'])
    assert all(video[k]==v for k,v in native_marks.items())
    assert guide.track(spans)==(REEL/'guide.srt').read_text('utf8')
    assert info['chapters']==read(REEL/'streams.json')['chapters']
    assert all(mix[k]>-54 for k in ('music_rms_dbfs','foley_rms_dbfs'))
    campaign(read(REEL/'wayfarer.json'),movie=True)
    browser=read(HERE/'output/playwright/gallery.json')
    assert browser['sha256']==sha(HERE/'showcase.html') and browser['mp4']==video['sha256']
    assert not browser['issues'] and browser['network_requests']==0 and browser['views']==9
    starts=browser['chapter_starts']
    assert len(set(starts))==6 and set(starts)<={r['first']/60 for r in spans}
    assert all(abs(start-float(mark['start_time']))<.0011 for start,mark in zip(starts,info['chapters'],strict=True))
    assert browser['stills']==len(SELECTION) and browser['decoded_frames']>=video['frames']-3
    assert browser['decoded_audio_bytes']>100000 and browser['shot_jumps']==len(spans)
    assert browser['playback']==dict(seen=list(range(6)),moments=list(range(30)),rates=[1])
    assert browser['chapter_codes']==re.findall(r'"code": "(LT8-[A-Z0-9-]+)"',program)
    assert len(browser['chapter_codes'])==6 and browser['chapter_codes'][-1]=='LT8-2055463-02345689AB7'
    return dict(gallery=browser,fidelity=fidelity,recorded_cues=len(actual['cues']),redraws=capture['offscreen_redraws'],integrated=integrated,true_peak=true_peak,retained=capture['kept'],draws=capture['draws'],
                screens={k:index[k] for k in ['archive','count','sha256']},movie=video,
                music=mix,chapters=len(read(REEL/'chapters.json')))


def permanent_assets():
    # Verify the pixel output against the original v7 sprites, including the
    # breathing mask. The hand-authored action sheet is never re-saved.
    actors=verify_log(HERE/'art_readonly/actions.log')
    assert actors.count("'screen': 0")==4 and actors.rstrip().endswith('STAG MATTE PASS')
    for pose in ['attack','cast','roar','break']:
        assert re.search(rf'(?m)^{pose} anchor 448\.(?:25|5) 569 ',actors)
    same=subprocess.check_output(['git','diff','--name-only','723d397da564232e9d54a4dd63ad5d715f0be9b7',
        '--','assets/characters/hero','assets/characters/boss','assets/raw'],cwd=ROOT,creationflags=qa.NO_WINDOW)
    assert not same
    data=read(HERE/'art/verified.json')
    assert len(data['files'])==26 and data['library']==sha(ROOT/'blender/eight.blend')
    assert sum(data['counts'].values())==26
    for k,v in data['files'].items():assert sha(ROOT/k)==v
    for p in sorted((HERE/'art').glob('*.log')):
        verify_log(p,p.name=='library.log')
    cfg=read(W/'runtime.json')
    assert len(cfg)==1848 and cfg==read(W/'normalized/runtime.json')
    first=read(W/'initial_import/runtime.json')
    changes=read(W/'normalized/comparison.json')
    assert changes['equal'] and read(W/'built.json')==changes['normalized']==read(W/'normalized/built.json')
    assert changes['baseline']==read(W/'initial_import/built.json')
    assert changes['baseline']['sha256']==changes['normalized']['sha256']
    assert set(cfg)==set(first) and {k for k,v in cfg.items() if v!=first[k]}==set(changes['input'])
    assert len(changes['input'])==4
    for k in changes['input']:
        assert k.endswith('.png.import')
        assert first[k]==hashlib.sha256((ROOT/k).read_bytes()+b'\r\n').hexdigest()
    for name in ('scan','reimport','export'):
        verify_log(W/'normalized'/(name+'.log'),False)
    checkout=HERE/'fresh_clone'
    verify_log(checkout/'launcher.log',False)
    smoke=verify_log(checkout/'smoke.log')
    assert 'ForestRPG smoke PASS' in smoke and 'PACING PASS' in smoke
    rows=(checkout/'after_launch.txt').read_text('utf8').splitlines()
    assert len(rows)==1 and rows[0].startswith('## feat/stage-8')
    return dict(assets=data,changed=changes,smoke_revision=(checkout/'revision.txt').read_text('ascii').strip())


def independent_checks(H,M):
    for name in ('eight_pace','eight_arrivals'):
        a=(H/(name+'.log')).read_text('utf8').splitlines()
        b=(M/name/'run.log').read_text('utf8').splitlines()
        assert a==b, name
        if name=='eight_pace':
            assert sum(row.startswith('PATROL ') for row in a)==12
            assert 'TREES valid 2245 over budget 499 dual skills 12 previews 22450' in a
            assert 'LADDER [1, 1, 220, 60, 34, 58, 77, 26]' in a
            assert 'LADDER [20, 5, 738, 132, 105, 239, 317, 12]' in a
            assert 'DISCOVER 1960 RACES 630 ALBUM 448 RANK 13' in a
            assert 'FARM false [6, 15, 26, 43]' in a and 'FARM true [6, 13, 23, 37]' in a
        else:
            assert 'Relocated 24 obstructed camps' in a
            assert sum(row.startswith('CAMP 1 ') for row in a)==10
            assert sum(row.startswith('CAMP 2 ') for row in a)==14
            assert all(abs(float(row.split(' moved ')[1])-.96)<.001 for row in a if row.startswith('CAMP '))


def farming():
    sources={
        'regular':(HERE/'grind_release',M/'eight_grind'),
        'merchant':(HERE/'grind_merchant',HERE/'grind_views'),
    }
    summaries={}
    for tag,(plain,second) in sources.items():
        rich=tag=='merchant'
        proof='grind_'+tag+'.json'
        rows=read(plain/proof)
        assert verify_log(plain/'eight_grind.log').count('GRIND PASS')==1
        assert verify_log(second/('eight_grind_render.log' if rich else 'run.log')).count('GRIND PASS')==1
        assert rows==read(second/proof),tag
        assert rows['passed'] and rows['merchant']==rich
        count=37 if rich else 43
        ranks=[6,13,23,37] if rich else [6,15,26,43]
        assert len(rows['levels'])==19 and [rows['levels'][i-2] for i in (5,10,15,20)]==ranks
        h=rows['profile']
        purse=rows['ledger']
        assert rows['gates']==2*count+12 and rows['recalls']==count-7
        assert h['wins']==count==purse['drops']==len(rows['wins'])==sum(purse['foes'].values())
        assert h['receipts']==[] and not h['sentinels'] and not h['seams'] and not h['ascents']
        assert h['xp']==7391 and (13 in h['nodes'])==rich and h['forge']==dict(worn=[4,4],made=[4,4])
        assert not purse['gear'] and not purse['meals'] and not purse['album'] and purse['level']==1
        assert rows['regions']==dict(Main=2,ForestTrail=4,Windward=3,Harbor=4 if rich else 6,
                                       Tidevault=5,Ridge=19 if rich else 23)
        xp=0
        wallet=42
        loot=Counter()
        turns=0
        for j,row in enumerate(rows['wins'],1):
            zone,foe=row['id'].split('_')
            amount=84 if zone in ['Main','ForestTrail'] else 138 if zone in ['Windward','Harbor'] else 205
            coins={'acorn':25,'bee':29,'fox':40,'crab':34}[foe]
            if rich and j>3:
                amount=(amount*6+2)//5
                coins=(coins*5+2)//4
            assert row['xp']==min(amount,7391-xp)
            xp+=row['xp']
            wallet+=coins
            loot.update(row['drops'])
            assert row['turn']==len(row['commands']) and 1<=row['turn']<=4
            turns+=row['turn']
        assert xp==7391 and turns==len(rows['inputs']) and rows['loot']==dict(loot)
        loot.subtract(dict(shell=4,honey=3,core=1,iron=12,carapace=5,bell=5,fur=5))
        assert min(loot.values())>=0 and dict(+loot)==h['stock']
        assert rows['payments']==405 and wallet-405==purse['coins']==(1273 if rich else 1188)
        assert rows['forged']==[[slot,tier] for tier in (2,3,4) for slot in (0,1)]
        summaries[tag]=dict(wins=count,recalls=rows['recalls'],turns=turns,levels=ranks,
                            funds=purse['coins'],frames=rows['ticks'],regions=rows['regions'])
    return summaries


def check_manifest(folder, pkg):
    rows=(folder/'SHA256SUMS.txt').read_text('utf8').splitlines()
    refs={n:h for h,n in (line.split('  ',1) for line in rows)}
    assert len(rows)==len(refs)==len(pkg['unpacked'])+1
    assert refs=={pkg['zip']:pkg['zip_sha'],**{pack.PACKAGE+'/'+n:h for n,h in pkg['unpacked'].items()}}
    assert all((folder/n).resolve().is_relative_to(folder) and sha(folder/n)==h for n,h in refs.items())
    assert {f.relative_to(folder).as_posix() for f in folder.rglob('*') if f.is_file()}==set(refs)|{'SHA256SUMS.txt'}


def clean_source(folder):
    verify_log(folder/'launcher.log',False)
    smoke=verify_log(folder/'smoke.log').splitlines()
    assert len(smoke)==25 and smoke[-2:] == ['RECEIPTS PASS','ForestRPG smoke PASS']
    assert (folder/'fsck.log').read_text('utf8').strip()==''
    status=(folder/'after_launch.txt').read_text('utf8').splitlines()
    assert len(status)==1 and status[0].startswith('## feat/stage-8')
    return (folder/'revision.txt').read_text('ascii').strip()


def deliveries():
    # Preserve the existing release and its evidence. Only nine scripts are
    # different. Require an independent digest for both versions of each.
    original=read(W/'runtime.json')
    now={p.relative_to(ROOT).as_posix():sha(p) for p in pack.files()}
    assert set(original)==set(now)
    edits=sorted(n for n,h in original.items() if h!=now[n])
    assert len(edits)==9 and all(n.startswith('scripts/') and n.endswith('.gd') for n in edits)
    for path in edits:
        datum=subprocess.check_output(['git','show',INITIAL+':'+path],cwd=ROOT,creationflags=qa.NO_WINDOW)
        assert original[path]==hashlib.sha256(datum).hexdigest()
    prior=windows(W,pack.WORK,pack.DEST/'candidates/initial/release',original)
    trial=windows(FINAL,CANDIDATE/'work',CANDIDATE/'release',now)
    assert prior['release']==read(HERE/'pre_settlement.json')['release']
    assert prior['release']['sha256']!=trial['release']['sha256']
    assert prior['native']==trial['native']
    font=read(FINAL/'fonts.json')
    assert (font['codepoints'],font['han'])==(1248,1132)
    assert set(font['required'])>=set(read(W/'fonts.json')['required'])
    twin=qa.WORK/'ForestRPG-Win64-8/candidates/twin'
    from eight_exports import compare
    for name in ['runtime.json','fonts.json','provenance.json']:
        assert sha(FINAL/name)==sha(twin/'evidence'/name),name
    # Fresh caches can choose different node_ids even with identical input.
    # Compare all PE and PCK content. Require byte-exact re-exports from
    # *both* caches, and identical input manifests for the independent clone.
    evidence=HERE/'source_purse'
    summary=verify_log(evidence/'matching.log',False)
    for home in (CANDIDATE,twin):
        root=home/'evidence'
        for name in ('scan','reimport','export','export_repeat'):verify_log(root/(name+'.log'),False)
        built=read(root/'built.json')
        assert built['runtime']==sha(root/'runtime.json')
        assert built['sha256']==sha(home/'work/build'/pack.GAME)==sha(home/'work/verification'/pack.GAME)
        assert built['sha256'] in summary
        assert built['bytes']==(home/'work/build'/pack.GAME).stat().st_size
        repeated=read(root/'repeat_export.json')
        assert repeated['exes']==[built['sha256']]*2 and repeated['identical']==1855 and repeated['scenes']==0
    binary=compare(CANDIDATE/'work/build'/pack.GAME,twin/'work/build'/pack.GAME)
    assert binary==read(evidence/'assets.json')
    assert (binary['delta'],binary['resources'],binary['identical'],binary['scenes'],binary['node_ids'])==(64,1855,1717,138,355)
    assert binary['by_type']['.gdc']==72 and binary['by_type']['.ctex']==624
    assert binary['exes'][0]==trial['release']['sha256']
    rev=clean_source(HERE/'source_purse')
    assert not subprocess.check_output(['git','diff','--name-only',rev,'--','scripts','assets','scenes','project.godot','main.tscn'],cwd=ROOT,creationflags=qa.NO_WINDOW)
    return dict(pre_settlement=prior,changed_scripts=edits,reproduction_commit=rev,binary=binary,**trial)


def receipts(reference,mat):
    # Never substitute a pre-patch run for the final source, renderer or EXE.
    views=HERE/'purse_view'
    adventure=HERE/'purse_trek'
    grid=read(HERE/'rehearsal/feature.json')
    assert len(grid['cues'])==780
    verify_log(PRIMARY/'import.log',False)
    for key in qa.FULL:
        verify_log(PRIMARY/(key+'.log'))
        verify_log(MOUNT/key/'run.log')
    render_counts={}
    for key in [*VIEWS,'eight_receipts']:
        directory=MOUNT/(key+'_render')
        lines=verify_log(directory/'run.log')
        frames={p.stem for p in directory.glob('*.png')}
        expected=set(re.findall(r'(?m)^Captured (\S+)',lines))
        assert len(frames)>0 and frames==expected,(key,frames^expected)
        render_counts[key]=len(frames)
    assert sum(render_counts.values())==135
    assert len(list((MOUNT/'eight_arrivals_render').glob('arrival_*.png')))==14
    for folder in [PRIMARY/'materials.json',MOUNT/'matte/materials.json']:
        assert read(folder)['counts']==mat
    for face in ['sans','serif']:
        assert f'FONT {face} 1248 missing 0' in (MOUNT/'matte/run.log').read_text('utf8')
    assert 'MIGRATE 2234 EXP / 11 level / 10 points' in (PRIMARY/'eight_growth.log').read_text('utf8')
    assert 'Checks 5436 seals 2124' in (PRIMARY/'eight_balance.log').read_text('utf8')
    for key in ['eight_grind','eight_tables','eight_movie']:verify_log(PRIMARY/(key+'.log'))
    assert sha(PRIMARY/'planner.json')==sha(HERE/'tables/planner.json')
    assert grid==read(PRIMARY/'feature.json')
    assert sha(PRIMARY/'fixed_60/eight_journey.log')==sha(PRIMARY/'eight_journey.log')
    campaign(read(PRIMARY/'wayfarer.json'),movie=True)
    walk=verify_log(adventure/'eight_journey_render.log')
    captured=re.findall(r'(?m)^Captured (\S+)',walk)
    assert len(captured)==len(set(captured))==136
    assert {x.stem for x in adventure.glob('*.png')}==set(captured)
    for story in [PRIMARY/'fixed_60',MOUNT/'eight_journey',adventure]:
        assert campaign(read(story/'wayfarer.json'))==reference,story
    verify_log(MOUNT/'eight_grind/run.log')
    assert read(PRIMARY/'grind_regular.json')==read(MOUNT/'eight_grind/grind_regular.json')==read(HERE/'grind_release/grind_regular.json')
    verify_log(HERE/'purse_merchant/eight_grind.log')
    assert read(HERE/'purse_merchant/grind_merchant.json')==read(HERE/'grind_merchant/grind_merchant.json')
    verify_log(views/'eight_growth_render.log')
    for log in [views/'eight_receipts.log',views/'eight_receipts_render.log',PRIMARY/'eight_receipts.log',
                MOUNT/'eight_receipts/run.log',MOUNT/'eight_receipts_render/run.log']:
        text=verify_log(log)
        for message in ('Wallet combinations 900','Clock reward deferred, current level 18 25  /  743',
                        '林币 +194    星辉 +12','林币 +113    星辉 +4','RECEIPTS PASS'):
            assert message in text,(log,message)
    for folder in [views,MOUNT/'eight_receipts_render']:
        for name in ['chime','chime_again','pouch','last_slot','one_iron','stock_full']:
            assert (folder/(name+'.png')).stat().st_size>=100000
    return dict(wallet=dict(grid=900,wins=28,first=194,replay=113,deferred=151,lv=18,value=25,next=743),
                journey_screens=len(captured),latest_inputs=len(grid['cues']),render_counts=render_counts)


def game():
    raw=qa.protect()
    reproduction=permanent_assets()
    independent_checks(H,M)
    independent_checks(PRIMARY,MOUNT)
    art={k for k in raw if k.lower().endswith('.jpg')}
    assert len(art)==6 and set(raw)-art=={'assets/raw/.gdignore'}
    textures=qa.scan()
    assert textures==624
    for key in EARLY:
        verify_log(H/(key+'.log'))
        verify_log(M/key/'run.log')
    replay=HERE/'repeat_gate'
    grind=HERE/'grind_release'
    for key in EARLY:verify_log(grind/(key+'.log'))
    assert read(grind/'materials.json')['counts']==read(H/'materials.json')['counts']
    verify_log(replay/'import.log',False)
    for key in [*EARLY,'eight_tables']:
        verify_log(replay/(key+'.log'))
    assert sha(replay/'planner.json')==sha(HERE/'tables/planner.json')
    assert read(replay/'materials.json')['counts']==read(H/'materials.json')['counts']
    for key in VIEWS:verify_log(M/(key+'_render')/'run.log')
    assert len(list((M/'eight_arrivals_render').glob('arrival_*.png')))==14
    assert len(EARLY)==40 and len(qa.FULL)==len(set(qa.FULL))==41
    for p in [HERE/'m6_render/eight_journey_render.log',HERE/'bank/eight_bank_render.log',
              HERE/'rehearsal/eight_movie.log',HERE/'m6_pages/eight_guides_render.log']:
        verify_log(p)
    for p in [H/'import.log',W/'scan.log',W/'reimport.log',W/'export.log']:
        verify_log(p,False)
    traces=[campaign(read(p/'wayfarer.json')) for p in [H,HERE/'m6_render',M/'eight_journey']]
    assert traces[0]==traces[1]==traces[2],'Different data after accounting for loot rolls'
    t=traces[0]
    assert t==campaign(read(replay/'wayfarer.json'))==campaign(read(grind/'wayfarer.json'))
    metrics=read(H/'materials.json')['counts']
    assert metrics['issues']==0 and metrics==read(M/'matte/materials.json')['counts']
    for face in ['sans','serif']:
        assert re.search(rf'FONT {face} [0-9]+ missing 0\b',(M/'matte/run.log').read_text('utf8'))
    assert 'MIGRATE 2234 EXP / 11 level / 10 points' in (H/'eight_growth.log').read_text('utf8')
    assert 'Checks 5436 seals 2124' in (H/'eight_balance.log').read_text('utf8')
    summary={k:t[k] for k in ['ticks','distance_m','gates','visits','laps','sites','jumps','misses','title','percent','forged','payments']}
    summary.update(fights=len(t['legacy'])+len(t['new'])+4,splits=t['profile']['best_tower'],sheet=t['milestones'][-1]['sheet'])
    return dict(farming=farming(),reproduction=reproduction,tests=qa.FULL,pack_render=VIEWS+['eight_receipts'],
                source=raw,lossless=textures,matte=metrics,route=summary,**companion(),**receipts(t,metrics),
                initial_rate=performance(HERE/'framerate'),**performance_archive(),**deliveries())


def startup_series():
    from PIL import Image
    import numpy as np
    # Keep the initial failure observable. It occurred before "loaded",
    # therefore the earlier partial native batch is never counted as a pass.
    failed=FINAL/'native/1227_004859/hard'
    trace=read(failed/'actions.json')
    assert [r[1] for r in trace]==['start','window','close'] and trace[-1][2]==0xC0000374
    partial=read(failed.parent/'cases.json')
    assert set(partial['passed'])==set('old5h old6 backup6 old7 backup7'.split())
    assert partial['exe']==read(FINAL/'package.json')['sha256']
    assert not (failed.parent/'result.json').exists()
    # Check each independent startup all the way through process shutdown.
    runs=sorted((FINAL/'startup').glob('*/result.json'))
    assert runs
    result=read(runs[-1])
    root=runs[-1].parent
    rows=read(root/'attempts.json')
    assert result['exe']==partial['exe'] and result['ok']
    assert result['save']==sha(CANDIDATE/'work/mounted/seven_trek'/pack.PROFILE/'trek7_return.cfg')
    rounds=result['rounds']
    assert len(rows)==len({r['name'] for r in rows})==4*rounds==result['launches'] and rounds>=8
    assert Counter((r['repeat'],r['immediate']) for r in rows)=={
        (a,b):rounds for a in [False,True] for b in [False,True]}
    seed={}
    for probe in rows:
        directory=root/probe['name']
        assert probe['ok'] and sha(directory/'logotype.png')==probe['region']
        for log in directory.glob('*.log'):verify_log(log,False)
        marks=read(directory/'actions.json')
        assert marks[0][1:3]==['start',probe['pid']]
        assert [r[1] for r in marks].count('loaded')==1 and marks[-1][1:]==['close',0]
        entry=next(r for r in marks if r[1]=='loaded')
        assert entry[2:]==[pack.TITLE,[1280,720]]
        if probe['repeat']:
            assert marks[0][-1][-2:]==['--','--bundled-fonts']
        else:
            assert not marks[0][-1]
        with Image.open(directory/'logotype.png') as image:
            assert image.size==(300,103)
            picture=np.asarray(image.convert('RGB'),dtype=np.int16)
        target=seed.setdefault(probe['repeat'],picture)
        assert round(float(np.abs(picture-target).mean()),3)==probe['title_error']<8
        assert picture.std()>25.
    # Replay all 14 scenarios in one batch, preserving the order of the
    # five historical saves immediately followed by Challenge and Boss Rush.
    series=['fresh','old5h','old6','backup6','old7','backup7','hard','relay',
            'Harbor','Ridge','Summit','growth','ascent','fourfold']
    clean_runs=[f for f in sorted((FINAL/'native').glob('*/result.json'))
                if read(f)['cases']==series and read(f)['ok'] and read(f)['exe']==result['exe']]
    assert clean_runs
    whole=clean_runs[-1]
    records=[read(d) for d in whole.parent.glob('*/actions.json')]
    assert len(records)>=len(series) and all(v[-1][1:]==['close',0] for v in records)
    assert read(whole.parent/'cases.json')['passed']==series
    assert len({v[0][2] for v in records})==len(records)==19
    # Only one PNG was made via the in-game photo button. It must be an exact
    # copy of the original in this test's private profile, not a window capture.
    captures={}
    for f in sorted(whole.parent.glob('*/actions.json')):
        calls=read(f)
        assert calls[0][1]=='start' and sum(row[1]=='loaded' for row in calls)==1
        expected={row[2] for row in calls if row[1]=='capture'}
        if f.parent.name=='fresh':
            root=CANDIDATE/'work/native_profiles'/whole.parent.name/'fresh'/pack.PROFILE/'views'
            shots=list(root.glob('*.png'))
            assert len(shots)==1 and sha(shots[0])==sha(f.parent/'landscape.png')
            expected.add('landscape')
        assert expected and {p.stem for p in f.parent.glob('*.png')}==expected
        for stem in sorted(expected):
            picture=f.parent/(stem+'.png')
            with Image.open(picture) as screen:
                assert screen.size==(1280,720)
                screen.verify()
            captures[f.parent.name+'/'+picture.name]=sha(picture)
    assert len(captures)==122
    return dict(series=whole.relative_to(ROOT.parent).as_posix(),processes=len(records),captures=captures,
                results=runs[-1].relative_to(ROOT.parent).as_posix(),runs=len(rows),rounds=rounds,
                first_exit=hex(trace[-1][2]),first_record=(failed/'actions.json').relative_to(ROOT.parent).as_posix(),
                first_failure_s=trace[-1][0],slowest=max(r['visible'] for r in rows))


def attempted_performance(folder):
    # Keep the actual slow samples visible. They do not count as passes or
    # contribute to a passing mean, even when only one scene missed the target.
    import csv
    root=HERE/folder
    log=root/'eight_perf_render.log'
    raw=log.read_text('utf8')
    data=read(root/'performance.json')
    assert len(data['rows'])==52 and data['duration']==4 and data['warmup']==96
    assert data['renderer']=='forward_plus' and data['version'].startswith('4.7.2')
    assert len({(r['site'],r['quality']) for r in data['rows']})==52
    digest=dict(log=sha(log),table=sha(root/'performance.json'))
    faults=[row for row in data['rows'] if row['fps']<50 or row['p95']>26 or row['over50']>2]
    assert 'REAL TIME FAILED' in raw and faults
    assert all(f"smooth frame pacing {r['site']} {r['quality']}" in raw for r in faults)
    assert len(faults)==len(re.findall(r'(?m)^ERROR: ',raw))
    assert not re.search(r'WARNING:|SCRIPT ERROR|FATAL:|leaked at exit',raw)
    clock=root/'load.csv'
    series=[]
    if clock.is_file():
        digest['clock']=sha(clock)
        with clock.open(encoding='utf8',newline='') as f:
            series=[{k:float(v) for k,v in x.items() if v} for x in csv.DictReader(f)]
        assert len(series)>160
    by_site={}
    for q in (2,1):
        points=[r for r in data['rows'] if r['quality']==q]
        by_site[str(q)]=dict(mean=round(statistics.mean(r['fps'] for r in points),2),
            minimum=min(r['fps'] for r in points),worst_p95=max(r['p95'] for r in points),
            over50=sum(r['over50'] for r in points))
    poor=min(faults,key=lambda r:r['fps'])
    observed=[]
    if series:
        moment=(root/f"bench_{poor['site']}{poor['quality']}.png").stat().st_mtime
        # The image is saved a few frames after measurement. This is only a
        # rough time alignment for diagnosis, never a filter on individual FPS.
        observed=[p for p in series if moment-4.6<=p['unix']<=moment]
        assert len(observed)>=2
    return dict(folder=folder,hashes=digest,summary=by_site,samples=len(series),
        nearby=observed,lowest=poor,exceptions=faults)


def performance_archive():
    # Only complete 52-position results can be counted. Preserve all attempts
    # from the shipping candidate as well as the two earlier comparisons.
    failures=[attempted_performance(name) for name in OUTLIERS]
    present={p.parent.name for p in HERE.glob('purse_*/performance.json')}
    assert present=={*OUTLIERS,*CLOCKS}
    passes={name:performance(HERE/name) for name in CLOCKS}
    assert passes
    assert len({v['device'] for v in passes.values()})==1
    assert passes['purse_raw']['vsync']==0 and passes['purse_sync']['vsync']==1
    for label,score in passes.items():
        assert 'SUITE PASS '+label in verify_log(HERE/label/'session.log')
        score['counters']=machine_load(label)
    return dict(performance_runs=passes,diagnostics=failures,**passes[CLOCKS[-1]])


def machine_load(label):
    """Read aggregate Windows engine counters. No FPS sample is discarded."""
    import csv
    probe=HERE/label/'load.csv'
    with probe.open(encoding='utf8',newline='') as src:
        sample=list(csv.DictReader(src))
    active=[float(x['other']) for x in sample if float(x['game'])>0]
    assert active and all(p['unix']<q['unix'] for p,q in zip(sample,sample[1:]))
    return dict(sha256=sha(probe),duration=round(float(sample[-1]['unix'])-float(sample[0]['unix']),2),
                count=len(sample),active=len(active),median_other=round(statistics.median(active),2),max_other=max(active))


def desktop_probes():
    import frames_eight as clock
    rows=[]
    exe=read(FINAL/'built.json')['sha256']
    for subpath in sorted((FINAL/'pilot').glob('*/samples.json')):
        probe=read(subpath)
        assert probe['exe']==exe and len(probe['rows'])==1
        hit=probe['rows'][0]
        assert hit['site']=='town' and hit['quality']==2
        path=subpath.parent/'town_2'
        for log in path.glob('*.log'):verify_log(log,False)
        assert read(path/'actions.json')[-1][1:]==['close',0]
        seconds=clock.samples(path)
        assert hit['fps']==seconds[-6:] and min(seconds[-6:])>=50
        assert hit['mean']==round(statistics.mean(hit['fps']),2)
        rows.append(dict(label=subpath.parent.name,fps=hit['mean']))
    observed=machine_load('purse_pilot_underload')
    assert rows==[{'label':'1227_011805','fps':109.67},{'label':'1227_014201','fps':121}]
    assert 'WINDOWED PASS 1227_014201' in verify_log(HERE/'purse_pilot_underload/session.log')
    return dict(measurements=rows,load=observed)


def retail():
    import frames_eight as clock
    winners=[]
    for source in sorted((FINAL/'performance').glob('*/samples.json')):
        record=read(source)
        if len(record['rows'])==10:
            winners.append((source,record))
    assert winners
    path,d=winners[-1]
    assert d['exe']==read(FINAL/'built.json')['sha256']
    locations=['town','Harbor','Ridge','owl','vault']
    profile=CANDIDATE/'work/mounted'
    assert d['sources']=={
        'Harbor':sha(profile/'seven_trek'/pack.PROFILE/'trek7_Harbor.cfg'),
        'Ridge':sha(profile/'seven_trek'/pack.PROFILE/'trek7_Ridge.cfg'),
        'owl':sha(profile/'seven_trek'/pack.PROFILE/'trek7_Summit.cfg'),
        'vault':sha(profile/'eight_journey'/pack.PROFILE/'route8_ascended.cfg')}
    assert {(row['site'],row['quality']) for row in d['rows']}=={(k,q) for k in locations for q in [2,1]}
    overall={}
    for row in d['rows']:
        name=row['site']+'_'+str(row['quality'])
        directory=path.parent/name
        for log in directory.glob('*.log'):
            verify_log(log,False)
        vals=clock.samples(directory)
        assert row['count']==len(vals)>=10
        assert row['fps']==vals[-6:] and row['mean']==round(statistics.mean(vals[-6:]),2)
        assert min(row['fps'])==row['minimum']>=50 and 9.25<=row['end']-row['start']<10
        actions=read(directory/'actions.json')
        assert actions[-1][1:]==['close',0]
        assert actions[0][1]=='start' and actions[0][-1][-2:]==['--print-fps','--disable-vsync']
        assert all(s not in actions[0][-1] for s in ['--fixed-fps','--max-fps','--write-movie'])
        assert any(k[1]=='loaded' and k[3]==[1280,720] for k in actions)
        assert not [s for s in actions if s[1]=='capture' and s[0]>row['start']]
        assert (directory/'warm.png').stat().st_size>100000
        profile=CANDIDATE/'work/native_profiles'/('clock_'+path.parent.name)/name/pack.PROFILE
        assert f"quality={row['quality']}" in (profile/'lantern_options.cfg').read_text('utf8')
    for q in (2,1):
        points=[r for r in d['rows'] if r['quality']==q]
        fps=[n for k in points for n in k['fps']]
        assert len(fps)==30
        overall[str(q)]=dict(mean=round(statistics.mean(fps),2),minimum=min(fps),maximum=max(fps),
                             sites={p['site']:p['mean'] for p in points})
    assert 'WINDOWED PASS '+path.parent.name in verify_log(HERE/'purse_exe/session.log')
    return dict(directory=path.relative_to(ROOT.parent).as_posix(),samples=overall,rows=d['rows'],
                counters=machine_load('purse_exe'))


def retained_records():
    data=read(HERE/'pre_settlement.json')
    old=data['log_hashes']
    assert len(old)==259
    for path,h in old.items():
        f=ROOT.parent/path
        assert sha(f)==h and LOGS[path]==h,path
    clean=read(REEL/'cleanup.json')
    assert clean['removed']==28 and clean['payload']==12927808565 and clean['measured']==27
    clips=[]
    for f in sorted((FINAL/'native').glob('*/fourfold/pid.json')):
        hand=read(f)
        if 'intermediate_size' not in hand:
            continue
        track=f.with_suffix('.flac')
        stem=f.parents[1].name
        source=CANDIDATE/'work/native_profiles'/stem/'fourfold/fourfold.avi'
        assert not source.exists() and sha(track)==hand['audio'] and (f.parent/'events.json').is_file()
        clips.append(dict(stamp=stem,bytes=hand['intermediate_size'],proof=f.relative_to(ROOT.parent).as_posix()))
    assert clips
    tally=dict(files=clean['removed']+len(clips),payload=clean['payload']+sum(x['bytes'] for x in clips),
               initial=clean,additional=clips)
    return dict(original_logs=len(old),cleanup=tally)


def validate():
    LOGS.clear()
    all_runs=dict(**game(),**media(),startup=startup_series(),pilots=desktop_probes(),retail=retail())
    all_runs.update(**retained_records(),log_hashes=LOGS.copy())
    return all_runs


def report(d):
    check_manifest(pack.DELIVERY,d['release'])
    assert sha(pack.DELIVERY/'SHA256SUMS.txt')==sha(CANDIDATE/'release/SHA256SUMS.txt')
    rows=[]
    for q,tag in [('2','高'),('1','标准')]:
        r=d['samples'][q]
        rows.append(f"| {tag} | {r['frames']:,} | {r['mean']:.2f} | {r['minimum']:.2f} – {r['maximum']:.2f} | "
                    f"{r['slowest']} | {r['worst_p95']:.3f} | {r['longest_ms']:.3f} | {r['over_50ms']} |")
    timing_notes=[]
    for sample in d['diagnostics']:
        low=sample['lowest']
        grade='高' if low['quality']==2 else '标准'
        path=sample['folder']
        comment=''
        if sample['nearby']:
            other=[r['other'] for r in sample['nearby']]
            comment=f" 取图前约四秒的[系统计数器]({path}/load.csv)中，同一繁忙 GPU 引擎上其他进程合计约占 {min(other):.1f}%～{max(other):.1f}%。"
        timing_notes.append(f"* [{path}]({path}/performance.json) 有 {len(sample['exceptions'])} / 52 个样本未达标。最低为 {low['site']}，{grade}画质 {low['fps']:.2f} FPS，P95 为 {low['p95']:.3f} 毫秒。[原始日志]({path}/eight_perf_render.log)。"+comment)
    measured=CLOCKS[-1]
    extra=[]
    for name,rate in d['performance_runs'].items():
        pairs=rate['samples']
        option='默认垂直同步' if rate['vsync'] else '关闭垂直同步'
        extra.append(f"[{option}]({name}/performance.json) 精细 {pairs['2']['mean']:.2f}、标准 {pairs['1']['mean']:.2f} FPS")
    retail_rows=[]
    for tier,caption in [('2','高'),('1','标准')]:
        whole=d['retail']['samples'][tier]
        fields=[caption,*[format(whole['sites'][s],'.2f') for s in ['town','Harbor','Ridge','owl','vault']],
                format(whole['mean'],'.2f'),str(whole['minimum'])]
        retail_rows.append('| '+' | '.join(fields)+' |')
    t=d['route']
    z=d['release']
    v=d['movie']
    s=d['screens']
    mat=d['matte']
    body=f"""# 提灯旅人 · 星穹与炉火　8.0 本机验收

[玩家指南](../../PLAY.md)　·　[成长手册](../../docs/05_growth.md)　·　[配装试算](planner.html)　·　[离线展映](showcase.html)　·　[短片]({v['name']})　·　[实机原图集]({s['archive']})　·　[Windows x64](../../../ForestRPG-Win64-8/release/{z['zip']})

## 从新档到星穹守灯人

[源码回归](purse_src/fixed_60/wayfarer.json)、[Vulkan 实机](purse_trek/wayfarer.json)、[从解压版加载内嵌资源](../../../ForestRPG-Win64-8/candidates/purse/evidence/mounted/eight_journey/wayfarer.json) 三次均从标题空档出发。[Vulkan 全程截图](purse_trek/)共 {d['journey_screens']} 张。通过键鼠操作推进，没有注入物品、等级、地点或完成标志。三条路线逐项核对，执行时长单独统计，「寻宝」的随机额外掉落先逐场对账。

* 全程 {t['ticks']:,} 个固定步，路径记录 {t['distance_m']:,.1f} 米。{t['gates']} 次进场含标题与战斗。六地四室、60 处发现、134 跳无失误、六条赛道、24 次钓获、十种图鉴、归帆灯会、三位首领。
* 21 场战斗。镇西首战后 Lv.2，靠镇内探索升至 Lv.6。六区探索结束 Lv.18，湖畔精英后 Lv.20。洗点后点出星陨连击和极光星爆。锻造八次共花 735 林币，最终装备两件传说、余烬戒指、琥珀护符与四级提灯。
* 四层深渊分别用 3、3、4、7 回合。返回标题继续旅程，保留 17 回合纪录和称号。[八种构筑与策略](purse_src/eight_balance.log) 各测 36 次。[河岸专项](bank/eight_bank_render.log) 另测空中存档保护、落水提示、原地救援及重回工坊。
* [旧档迁移](purse_src/eight_growth.log) 验证补发与幂等性。独立版用以往验收的 5H、6、7 存档及 6、7 备份实测。7 版样本共计 5,473 EXP、Lv.17、16 点天赋，主档和备份结果相同。

## 养成节奏与攻略

[发育对照](purse_src/eight_pace.log)与[配置手册](../../docs/05_growth.md)列出分级测量和七回合顶层路线。对同一只有盾的普通鹿神，单发圣辉祷言从 77 提升到 317，第一击所受伤害从 26 降为 12。终点是满级、双传说、双系天赋。不带饰品、提灯额外加成、增压或料理。六地的 12 条巡逻路线按各区建议等级下限、初始装备、每回合增压 1 次打弱点，均在 2～5 回合获胜。

* 只打普通巡游兽，在 Lv.5、10 更换地区。未点行商需 43 胜，Lv.3 点出行商后需 37 胜。60 处发现、六场风铃首通、十种风物首钓的基础经验合计 3,038，够到 Lv.13。
* 三系共 2,744 种分支组合，2,245 种在满级预算内。逐份写入、重读角色快照，核对技能与 22,450 次试穿。同样的毕业装只增压普攻，深渊 36 次均未全通。双修按星印和技能预估出招，36 次全部通过。
* [旧档落点](purse_src/eight_arrivals.log)覆盖 10 处格式一和 14 处格式二的新增障碍。均移到原记录约 0.96 米内的地面，实测起跳、走动及重新存档。[14 张包内实机图](../../../ForestRPG-Win64-8/candidates/purse/evidence/mounted/eight_arrivals_render/)保留现场。

### 只靠巡游兽练到满级

[常规路线](purse_src/grind_regular.json)和[行商路线](purse_merchant/grind_merchant.json)均按键走遍六区。初始提灯、无饰品，探索领取记录、矿点记录和精英战绩均为空。引怪铃分别用了 36 和 30 次，全部战斗共用 85 和 73 回合。各自花 405 林币锻出两件 IV 阶，分别余 1,188 和 1,273 林币。独立重算逐场 EXP、林币、库存和六笔锻造支出。常规路线与[包内资源](../../../ForestRPG-Win64-8/candidates/purse/evidence/mounted/eight_grind/grind_regular.json)一致，行商路线与[图形实机](grind_views/grind_merchant.json)一致。

### 离线配装试算

在[试算手册](planner.html)中载入 `{d['gallery']['chapter_codes'][-1]}`，可以看到实走连战时的角色。手册独立运行，不读写游戏存档。表格由 Godot 直接算出，[4,000 行属性、3,200 行伤害](companion/eight_tables.log)经过 7,518 次攻击对照。补充回归共 {len(d['companion_tests'])} 组，覆盖完整的录像路线，[两次预演](companion/feature.json)全部 {d['recording_cues']} 个时点吻合。[浏览器实测](output/playwright/planner.json)九种窗口宽度、三页签、2,245 种合法加点的方案码往返与 499 种超支拦截。

## 战后结算与容量边界

[在解压版激活行商](../../../ForestRPG-Win64-8/candidates/purse/evidence/mounted/eight_receipts_render/run.log)，敲钟后立即交战。霜冠古鸮首胜获得 194 林币、12 星辉、722 EXP，升到 Lv.18。返场左上角仍是 25 / 743，战前那次探索获得的 151 EXP 单独列明。再战领到 113 林币与 4 星辉。独立核对 900 种钱包与印记组合和 28 组敌人与剩余容量的组合，验证重复点击不发两次、材料满仓时不消耗矿点。

[跨两级](../../../ForestRPG-Win64-8/candidates/purse/evidence/mounted/eight_receipts_render/pouch.png)　·　[返回钟塔](../../../ForestRPG-Win64-8/candidates/purse/evidence/mounted/eight_receipts_render/chime.png)　·　[再战](../../../ForestRPG-Win64-8/candidates/purse/evidence/mounted/eight_receipts_render/chime_again.png)　·　[背包只剩一格](purse_view/last_slot.png)　·　[素材已满](purse_view/stock_full.png)　·　[腾出一个位置](purse_view/one_iron.png)

## 回归与画质

- Godot {d['engine']}，源码和已解压 PE 的内嵌资源各通过 {len(d['tests'])} 组，包内资源另跑 {len(d['pack_render'])} 个图形用例，核对 {sum(d['render_counts'].values())} 张图与取图日志。独立启动游戏进程实测 {len(d['native'])} 类场景。最终验证日志 0 报错、0 警告。保留早期排查记录，最终用例、音频匹配值和 {len(d['log_hashes'])} 份日志的 SHA-256 见 [验收数据](acceptance.json)。
- 首轮验收包含 40 项。独立工作区的[复战版](repeat_gate/wayfarer.json)和[巡游版](grind_release/wayfarer.json)各跑一次，另核对[导出数据](repeat_gate/eight_tables.log)。新一轮覆盖首轮所有用例，并新增奖励专项。前后各次旅程按相同的固定步、位置、战斗指令和资产账目核对。首轮 {d['original_logs']} 份日志的摘要仍与[当时的记录](pre_settlement.json)完全吻合。
- 包内资源用独立启动的 Godot 控制台加载，直接运行 EXE 的图像、输入与音频测试单独计数。新版 [Windows 程序](../../../ForestRPG-Win64-8/candidates/purse/evidence/built.json)在[独立本地检出](source_purse/revision.txt)再次导出，运行时清单、字体与输入来源[逐字节一致](source_purse/matching.log)。[23 项冒烟](source_purse/smoke.log)执行后[工作区干净](source_purse/after_launch.txt)。
- 单独用[从 ZIP 解压的 EXE](../../../{d['repeat']['directory']})重新登塔。读取第一次登顶时保存的记录，按屏幕上的技能栏、增压标志和血蓝条核对每回合。再次以 3 / 3 / 4 / 7 胜出，重启后登顶次数为 2、纪录仍为 17，林币 +160、星辉 +8、守望辉晶 +2。冒险补给和生命、魔力原样保留。
- [材质检查](purse_src/materials.json) 共 {mat['models']} 个模型、{mat['standard']:,} 次标准材质访问、{mat['unshaded']} 次着色器材质访问，违规 {mat['issues']} 项。{d['lossless']} 张 PNG 均无损、关闭 Mipmaps。六张原始 JPG 和导入保护文件保持原样。
- Windows 包内嵌资源，{d['runtime_files']:,} 份运行时输入逐项复核。中文字体各覆盖 {d['glyphs']:,} 个所需码位，其中 {d['han']:,} 个汉字。进程回放录音实测背景乐、脉冲、脚步与点星、锻造音效。[进程回录](../../../ForestRPG-Win64-8/candidates/purse/evidence/native/)共 {len(d['process_audio'])} 段，仅统计已取得的游戏进程音频。
- 首轮复战时，Windows 混音器里测试进程的会话为静音。保留此设置和[只读诊断](native8_follow/session_state.txt)。原先的静音片段不计入音频通过记录。两次导出都通过 EXE 内置 Movie Maker 的立体声混音，核对[四次开场战技与四次过关音效](../../../{d['repeat']['directory'].replace('repeat.json','events.json')})，最低相关系数为 {min(x['correlation'] for x in d['repeat']['events']):.3f}。这段验证到系统输出之前，不代表扬声器实际发声。
- 首轮用[新检出副本](fresh_clone/revision.txt)从零导入，[22 组冒烟](fresh_clone/smoke.log)通过，[工作区](fresh_clone/after_launch.txt)仍干净。首次导入会去掉四份旧配置各两个末尾空白字节，分支已保留这项修正。沿用同一份导入缓存时，[修正前、修正后与独立检出的导出](../../../ForestRPG-Win64-8/evidence/normalized/comparison.json)得到同一 EXE。
- [素材复现](art/verified.json)在隔离目录按生成脚本重制 26 份文件。GLB、建模纹理、精英动画、图标与音效全部逐字节一致。[鹿神四动作复验](art_readonly/actions.log)从原始 JPG 解码，核对像素、脚底、朝向与绿幕残留。[Blender 编辑库](art/library.log)的三个网格与九张内嵌纹理通过复验。

### 两次独立导出

[逐件比较](source_purse/assets.json)两份未签名 Windows 程序。不同的空缓存会生成不同的场景节点编号。两次导出都含 1,855 个资源，其中 1,717 份资源逐字节相同，包括 624 份纹理、72 份游戏脚本和全部音频与字体。其余 138 个场景解压后只在 355 个 `node_ids` 整数上有差异。对这 138 项，逐个检查编号个数、唯一性和数组前后全部字节。压缩后的程序大小相差 64 字节。Windows 代码与资源段一致，PE 文件头只在内嵌包的长度字段上不同。

两边分别沿用各自的导入缓存再导出一次。[正式包](../../../ForestRPG-Win64-8/candidates/purse/evidence/repeat_export.json)与[独立副本](../../../ForestRPG-8-work/ForestRPG-Win64-8/candidates/twin/evidence/repeat_export.json)均复现了各自的 EXE 哈希。下表校验值对应本次实际交付的文件。

### Windows 独立启动复核

一次启动高难用例时，[子进程在标题出现前退出](../../../{d['startup']['first_record']})，Windows 代码为 `{d['startup']['first_exit']}`。当时运行着额外的无窗口回归。该批次未计通过，保留原日志。相同 EXE 和相同存档随后重跑了高难战及标题连战，旧档用例另在独立目录逐一重跑。随后再按当时的先后顺序执行[完整 14 类用例](../../../{d['startup']['series']})，核对 {d['startup']['processes']} 份独立窗口操作记录，退出码均为 0。保留 {len(d['startup']['captures'])} 张实机图，其中一张用游戏拍照键生成，逐字节核对了原图。没有对系统设置或驱动做改动。

在独立目录追加[连续启动实测](../../../{d['startup']['results']})。{d['startup']['rounds']} 轮合计 {d['startup']['runs']} 次，每轮四个新进程，分别使用空白目录和高难战可用的存档。两组都分别在窗口刚建立时或出现完整标题后取图。检查标题像素、窗口尺寸、关窗后的退出码和存档。每个进程都用新的应用数据目录，未清空系统显卡缓存。

## 真实时钟

[六境帧率手记](performance.html)可逐站查看精细、标准两档的截图与数据。选择站点后按 ↑ ↓ 换地点，按 ← → 对照画质。右上角可选工程实跑、Windows 独立版和各次过程记录。[浏览器检查](output/playwright/performance.json)包含图片解码、九种宽度、数值、排序和方向键。

{d['device']}，Forward+，窗口 1280 × 720。Godot 调试版工程在 26 个站点各跑两档。每站先预热 96 帧，再以真实时钟计 4 秒。排除场景加载和截图。均值取站点 FPS 的算术平均。P95 取各站最差值。结果只代表本机这次测试。

| 画质 | 采样帧 | 平均 FPS | 各站 FPS | 最慢站点 | 最差 P95 毫秒 | 最长帧毫秒 | 超过 50 毫秒 |
| --- | ---: | ---: | --- | --- | ---: | ---: | ---: |
{chr(10).join(rows)}

[默认逐站数据]({measured}/performance.json)　·　[关闭垂直同步逐站数据](purse_raw/performance.json)　·　[帧率日志]({measured}/eight_perf_render.log)　·　[首轮对照](framerate/performance.json)　·　[原生进程](../../../ForestRPG-Win64-8/candidates/purse/evidence/native/)　·　[字体与打包记录](../../../ForestRPG-Win64-8/candidates/purse/evidence/)

### 帧率复核与过程记录

按完整轮次核对，每轮都是相同的走位、释放战技和 52 组采样。每项需平均至少 50 FPS、P95 不超过 26 毫秒、超过 50 毫秒的帧至多两帧。表格采用最后一次通过的整轮数据，各次通过结果为{'，'.join(extra)}。

以下为未达标的整轮记录，保留全部帧率与失败地点。系统计数器每秒取一次，取图前的时间只用来估计附近负载。不同任务会争用图形资源，具体掉速原因仍不能仅凭这一项确定。没有关闭其他用户程序，也没有改动系统画质或测试门槛。

{chr(10).join(timing_notes)}

两次独立版高画质预检各只取森荫镇一处，最后 6 秒分别为 109.67 和 121.00 FPS，未并入下表。[第二次预检](purse_pilot_underload/load.csv)可看到启动前后桌面负载变化。后台图形占用会在游戏窗口显示后回落，因此最终复测先等待其他图形负载回落，再从第一站起连续采集，保留所有实测结果。记录[工程运行时]({measured}/load.csv)与[独立版运行时](purse_exe/load.csv)的计数器，每次取较忙的图形引擎，不能视为整块 GPU 的使用率。

### 解压版直接测量

用同一份[Windows 独立版](../../../{d['retail']['directory']})分别启动 10 个游戏进程，在 1280 × 720 窗口关闭垂直同步。读取游戏本身输出的每秒帧率。每一处都等场景加载完成，再保留 9 秒以上的相同机位。计入最后连续 6 个整秒，期间没有截图和输入。两档画质的先后顺序交替。每组运行时的外部负载不同，单个站点的两档差值不能单独归因于画质。城镇、湖畔、雪岭包含环境动画，古鸮与深渊在首轮指令界面。此处更适合比较同地点两档画质。上面的 26 站还包含移动和施法，负载不同。

| 画质 | 森荫镇 | 渔港 | 雪岭 | 古鸮 | 深渊一层 | 30 秒均值 | 最低一秒 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
{chr(10).join(retail_rows)}

## 交付物

视频取自本章首轮的完整冒险，固定 60 Hz。修正奖励显示后对同一路线再做[一次预演](purse_src/feature.json)。{d['latest_inputs']} 个标记和 66,587 个固定步与原始录制吻合。共绘制 {d['draws']:,} 帧，分段保留 {d['retained']:,} 个无损画面。{d['chapters']} 段原速片段，共 {v['seconds']:.2f} 秒、{v['frames']:,} 帧。H.264 1280 × 720，AAC 48 kHz 立体声。游戏音乐与音效两轨校准，丢样为零。全片解码未检出异常长黑屏、停帧或静音段。综合响度 {d['integrated']:.1f} LUFS，真峰值 {d['true_peak']:.1f} dBTP。

MP4 内含 {v['chapters']} 个中文章节和 {v['closed_captions']} 条可选的[玩法字幕](cinema/guide.srt)，默认关闭。逐章核验起始关键帧，逐条解出字幕对比文字、起止时间。七处静态菜单保留原速，剪入同一段游戏实录的最近邻放大特写。全片另对照编码前的剪辑源[逐帧计算 SSIM](cinema/fidelity.json)，平均 {d['fidelity']['mean']:.5f}，最低 {d['fidelity']['minimum']:.5f}。保留[每帧得分](cinema/frames.log)。

[离线展映](showcase.html)可按六个章节跳转。六张成长记录分别标出取样时刻，均能按「试配这一套」在新页核对当时的属性、饰品槽、提灯和加点顺序。[浏览器验收](output/playwright/gallery.json)实测九种窗口宽度、16 张图片、六处章节、30 处镜头跳转、六次两页联动以及原速连续播放，顺序播放计入 {d['gallery']['decoded_frames']:,} 个视频帧，丢帧 {d['gallery']['dropped']}，音频解码量 {d['gallery']['decoded_audio_bytes']:,} 字节。展映与试算均通过本地文件打开，检测到的网络请求为零。

[录制清单](cinema/cleanup.json)与后续复战合计移除 {d['cleanup']['files']} 个本轮中间文件，按文件长度为 {d['cleanup']['payload']:,} 字节，约 {d['cleanup']['payload']/2**30:.2f} GiB。首批 27 个文件有单独记录，清理时磁盘可用空间净增 {d['cleanup']['initial']['measured_GiB']:.2f} GiB。复战 AVI 在音频与存档验证后随即清理，未单独测量磁盘空间。上述文件大小与磁盘净变化分别统计。

[镜头表](cinema/chapters.json)　·　[录制数据](cinema/capture.json)　·　[混音](cinema/mix.json)　·　[全片解码](cinema/quality.json)　·　[原图来源](screens.json)

| 文件 | SHA-256 |
| --- | --- |
| {z['zip']} | {z['zip_sha']} |
| 提灯旅人 8.exe | {z['sha256']} |
| {v['name']} | {v['sha256']} |
| {s['archive']} | {s['sha256']} |
"""
    (HERE/'acceptance.md').write_text(body,'utf8',newline='\n')
    (HERE/'acceptance.json').write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n','utf8')
    print('STAGE EIGHT PASS',len(LOGS),'logs,',len(d['tests']),'cases per build',d['matte'])

def main():
    import argparse
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check-only',action='store_true',help='check the published files without overwriting the local report')
    args=parser.parse_args()
    needed=[HERE/'pre_settlement.json',FINAL/'package.json',REEL/'cleanup.json',PRIMARY/'fixed_60/wayfarer.json']
    missing=[str(p) for p in needed if not p.is_file()]
    if missing:
        parser.error('Requires local delivery records. For an independent checkout run checks/eight.py '
                     'review --prepare --full instead. Missing: '+', '.join(missing))
    evidence=validate()
    if args.check_only:
        check_manifest(pack.DELIVERY,evidence['release'])
        assert sha(pack.DELIVERY/'SHA256SUMS.txt')==sha(CANDIDATE/'release/SHA256SUMS.txt')
        # Compare the parsed JSON so a changed screenshot, test log or
        # measured result is detectable without regenerating the report.
        assert read(HERE/'acceptance.json')==json.loads(json.dumps(evidence,ensure_ascii=False))
        from eight_benchbook import render,series
        book=HERE/'performance.html'
        pages=series(evidence)
        result=read(HERE/'output/playwright/performance.json')
        assert render(pages).encode('utf8')==book.read_bytes()
        assert result['html']==sha(book) and len(result['sizes'])==9
        assert result['views']==sum(2*len(k['points']) for k in pages)
        assert result['variants']==len(pages) and result['network']==0 and not result['errors']
        print('DELIVERY VERIFIED',evidence['release']['zip_sha'],len(LOGS),'logs',result['views'],'views')
        return
    report(evidence)


if __name__=='__main__':main()
