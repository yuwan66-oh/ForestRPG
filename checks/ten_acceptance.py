"""Delivery-machine verification for Chapter 10. All checks are read-only
except the optional new evidence manifest under checks/ten. A fresh checkout
should run checks/ten.py instead. See docs/04_progress.md for the distinction.
"""
from __future__ import annotations
import argparse
import json
from pathlib import Path
import re
from PIL import Image

# Keep the same physical tests and FPS budgets as the continuous continent.
import nine_acceptance as legacy
from ten import runner, FULL
from ten_gallery import GALLERY
from ten_mix import verify
from nine_acceptance import log, data, digest, pack

pack.target(10)
ROOT=runner.ROOT
OUT=legacy.OUT=runner.RESULTS
SRC=legacy.SRC=OUT/'pixels-full'
BASE=legacy.BASE=pack.BASE
PE=legacy.PE=BASE/'mounted'
legacy.FULL=FULL
SHOTS='ten_cover ten_route ten_steps ten_errands ten_chambers ten_collect ten_ray ten_retry ten_table ten_archive ten_ensemble ten_promenade ten_journey'.split()
EXTRA=['old9','backup9','post','closing','concert','library','ray','fallback10']


def all_files(directory):
    return {p.relative_to(directory).as_posix():p for p in directory.rglob('*') if p.is_file()}


def prior_releases():
    # Only read the historic delivery directories, no export or game launch.
    historic={}
    for version in ('5H','6','7','8','9'):
        base=ROOT.parent/f'ForestRPG-Win64-{version}'/'release'
        expected={}
        for line in (base/'SHA256SUMS.txt').read_text('utf-8-sig').splitlines():
            if line:
                want,k=line.split('  ',1)
                assert (base/k).resolve().is_relative_to(base.resolve())
                assert digest(base/k)==want.lower(),k
                expected[k]=want
        assert any(k.endswith('.zip') for k in expected)
        historic[version]=expected
    return historic


def repo():
    info=legacy.repository()
    assert info['added_imports']==info['imports']-849
    assert info['lossless_png']==805 and len(info['originals'])==7
    assert len([f for f in info['originals'] if f.endswith('.jpg')])==6
    assert len(list((ROOT/'assets/models').glob('*.glb')))==151
    # Formal screenshots belong under docs, recordings and scratch never do.
    for p in ['PLAY.md','README.md','Play.cmd','docs/06_story.md']:
        assert legacy.git('ls-files','--',p)==p
    tracked=set(legacy.git('ls-files','-z').split('\0'))
    for k in ('assets','scripts','scenes'):
        for relative in all_files(ROOT/k):
            assert k+'/'+relative in tracked,(k,relative)
    info['bytes']=sum((ROOT/p).stat().st_size for p in tracked if p)
    return info


def chapter(packed):
    # Includes landings, legacy flags, races and the 4-layer tower.
    old=legacy.campaign(packed)
    assert len(FULL)==68 and old['materials']['models']==151
    assert old['materials']['textures']==805 and old['materials']['standard']==40915
    material_log=log(PE/'matte/run.log' if packed else SRC/'matte.log')
    assert 'res://scenes/archive.tscn' in material_log and 'Compiled pixel textures 805' in material_log
    def read(name,doc):
        return data((PE/name if packed else SRC)/(doc+'.json'))
    def checked(name):
        return log(PE/name/'run.log' if packed else SRC/(name+'.log'))
    for case,label,places in [('seven_trek','trek','places'),('eight_journey','wayfarer','visits')]:
        result=read(case,label)
        assert set(legacy.ORDER+['HearthInn','Bakehouse','SnowInn','Watchroom','Archive','Title','BossArena'])<=set(result[places])
        assert result[places][-2:]==['Archive','Main'] and 'library round trip' in checked(case)
        assert result['percent']==100
    journey=read('ten_journey','postroad')
    assert not journey['failed'] and journey['resume']==0 and journey['walked']>1700
    assert len(journey['borders'])==9 and len(journey['landings'])==10 and journey['conversations']>=24
    assert {x for pair in journey['borders'] for x in pair}==set(legacy.ORDER)
    assert [r[0] for r in journey['fights']]==['stag','fox','ray']
    assert journey['fights'][-1][3]>=3
    records=journey['letters']
    flags=records['marks']
    assert len(flags)==len(set(flags)) and records['edition']==1
    assert {'letter','boat','end','postlude','nightwatch','public','promise'}<=set(flags)
    for key,n in [('done',6),('mail',12),('seal',3),('soot',3)]:
        assert all(key+str(i) in flags for i in range(n))
    climb=read('ten_archive','book_progress')
    assert climb['jumps']==len(climb['trace'])==9
    assert {'lampgift','bound','tollpage','rainpage','library'}<=set(climb['state']['marks'])
    night=read('ten_ray','flight')
    assert night['peak']>.97 and all(k in night['motion'] for k in ('contact','spell','storm','break','awakening','delivered'))
    trials=read('ten_rules','balance')
    assert len(trials)==24 and 'Verified postmark outcomes 11760' in checked('ten_rules')
    board=read('ten_table','table')
    patterns=read('ten_lamps','lamps')
    assert patterns['plies']==1408 and len(patterns['matches'])==6
    assert all('won'+str(i) in board['marks'] and board['scores'][i]>0 for i in range(6))
    music=read('ten_ensemble','chorus')
    parts=music['marks']['marks']
    assert len(music['samples'])==6 and 'encore' in parts
    assert all(k+str(i) in parts for i in range(6) for k in ('met','air','part'))
    land=int(re.search(r'Bandstand vegetation checked (\d+)',checked('ten_ensemble'))[1])
    assert land>1000
    tracks=read('ten_promenade','promenade')
    assert set(tracks)==set(legacy.ORDER)
    assert all(set(row[2])==set(range(12)) and row[3]<.095 for row in tracks.values())
    return dict(legacy=old,metres=journey['walked'],talks=journey['conversations'],crossings=journey['borders'],
        battles=journey['fights'],end=records,jumps=climb['jumps'],lamp_plies=patterns['plies'],
        chess=board['scores'],balance=trials,foliage=land,pose_samples=72,chorus=parts)


