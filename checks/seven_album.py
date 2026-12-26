"""Build the offline exhibition beside the local film, never inside a game export."""
from html import escape
import json
from seven_gallery import SELECTION, HERE, ALBUM

MOVIE = HERE / 'Lantern-Traveler-7.mp4'
SHOTS = '../../docs/screenshots/v7/'
AUDIO = '../../assets/audio/journey/seven_'
PACKAGE = '../../../ForestRPG-Win64-7/release/Lantern-Traveler-7-Windows-x64.zip'
STOPS = ['提灯旅人', '垂钓日冕龙鱼', '踏星渡水', '霜星雪岭', '融冰敲钟', '霜冠古鸮', '归帆灯会']
SIDES = [('amber', '晚潮', '琥珀湖畔', '01:08'), ('polar', '北风星屑', '霜星雪岭', '01:06'),
         ('hours', '霜钟', '古鸮战', '01:00'), ('lanterns', '归帆', '湖上灯会', '01:00')]

def exhibition():
    quality = json.loads((HERE/'cinema/quality.json').read_text('utf8'))
    cuts = json.loads((HERE/'cinema/chapters.json').read_text('utf8'))
    assert MOVIE.stat().st_size == quality['size'] and not quality['alerts']
    assert ALBUM.is_file() and (HERE/PACKAGE).is_file()
    minutes, seconds = divmod(int(quality['seconds']), 60)
    chapters = ''
    for c in cuts:
        if c['label'] not in STOPS:
            continue
        m, s = divmod(int(c['seconds']), 60)
        chapters += f'<button data-go="{c["seconds"]}"><span>{m:02}:{s:02}</span>{escape(c["label"])}</button>\n'
    assert chapters.count('data-go') == len(STOPS)
    songs = ''
    for i, (key, name, zone, duration) in enumerate(SIDES, 1):
        src = AUDIO + key + '.ogg'
        assert (HERE/src).is_file()
        songs += f'<button data-tune="{src}" aria-pressed="false"><span>0{i}</span><strong>{name}</strong><small>{zone}</small><time>{duration}</time><b aria-hidden="true">▶</b></button>\n'
    cards = ''
    for i, (key, name, _, __) in enumerate(SELECTION, 1):
        assert (HERE/SHOTS/(key+'.png')).is_file()
        cards += f'<button class="photo" data-name="{name}" aria-label="查看大图 · {name}"><img loading="lazy" width="1280" height="720" src="{SHOTS}{key}.png" alt="{name}"><span><i>{i:02}</i>{name}</span></button>\n'
    page = (PAGE.replace('@@FRAMES@@', cards).replace('@@CHAPTERS@@', chapters).replace('@@SONGS@@', songs)
            .replace('@@ROOT@@', SHOTS).replace('@@MOVIE@@', MOVIE.name).replace('@@ALBUM@@', ALBUM.name)
            .replace('@@ZIP@@', PACKAGE).replace('@@TIME@@', f'{minutes:02}:{seconds:02}'))
    assert '@@' not in page
    (HERE/'showcase.html').write_text(page, encoding='utf8', newline='\n')
    print('Local exhibition', len(SELECTION), 'photographs,', len(STOPS), 'chapters,', len(SIDES), 'tracks')

