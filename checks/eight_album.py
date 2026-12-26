"""Build the local offline program from game captures, cue points and actual hero sheets.

    python -B checks/eight_album.py --preview
    python -B checks/eight_album.py

The preview is intentionally independent of the movie writer until the mix is ready.
"""
import json
from html import escape
import sys
from eight_chapters import PARTS, TIPS
from eight_gallery import SELECTION, HERE, DOCS, ALBUM, ROOT, digest

# These are test-only archives, never the player's save directory. Only the
# worn slots and lamp tier are missing from the six primary-stat snapshots.
SAVES = ROOT.parent / 'ForestRPG-8-work/userdata-clean/Godot/app_userdata/ForestRPG'
ARCHIVES = {
    'departure': ('镇西出发时', None),
    'forged 韧壳轻甲': ('轻甲锻成后', 'start'),
    'sixty': ('游遍六境后', 'world'),
    'victory Harbor_watch': ('王蟹战胜利后', 'sixcrowns'),
    'dual': ('旅店洗点后', 'legend'),
    'summit': ('深渊登顶后', 'ascended'),
}
MOVIE = HERE / 'Lantern-Traveler-8.mp4'
CINEMA = HERE / 'cinema'
DOWNLOAD = ROOT.parent / 'ForestRPG-Win64-8/release/Lantern-Traveler-8-Windows-x64.zip'
STILLS = '../../docs/screenshots/v8/'
ROUTE = [
    # Recorded progress mark, caption and preview still per MP4 chapter.
    ('departure',
     '木提灯、森林布篷和 42 枚林币。镇西果壳骑士的硬壳，可以留着做第一件轻甲。', 'foundry'),
    ('forged 韧壳轻甲',
     '首战 84 经验，升到二级。再从霞翅蜂手里收一块蜂蜡，在南河桥头打造韧壳轻甲。', 'promotion'),
    ('sixty',
     '跑完六条风铃赛道，点亮六地最后一处发现。路上的钓获、委托和战斗也都算进了经验。', 'gate'),
    ('victory Harbor_watch',
     '用「行商」多赚两成经验。在落日下击败珀壳王蟹，等级到达上限。接着去雪岭取绒毛。', 'crab'),
    ('dual',
     '用三位首领的信物铸出拂晓杖和守灯袍。旅店洗点后，把 19 点天赋分给剑杖与秘术。', 'dual'),
    ('summit',
     '一趟连战，四层各用 3、3、4、7 回合。新的 17 回合纪录与「星穹守灯人」称号一起写入手记。', 'awakening'),
]
FIELDS = [('hp','生命'), ('mp','魔力'), ('power','物攻'), ('magic','法攻'), ('guard','防御'), ('speed','速度')]


def read(f):
    return json.loads(f.read_text('utf8'))


def setup(mark, sheet, xp, gear):
    label, save = ARCHIVES[mark]
    if save is None:
        assert xp == 0 and sheet['rank'] == 1
        lamp, wear = 1, ['', '']
    else:
        # Only read named top-level fields of the isolated Godot fixture.
        # Some other dictionaries have integer keys and are not JSON.
        lines = (SAVES / f'route8_{save}.cfg').read_text('utf8').splitlines()

        def take(name):
            value, = [row.split(': ',1)[1].rstrip(',') for row in lines if row.startswith(f'"{name}": ')]
            return json.loads(value)

        assert [sheet['staff'],sheet['coat']] == take('worn')
        assert sheet['nodes'] == take('nodes') and xp == take('xp')
        lamp, wear = take('level'), take('slots')
    assert 1<=lamp<=4 and len(wear)==2
    slots = ''.join(str(gear.index(k)+1) if k else '0' for k in wear)
    stars = ''.join('0123456789ABCDEFGH'[k] for k in sheet['nodes']) or 'X'
    code = f"LT8-{sheet['rank']:02d}{sheet['staff']}{sheet['coat']}{lamp}{slots}-{stars}"
    return label, code