def windows(native_stamp=None):
    meta=legacy.package(SHOTS)
    hashes=pack.compiled_pixels(pack.STAGE)
    assert len(hashes)==805 and hashes==data(BASE/'pixels.json')
    assert hashes==pack.compiled_pixels(runner.WORK/'locked'/'clean')
    assert data(PE/'matte_render/materials.json')['counts']['issues']==0
    log(PE/'matte_render/run.log')
    for take in ('matte','ten_ensemble'):log(BASE/'first-zip-test'/take/'run.log')
    meta['cache_proof']=digest(BASE/'pixels.json')
    rejected=pack.DEST/'candidates/concert/evidence/mounted/matte'
    assert 'IXEarth.png extra mipmap levels 12' in (rejected/'run.log').read_text('utf8')
    assert 'MATTE FAILED' in (rejected/'run.log').read_text('utf8')
    assert '"issues": 1' in (rejected/'run.log').read_text('utf8')
    audio_issue=PE/'ten_errands_audio_invalidated/run.log'
    assert 'output_device invalidated' in audio_issue.read_text('utf8')
    meta['audio_interruption']=digest(audio_issue)
    assert 'ERRANDS PASS' in log(PE/'ten_errands_render/run.log')
    assert f'MOUNTED PASS {meta["sha256"]}' in log(OUT/'pixels-smoke.log',False)
    meta['negative_control']=digest(rejected/'run.log')
    # The rendered trip uses only the bundled fonts. Verify its outcomes
    # against both headless runs and inspect every original PNG in the set.
    replay=data(PE/'ten_journey_render/postroad.json')
    for reference in [data(SRC/'postroad.json'),data(PE/'ten_journey/postroad.json')]:
        for key in ['letters','fights','landings','borders','conversations','resume','failed']:
            assert reference[key]==replay[key],key
    batches={}
    for case in ['title','nine_rig','nine_atlas','nine_sights','nine_walk',*SHOTS,'ten_afterword','matte']:
        pictures=list((PE/(case+'_render')).glob('*.png'))
        assert pictures,case
        for picture in pictures:
            with Image.open(picture) as shot:
                assert shot.size==(1280,720)
                shot.verify()
        batches[case]=len(pictures)
    meta['rendered_frames']=batches
    assert meta['font_glyphs']==1557 and data(BASE/'fonts.json')['han']==1438
    assert all(not face['missing'] for face in data(BASE/'fonts.json')['faces'].values())
    assert digest(ROOT/'tools/windows_ten.txt')==digest(pack.DELIVERY/pack.PACKAGE/'游玩说明.txt')
    result=legacy.native(native_stamp,meta['sha256'],EXTRA)
    root=BASE/'native'/result['stamp']
    backup=data(root/'fallback10/fallback.json')
    assert backup['current_backup'] and backup['unmodified']
    assert backup['fixture']==digest(pack.WORK/'mounted/ten_journey'/pack.PROFILE/'journey10_final.cfg')
    assert backup['v9']==digest(ROOT.parent/'ForestRPG-Win64-9/work/mounted/eight_journey/LanternTraveler9/route8_ascended.cfg')
    result['restored_backup']=backup
    # The first rehearsal reported resources in use on close. Keep its log,
    # and check each of the five isolated reproductions, not just the last.
    findings=(OUT/'native_rehearsal.log').read_text('utf8',errors='replace')
    assert '22 ObjectDB instances' in findings and '9 resources still in use' in findings
    result['rehearsal_log']=digest(OUT/'native_rehearsal.log')
    repeated={}
    for stamp in re.findall(r"NATIVE PASS (\d{4}_\d{6}) \['fallback10'\]",log(OUT/'pixels-recovery.log',False)):
        folder=BASE/'native'/stamp
        assert data(folder/'result.json')==dict(cases=['fallback10'],exe=meta['sha256'],ok=True)
        case=folder/'fallback10'
        assert data(case/'actions.json')[-1][1:]==['close',0]
        evidence=data(case/'fallback.json')
        for k in ('fixture','v9','current_backup','unmodified'):
            assert evidence[k]==backup[k]
        for root_path in (folder,pack.WORK/'native_profiles'/stamp):
            for f in root_path.rglob('*.log'):
                log(f,False)
        repeated[stamp]=evidence['recovered']
    assert len(repeated)==5
    result['backup_trials']=repeated
    mix=data(root/'concert/concert.json')
    assert [r['muted'] for r in mix]==[None,4,None]
    for interval in mix:
        verify(interval)
        assert abs(interval['onset']-mix[0]['onset'])<.029
    for name in ('library','ray'):
        evidence=data(root/name/'matched.json')
        assert evidence['rms']>.00075 and not evidence['clipping']
        assert all(s['correlation']>=s['minimum'] for s in evidence['assets'].values())
        result['audio'][name]=evidence['assets']
    result['synchronized']=mix
    return dict(package=meta,native=result)


