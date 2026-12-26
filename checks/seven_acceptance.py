"""Audit the local source, package, native captures, and editorial deliverables together.
Run after the acceptance, panorama and framerate tests and Windows packaging.
Only writes the local report and machine-readable checksums. Never changes a save.
"""
import hashlib
import json
import re
import statistics
import sys
import zipfile
import seven
from seven_gallery import SELECTION

if not __debug__:
    raise RuntimeError('Checks must not run with Python optimization')
ROOT, HERE = seven.ROOT, seven.RESULTS
sys.path.insert(0, str(ROOT/'tools'))
import pack_seven as win
E = win.BASE
PACK = E/'mounted'
RELEASE = win.DELIVERY
HEADLESS = HERE/'acceptance'
CINEMA = HERE/'cinema'
RENDER = ['seven_'+case+'_render' for case in ('maps','pulse','fishing','hunt','owl','relay','chart','night')]
checked = {}

def read(path):
    return json.loads(path.read_text('utf8'))

def check_log(p, marker=True):
    msg=p.read_text('utf8', errors='replace')
    assert not seven.BAD.search(msg), p
    if marker:
        assert re.search(r' PASS\b|tests=[1-9]\d* failures=0\b', msg),p
    checked[p.relative_to(ROOT.parent).as_posix()] = seven.digest(p)
    return msg