def timing(preview):
    if preview:
        from eight_cinema import select
        start = 0
        seq = []
        for key, a, b in select(read(HERE/'rehearsal/feature.json')['cues']):
            seq.append(dict(label=key, first=start, length=b-a))
            start += b-a
    else:
        seq = read(CINEMA/'chapters.json')
        metric = read(CINEMA/'quality.json')
        assert digest(MOVIE) == metric['sha256'] and not metric['alerts']
        assert metric['frames'] == sum(s['length'] for s in seq)
    assert len(seq) == len({s['label'] for s in seq}) and seq[0]['first'] == 0
    assert all(a['first'] + a['length'] == b['first'] for a,b in zip(seq,seq[1:]))
    assert [s["label"] for s in seq] == list(TIPS)
    return {part['label']:part['first'] for part in seq}, sum(s['length'] for s in seq)


def timestamp(frames):
    seconds = frames//60
    return f'{seconds//60:02d}:{seconds%60:02d}'


def build(preview=False):
    cue, total = timing(preview)
    log = read(HERE/'m6_render/wayfarer.json' if preview else CINEMA/'wayfarer.json')
    gear = list(read(HERE/'tables/planner.json')['gear'])
    assert log['passed'] and log['profile']['best_tower'] == [3,3,4,7]
    assert ALBUM.is_file() and DOWNLOAD.is_file() and (HERE/'planner.html').is_file()
    records = {row['event']:row for row in log['milestones']}
    tracks = []
    for (key,name),(mark,caption,picture) in zip(PARTS.items(),ROUTE,strict=True):
        m = records[mark]
        stats = [m['sheet'][k] for k,_ in FIELDS]
        label, code = setup(mark, m['sheet'], m['xp'], gear)
        tracks.append(dict(stamp=label, code=code, at=cue[key]/60, name=name, time=timestamp(cue[key]), level=m['sheet']['rank'],
                           xp=m['xp'], caption=caption, stats=stats, picture=picture))
    assert all(a['at'] < b['at'] for a,b in zip(tracks,tracks[1:]))
    assert tracks[-1]['stats'][:2] == [738,132]
    assert all((DOCS/(key+'.png')).is_file() for key,*_ in SELECTION)
    gallery = '\n'.join(
        f'<button class="still" aria-label="放大{escape(label)}">'
        f'<img loading="lazy" alt="{escape(label)}" width="1280" height="720" src="{STILLS}{key}.png">'
        f'<span><i>{i:02d}</i>{escape(label)}</span></button>'
        for i,(key,label,*_) in enumerate(SELECTION,1))
    preview_name = 'preview.html' if preview else 'showcase.html'
    shots = [[frame/60, timestamp(frame), key, TIPS[key]] for key,frame in cue.items()]
    html = PAGE.replace('%%GALLERY%%', gallery).replace('%%TRACKS%%', json.dumps(tracks, ensure_ascii=False))
    html = html.replace('%%SHOTS%%', json.dumps(shots, ensure_ascii=False))
    html = html.replace('%%VIDEO%%', '' if preview else f'src="{MOVIE.name}"')
    html = html.replace('%%FILM%%', MOVIE.name).replace('%%ALBUM%%', ALBUM.name)
    html = html.replace('%%DURATION%%', timestamp(total)).replace('%%DOWNLOAD%%', DOWNLOAD.name)
    html = html.replace('%%STATS%%', json.dumps([n for _,n in FIELDS], ensure_ascii=False))
    assert '%%' not in html
    (HERE / preview_name).write_text(html, encoding='utf8', newline='\n')
    print(preview_name, len(ROUTE), 'chapters,', len(SELECTION), 'stills,', total, 'frames')