def veteran(rendered=True):
    """A separate cross-version route requiring a preserved, known QA save."""
    fixture=ROOT.parent/'ForestRPG-Win64-9/work/mounted/eight_journey/LanternTraveler9/route8_ascended.cfg'
    ref=data(OUT/'pixels-veteran/veteran.json')
    log(OUT/'pixels-veteran/ten_veteran.log')
    log(PE/'ten_veteran/run.log')
    assert ref['sha']==digest(fixture)=='4eab2458e5a5c8ebb03127dd8347bfc5d1d8cc92be155db682b979413a9acb4d'
    assert ref==data(PE/'ten_veteran/veteran.json')
    assert ref['percent']==100 and len(ref['samples'])==6
    assert ref['main']['xp']==7391 and ref['main']['forge']['worn']==[5,5]
    assert ref['main']['best_tower']==[3,3,4,7]
    expected=['arrival','seals','lantern','private','trio','encore']
    assert [point[0] for point in ref['progress']]==expected
    assert ref['progress'][0][1:]==[0,1655,188,0] and ref['progress'][-1][1:]==[6,2698,222,6]
    marks=ref['items']['marks']
    assert all(k in marks for k in ('promise','end','nightwatch','encore')) and 'public' not in marks
    assert all('part'+str(i) in marks for i in range(6))
    assert all('seal'+str(i) in marks and 'ask'+str(i) not in marks for i in range(3))
    assert ref['items']['companion']==3 and ref['items']['ink']==0 and ref['items']['best']==4
    if rendered:
        path=PE/'ten_veteran_render'
        log(path/'run.log')
        live=data(path/'veteran.json')
        for key in ('sha','percent','main','progress','items','fight'):
            assert live[key]==ref[key],key
        shots={p.stem:digest(p) for p in path.glob('*.png')}
        assert {'old_start','old_delivery','old_flight','old_private','old_home','old_score','ensemble','encore',
                'evening','matinee','old_canvas','old_canvas_story','restored','restored_story'}<=shots.keys()
        for image in path.glob('*.png'):
            with Image.open(image) as pic:
                assert pic.size==(1280,720)
                pic.verify()
        ref['stills']=shots
    return ref


def afterword():
    """Chain the *earned* journey save through the optional late-game systems."""
    q=OUT/'pixels-united'
    samples=[]
    for run,report,save in (
        (q/'ten_afterword.log',q/'afterword.json',
         runner.WORK/'userdata-clean/Godot/app_userdata/ForestRPG/journey10_final.cfg'),
        (PE/'ten_afterword/run.log',PE/'ten_afterword/afterword.json',
         pack.WORK/'mounted/ten_journey'/pack.PROFILE/'journey10_final.cfg'),
        (PE/'ten_afterword_render/run.log',PE/'ten_afterword_render/afterword.json',
         pack.WORK/'mounted/ten_journey'/pack.PROFILE/'journey10_final.cfg')):
        assert 'AFTERWORD PASS' in log(run)
        info=data(report)
        assert info['original']==digest(save)
        assert info['receipts']==[['arrival',59,0,0,13,1936,72],['winners',65,6,0,14,2260,84],
                                  ['book',70,6,0,14,2515,96],['encore',89,6,6,15,2911,106]]
        assert info['jumps']==9 and sorted(k for k,_,_ in info['scores'])==list(range(6))
        book=info['book']
        assert all(a>b and book['scores'][k]==a for k,a,b in info['scores'])
        assert book['pack']==[1,5,13,15] and book['ink']==3 and book['companion']==3
        assert book['aurora'] and book['best']==10
        assert set(data(SRC/'postroad.json')['letters']['marks'])<=set(book['marks'])
        assert len(set(book['marks']))==89
        for prefix in ['start','done','met','air','part','won']:
            assert all(prefix+str(i) in book['marks'] for i in range(6))
        assert {'nightwatch','lampgift','encore','bound','postlude','public'}<=set(book['marks'])
        samples.append(info)
    for key in ['book','jumps','scores','receipts','new_growth','kit']:
        assert samples[0][key]==samples[1][key]==samples[2][key],key
    pictures={p.name:digest(p) for p in (PE/'ten_afterword_render').glob('*.png')}
    assert {'morning.png','opening.png','friends.png','gift.png','evening.png','returned.png'}<=pictures.keys()
    return dict(start=[s['original'] for s in samples],state=samples[0],observed=pictures)