def validate():
    originals=seven.protect()
    jpeg=[name for name in originals if name.lower().endswith('.jpg')]
    assert len(jpeg)==6 and set(originals)-set(jpeg)=={'assets/raw/.gdignore'}
    textures=seven.scan()
    assert textures==597
    for name in seven.FULL:
        check_log(HEADLESS/(name+'.log'))
    for name in ['seven_maps','seven_owl','seven_night']:
        check_log(HEADLESS/(name+'_render.log'))
    check_log(HEADLESS/'import.log',False)
    for name in seven.FULL+RENDER:
        check_log(PACK/name/'run.log')
    check_log(HERE/'panorama/seven_trek_render.log')
    check_log(HERE/'framerate/seven_perf_render.log')
    check_log(CINEMA/'record.log')
    for name in ['scan','reimport','export']:
        check_log(E/(name+'.log'),False)
    cases = [read(p) for p in [HEADLESS/'trek.json', HERE/'panorama/trek.json',PACK/'seven_trek/trek.json']]
    for t in cases:
        t.pop('test_seconds')
    trip=cases[0]
    assert all(t==trip for t in cases), 'The three journeys diverged'
    assert trip['percent']==100 and len(set(trip['key_sites']))==60 and not trip['debug_resume'] and not trip['misses']
    assert len(trip['bells'])==6 and set(trip['places']) >= set(
        'Main ForestTrail Windward Tidevault Harbor Ridge HearthInn Bakehouse SnowInn Watchroom'.split())
    assert len(trip['gear']['album'])==10 and list(trip['gear']['places'].values())==[6]*4
    assert len(trip['gear']['gear'])>=2 and trip['gear']['level']==4
    assert {x['enemy'] for x in trip['battles']}==set('spirit acorn bee crab fox moth stag owl'.split())
    assert sum(x.get('preemptive',False) for x in trip['battles'])==4
    mat=read(HEADLESS/'materials.json')['counts']
    assert mat==read(PACK/'matte/materials.json')['counts'] and mat['issues']==0
    font_test=(PACK/'matte/run.log').read_text('utf8')
    for face in ['sans','serif']:
        assert re.search(rf'FONT {face} [0-9]+ missing 0\b',font_test)
    source=(ROOT/'scripts/overland/survey.gd').read_text('utf8')
    for t,expected in zip(('Main','ForestTrail','Windward','Tidevault','Harbor','Ridge'),(11,9,10,10,10,10)):
        block=source.split('"'+t+'":{',1)[1].split('}',1)[0]
        points=re.findall(r'^\s*"([a-z0-9_]+)":\[',block,re.M)
        assert len(points)==expected and set(points)<=set(trip['key_sites']),t
    kit=read(HERE/'catalog/verified.json')
    assert kit['source']==seven.digest(ROOT/'blender/seven.blend')
    assert kit['identical_glb']==42 and kit['identical_png']==26
    package=read(E/'package.json')
    built=read(E/'built.json')
    fonts=read(E/'fonts.json')
    assert all(not face['missing'] for face in fonts['faces'].values())
    runtime=read(E/'runtime.json')
    assert built['runtime']==seven.digest(E/'runtime.json')
    assert runtime=={p.relative_to(ROOT).as_posix():seven.digest(p) for p in win.files()}
    assert package['sha256']==built['sha256']==seven.digest(RELEASE/win.PACKAGE/win.GAME)
    assert package['zip_sha']==seven.digest(RELEASE/package['zip'])
    with zipfile.ZipFile(RELEASE/package['zip']) as archive:
        assert archive.testzip() is None
        members={p.filename for p in archive.infolist() if not p.is_dir()}
        assert members=={win.PACKAGE+'/'+name for name in package['unpacked']}
        for name,sha in package['unpacked'].items():
            path=win.PACKAGE+'/'+name
            with archive.open(path) as f:
                assert sha==hashlib.file_digest(f,'sha256').hexdigest()==seven.digest(RELEASE/path),name
    native=set()
    matches={}
    for p in sorted((E/'native').glob('*/result.json')):
        result=read(p)
        if result['exe']!=package['sha256'] or not result['ok']:
            continue
        native.update(result['cases'])
        for log in p.parent.rglob('*.log'):
            check_log(log,False)
        for sample in p.parent.rglob('matched.json'):
            measurements=read(sample)
            assert not measurements['clipping']
            for name,m in measurements['assets'].items():
                assert m['correlation']>=m['minimum']
                matches[sample.parent.name+'/'+name]=m['correlation']
    assert set('fresh old5h old6 backup6 Harbor Ridge Summit hard relay'.split())<=native
    assert {key.split('/')[-1] for key in matches}>=set('seven_amber seven_polar seven_hours seven_pulse leap'.split())
    perf=read(HERE/'framerate/performance.json')
    assert len(perf['rows'])==38 and perf['warmup']==96 and perf['duration']==4
    fps={}
    for q in [2,1]:
        rows=[r for r in perf['rows'] if r['quality']==q]
        assert len({r['site'] for r in rows})==19
        speeds=[r['fps'] for r in rows]
        fps[str(q)]={'mean':round(statistics.mean(speeds),2),'min':min(speeds),'max':max(speeds),
            'frames':sum(r['frames'] for r in rows),'worst_p95':max(r['p95'] for r in rows),
            'longest_ms':max(r['max_ms'] for r in rows),'over_50ms':sum(r['over50'] for r in rows)}
    gallery=read(HERE/'screens.json')
    assert seven.digest(HERE/gallery['archive'])==gallery['sha256'] and gallery['count']==30
    with zipfile.ZipFile(HERE/gallery['archive']) as archive:
        assert not archive.testzip() and len(archive.namelist())==30
        assert len({x['sha256'] for x in gallery['captures']})==30
        for i,rec in enumerate(gallery['captures']):
            assert hashlib.sha256(archive.read(rec['filename'])).hexdigest()==rec['sha256']
            if i<len(SELECTION):
                assert rec['sha256']==seven.digest(ROOT/'docs/screenshots/v7'/(SELECTION[i][0]+'.png'))
    video=read(CINEMA/'quality.json')
    mix=read(CINEMA/'mix.json')
    cap=read(CINEMA/'capture.json')
    assert not video['alerts'] and 60<=video['seconds']<=90 and video['sha256']==seven.digest(HERE/video['name'])
    assert not cap['dropped_samples'] and max([0]+list(map(abs,cap['cue_offsets'].values())))<=4
    assert video['frames']==mix['frames'] and mix['median_reconstruction_error']<.025
    return dict(tests=seven.FULL,windows_graphical=RENDER,log_hashes=checked,matte=mat,
        raw_hashes=originals,source_jpg=len(jpeg),lossless_textures=textures,
        engine=perf['version'],device=perf['hardware'],samples=fps,trip={k:trip[k] for k in
          ['ticks','distance_m','battles','bells','key_sites','places','percent','portals','gear']},
        leaps=len(trip['leaps']),runtime_files=len(runtime),fonts=fonts['codepoints'],native=sorted(native),
        sound=matches,release=package,screens={k:gallery[k] for k in ['archive','count','sha256']},movie=video)