PAGE = r"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>星穹与炉火 · 提灯旅人</title>
<link rel="icon" href="../../assets/ui/lamp.png">
<style>
:root{color-scheme:dark;--paper:#fbebce;--sun:#f9c879;--moss:#79d6bc;--dim:#adc0bf;--hair:#344541;
--serif:"STZhongsong","Songti SC","Noto Serif CJK SC","SimSun",serif;--count:Georgia,"Times New Roman",serif}
*{box-sizing:border-box}
body{margin:0;font:15px/1.65 "Microsoft YaHei","PingFang SC",sans-serif;letter-spacing:.035em;
color:var(--paper);background:radial-gradient(ellipse at 78% 0,#16404188,transparent 55rem),
radial-gradient(ellipse at 8% 67%,#151f22,transparent 43rem),#091317}
a{color:inherit;text-decoration:none}a:hover,.sun{color:var(--sun)}
img{display:block;max-width:100%;height:auto}
button{font:inherit;letter-spacing:inherit;text-align:inherit;color:inherit;border:0;background:none;padding:0;cursor:pointer}
button:focus-visible,a:focus-visible{outline:2px solid var(--moss);outline-offset:4px}
main,header,footer{max-width:1400px;margin:auto;width:92%}
header,nav,footer,.top,.chapter,.minor,.group{display:flex;align-items:center}
header,footer,.top,.minor,.group{justify-content:space-between}
header{min-height:74px;border-bottom:1px solid var(--hair)}
.brand{font:700 21px var(--serif);display:flex;align-items:center;gap:12px;letter-spacing:.15em}
.brand img,.stamp{width:38px;image-rendering:pixelated;filter:drop-shadow(0 0 14px #ffc46466)}
.brand em{font:14px var(--serif);color:var(--dim);letter-spacing:.24em;padding-left:16px;border-left:1px solid #877859}
nav{gap:26px;font-size:14px;color:#dfdfd1}
.box{display:inline-flex;align-items:center;gap:12px;border:1px solid #b99558;border-radius:3px;
font-size:14px;padding:8px 17px;background:linear-gradient(110deg,#513d2199,#392b1770);color:var(--sun)}
.box:hover{background:#fcc879;color:#181d1b}
.box svg{width:17px}
.decor{position:absolute;inset:0 0 auto 0;z-index:-1;height:480px;overflow:hidden;pointer-events:none}
.decor svg{position:absolute;left:36%;width:min(64%,770px);height:auto;top:-120px;color:#bd9868;opacity:.52}
.top{padding:32px 0 24px;align-items:end}
.rubric{display:flex;align-items:center;gap:13px;color:var(--sun);font-size:12px;letter-spacing:.22em}
.rubric:before{content:"";display:block;width:7px;height:7px;background:var(--sun);transform:rotate(45deg);box-shadow:0 0 12px #efb26080}
h1,h2,h3,p{margin:0}
h1,h2,h3{font-family:var(--serif);font-weight:700}
h1{font-size:clamp(32px,3.65vw,62px);line-height:1.22;letter-spacing:.13em;margin-top:8px}
.top a{color:#d4ddd8;font-size:14px;display:inline-flex;align-items:center;gap:10px}
.top a:hover,.minor a:hover{color:var(--sun)}
.top b{font:18px var(--count);font-variant-numeric:lining-nums tabular-nums;color:var(--sun)}
.stage{display:grid;grid-template-columns:minmax(0,3.1fr) minmax(294px,1fr);background:#0d1c20;
border:1px solid #775d37;box-shadow:0 16px 44px #05090c69;position:relative}
.player{position:relative;aspect-ratio:16/9;background:#050809;align-self:center}
video{display:block;width:100%;height:100%;position:absolute;inset:0}
#start{position:absolute;inset:0;display:flex;align-items:flex-end;padding:4.5%;
background:linear-gradient(transparent 70%,#030a1499)}
#start strong{background:#0a181bea;display:flex;gap:15px;align-items:center;padding:11px 20px 11px 15px;
border:1px solid #dfb771;font-size:14px;letter-spacing:.16em;box-shadow:0 0 30px #10111255}
#start:hover strong{background:#263c3b}
#start b{display:grid;place-items:center;border-radius:100%;background:var(--sun);width:34px;height:34px}
#start b:before{display:block;content:"";width:0;height:0;border-style:solid;border-width:6px 0 6px 10px;border-color:transparent transparent transparent #1a211e;margin-left:2px}
[hidden]{display:none!important}
.index{border-left:1px solid #755e3d;display:flex;flex-direction:column;min-height:0}
.group{padding:5% 7%;border-bottom:1px solid var(--hair);color:var(--sun);font:700 18px var(--serif);letter-spacing:.15em}
.group small{font:13px var(--count);letter-spacing:.14em;color:var(--dim)}
#tracks{display:grid;grid-template-rows:repeat(6,1fr);flex:1}
.chapter{position:relative;padding:9px 7%;gap:7%;border-bottom:1px solid #26383a}
.chapter:last-child{border-bottom:none}
.chapter:before{content:"";width:5px;height:5px;transform:rotate(45deg);background:#617267}
.chapter[aria-current="true"]{color:var(--sun);background:linear-gradient(90deg,#473922de,#1b2623);box-shadow:inset 3px 0 #eebb68}
.chapter[aria-current="true"]:before{background:var(--sun);box-shadow:0 0 10px #e4ad5d}
.chapter:hover{background-color:#203c3c;color:#ffe4af}
.chapter time{margin-left:auto;font:14px var(--count);font-variant-numeric:lining-nums tabular-nums;color:#b2c4bf;letter-spacing:.06em}
.chapter[aria-current="true"] time{color:var(--sun)}
.sheet{display:grid;grid-template-columns:auto minmax(220px,1fr) minmax(300px,.88fr);gap:4%;align-items:center;padding:26px 0 30px;
border-bottom:1px solid #435047}
.hero{display:flex;align-items:center;gap:12px}
.hero img{width:74px;image-rendering:pixelated;filter:drop-shadow(0 2px 12px #ffa63a60)}
.hero span,.note{font-size:12px;color:var(--dim);letter-spacing:.12em}
.level{font:34px/1.3 var(--count);color:#ffd389;white-space:nowrap}
h3{font-size:20px;letter-spacing:.12em;margin-bottom:6px}
.storyhead{display:flex;align-items:baseline;gap:10px;flex-wrap:wrap;justify-content:space-between}
#try{color:var(--sun);font-size:13px;white-space:nowrap;letter-spacing:.08em}
#try:hover{color:var(--moss);text-decoration:underline;text-underline-offset:4px}
#account{font-size:14px;line-height:1.85;color:#c6d6d1;max-width:40em}
#stats{display:grid;grid-template-columns:repeat(3,1fr);row-gap:13px}
#stats div{padding:0 12%;border-left:1px solid var(--hair);line-height:1.35}
#stats b{font:25px var(--count);margin-right:8px}
#stats small{font:12px var(--count);color:var(--moss)}
#stats span{display:block;font-size:12px;color:var(--dim);letter-spacing:.15em}
.guide{border-bottom:1px solid var(--hair)}
.guide summary,.beat{display:grid;align-items:baseline;column-gap:18px;row-gap:4px}
.guide summary{grid-template-columns:auto auto 1fr auto;padding:17px 0;cursor:pointer;list-style:none}
.guide summary::-webkit-details-marker{display:none}
.guide summary:after{content:"＋";font:17px var(--serif);color:var(--sun)}
.guide[open] summary:after{content:"−"}
.guide summary strong{font:700 16px var(--serif);color:var(--sun);letter-spacing:.09em}
.guide summary:focus-visible{outline:2px solid var(--moss);outline-offset:3px}
#counter,.beat time{color:var(--moss);font:15px var(--count);font-variant-numeric:tabular-nums}
#sub{color:var(--dim);border-left:1px solid var(--hair);padding-left:18px;font-size:14px}
#moments{display:grid;grid-template-columns:1fr 1fr;gap:0 4%;padding:0 0 24px}
.beat{grid-template-columns:48px auto 1fr;padding:11px 6px;border-top:1px solid #324446;gap:2px 10px}
.beat b{font:16px var(--serif)}
.beat span{font-size:13px;color:var(--dim);grid-column:2/-1;line-height:1.6}
.beat[aria-current=true],.beat:hover{background:#143030;color:var(--sun)}
.beat[aria-current=true] b:after{content:"  ◂"}
.plates{padding:44px 0}
.minor{margin-bottom:22px;gap:18px}
.minor h2{font-size:29px;letter-spacing:.1em}
.minor a{color:#ecc989;font-size:14px}
#album{display:grid;grid-template-columns:repeat(4,1fr);gap:24px 16px}
.still img{border:1px solid #596056}
.still span{display:flex;align-items:baseline;padding-top:10px;gap:12px;font:16px var(--serif)}
.still i{font:italic 16px var(--count);color:var(--sun)}
.still:hover img{border-color:var(--sun)}
.still:hover span{color:var(--sun)}
footer{min-height:100px;border-top:1px solid var(--hair);color:var(--dim);font-size:13px;gap:20px;flex-wrap:wrap}
footer p{display:flex;align-items:center;gap:14px}
footer a{margin-right:16px}
dialog{width:min(96vw,calc((100dvh - 122px)*16/9),1280px);max-width:none;max-height:none;
padding:0;overflow:visible;border:1px solid #927543;background:#081316;color:var(--paper)}
dialog::backdrop{background:#01090bf0}
body:has(dialog[open]){overflow:hidden}
#big{width:100%}
.bar{display:flex;align-items:center;gap:14px;padding:10px 14px;flex-wrap:wrap;font-size:14px}
.bar a{margin-left:auto;color:var(--sun)}
.bar button{border:1px solid var(--hair);padding:2px 12px;line-height:2}
.bar button:hover{color:var(--sun);border-color:var(--sun)}
#number{font:italic 18px var(--count);color:var(--sun)}
@media(max-width:1030px){
.stage{display:block}
.index{border-left:0;border-top:1px solid #755e3d}
.group{display:none}
#tracks{grid-template-rows:auto;grid-template-columns:repeat(3,1fr)}
.chapter{padding:14px 7%;border-right:1px solid #26383a}
.sheet{grid-template-columns:auto 1fr;gap:20px 8%}
#stats{grid-column:1/-1;grid-template-columns:repeat(6,1fr)}
#album{grid-template-columns:repeat(3,1fr)}
}
@media(max-width:730px){
header{min-height:65px}
nav{gap:18px;font-size:13px}
.brand em,.brand img,.fold{display:none}
.box{font-size:13px;padding:6px 10px;gap:8px}
.brand{font-size:18px}
.top{padding:24px 0 18px}
.top a{font-size:12px;gap:6px}
.top b{font-size:15px}
h1{letter-spacing:.065em}
.rubric{font-size:11px}
#tracks{grid-template-columns:repeat(2,1fr)}
.chapter{font-size:13px;padding:11px 6%;gap:8px}
.chapter time{font-size:12px;letter-spacing:0}
.chapter:before{width:4px;height:4px}
#start{align-items:flex-start;background:linear-gradient(#030a1488,transparent 35%)}
#start strong{font-size:13px;padding:5px 10px;gap:8px}
#start b{width:26px;height:26px}
.sheet{grid-template-columns:1fr;gap:14px;padding:20px 0}
#stats{grid-template-columns:repeat(3,1fr)}
#stats div{border-left:0;padding:0 8px 0 0}
#stats b{font-size:23px}
#account{font-size:13px}
.hero img{width:56px}
.hero{gap:10px}
.hero div{display:flex;align-items:baseline;gap:6px 12px;flex-wrap:wrap}
.level{font-size:27px}
.guide summary{grid-template-columns:auto 1fr auto;gap:6px 14px;padding:14px 0}
.guide summary:after{grid-area:1/3}
#sub{grid-column:1/-1;padding:0;border:none;font-size:13px}
#moments{grid-template-columns:1fr}
.plates{padding:34px 0}
.minor h2{font-size:22px}
.minor a{font-size:13px}
#album{grid-template-columns:repeat(2,1fr);gap:20px 10px}
.still span{gap:6px;font-size:14px;line-height:1.6}
.still i{font-size:14px}
footer{display:block;padding:20px 0}
footer p{margin-bottom:10px}
.bar{gap:6px;padding:10px}
.bar button{padding:3px 8px}
#caption{order:4;width:100%;padding-top:4px}
}
@media(max-width:365px){.chapter:before,.top b,nav>a:first-child{display:none}#start{padding:5% 3%}#start strong{font-size:12px;padding:3px 7px;letter-spacing:.04em}.chapter{padding:10px 5%}}
</style>
</head>
<body>
<div class="decor" aria-hidden="true">
<svg viewBox="0 0 740 550" fill="none" stroke="currentColor">
 <g opacity=".42">
 <circle cx="380" cy="325" r="232" stroke-width=".7"/>
 <circle cx="380" cy="325" r="221" stroke-width="3" stroke-dasharray="1 7"/>
 <circle cx="380" cy="325" r="212" stroke-width=".5"/>
 <ellipse cx="383" cy="331" rx="352" ry="123" transform="rotate(-28 383 331)"/>
 <path d="M33 245L158 258L200 180L272 224L345 142L438 217L516 152L675 193L722 121" stroke-width=".86"/>
 </g>
 <g fill="#d6b780"><circle cx="158" cy="258" r="2"/><circle cx="345" cy="142" r="2"/>
 <path d="M200 172L202 178L208 180L202 182L200 188L198 182L192 180L198 178Z"/>
 <circle cx="272" cy="224" r="3"/><circle cx="438" cy="217" r="1.8"/><circle cx="516" cy="152" r="2"/>
 <circle cx="675" cy="193" r="2"/><circle cx="722" cy="121" r="1.5"/></g>
</svg>
</div>
<header>
<div class="brand"><img alt="" src="../../assets/ui/lamp.png">提灯旅人<em>苍林之歌</em></div>
<nav aria-label="展映导航"><a href="#plates">实机图册</a><a class="fold" href="planner.html">配装试算</a><a class="fold" href="../../PLAY.md">游玩指南</a>
<a class="box" download href="../../../ForestRPG-Win64-8/release/%%DOWNLOAD%%"><svg fill="none" aria-hidden="true" viewBox="0 0 20 20" stroke="currentColor" stroke-width="1.5"><path d="M10 2v11m-5-5 5 5 5-5M3 12v5h14v-5"/></svg>Windows 试玩包</a>
</nav>
</header>
<main>
<section aria-labelledby="name">
<div class="top">
<div><p class="rubric">第八章　·　实机短片</p><h1 id="name">星穹与炉火</h1></div>
<a href="%%FILM%%" download><b>%%DURATION%%</b> 保存短片 ↓</a>
</div>
<div class="stage">
<div class="player">
<video id="play" %%VIDEO%% playsinline preload="metadata" controls poster="../../docs/screenshots/v8/clock.png" aria-label="从第一颗星到星穹守灯人"></video>
<button id="start" aria-label="播放实机短片"><strong><b></b>播放短片</strong></button>
</div>
<div class="index">
<div class="group">沿途纪事<small>60 FPS</small></div>
<div id="tracks" aria-label="按章节播放"></div>
</div>
</div>
<p role="status" id="notice" hidden></p>
<div class="sheet" aria-live="polite">
<div class="hero"><img alt="" src="../../assets/characters/hero/walk_S_01.png">
<div><span id="snapshot"></span><p class="level" id="level"></p><span id="xp"></span></div></div>
<div><div class="storyhead"><h3 id="nameplate"></h3>
<a id="try" href="planner.html" target="_blank" rel="noopener">试配这一套 ↗</a></div><p id="account"></p></div>
<div id="stats" aria-label="本段属性与开局相比的增量"></div>
</div>
<details class="guide">
<summary aria-label="逐镜玩法索引，展开即可跳转"><strong>逐镜看玩法</strong><span id="counter"></span><span id="sub"></span></summary>
<div id="moments"></div>
</details>
</section>
<section id="plates" class="plates" aria-labelledby="atlas">
<div class="minor"><h2 id="atlas">实机图册</h2><a href="%%ALBUM%%" download>全部 36 张原图 ↓</a></div>
<div id="album">%%GALLERY%%</div>
</section>
</main>
<dialog aria-label="实机原图" id="lightbox">
<img id="big" alt="">
<div class="bar"><span id="number"></span><span id="caption" aria-live="polite"></span>
<a href="#" target="_blank" rel="noopener" id="original">原图 ↗</a>
<button aria-label="上一张" id="previous">←</button><button aria-label="下一张" id="next">→</button>
<button aria-label="关闭图册" id="close">关闭</button></div>
</dialog>
<footer>
<p><img class="stamp" alt="" src="../../assets/ui/lamp.png">提灯旅人　·　星穹与炉火　8.0</p>
<div><a href="planner.html">配装试算</a><a href="../../PLAY.md">游玩指南</a><a href="../../docs/05_growth.md">成长手册</a><a href="acceptance.md">验收记录</a></div>
</footer>
<script>
"use strict";
const parts=%%TRACKS%%, fields=%%STATS%%, shots=%%SHOTS%%;
const $=selector=>document.querySelector(selector);
const film=$("#play"), trigger=$("#start"), info=$("#notice");
const gallery=$("#lightbox"), stills=[...document.querySelectorAll(".still")];
let active=-1, current=0, beat=-1;
function show(n){
  if(active===n)return;
  active=n;
  const item=parts[n];
  [...$("#tracks").children].forEach((button,i)=>button.setAttribute("aria-current",String(i===n)));
  $("#level").textContent="Lv. "+item.level;
  $("#xp").textContent="EXP　"+item.xp.toLocaleString("en-US");
  $("#nameplate").textContent=item.name;
  $("#snapshot").textContent=item.stamp;
  $("#try").href="planner.html#"+item.code;
  $("#try").setAttribute("aria-label","试配"+item.stamp+"的装备和天赋，在新标签页打开");
  $("#account").textContent=item.caption;
  $("#stats").innerHTML=fields.map((name,i)=>{
    const amount=item.stats[i], diff=amount-parts[0].stats[i];
    return "<div><span>"+name+"</span><b>"+amount+"</b>"+(diff?"<small>+"+diff+"</small>":"")+"</div>";
  }).join("");
  if(!film.hasAttribute("src") && n) film.poster="../../docs/screenshots/v8/"+item.picture+".png";
}
async function play(at=0){
  if(!film.hasAttribute("src")){
    follow(at);
    return;
  }
  info.hidden=true;
  try{
    if(film.getBoundingClientRect().top<0) film.scrollIntoView({block:"center"});
    film.currentTime=at;
    await film.play();
  }catch(err){
    if(err.name==="AbortError")return;
    info.textContent="此浏览器未能播放视频。请保存短片后用本地播放器打开。";
    info.hidden=false;
  }
}
for(const [n,{name,time}] of parts.entries()){
  const button=document.createElement("button");
  button.className="chapter";
  button.innerHTML="<span>"+name+"</span><time>"+time+"</time>";
  button.addEventListener("click",()=>play(parts[n].at));
  $("#tracks").append(button);
}
for(const [time,stamp,name,tip] of shots){
  const button=document.createElement("button");
  button.className="beat";
  button.innerHTML="<time>"+stamp+"</time><b>"+name+"</b><span>"+tip+"</span>";
  button.addEventListener("click",()=>play(time));
  $("#moments").append(button);
}
function follow(time){
  let n=0,i=0;
  while(n+1<parts.length && time+0.001>=parts[n+1].at)n++;
  while(i+1<shots.length && time+0.001>=shots[i+1][0])i++;
  show(n);
  if(beat===i)return;
  beat=i;
  $("#counter").textContent=String(i+1).padStart(2,"0")+" / "+shots.length;
  $("#sub").textContent=shots[i][3];
  [...$("#moments").children].forEach((e,k)=>e.setAttribute("aria-current",String(i===k)));
}
follow(0);
film.controls=false;
film.volume=.78;
film.addEventListener("timeupdate",()=>follow(film.currentTime));
film.addEventListener("seeked",()=>follow(film.currentTime));
film.addEventListener("play",()=>{trigger.hidden=true;film.controls=true;});
film.addEventListener("ended",()=>{
  film.controls=false;
  trigger.querySelector("strong").innerHTML="<b></b>再看一次";
  trigger.hidden=false;
});
trigger.addEventListener("click",()=>play(0));
$("#try").addEventListener("click",()=>film.pause());
function openStill(i){
  current=(i+stills.length)%stills.length;
  const src=stills[current].querySelector("img");
  $("#big").src=src.src;
  $("#big").alt=src.alt;
  $("#original").href=src.src;
  $("#number").textContent=(current+1).toString().padStart(2,"0")+" / "+stills.length;
  $("#caption").textContent=src.alt;
  if(!gallery.open){
    film.pause();
    gallery.showModal();
    $("#close").focus({preventScroll:true});
  }
}
stills.forEach((node,i)=>node.addEventListener("click",()=>openStill(i)));
$("#previous").onclick=()=>openStill(current-1);
$("#next").onclick=()=>openStill(current+1);
$("#close").onclick=()=>gallery.close();
gallery.addEventListener("click",event=>{if(event.target===gallery)gallery.close()});
gallery.addEventListener("keydown",event=>{
  if(event.key==="ArrowLeft"||event.key==="ArrowRight"){
    event.preventDefault();
    openStill(current+(event.key==="ArrowLeft"?-1:1));
  }
});
</script>
</body></html>
"""

if __name__ == '__main__':
    build('--preview' in sys.argv)