def stations(label):
    """Recompute each station's actual FPS and tail latencies from the CSV."""
    import csv
    import math
    key='stations_'+label
    folder=OUT/('pixels-stations-'+label)
    log(folder/'ten_hotspots_render.log')
    report=data(folder/(key+'.json'))
    with (folder/(key+'.csv')).open(encoding='utf-8-sig') as f:
        rows=list(csv.DictReader(f))
    expected=['postbox','letters','chess','archive','parts','concert','evening','flight']
    assert report['order']==list(dict.fromkeys(row['station'] for row in rows))==expected
    assert report['size']=='(1280, 720)' and report['vsync']==0
    assert report['ssao']==report['fog']==(label=='high')
    assert report['profile']==(2 if label=='high' else 1)
    assert set(report['events'])=={r['activity'] for r in rows if r['station']=='flight'}
    assert {'break','awakening','delivered'}<=set(report['events'])
    for name in expected:
        segment=[r for r in rows if r['station']==name]
        ms=sorted(float(r['ms']) for r in segment)
        d=report['timing'][name]
        assert ms[0]>0 and d['frames']==len(segment)
        assert all(int(r['frame'])==n+1 for n,r in enumerate(segment))
        assert abs(sum(ms)*.001-d['seconds'])<.001 and d['seconds']>3.95
        assert abs(len(ms)*1000/sum(ms)-d['fps'])<.001 and d['fps']>=60
        for p in [50,95,99,100]:
            assert abs(ms[math.ceil(p/100*len(ms))-1]-d['max' if p==100 else 'p'+str(p)])<.001
        assert d['p95']<1000/60
        d['over_60hz']=sum(t>1000/60 for t in ms)
        d['over_30hz']=sum(t>1000/30 for t in ms)
        with Image.open(folder/(key+'_'+name+'.png')) as pic:
            assert pic.size==(1280,720)
            pic.verify()
    report['trace_sha256']=digest(folder/(key+'.csv'))
    return report


def letter_widths():
    """Conservative two-line bounds for authored postal text. These cover
    literals only. Screenshots also exercise labels assembled at runtime."""
    import math
    from fontTools.ttLib import TTFont

    def measure(s):
        return sum(math.ceil(font['hmtx'].metrics[chars[ord(c)]][0]*21/em) for c in s)

    def lines(s):
        # Keep in sync with dialogue() in scripts/ui/field.gd.
        n=36
        if len(s)>n:
            for i in range(35,15,-1):
                if s[i] in '。？！，、」' and 7<len(s)-i<28:
                    n=i+1
                    break
            if n==36 and len(s)<43:n=26
            if s[n] in '。？！，、」':n+=1
        return measure(s[:n]),measure(s[n:])

    sizes={}
    for face in ('sans','serif'):
        asset=pack.STAGE/'assets/type'/(face+'.ttf')
        records=[]
        with TTFont(asset) as font:
            em=font['head'].unitsPerEm
            chars=font.getBestCmap()
            for path in sorted((ROOT/'scripts/post').glob('*.gd')):
                for i,line in enumerate(path.read_text('utf8').splitlines(),1):
                    for s in re.findall(r'"([^"]*[\u4e00-\u9fff][^"]*)"',line):
                        if len(s)<4:continue
                        x,y=lines(s)
                        assert x<848 and y<779,(path.name,i,x,y)
                        records.append([x,y,path.name,i])
        sizes[face]=dict(font_sha=digest(asset),checked=len(records),first=max(records),
                         second=max(records,key=lambda r:r[1]))
        assert len(records)>=500
        assert sizes[face]['font_sha']==data(BASE/'fonts.json')['faces'][face.capitalize()]['sha256']
    return sizes