PAGE = r"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="theme-color" content="#0c171d">
<title>晚潮与霜钟 · 提灯旅人 7</title>
<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2016%2016'%3E%3Cpath%20fill='%23ce8f44'%20d='M6%200h4v2H6zM4%202h2v3H4zm6%200h2v3h-2zM2%204h12v2H2zm1%202h10v7H3zm-1%207h12v2H2z'/%3E%3Cpath%20fill='%23ffeb9c'%20d='M5%206h6v7H5z'/%3E%3C/svg%3E">
<style>
:root{color-scheme:dark;--leaf:#0b171d;--cloud:#fcf2d9;--cool:#afc3c4;--gold:#e6bc79;--line:#304147;--serif:"STSong","Songti SC","Noto Serif SC","SimSun",serif}
*{box-sizing:border-box}
body{margin:0;background:var(--leaf);color:var(--cloud);font:16px/1.75 "Microsoft YaHei",system-ui,sans-serif}
a,button{color:inherit;text-decoration:none}
button{cursor:pointer;border:none;background:none;font:inherit;padding:0}
button,a{touch-action:manipulation}
:focus-visible{outline:3px solid #ffdb8f;outline-offset:4px}
img,video,audio{display:block;width:100%;height:auto}
audio{height:40px}
h1,h2,h3,p{margin:0}
h1,h2,h3,.word,.tracklist strong{font-family:var(--serif);line-height:1.2}
.wrap{width:min(87%,1240px);margin:auto}
nav,nav .word,nav div,.actions,.cap,footer .wrap,.switches,.arrowrow{display:flex;align-items:center}
nav{justify-content:space-between;min-height:74px}
.word{font-size:22px;font-weight:bold;letter-spacing:.12em;gap:12px}
.word svg{width:27px;height:36px;filter:drop-shadow(0 0 8px #ffa32655)}
nav div{font-size:14px;gap:34px}
nav div a:hover,footer a:hover,.quiet:hover{color:var(--gold)}
.curtain{position:relative;isolation:isolate;overflow:hidden;min-height:clamp(510px,72vh,830px);display:flex;flex-direction:column;justify-content:center;border-block:1px solid #fdd8924a;background:#172126}
.curtain>img,.curtain:after{position:absolute;inset:0;width:100%;height:100%;z-index:-1;object-fit:cover;object-position:50% 58%}
.curtain>img{width:81%;left:auto}
.curtain:after{content:"";background:linear-gradient(90deg,#071219 3%,#071219 19.3%,#071219a6 34%,#07121904 62%),linear-gradient(transparent 65%,#08151be0)}
.curtain .wrap{margin:0 auto;padding:64px 0 93px}
.kicker{color:var(--gold);font-size:13px;letter-spacing:.19em;font-weight:600}
.kicker:before{content:"";display:inline-block;width:34px;height:1px;background:currentColor;vertical-align:middle;margin-right:14px}
h1{margin:23px 0;font-weight:bold;font-size:clamp(67px,7.2vw,112px);letter-spacing:.08em;line-height:1.07;text-shadow:0 4px 30px #09151d}
h1 span{display:block}
h1 em{font-size:.57em;vertical-align:.21em;color:var(--gold);font-style:normal;margin-right:.27em}
.lead{font-size:16px;color:#f1e7ce;letter-spacing:.06em;text-shadow:0 1px 5px #02101c,0 1px 18px #111}
.actions{gap:28px;margin-top:32px;font-size:15px}
.primary{display:inline-flex;align-items:center;justify-content:center;background:#f3cd8e;color:#211e18;font-weight:650;padding:13px 23px;gap:20px;border-radius:2px}
.primary:hover{background:#ffe5b4}
.primary svg{height:14px;width:13px}
.quiet{border-bottom:1px solid #e9d8aa8c;padding:8px 0;letter-spacing:.04em}
.switches{position:absolute;right:6.5%;bottom:20px;gap:18px;font-size:14px;color:#ffffffc9}
.switches button{padding:6px 0;text-shadow:1px 2px 6px #071219}
.switches button:before{content:"";display:inline-block;transform:rotate(45deg);border:1px solid currentColor;width:6px;height:6px;vertical-align:.15em;margin-right:9px}
.switches [aria-pressed=true]{color:#ffe0a2}
.switches [aria-pressed=true]:before{background:currentColor}
section{padding:82px 0 0;scroll-margin-top:-32px}
.cap{justify-content:space-between;gap:15px;flex-wrap:wrap;margin-bottom:25px}
h2{font-size:clamp(31px,3.5vw,52px);letter-spacing:.07em}
.cap .kicker{margin-bottom:10px}
.cap .quiet{font-size:14px;color:var(--gold);align-self:flex-end}
video{background:#060c11;aspect-ratio:16/9}
#chapters{display:grid;grid-template-columns:repeat(7,1fr)}
#chapters button{text-align:left;font-size:14px;border-top:2px solid var(--line);padding:14px 0 8px 8px;color:var(--cool)}
#chapters button[aria-current],#chapters button:hover{border-color:var(--gold);color:var(--cloud)}
#chapters span,.photo i,time,.tracklist span,footer small,.folio{font:13px/1.6 Consolas,monospace;letter-spacing:.09em;color:var(--gold)}
#chapters span{display:block}
#music{display:grid;grid-template-columns:1.1fr 1fr;gap:8%;align-items:center}
#music .record{position:relative;aspect-ratio:1.7;display:flex;align-items:end;background:linear-gradient(transparent 31%,#091920e3),url("@@ROOT@@regatta.png") 50% 47%/cover}
.record div{padding:6%;width:100%}
.record p{font:14px/1.5 var(--serif);letter-spacing:.13em;margin:18px 0;color:#ffdda0}
.tracklist h2{margin:14px 0 20px}
.tracklist button{display:grid;width:100%;grid-template-columns:2em 1fr 1fr 4em 2em;align-items:center;gap:10px;text-align:left;min-height:59px;border-top:1px solid var(--line)}
.tracklist button:hover,.tracklist button[aria-pressed=true]{background:#f5d0870a;color:var(--gold)}
.tracklist strong{font-size:19px}
.tracklist b{font-size:11px;text-align:center}
.tracklist small{color:var(--cool)}
time{color:var(--cool)}
#prints{display:grid;grid-template-columns:repeat(3,1fr);gap:24px 18px}
.photo{text-align:left;min-width:0}
.photo span{display:block;font-size:15px;padding:9px 0}
.photo i{margin-right:12px}
.photo img{outline:1px solid #aa996535;outline-offset:-1px}
.photo:hover img{outline-color:var(--gold)}
.photo:hover{color:var(--gold)}
#take{display:flex;align-items:center;justify-content:space-between;gap:32px;padding:55px 0;margin-top:74px;border-block:1px solid var(--line)}
#take h2{margin-bottom:13px}
#take p{color:var(--cool);font-size:15px}
#take .actions{margin:0;flex-shrink:0}
footer .wrap{justify-content:space-between;gap:12px;padding:32px 0;color:var(--cool);font-size:14px}
footer .wrap div{display:flex;gap:24px}
dialog{padding:0;max-width:min(1280px,94vw,calc((100dvh - 100px)*1.777));border:0;background:var(--leaf);color:inherit;width:100%;overflow:visible}
dialog::backdrop{background:#03070bf5}
.arrowrow{justify-content:space-between;font-size:15px;padding-left:10px}
.arrowrow div{display:flex;gap:9px}
.arrowrow button{min-width:44px;padding:10px 0;font-size:20px;color:var(--gold)}
.arrowrow button:hover{background:var(--line)}
@media(max-width:950px){
#music{gap:4%;grid-template-columns:1fr 1.3fr}
#music .record{height:100%;aspect-ratio:auto}
#chapters{grid-template-columns:repeat(4,1fr)}
#prints{grid-template-columns:repeat(2,1fr)}
nav div{gap:20px}
#take{flex-wrap:wrap}
}
@media(max-width:700px){
.wrap{width:90%}
nav{min-height:63px}
.word{font-size:17px;gap:7px}
.word svg{width:22px}
nav div{gap:18px;font-size:13px}
nav .mobilehide,.folio{display:none}
.curtain{min-height:0;justify-content:flex-end}
.curtain>img{inset:0;width:100%;height:58%;object-position:center}
.curtain:after{background:linear-gradient(0deg,#071219 0%,#071219 42%,#071219cd 49%,#07121900 67%)}
.curtain .wrap{padding:max(215px,55vw) 0 83px}
.curtain .kicker{color:#ffd78e;text-shadow:0 2px 7px #030909}
h1{display:flex;gap:4px;font-size:clamp(40px,11vw,61px);margin:17px 0 15px}
.lead{font-size:14px}
.actions{gap:19px;margin-top:24px;font-size:14px}
.primary{padding:12px 17px;gap:9px}
.switches{font-size:13px;gap:16px;right:auto;left:5%}
section{padding:50px 0 0}
#music{display:flex;flex-direction:column-reverse;gap:16px}
#music .record{aspect-ratio:1.45}
.tracklist,.record{width:100%}
.tracklist button{gap:5px;grid-template-columns:1.7em 1.35fr 1fr 3.5em 1.5em}
.tracklist strong{font-size:17px}
#chapters{grid-template-columns:repeat(3,1fr)}
#chapters button{padding:9px 0;font-size:13px}
.cap{gap:12px;margin-bottom:17px}
.cap .quiet{font-size:13px;padding:6px 0}
#prints{gap:15px 10px}
.photo span{font-size:13px;padding:6px 0}
.photo i{display:none}
#take{padding:35px 0;margin-top:49px;gap:22px}
#take p{font-size:13px}
footer .wrap{flex-wrap:wrap}
.arrowrow{font-size:13px}
.arrowrow div{gap:0}
}
</style>
</head>
<body id="start">
<header class="wrap">
<nav aria-label="展映目录">
<a href="#start" class="word">
<svg viewBox="0 0 18 24" aria-hidden="true" shape-rendering="crispEdges">
<path fill="#bf8641" d="M6 0h6v2H6zM4 2h2v5H4zm8 0h2v5h-2zM2 6h14v3H2zM0 8h18v2H0zM2 10h2v9H2zm12 0h2v9h-2zM0 18h18v2H0zm3 2h12v2H3zm5 2h2v2H8z"/>
<path fill="#ffb143" d="M4 10h10v8H4zM6 6h6v2H6z"/>
<path fill="#fff1a6" d="M8 10h2v3h2v5H6v-4h2z"/></svg>
提灯旅人</a>
<div><a href="#film">短片</a><a href="#music">原声</a><a href="#photos">图册</a><a href="#take" class="mobilehide">下载</a></div>
</nav>
</header>
<main>
<div class="curtain">
<img src="@@ROOT@@harbor.png" alt="落日下的港口，提灯旅人独自站在栈桥尽头" id="scene">
<div class="wrap">
<p class="kicker">苍林之歌　/　第七章</p>
<h1>晚潮<span><em>与</em>霜钟</span></h1>
<p class="lead">提灯越过九秒星桥，<br>去听雪山上失落的第三声钟鸣。</p>
<div class="actions">
<button type="button" id="play" class="primary"><svg viewBox="0 0 10 12" aria-hidden="true"><path d="M1 0L10 6L1 12Z" fill="currentColor"/></svg>播放短片　@@TIME@@</button>
<a href="#take" class="quiet">下载游戏 ↓</a>
</div>
</div>
<div class="switches" aria-label="切换封面" role="group">
<button aria-pressed="true" data-cover="harbor">琥珀湖畔</button><button aria-pressed="false" data-cover="ridge">霜星雪岭</button><button aria-pressed="false" data-cover="regatta">归帆灯会</button>
</div></div>
<div class="wrap">
<section id="film">
<div class="cap"><div><p class="kicker">01　/　实机短片　·　60 FPS</p><h2>从落日到零点</h2></div>
<a href="@@MOVIE@@" class="quiet" download>保存影片　↓</a></div>
<video controls preload="metadata" playsinline poster="@@ROOT@@bridge.png" src="@@MOVIE@@" aria-label="晚潮与霜钟实机短片"></video>
<div id="chapters" role="group" aria-label="跳至片中章节">
@@CHAPTERS@@</div>
</section>
<section id="music">
<div class="record"><div>
<p id="now" aria-live="polite">晚潮　·　琥珀湖畔</p>
<audio controls preload="metadata" loop aria-label="原声试听"></audio>
</div></div>
<div class="tracklist"><p class="kicker">02　/　原声选听</p><h2>沿途听见的歌</h2>
@@SONGS@@</div>
</section>
<section id="photos">
<div class="cap"><div><p class="kicker">03　/　六地相簿</p><h2>旅人留下的光</h2></div>
<a class="quiet" href="@@ALBUM@@" download>打包下载 30 张 PNG　↓</a></div>
<div id="prints">@@FRAMES@@</div>
</section>
<section id="take">
<div><h2>轮到你提灯了</h2>
<p>Windows x64　·　免安装版 7.0<br>完整解压后，双击「提灯旅人 7.exe」。</p></div>
<div class="actions"><a class="primary" href="@@ZIP@@" download>下载游戏　64.3 MiB ↓</a>
<a class="quiet" href="../../PLAY.md">游玩指南 ↗</a></div>
</section>
</div>
</main>
<footer><div class="wrap"><small>FOREST RPG　 /　07</small><div><a href="../six/showcase.html">回望第六章</a><a href="#start">回到顶部 ↑</a></div></div></footer>
<dialog id="light" aria-label="原图浏览">
<img alt="" id="big">
<div class="arrowrow"><span id="counter" class="folio"></span><span id="caption" aria-live="polite"></span>
<div><button aria-label="上一张" id="prev">←</button><button aria-label="下一张" id="next">→</button><button aria-label="合上图册" id="close">×</button></div></div>
</dialog>
<script>
'use strict';
const el=s=>document.querySelector(s), all=s=>Array.from(document.querySelectorAll(s));
const covers=all('[data-cover]'), video=el('video'), audio=el('audio'), tracks=all('[data-tune]'), stops=all('[data-go]'), dialog=el('#light'), pictures=all('.photo');
const press=(list,btn)=>list.forEach(b=>b.setAttribute('aria-pressed',String(b===btn)));
covers.forEach(b=>b.onclick=()=>{
  press(covers,b);
  el('#scene').src='@@ROOT@@'+b.dataset.cover+'.png';
  el('#scene').alt=b.textContent;
});
function startVideo(s){
  audio.pause();
  video.currentTime=s;
  video.play().catch(()=>video.focus());
}
el('#play').onclick=()=>{
  el('#film').scrollIntoView();
  startVideo(0);
};
stops.forEach(b=>b.onclick=()=>startVideo(+b.dataset.go));
video.ontimeupdate=()=>{
  let active=stops.filter(b=>+b.dataset.go<=video.currentTime+.003).pop();
  stops.forEach(b=>b===active?b.setAttribute('aria-current','time'):b.removeAttribute('aria-current'));
};
video.onplay=()=>audio.pause();
let current=tracks[0];
audio.src=current.dataset.tune;
function reflect(){
  const on=audio.paused?null:current;
  press(tracks,on);
  tracks.forEach(b=>b.querySelector('b').textContent=b===on?'Ⅱ':'▶');
  el('#now').textContent=current.querySelector('strong').textContent+'　·　'+current.querySelector('small').textContent;
}
tracks.forEach(b=>b.onclick=()=>{
  if(b!==current){
    current=b; audio.src=b.dataset.tune;
  }else if(!audio.paused){
    audio.pause();return;
  }
  video.pause();
  audio.play().catch(()=>audio.focus());
});
audio.onplay=()=>{video.pause();reflect()};
audio.onpause=reflect;
let index=0;
function flip(i){
  index=(i+pictures.length)%pictures.length;
  const card=pictures[index];
  el('#big').src=card.querySelector('img').src;
  el('#big').alt=el('#caption').textContent=card.dataset.name;
  el('#counter').textContent=String(index+1).padStart(2,'0')+' / '+pictures.length;
}
pictures.forEach((card,i)=>card.onclick=()=>{video.pause();flip(i);dialog.showModal()});
el('#prev').onclick=()=>flip(index-1);
el('#next').onclick=()=>flip(index+1);
el('#close').onclick=()=>dialog.close();
dialog.onclick=e=>{if(e.target===dialog)dialog.close()};
dialog.onkeydown=e=>{
  if(e.key==='ArrowLeft')flip(index-1);
  if(e.key==='ArrowRight')flip(index+1);
};
let touch;
dialog.ontouchstart=e=>touch=e.changedTouches[0].clientX;
dialog.ontouchend=e=>{
  const d=touch-e.changedTouches[0].clientX;
  if(Math.abs(d)>55)flip(index+Math.sign(d));
};
</script>
</body></html>
"""

if __name__ == '__main__':
    exhibition()
