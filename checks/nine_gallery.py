"""Build the portable, offline replay viewer from an actual movie and two live runs.
Open checks/nine/showcase.html via Play.cmd --showcase. No HTTP server required.
"""
import argparse
import csv
from pathlib import Path
import json
import re
import statistics

from nine import runner

ROOT=runner.ROOT
OUT=runner.RESULTS
NAMES={'Harbor':'琥珀湖畔','Main':'森荫镇','ForestTrail':'荧光林道','Windward':'微风高地','Tidevault':'苍苔秘谷','Ridge':'霜星雪岭'}
PALETTE=['#ffb46e','#c5dc82','#60d9c7','#f4d282','#c99bee','#9dcaff']


def get(f):
    return json.loads(f.read_text('utf8'))


def traces(folder,quality,hike):
    key='performance_'+quality
    directory=OUT/folder
    run=get(directory/(key+'.json'))
    with (directory/(key+'.csv')).open(encoding='utf-8-sig') as f:
        samples=list(csv.DictReader(f))
    assert run['frames']==len(samples) and run['saves']==5
    elapsed=sum(float(s['ms']) for s in samples)
    assert abs(run['fps']-len(samples)*1000/elapsed)<.01
    assert run['quality']==(2 if quality=='high' else 1)
    # No outlier rejection. Each mark carries a six-tick median and the
    # slowest actual frame, even for the final incomplete interval.
    bins={}
    for s in samples:
        tick=int(s['physics_step'])
        bins.setdefault(tick//6,[]).append(float(s['ms']))
    assert min(bins)==0 and max(bins)==hike['ticks']//6
    plot=[[round(statistics.median(bins[x]),3),max(bins[x])] for x in range(len(bins))]
    assert abs(max(z[1] for z in plot)-run['ms_max'])<.0001
    for region,step,*_ in hike['stamps'][1:]:
        assert abs(run['crossings'][region]['physics_tick']-step)<=2
    return dict(run=run,curve=plot,source=folder+'/'+key+'.csv')


def build(args):
    base=OUT/args.film
    film=get(base/'proof.json')
    enc=get(base/'encoding.json')
    hike=get(base/'hike.json')
    assert runner.digest(base/'one-take.mp4')==film['sha256']
    assert not film['issues'] and 60<film['seconds']<90
    assert list(NAMES)==[s[0] for s in hike['stamps']]
    assert not any(hike[n] for n in ('fades','scene_changes','rescues','warps','fields'))
    suite=[traces(d,q,hike) for d,q in [(args.high,'high'),(args.standard,'standard')]]
    assert suite[0]['run']['device']==suite[1]['run']['device']
    assert all(v['run']['size']=='(1280, 720)' for v in suite)
    snaps=['lighthouse','amber','brook','gold','purple','ice_panorama']
    for f in [*snaps,'mainland']:
        assert (ROOT/'docs/screenshots/v9'/(f+'.png')).exists(),f
    timeline=dict(labels=list(NAMES.values()),colors=PALETTE,lead=enc['lead_ticks']/60.,
                  states=[s[1]/60. for s in hike['stamps']],
                  trace=[[tick,round(x,3),round(y,3),round(z,3),list(NAMES).index(region)]
                         for tick,x,y,z,region,*_ in hike['samples']], length=hike['ticks']/60.,runs=suite)
    page=PAGE.replace('$DATA',json.dumps(timeline,ensure_ascii=False,separators=(',',':')))
    page=page.replace('$FILM',args.film).replace('$LENGTH','%.1f'%hike['metres'])
    page=page.replace('$SECONDS','%.2f'%film['seconds']).replace('$LEAPS',str(hike['jumps']))
    names=['从灯塔看森荫镇','镇南的红枫坡','霜叶桥上的暮光','东风麦垄','雾晶隘口','古钟与冰湖']
    stills=''.join('<a href="../../docs/screenshots/v9/{0}.png"><img loading="lazy" width="1280" height="720" src="../../docs/screenshots/v9/{0}.png" alt="{1}"><span>{1}</span></a>'.format(s,n) for s,n in zip(snaps,names))
    page=page.replace('$VIEWS',stills)
    dest=OUT/'showcase.html'
    dest.write_text(page,'utf8',newline='\n')
    print('GALLERY',dest,dest.stat().st_size)


PAGE=r"""<!doctype html>
<html lang="zh-CN"><head><meta charset="UTF-8">
<title>山海同途　·　提灯旅人</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="icon" href="../../assets/ui/lamp.png">
<style>
:root{color-scheme:dark;--paper:#fff2d8;--accent:#ecc77f;--shade:#9ab2ad;--border:#385455;--lake:#102326;--cyan:#86e2cf;--brown:#8e764a;--serif:STZhongsong,SimSun,serif}
*{box-sizing:border-box}
html{background:#091718;color:var(--paper);font:15px/1.65 "Microsoft YaHei UI","Microsoft YaHei",sans-serif;scroll-padding-top:22px}
body{margin:0 auto;max-width:1510px;padding:0 clamp(17px,4vw,66px) 38px}
header,.row,.legend,.fig,.end,.live,.head,.read,.links{display:flex;align-items:center;justify-content:space-between;gap:20px}
header{height:79px;border-bottom:1px solid var(--border)}
.brand{font:600 22px var(--serif);letter-spacing:.13em;display:flex;align-items:center;gap:12px}
.brand img{height:46px;image-rendering:pixelated;width:auto}
a,button{color:inherit}button{cursor:pointer;background:none;font:inherit;border:0}
a{text-decoration:none}a:hover,button:hover{color:#ffe3a0}a:focus-visible,button:focus-visible,video:focus-visible,canvas:focus-visible{outline:2px solid var(--cyan);outline-offset:3px}
nav{display:flex;align-items:center;gap:clamp(15px,3vw,46px);color:#cddece;font-size:14px}
.head{margin:32px 0 24px}.eyebrow{color:var(--accent);font-size:13px;letter-spacing:.18em}
h1,h2,h3,p,figure,dl,dd{margin:0}h1,h2,h3{font-family:var(--serif);font-weight:500}
h1{font-size:clamp(32px,4.1vw,56px);letter-spacing:.12em;line-height:1.35}
h2{font-size:27px;letter-spacing:.08em}
h3{font-size:22px}
p,small,.unit,dt{color:var(--shade)}
.stat{display:flex;align-items:baseline;gap:clamp(18px,3vw,48px)}
dd{font:27px Georgia,serif;font-variant-numeric:tabular-nums;letter-spacing:.015em;color:#f3d8a0}
.unit,dt{font:13px/1.9 "Microsoft YaHei",sans-serif}.unit{margin-left:4px;color:#d6ba81}
.replay{display:grid;grid-template-columns:minmax(0,2.2fr) minmax(295px,1fr);gap:22px;align-items:stretch}
video{width:100%;aspect-ratio:16/9;display:block;object-fit:contain;background:#081213;outline:1px solid #887449}
.player{align-self:start}.fig{font-size:14px;margin-top:13px;color:var(--shade);flex-wrap:wrap;gap:5px}
.fig a,.links a{color:var(--accent)}.fig a:hover,.links a:hover{text-decoration:underline}
.companion{display:flex;flex-direction:column;justify-content:space-between;gap:14px}
.map{position:relative;outline:1px solid var(--border);overflow:hidden}
.map img{display:block;width:100%;height:auto;image-rendering:pixelated}
.map svg{position:absolute;inset:0;width:100%;height:100%}
.live{gap:12px}.live span{color:var(--cyan);font:13px/1.4 Consolas,monospace}
#position{white-space:nowrap}
#stops{display:grid;grid-template-columns:1fr 1fr;gap:6px 12px}
#stops button{text-align:left;display:flex;align-items:center;justify-content:space-between;gap:5px;padding:10px 7px 10px 11px;line-height:1.1;border:1px solid var(--border);border-left:3px solid var(--c);font-size:14px}
#stops button.current,#stops button:hover{background:#233935;color:#ffebbc;border-color:var(--c)}
#stops b{font:13px/1.5 Consolas,monospace;color:var(--c)}
.caption{font-size:13px;line-height:1.8}
section{margin-top:59px}
#report{padding:26px 28px 18px;background:var(--lake);border:1px solid var(--brown);position:relative}
#report .row{align-items:baseline}#device{font-size:13px}
.legend{gap:8px 22px;margin-top:10px;justify-content:flex-start;flex-wrap:wrap;font-size:13px;color:var(--shade)}
.legend i{display:inline-block;width:24px;margin-right:7px;vertical-align:middle;border-top:2px solid var(--accent)}
.legend span:nth-child(2) i{border-width:7px;opacity:.48}.legend span:nth-child(3) i{border-top:1px dashed #db9980}
.run{margin-top:18px;border-top:1px solid var(--border);padding-top:16px}
.run .row{padding-left:6px}
.run strong{font-family:Georgia,serif;font-weight:400;font-size:23px;color:var(--accent)}
.metrics{color:#bed0c8;font-size:14px;font-variant-numeric:tabular-nums;display:flex;flex-wrap:wrap;gap:6px 25px}
.metrics span{white-space:nowrap}
canvas{display:block;width:100%;height:178px;cursor:crosshair}
.read{gap:12px;font-size:13px;flex-wrap:wrap;border-top:1px solid var(--border);padding-top:14px;color:var(--shade)}
.links{gap:19px}.read output{color:var(--cyan)}
.stills{display:grid;grid-template-columns:repeat(3,1fr);gap:23px 22px;margin-top:18px}
.stills img{display:block;width:100%;height:auto;outline:1px solid var(--border)}
.stills a:hover img{outline:1px solid var(--accent)}
.stills span{display:block;margin-top:7px;font-family:var(--serif);font-size:18px}
.end{margin-top:44px;border-top:1px solid var(--border);padding-top:22px;color:var(--shade);font-size:13px}
@media(max-width:930px){
.replay{grid-template-columns:1fr}.companion{display:grid;grid-template-columns:minmax(0,1.1fr) minmax(0,1fr);gap:12px 17px}.map{grid-row:1 / span 3;align-self:center}.live{flex-wrap:wrap}.stills{grid-template-columns:repeat(2,1fr)}
.head{gap:18px}.stat{gap:12px}.row{flex-wrap:wrap;gap:4px 18px}#report{padding:21px 15px 14px}}
@media(max-width:675px){
header{height:66px}.brand{font-size:17px;gap:2px}.brand img{height:33px}nav{font-size:12px;gap:11px}nav a:last-child{display:none}
.head{display:block;margin-top:23px}.stat{margin-top:16px;justify-content:space-between}dd{font-size:21px}.unit,dt,.caption,.fig{font-size:12px}
.companion{display:flex}.map{width:100%}.live{width:100%}.metrics{font-size:12px;display:grid;width:100%;grid-template-columns:1fr 1fr;gap:2px 8px}.metrics span:first-child{grid-column:1/-1}.metrics span:last-child{grid-column:1/-1}
h2{font-size:23px}h3{font-size:20px}section{margin-top:37px}#device,.legend,.read,.end{font-size:12px}
.stills{grid-template-columns:1fr}.stills span{font-size:16px}.end{align-items:baseline}.end a{white-space:nowrap}}
</style></head>
<body id="top">
<header><a href="#top" class="brand"><img src="../../assets/ui/lamp.png" alt="">提灯旅人</a><nav><a href="#report">帧时间实测</a><a href="#views">沿途风景</a><a href="../../PLAY.md">游玩指南 ↗</a></nav></header>
<main>
<div class="head"><div><div class="eyebrow">第九章　/　六地一镜</div><h1>山海同途</h1></div>
<dl class="stat"><div><dt>影片时长</dt><dd>$SECONDS<span class="unit">秒</span></dd></div><div><dt>实际路程</dt><dd>$LENGTH<span class="unit">米</span></dd></div><div><dt>跳跃</dt><dd>$LEAPS<span class="unit">次</span></dd></div><div><dt>切场与黑屏</dt><dd>0<span class="unit">次</span></dd></div></dl></div>
<div class="replay" id="replay">
<div class="player"><video controls playsinline preload="metadata" poster="../../docs/screenshots/v9/lighthouse.png" src="$FILM/one-take.mp4" aria-label="从落日渔港到霜星雪岭的连续实机录像"></video>
<div class="fig"><span>Godot 实机录制　1280 × 720　60 FPS　游戏原声</span><a href="$FILM/one-take.mp4" download>保存影片 ↓</a></div></div>
<div class="companion">
<div class="map"><img src="../../assets/ui/nine/mainland.png" width="792" height="478" alt="六地行走路线">
<svg viewBox="0 0 792 478" aria-hidden="true"><polyline id="route" fill="none" stroke="#091827" stroke-width="7" stroke-linejoin="round"/><polyline id="trace" fill="none" stroke="#ffeb9e" stroke-linejoin="round" stroke-width="4"/>
<g id="lamp"><circle r="12" fill="#fff2b5" stroke="#131f20" stroke-width="4"/><circle r="6" fill="#c84f1d"/></g></svg>
</div>
<div class="live"><h3 id="zone">琥珀湖畔</h3><span id="position"></span></div>
<div id="stops" aria-label="跳至指定地域"></div>
<p class="caption">选地名跳到入境时刻。金线根据角色的真实位置绘制，沿路从南向北，再向东越过高地。</p>
</div></div>
<section id="report">
<div class="row"><h2>六地漫游 · 帧时间</h2><p id="device"></p></div>
<div class="legend"><span><i></i>每 0.1 秒的中位数</span><span><i></i>最慢一帧</span><span><i></i>60 FPS 参考线</span><span>实机解锁帧率，完整计入过界存档和慢帧</span></div>
<div id="runs"></div><div class="read"><output id="detail">指向曲线查看耗时，点击回看。也可用方向键选秒，回车跳转。</output><span class="links"></span></div>
</section>
<section id="views"><div class="row"><h2>沿途风景</h2><a href="../../docs/screenshots/v9/mainland.png">打开大陆全图 ↗</a></div><div class="stills">$VIEWS</div></section>
</main>
<footer class="end"><span>提灯旅人　·　苍林之歌　/　山海同途</span><a href="#top">回到页首 ↑</a></footer>
<script>
'use strict';
const db=$DATA;
const $=s=>document.querySelector(s),film=$('video'),secs=t=>String(Math.floor(t/60)).padStart(2,'0')+':'+String(Math.floor(t%60)).padStart(2,'0');
const pts=db.trace.map(r=>[((r[1]+56)*792/288).toFixed(2),((r[3]+123)*478/236).toFixed(2)].join(','));
$('#route').setAttribute('points',pts.join(' '));
const labels=db.labels.map((name,i)=>{
 const start=i?db.states[i]+db.lead:0;
 const b=document.createElement('button');
 b.style.setProperty('--c',db.colors[i]);
 b.innerHTML='<span>'+name+'</span><b>'+secs(start)+'</b>';
 b.onclick=()=>seek(start+.04);$('#stops').append(b);return b;
});
let last=-1;
function update(){
 const i=Math.max(0,Math.min(pts.length-1,Math.floor((film.currentTime-db.lead)*20)));
 if(last===i)return;last=i;
 const r=db.trace[i];
 $('#zone').textContent=db.labels[r[4]];
 $('#position').textContent='X '+r[1].toFixed(1)+'   ·   Z '+r[3].toFixed(1);
 $('#lamp').setAttribute('transform','translate('+pts[i]+')');
 $('#trace').setAttribute('points',pts.slice(0,i+1).join(' '));
 labels.forEach((b,j)=>{b.classList.toggle('current',r[4]===j);b.setAttribute('aria-pressed',String(r[4]===j))});
}
function seek(t){film.currentTime=Math.min(film.duration||t,t);update()}
function cycle(){update();if(!film.paused&&!film.ended)requestAnimationFrame(cycle)}
film.addEventListener('play',cycle);['seeking','seeked','loadedmetadata','timeupdate'].forEach(n=>film.addEventListener(n,update));update();
const maxMS=Math.max(25,...db.runs.map(o=>Math.ceil((o.run.ms_max+1)/5)*5));
const fmt=(val,p=1)=>val.toFixed(p), number=(v)=>v.toLocaleString('en-US');
$('#device').textContent=db.runs[0].run.device.replaceAll('(R)','').replaceAll('(TM)','')+'　/　1280 × 720　/　Vulkan Forward+';
function paint(c,hover=-1){
 const W=c.clientWidth,H=c.clientHeight,dpr=Math.max(1,window.devicePixelRatio);
 c.width=Math.round(W*dpr);c.height=Math.round(H*dpr);const g=c.getContext('2d');
 g.scale(dpr,dpr);const mobile=W<510, pad=mobile?29:44,end=W-6,top=33,bottom=H-24;
 const X=t=>pad+(end-pad)*t/db.length,Y=ms=>bottom-(bottom-top)*ms/maxMS;
 const line=(x,y,x2,y2,color,w=1)=>{g.strokeStyle=color;g.lineWidth=w;g.beginPath();g.moveTo(x,y);g.lineTo(x2,y2);g.stroke()};
 const label=(txt,x,y,color,align='center',sz=12)=>{g.fillStyle=color;g.textAlign=align;g.font=sz+'px "Microsoft YaHei UI", sans-serif';g.fillText(txt,x,y)};
 db.states.forEach((start,i)=>{
  let a=X(start),b=X(db.states[i+1]||db.length);
  g.fillStyle=db.colors[i]+'09';g.fillRect(a,top,b-a,bottom-top);
  label(mobile?['湖畔','小镇','林道','高地','秘谷','雪岭'][i]:db.labels[i],(a+b)/2,21,db.colors[i],'center',mobile?11:12);
  line(a,top,b-2,top,db.colors[i],2);
  if(i>0){g.setLineDash([2,4]);line(a,top,a,bottom,'#829891');g.setLineDash([])}
 });
 for(let m=0;m<maxMS;m+=maxMS>30?10:5){
  line(pad,Y(m),end,Y(m),'#335052');label(m,pad-7,Y(m)+4,'#98b5b0','right',11);
 }
 label('ms',pad-6,22,'#98b5b0','right',12);
 for(let i=0;i<=80;i+=mobile?20:10)label(i+'s',X(i),H-6,'#a9c4b9');
 const values=c.stats.curve;
 g.beginPath();g.moveTo(X(0),bottom);
 values.forEach((r,i)=>g.lineTo(X(i*.1),Y(r[1])));g.lineTo(X(db.length),bottom);g.closePath();g.fillStyle='#e6bc714c';g.fill();
 g.beginPath();values.forEach((r,i)=>g.lineTo(X(i*.1),Y(r[0])));g.lineWidth=1.4;g.strokeStyle='#ffdc8e';g.stroke();
 g.setLineDash([7,6]);line(pad,Y(1000/60),end,Y(1000/60),'#e5a986');g.setLineDash([]);
 if(hover>=0){
  line(X(hover),top,X(hover),bottom,'#fff8de',1.5);
  const idx=Math.min(values.length-1,Math.floor(hover*10));
  const r=values[idx],loc=db.trace[Math.min(db.trace.length-1,Math.floor(20*hover))];
  $('#detail').textContent=c.titleName+'   '+db.labels[loc[4]]+'   第 '+fmt(hover)+' 秒　中位 '+fmt(r[0],2)+' ms　最慢 '+fmt(r[1],2)+' ms';
 }
 c.at=clientX=>Math.max(0,Math.min(db.length,(clientX-c.getBoundingClientRect().left-pad)/(end-pad)*db.length));
}
db.runs.forEach((o,i)=>{
 const s=o.run,name=['精细','标准'][i],r=document.createElement('div');r.className='run';
 r.innerHTML='<div class="row"><h3>'+name+'　<strong>'+fmt(s.fps)+' FPS</strong></h3><div class="metrics"><span>'+number(s.frames)+' 帧　·　'+fmt(s.seconds,2)+' s</span><span>P95　'+fmt(s.ms_p95,2)+' ms</span><span>P99　'+fmt(s.ms_p99,2)+' ms</span><span>最长　'+fmt(s.ms_max,2)+' ms</span></div></div>';
 const c=document.createElement('canvas');c.stats=o;c.titleName=name;c.setAttribute('aria-label',name+'画质全程帧时间，方向键选秒，回车回看');
 c.tabIndex=0;c.setAttribute('role','slider');c.setAttribute('aria-valuemin','0');c.setAttribute('aria-valuemax',Math.floor(db.length));c.setAttribute('aria-valuenow','0');
 let selected=0;
 function cursor(at){
  selected=Math.max(0,Math.min(Math.floor(db.length),Math.round(at)));
  c.setAttribute('aria-valuenow',selected);paint(c,selected);
  c.setAttribute('aria-valuetext',$('#detail').textContent);
 }
 c.addEventListener('focus',()=>cursor(film.currentTime-db.lead));
 c.addEventListener('blur',()=>paint(c));
 c.addEventListener('keydown',e=>{
  switch(e.key){
   case 'Home':cursor(0);break;
   case 'End':cursor(db.length);break;
   case 'ArrowLeft':case 'ArrowDown':cursor(selected-1);break;
   case 'ArrowRight':case 'ArrowUp':cursor(selected+1);break;
   case 'Enter':seek(selected+db.lead);film.focus();$('#replay').scrollIntoView({block:'center'});break;
   default:return;
  }
  e.preventDefault();
 });
 r.append(c);$('#runs').append(r);paint(c);c.addEventListener('pointermove',e=>paint(c,c.at(e.clientX)));
 c.addEventListener('pointerleave',()=>{paint(c);$('#detail').textContent='指向曲线查看耗时，点击回看。也可用方向键选秒，回车跳转。'});
 c.addEventListener('click',e=>{seek(c.at(e.clientX)+db.lead);$('#replay').scrollIntoView({block:'center'})});
 let a=document.createElement('a');a.href=o.source;a.textContent=name+' CSV ↓';a.download='';$('.links').append(a);
});
window.addEventListener('resize',()=>document.querySelectorAll('canvas').forEach(c=>paint(c)));
</script></body></html>
"""


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--film',default='showcase')
    parser.add_argument('--high',default='timing-high')
    parser.add_argument('--standard',default='timing-standard')
    args=parser.parse_args()
    if not __debug__ or not all(re.fullmatch('[a-z0-9-]+',arg) for arg in vars(args).values()):
        parser.error('Use plain labels and enable assertions')
    build(args)