def media():
    release=data(OUT/'exhibition.json')
    page=OUT/'showcase.html'
    film=OUT/release['film']
    assert digest(page)==release['page']
    for relative in re.findall(r'(?:src|poster)="([^"]+)"',page.read_text('utf8')):
        assert (OUT/relative).is_file(),relative
    assert digest(film/'chapter.mp4')==release['video']
    stills=data(OUT/'stills.json')
    assert len(stills)==len(GALLERY)==20
    reviewed=pack.DEST/'candidates/before-curtain/evidence'
    known=data(reviewed/'runtime.json')
    now=data(BASE/'runtime.json')
    assert known.keys()==now.keys()
    assert {k for k in known if known[k]!=now[k]}=={'scripts/post/troupe.gd','assets/models/nine_land_IXEarth.png.import'}
    assert data(reviewed/'package.json')['sha256']=='27f76dcf11bee41a72c5c757a2397917ed292cf908984ac121d10b6ee4eb073c'
    for key,suite,pic,title in GALLERY:
        f=ROOT/'docs/screenshots/v10'/(key+'.png')
        doc=stills[f.name]
        assert doc['source']==suite+'_render/'+pic+'.png'
        # The curated originals are from the first ZIP. Preserve their
        # provenance and compare each to the corresponding final run.
        assert digest(f)==doc['sha256']==digest(reviewed/'mounted'/doc['source'])
        other=PE/doc['source']
        from PIL import ImageChops, ImageStat
        with Image.open(f) as left, Image.open(other) as right:
            change=ImageChops.difference(left.convert('RGB'),right.convert('RGB'))
            doc['final_rgb_error']=ImageStat.Stat(change).mean
            assert max(doc['final_rgb_error'])<2,key
            doc['final_frame']=digest(other)
        with Image.open(f) as image:
            assert image.size==(1280,720)
            image.verify()
    shot=log(film/'take.log')
    assert 'TRAILER PASS' in shot
    seq=data(film/'reel.json')
    proof=data(film/'proof.json')
    take=data(film/'capture.json')
    video,audio=data(film/'streams.json')['streams']
    assert digest(ROOT/'checks/ten_movie.gd')==take['route']
    assert take['band']==digest(ROOT/'assets/models/ten_bandstand.glb')
    assert not proof['issues'] and proof['sha256']==release['video']
    assert int(video['nb_frames'])==proof['frames']==sum(end-start for _,start,end in seq['cuts'])
    assert proof['rate']==60 and [video['codec_name'],audio['codec_name']]==['h264','aac']
    assert abs(float(audio['duration'])-proof['seconds'])<.035 and 60<=proof['seconds']<=90
    assert (video['width'],video['height'],audio['channels'])==(1280,720,2)
    assert all(p['correlation']>.105 for p in proof['audio'].values())
    verify(proof['parts'])
    from ten_replay import compare
    log(PE/'ten_reprise_render/run.log')
    performance=compare(PE)
    assert performance==data(OUT/'film-replay.json')
    assert performance['published']==release['video']
    check=data(OUT/'edge-watch/result.json')
    assert check['page']==release['page'] and check['video']==release['video']
    assert len(check['layout'])>=12 and not check['remote'] and not check['errors']
    assert len(check['controls']['stems'])==6 and len(check['controls']['chapters'])==15
    assert check['playback']['seeks']==0 and check['playback']['seen']==list(range(15))
    return dict(stills=stills,film=proof,view=check,win64_replay=performance)


def interrupted_run():
    """Preserve the noisy run separately from the normal timing data."""
    interrupted=OUT/'pixels-timing-standard-audio'
    report=data(interrupted/'performance_standard.json')
    log_content=(interrupted/'nine_perf_render.log').read_text('utf8')
    assert 'WASAPI: GetBufferSize error' in log_content
    assert 'Current output_device invalidated' in log_content
    assert 'PERF PASS' in log_content and abs(report['ms_max']-494.098)<.001
    traces={p.name:digest(p) for p in interrupted.iterdir() if p.is_file()}
    assert len(traces)==5 and 'performance_standard.csv' in traces
    original=data(interrupted/'observed-process.json')
    fresh=data(OUT/'pixels-timing-standard/observed-process.json')
    assert sorted(original['invocations'])==sorted(fresh['invocations'])
    return dict(interrupted=traces,abnormal_max=report['ms_max'])


def followup_audio():
    """Report the interrupted Windows check separately from the complete suite.
    Never substitute an offline match for an operating system measurement.
    """
    import numpy as np
    import soundfile as sf

    monitor=data(OUT/'output-notes.json')
    detail={}
    for stamp,case_log in [('1228_131745','audio-confidence'),('1228_131925','library-output'),('1228_132039','library-channel')]:
        case=BASE/'native'/stamp/'library'
        f=OUT/(case_log+'.log')
        transcript=f.read_text('utf8',errors='replace')
        assert stamp in transcript and 'NATIVE PASS' not in transcript
        assert 'AssertionError' in transcript
        info=data(case/'pid.json')
        signal,hz=sf.read(case/'pid.flac',always_2d=True)
        assert hz==48000 and len(signal)==info['samples']
        assert info['method']=='Windows WASAPI Process Loopback, game PID only'
        peak=np.max(np.abs(signal),axis=1)
        last=np.flatnonzero(peak>1/32768)
        detail[stamp]=dict(pid=info['pid'],peak=info['peak'],length=len(signal)/hz,
                           log=digest(f),recording=digest(case/'pid.flac'))
        if case_log=='audio-confidence':
            assert 'SIX LIVE PARTS, MUTE AND PHASE PASS' in transcript
            ensemble=data(case.parent/'concert'/'concert.json')
            assert [q['muted'] for q in ensemble]==[None,4,None]
            for q in ensemble:
                verify(q)
                assert abs(q['onset']-ensemble[0]['onset'])<.029
            library=data(case/'matched.json')['assets']['ten_pages']
            assert library['correlation']<library['minimum']==.39
            assert len(last)>0 and len(signal)-last[-1]>hz*6
            detail[stamp].update(library=library,concert=ensemble,last_signal=(int(last[-1])+1)/hz)
        else:
            assert not len(last) and info['peak']==1
        log(case/'game.log',False)
    assert monitor['pid']==detail[monitor['stamp']]['pid'] and monitor['app_mute']
    assert not monitor['system_mute'] and not monitor['writes']
    return dict(windows_retest_passed=False,
        note='Concert passed. Library interrupted. Test process muted on last check. Flight not reached on this repeat.',
        readings=monitor,attempts=detail)