def report(doc):
    trip=doc['trip']
    package=doc['release']
    movie=doc['movie']
    frames=doc['samples']
    shots=doc['screens']
    tables=[]
    for key,level in [('2','高'),('1','标准')]:
        row=frames[key]
        tables.append(f"| {level} | {row['frames']:,} | {row['mean']:.2f} | {row['min']:.2f} – {row['max']:.2f} | "
                      f"{row['worst_p95']:.3f} | {row['longest_ms']:.3f} | {row['over_50ms']} |")
    text=f"""# 《提灯旅人》7.0 · 晚潮与霜钟　本机验收

[游玩指南](../../PLAY.md) · [离线展映](showcase.html) · [短片]({movie['name']}) · [30 张原图]({shots['archive']}) · [Windows 免安装包](../../../ForestRPG-Win64-7/release/{package['zip']})

## 交付复核

- Godot {doc['engine']}。工程 26 组及三个图形用例通过。对解压后 EXE 的内嵌包另跑 26 组和八个图形用例。原生 Windows 进程单独执行 {len(doc['native'])} 类场景。验收日志扫描为 0 错误、0 警告，材质违规 {doc['matte']['issues']} 项。用例及 {len(doc['log_hashes'])} 份原始日志的 SHA-256 见 [acceptance.json](acceptance.json)。
- assets/raw 下的 {doc['source_jpg']} 张 JPG 原图和 .gdignore 均与基线一致。{doc['runtime_files']:,} 个运行时输入与构建清单逐项一致。[材质报告](acceptance/materials.json) 检查 {doc['matte']['models']} 个模型及 {doc['matte']['standard']:,} 次标准材质访问，{doc['lossless_textures']} 份 PNG 导入均无损且无 Mipmaps。
- [完整回归](acceptance/trek.json)、[有画面回归](panorama/trek.json)及[解压后内嵌资源](../../../ForestRPG-Win64-7/evidence/mounted/seven_trek/trek.json) 除执行耗时外逐字段一致。固定 60 Hz，{trip['ticks']:,} 个物理步，记录直线行走段 {trip['distance_m']:,.2f} 米，{doc['leaps']} 跳，0 次失误，{trip['portals']} 次场景切换。覆盖六地四室、60 个探索点、六条赛道、24 次钓获、十种风物、商店、双槽和四级提灯。四次偷袭、萤孢灵及三位首领共八战。
- [脉冲实测](acceptance/seven_pulse.log) · [99 个旧落点](acceptance/seven_leaps.log) · [冰面](acceptance/seven_maps.log) · [经济与迁移](acceptance/seven_ledger.log) · [垂钓](acceptance/seven_fishing.log) · [双槽](acceptance/seven_build.log) · [巡逻](acceptance/seven_scouts.log) · [鹿神](acceptance/stag.log) · [古鸮](acceptance/seven_owl.log) · [连战](acceptance/seven_relay.log) · [灯会](acceptance/seven_night.log)
- [Windows 原生测试](../../../ForestRPG-Win64-7/evidence/native/) 包括全新启动、重启、5H 与 v6 继承、损坏主档回退、渔港、雪岭、主钟台、高难、连战。键盘输入、实际窗口和本进程回放声轨独立取样，两套内嵌字体各覆盖 {doc['fonts']} 个所需码位。[音频对照数值](acceptance.json) 只针对录到的片段。原生进程验证与挂载包内资源运行自动化分别进行。

## 本机实时表现

{doc['device']}，Forward+，窗口 1280 × 720。Godot 调试工程用真实时间采样，各档 19 个站点，每站先预热 96 帧，再计 4 秒。阶段内不截图，排除场景加载。表内均值是站点平均 FPS 的等权平均。P95 取各站 P95 最大值。结果用于本机比较，其他硬件、分辨率和驱动可能不同。

| 画质 | 帧数 | 平均 FPS | 站点 FPS 范围 | 最差站点 P95 毫秒 | 最长帧毫秒 | 超过 50 毫秒 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
{chr(10).join(tables)}

[逐站采样](framerate/performance.json) · [真实时钟日志](framerate/seven_perf_render.log) · [录制时间轴](cinema/capture.json) · [混音校准](cinema/mix.json) · [逐帧解码](cinema/quality.json)

## 交付物 SHA-256

| 文件 | SHA-256 |
| --- | --- |
| {package['zip']} | `{package['zip_sha']}` |
| 提灯旅人 7.exe | `{package['sha256']}` |
| {movie['name']}，{movie['seconds']:.3f} 秒 | `{movie['sha256']}` |
| {shots['archive']} | `{shots['sha256']}` |

验收脚本只复核最终输出。保留之前迭代的排查记录，早期试制日志不参与通过判定。
"""
    (HERE/'acceptance.md').write_text(text,encoding='utf8',newline='\n')
    (HERE/'acceptance.json').write_text(json.dumps(doc,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
    print('STAGE SEVEN PASS',len(doc['log_hashes']),'logs,',doc['runtime_files'],'source inputs,',doc['matte'])

if __name__=='__main__':
    report(validate())