def master_audio(exe):
    """Keep a separate, hardware-free check of the shipped mixing path."""
    import numpy as np
    import soundfile as sf
    import ten_listen

    root=OUT/'master-monitor'
    assert 'INTERNAL MASTER PASS '+exe in log(OUT/'mix-master.log',False)
    cases={}
    for label,(test,filename) in ten_listen.CASES.items():
        case=root/label
        assert 'LISTEN PASS' in log(case/'run.log')
        result=data(case/'origin.json')
        assert result['method']=='Godot master bus after limiter, Dummy driver, no hardware'
        assert result['app']==exe and result['monitor']==digest(ROOT/'checks/ten_listen.gd')
        assert result['checker']==digest(ROOT/'checks/ten_listen.py')
        assert result['source']==digest(pack.WORK/'mounted'/test/pack.PROFILE/filename)
        assert result['master']==digest(case/'master.flac')
        info=data(case/'inspect.json')
        assert info['audio_bus']=='Master' and info['driver']=='Dummy' and info['lost']==0
        assert info['mode']==label and 6<=info['frames']/info['rate']<42
        signal,hz=sf.read(case/'master.flac',always_2d=True)
        assert hz==48000 and signal.shape[1]==2 and np.max(np.abs(signal))<.99996
        assert abs(len(signal)-info['frames']*hz/info['rate'])<1
        active=signal[round(hz*info['cue']['ready']):]
        n=len(active)//(hz//4)
        quietest=np.std(active[:n*(hz//4)].reshape(n,hz//4,2),axis=(1,2)).min()
        assert n==result['quarters']>24 and abs(quietest-result['lowest_quarter'])<1e-8 and quietest>.00075
        if label=='concert':
            matches=data(case/'concert.json')
            assert [q['muted'] for q in matches]==[None,4,None]
            assert 0<=matches[0]['onset']-info['cue']['play']<.75
            for q in matches:
                verify(q)
                assert abs(q['onset']-matches[0]['onset'])<.029
        else:
            matches=data(case/'matched.json')['assets']
            targets={'ten_pages':.39} if label=='library' else {'ten_flight':.31,'ten_stamp':.08}
            assert set(matches)==set(targets)
            for k,threshold in targets.items():
                assert matches[k]['correlation']>=matches[k]['minimum']==threshold
            if label=='ray':
                assert matches['ten_flight']['at']<info['cue']['dive']
                assert 0<matches['ten_stamp']['at']-info['cue']['delivery']<2.5
        cases[label]=dict(origin=result,readback=info,signals=matches)
    return cases


def recovery_audio(exe,confidence_log):
    # The final unmodified executable has to produce the score AND the cues,
    # with the actual hardware endpoint (no dummy output or silent bypass).
    found=re.search(r"NATIVE PASS (\d{4}_\d{6}) \['concert', 'library', 'ray'\]",log(confidence_log,False))
    assert found,'Native Windows repeat did not finish all three sound checks'
    stamp=found[1]
    root=BASE/'native'/stamp
    assert data(root/'result.json')==dict(ok=True,cases=['concert','library','ray'],exe=exe)
    for folder in (root,pack.WORK/'native_profiles'/stamp):
        for f in folder.rglob('*.log'):
            log(f,False)
    evidence={}
    for case in ('library','concert','ray'):
        folder=root/case
        assert data(folder/'actions.json')[-1][1:]==['close',0]
        if case=='concert':
            mix=data(folder/'concert.json')
            assert [x['muted'] for x in mix]==[None,4,None]
            for interval in mix:
                verify(interval)
                assert abs(interval['onset']-mix[0]['onset'])<.029
        else:
            mix=data(folder/'matched.json')
            assert mix['rms']>.00075 and not mix['clipping']
            assert all(s['correlation']>=s['minimum'] for s in mix['assets'].values())
        evidence[case]=mix
    return dict(stamp=stamp,wasapi=evidence)


def repeat_runs():
    """Retain every excursion, including the long frames from the first trip."""
    import csv
    out={}
    for profile in ('high','standard'):
        info=legacy.performance(profile,'pixels-repeat-')
        ref=legacy.performance(profile,'pixels-timing-')
        assert info['device']==ref['device'] and info['quality']==ref['quality']
        assert info['size']==ref['size'] and info['saves']==ref['saves']==5
        def rows(prefix):
            folder=OUT/f'pixels-{prefix}-{profile}'
            with (folder/f'performance_{profile}.csv').open(encoding='utf-8-sig') as f:
                return list(csv.DictReader(f))
        first=rows('timing')
        second=rows('repeat')
        matched=[]
        for r in first:
            if float(r['ms'])<=1000/30:continue
            adjacent=[s for s in second if abs(int(s['physics_step'])-int(r['physics_step']))<=4]
            assert adjacent and any(s['region']==r['region'] for s in adjacent)
            matched.append(dict(place=r['region'],tick=int(r['physics_step']),original=float(r['ms']),
                                nearby_max=max(float(s['ms']) for s in adjacent)))
        out[profile]=dict(repeat=info,matched=matched)
    return out


def chart():
    import ten_chart
    assert ten_chart.draw()==ten_chart.CHART.read_bytes()
    return dict(svg=digest(ten_chart.CHART),
                cli={name:data(OUT/('pixels-timing-'+name)/'observed-process.json')
                     for name in ['standard','high']})


def atlas():
    """Match the distributed HTML against art, trace, saves and browser results."""
    import ten_atlas
    folder=OUT/'atlas-qa'
    report=data(folder/'result.json')
    page=ten_atlas.OUTPUT
    assert report['atlas']==digest(page) and ten_atlas.render()==page.read_bytes()
    assert not report['network'] and not report['errors'] and report['mobile']
    assert len(report['views'])>=17 and min(x for x,y in report['views'])<=320
    assert max(x for x,y in report['views'])>=1440
    assert [x for x,y in report['hits']]==[x for x,y in report['views']]
    assert all(20<n<=49 for _,n in report['hits'])
    for file,checksum in report['shots'].items():
        assert digest(folder/file)==checksum
        with Image.open(folder/file) as image:
            image.verify()
    marks=ten_atlas.content()
    assert report['map']['visited']==[r['k'] for r in marks['items']]
    assert [sum(r['g']==i for r in marks['items']) for i in range(6)]==[9,6,12,13,4,7]
    assert len(marks['art'])==19 and len(marks['doors'])==5
    run=OUT/'paper-track/ten_track'
    assert 'POSTROAD PASS' in log(run/'run.log')
    assert data(run/'postroad.json')==data(SRC/'postroad.json')
    assert marks['trace']==ten_atlas.compact(data(run/'footprints.json'))
    assert len(marks['trace']['paths'])==report['map']['segments']==3
    proof=report['proof']
    assert proof['trace']==digest(run/'footprints.json')
    assert proof['line']==digest(ten_atlas.SRC/'footsteps.json')
    assert proof['counts']==[0,30,51] and proof['damaged']>=7
    history=ROOT.parent/'ForestRPG-Win64-9/work/mounted/eight_journey/LanternTraveler9/route8_ascended.cfg'
    files=[history,*sorted((pack.WORK/'mounted').glob('*/LanternTraveler10/*.cfg'))]
    assert {f.relative_to(ROOT.parent).as_posix():digest(f) for f in files}==proof['checked']
    assert len(proof['positions'])==len(files)>=81
    assert set(p[0] for p in proof['positions'])>=set(legacy.ORDER+['Archive'])
    assert [p[3] for p in proof['positions']].count(51)>0
    return report


def storage():
    """Inspect only captures created here. No removal or recycle operations.
    Keep storage state distinct from the verdict on the game and movie.
    """
    import csv
    takes={}
    for label in ('chapter','seventh'):
        base=OUT/label
        folder=runner.WORK/('raw-'+label)
        final=digest(base/'chapter.mp4')
        proof=data(base/'proof.json')
        take=data(base/'capture.json')
        assert final==proof['sha256'] and proof['bytes']==(base/'chapter.mp4').stat().st_size
        assert (not proof['issues'])==(label=='seventh')
        manifest=base/'intermediates.csv'
        with manifest.open(encoding='utf-8-sig') as src:
            entries=list(csv.DictReader(src))
        expected=['chapter.wav',*[f'chapter{i:08d}.png' for i in range(take['frames'])],'chapters-stereo.flac']
        assert expected==[entry['name'] for entry in entries]
        volume=sum(int(row['size']) for row in entries)
        assert volume==take['bytes']+int(entries[-1]['size'])
        assert folder.resolve()==folder
        receipt=base/'cleanup.json'
        if receipt.is_file():
            tidy=data(receipt)
            assert take['frames']==tidy['frames'] and tidy['removed'] and tidy['verified_mp4']==final
            assert tidy['manifest']==digest(manifest)
            assert tidy['files']==take['frames']+2 and tidy['capture_bytes']==take['bytes']
            assert tidy['bytes']==volume>take['bytes']
            assert not folder.exists() or not list(folder.iterdir())
            takes[label]=tidy
        else:
            # Approval review declined removal. Inspect every retained hash,
            # including the earlier draft. Never report these bytes as freed.
            assert {p.name for p in folder.iterdir()}==set(expected)
            for row in entries:
                p=folder/row['name']
                assert p.is_file() and p.resolve()==p and p.stat().st_size==int(row['size'])
                assert digest(p)==row['hash'],p
            takes[label]=dict(removed=False,files=len(entries),bytes=volume,freed=0,
                manifest=digest(manifest),verified_mp4=final,target=str(folder))
    return dict(takes=takes,clean=all(t['removed'] for t in takes.values()),
                retained_bytes=sum(t['bytes'] for t in takes.values() if not t['removed']))


def checkout():
    head=legacy.git('rev-parse','HEAD')
    folder=next(p.parent for p in sorted(OUT.glob('checkout*/checkout.json'),reverse=True) if data(p)['commit']==head)
    info=data(folder/'checkout.json')
    assert info['commit']==head
    assert info['files']==len(legacy.git('ls-files','-z').rstrip('\0').split('\0'))
    assert info['imports']==1051 and info['removed_temporary_checkout']
    assert info['smoke']==39 and info['added']==[] and info['changed']==[]
    for key in ('smoke','prepare'):
        f=folder/(key+'.log')
        assert info[key+'_sha256']==digest(f)
        text=log(f,False)
        if key=='smoke':
            assert 'ForestRPG smoke PASS' in text and 'ENSEMBLE PASS' in text
        else:
            assert '4.7.2.stable' in text
    return info


def launch():
    folder=OUT/'pixels-launcher'
    for session in ('prepare','source','standalone'):log(folder/(session+'.log'),False)
    summary=log(folder/'smoke.log',False)
    assert 'ForestRPG smoke PASS' in summary and 'ENSEMBLE PASS' in summary
    assert 'PACING PASS' in summary and 'MATTE PASS' in summary
    shortcut=data(folder/'shortcuts.json')
    assert shortcut['standalone']['exit']==0 and shortcut['standalone']['title']==pack.TITLE
    assert Path(shortcut['standalone']['path'])==pack.DELIVERY/pack.PACKAGE/pack.GAME
    assert shortcut['source']['exit']==0 and shortcut['source']['title']
    assert shortcut['launcher']==digest(ROOT/'Play.cmd')
    for name in ('source','standalone'):
        game_log=runner.WORK/shortcut[name]['log']
        assert game_log.resolve().is_relative_to(runner.WORK.resolve())
        assert digest(game_log)==shortcut[name]['sha256']
        log(game_log,False)
    return shortcut


def main():
    if not __debug__:raise RuntimeError('Enable assertions')
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument('--native')
    args.add_argument('--wasapi-log',type=Path,
                      help='Additionally require a fresh concert, library and ray Windows loopback pass')
    args.add_argument('--verify',action='store_true')
    args.add_argument('--require-clean',action='store_true',help='Also require recording intermediates to be removed')
    opts=args.parse_args()
    source=chapter(False)
    mounted=chapter(True)
    assert source['legacy']['materials']==mounted['legacy']['materials']
    assert source['legacy']['hike']['stamps']==mounted['legacy']['hike']['stamps']
    assert source['end']==mounted['end'] and source['battles']==mounted['battles']
    assert source['balance']==mounted['balance'] and source['chess']==mounted['chess']
    log(SRC/'import.log',False)
    results=dict(source=source,shipped=mounted,history=prior_releases(),
                 realtime={k:legacy.performance(k,'pixels-timing-') for k in ('high','standard')},
                 stations={k:stations(k) for k in ('high','standard')},
                 veteran=veteran(),afterword=afterword(),game=windows(opts.native),launch=launch(),show=media(),type_sizes=letter_widths(),
                 repository=repo(),cold_boot=checkout(),atlas=atlas(),chart=chart(),recording_storage=storage())
    results['second_route']=repeat_runs()
    exe=results['game']['package']['sha256']
    results['interruption']=interrupted_run()
    results['second_audio']=followup_audio()
    results['internal_mix']=master_audio(exe)
    results['logs']=dict(legacy.logs)
    if opts.wasapi_log:
        extra=recovery_audio(exe,opts.wasapi_log)
    path=OUT/'acceptance.json'
    if opts.verify:
        assert json.loads(json.dumps(results))==data(path)
    else:
        entry=json.dumps(results,ensure_ascii=False,indent=2)+'\n'
        with path.open('x',encoding='utf8',newline='\n') as stream:
            stream.write(entry)
    status=results['recording_storage']
    print('Recording storage',status['retained_bytes'],'bytes retained. Clean:',status['clean'])
    if opts.require_clean and not status['clean']:raise SystemExit('Recording cleanup pending')
    print('Native Windows suite passed:',results['game']['native']['stamp'])
    print('Additional Windows audio repeat NOT PASSED:',results['second_audio']['note'])
    print('Independent internal game mix passed. This does not measure the output endpoint.')
    if opts.wasapi_log:print('Additional full Windows loopback passed:',extra['stamp'])
    print('STAGE 10 GAME PASS',len(FULL),'source + mounted,',len(results['logs']),'logs,',results['repository']['commit'])
    print(path,digest(path))

if __name__=='__main__':main()
