"""Local presentation template for checks/ten_gallery.py."""
TEMPLATE=r'''<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="dark">
<title>第七封信　·　提灯旅人</title>
<style>
:root{--bg:#0a191c;--ink:#102426;--panel:#142d30;--line:#68593d;--cream:#f5e9cd;--sea:#95d8c3;--dim:#b9c8be;--gold:#e4c082;--serif:"Noto Serif SC","Source Han Serif SC","Songti SC",SimSun,serif;--sans:"Microsoft YaHei UI","PingFang SC","Noto Sans SC",sans-serif}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;background:radial-gradient(ellipse at 72% 0%,#213b38 0%,transparent 44%),var(--bg);color:var(--cream);font:15px/1.7 var(--sans)}
main,header,footer{width:min(1430px,92%);margin:auto}
button,a,input{font:inherit;color:inherit;cursor:pointer}
a{text-decoration:none}
button{border:none;background:none;padding:0}
button:hover,a:hover{color:var(--gold)}
:focus-visible{outline:2px solid #ffdd92;outline-offset:3px;border-radius:2px}
h1,h2,b,p,figure{margin:0;font-weight:normal}
header,.head,.tools,.progress,.dialogFoot,footer,.track{display:flex;align-items:center;justify-content:space-between;gap:18px}
header{padding:23px 0 19px;border-bottom:1px solid var(--line)}
.logo{display:flex;gap:16px;align-items:center;color:var(--gold);font:600 20px var(--serif);letter-spacing:.16em}
.logo span{color:var(--dim);font:14px var(--serif);letter-spacing:.13em;border-left:1px solid var(--line);padding-left:18px}
nav{display:flex;gap:27px;font-size:14px;color:var(--dim)}
.head{align-items:end;margin:30px 0 19px}
.eyebrow{color:var(--sea);font:13px/1.75 var(--sans);letter-spacing:.21em}
h1,h2{color:var(--cream);font:normal clamp(34px,3.1vw,48px)/1.18 var(--serif);letter-spacing:.14em;margin-top:6px}
h2{font-size:clamp(26px,2.5vw,35px)}
.head>p,.fine,.progress,footer{color:var(--dim);font-size:13px;line-height:1.9}
.stage{display:grid;gap:26px;grid-template-columns:minmax(0,1fr) clamp(251px,23%,327px)}
.film{min-width:0}
video{width:100%;aspect-ratio:16/9;display:block;background:#050f12;object-fit:contain;outline:1px solid #a4844f;outline-offset:3px}
video:focus-visible{outline:2px solid var(--cream)}
.screen{position:relative}
#premiere{position:absolute;top:16px;right:14px;display:flex;align-items:center;gap:10px;padding:7px 14px;font-size:14px;letter-spacing:.12em;border:1px solid var(--gold);color:#ffdfab;background:#0b181bf0}
#premiere::before{content:"";border:6px solid transparent;border-left:10px solid currentcolor;border-right:0}
#premiere:hover{background:var(--gold);color:var(--bg)}
#premiere[hidden]{display:none}
.chapters{display:flex;min-height:0;flex-direction:column;gap:9px}
.track{padding:0 6px 12px;line-height:1.3;font:19px var(--serif);border-bottom:1px solid var(--line)}
.track span{font:12px var(--sans);letter-spacing:.08em;color:var(--gold)}
#cues{overflow-y:auto;min-height:0;height:0;flex:1;scrollbar-color:var(--line) #173134;scrollbar-width:thin;padding:3px}
.cue{position:relative;display:grid;align-items:center;grid-template-columns:21px 1fr auto;gap:7px;width:100%;text-align:left;border-bottom:1px solid #314743;color:var(--dim);padding:11px 10px 11px 8px;line-height:1.65;transition:background-color .16s}
.cue span,.cue time{font:normal 12px/1.4 Consolas,monospace;font-variant-numeric:tabular-nums;color:#91a99f}
.cue:hover{background:#24403d}
.cue[aria-pressed=true]{background:linear-gradient(90deg,#503e29,#3d3627);color:#ffe4ad}
.cue[aria-pressed=true] time,.cue[aria-pressed=true] span{color:#fbd187}
.progress{font-size:14px;min-height:69px;justify-content:start;gap:22px;padding:15px 0 7px}
.progress b{flex:none;color:var(--gold);font:20px/1.5 var(--serif);letter-spacing:.07em}
#caption{padding-left:22px;border-left:1px solid var(--line)}
section{margin:0 0 42px;scroll-margin-top:15px}
#concert,#stills{border-top:1px solid var(--line);padding-top:3px}
#concert .head{align-items:center}
.tools{font-size:14px;flex-wrap:wrap;justify-content:start;gap:10px}
.tools button,.dctl{padding:8px 21px;border:1px solid #8e794f;color:var(--gold);background:#1b302e}
.tools button:hover,.dctl:hover{background:#29433e}
#play{min-width:120px;background:var(--gold);color:#211c11;border:1px solid var(--gold);font-weight:600}
#play:hover{background:#ffda9a}
#play:disabled{opacity:.73}
label{display:flex;align-items:center;color:var(--dim);gap:10px;margin-left:8px}
input{width:95px;accent-color:var(--gold)}
.ensemble{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));background:#0e2224;border:1px solid #635737;box-shadow:0 20px 40px #06111233}
.part{display:flex;align-items:center;flex-direction:column;position:relative;padding:22px 8px 18px;gap:4px;transition:background .18s;border-left:1px solid #374941}
.part:first-child{border:0}
.part:hover{background:#304441}
.part[aria-pressed=true]{background:radial-gradient(ellipse at top,color-mix(in srgb,var(--tone) 14%,transparent),transparent 80%)}
.part[aria-pressed=true]:hover{background-color:#193430}
.part i{background-size:auto 100%;background-repeat:no-repeat;image-rendering:pixelated;width:88px;aspect-ratio:1;display:block;margin-bottom:3px}
.part b{font:19px/1.64 var(--serif);color:var(--tone)}
.part small{font:13px/1.6 var(--sans);color:var(--dim)}
.part[aria-pressed=false] i{filter:grayscale(.94);opacity:.45}
.part[aria-pressed=false] b,.part[aria-pressed=false] small{color:#93a49d}
.part::before{content:"";width:7px;height:7px;transform:rotate(45deg);position:absolute;right:14px;top:15px;border:1px solid #869b8e}
.part[aria-pressed=true]::before{background:var(--tone);border-color:var(--tone)}
.part span{display:block;width:68%;height:3px;margin-top:12px;background:#324043}
.part em{width:100%;background:var(--tone);display:block;height:100%;transform:scaleX(.09);transform-origin:left}
.part[aria-pressed=false] em{opacity:0}
.fine{margin-top:11px;letter-spacing:.025em}
#mixState{color:var(--sea);margin-right:12px}
.photos{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:21px 14px}
.still{display:flex;align-items:flex-start;gap:7px;flex-direction:column;letter-spacing:.05em;font-size:14px}
.still img{display:block;aspect-ratio:16/9;width:100%;height:auto;outline:1px solid #695636;outline-offset:-1px}
.still:hover img{outline:2px solid var(--gold);filter:brightness(1.08)}
footer{border-top:1px solid var(--line);padding:20px 0 43px}
footer a{color:var(--gold);white-space:nowrap}
dialog{padding:10px 10px 2px;color:var(--cream);background:var(--ink);border:1px solid var(--gold);max-width:min(95vw,calc(148vh - 70px),1302px)}
dialog::backdrop{background:#020d11ee}
#large{display:block;max-height:79vh;width:100%;aspect-ratio:16/9;object-fit:contain}
.dialogFoot{padding:10px 3px;gap:10px}
.dctl{font-size:13px;padding:6px 14px}
#detail{font:18px/1.5 var(--serif);margin-right:auto}
#count{color:var(--gold);font:14px Consolas,monospace;white-space:nowrap}
@media(min-width:831px){.chapters{contain:size;min-width:0}#cues{display:flex;flex-direction:column}.cue{flex:1 0 32px;padding:3px 10px 3px 8px}}
@media(max-width:1000px){.photos{grid-template-columns:repeat(3,minmax(0,1fr))}.stage{gap:19px}.head{align-items:start}#concert .head{align-items:flex-start;flex-direction:column}.ensemble{grid-template-columns:repeat(3,minmax(0,1fr))}.part:nth-child(n+4){border-top:1px solid #374941}.part:nth-child(4){border-left:none}.progress{align-items:start;gap:14px}.progress b{font-size:17px}#caption{padding-left:15px}}
@media(max-width:830px){.stage{display:flex;flex-direction:column;gap:12px}#cues{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));height:auto;flex:none;column-gap:10px}.cue{font-size:14px}header{padding:19px 0}.head{margin:20px 0 17px}.logo span{display:none}.photos{grid-template-columns:repeat(2,minmax(0,1fr))}.tools{gap:8px}.tools button{padding:7px 13px}.head>p{text-align:right;max-width:40%}#detail{font-size:15px}}
@media(max-width:550px){nav{gap:14px;font-size:13px}.logo{font-size:17px;gap:7px}.logo svg{width:22px}#premiere{font-size:12px;top:8px;right:7px;padding:4px 7px}.head{flex-direction:column;gap:8px}.head>p{text-align:left;max-width:none}.head br{display:none}.progress{display:block;min-height:89px}#caption{border:none;padding:0;display:block;margin-top:4px;font-size:13px}.cue{display:flex;gap:6px;padding:10px 4px;font-size:13px}.cue span{display:none}.cue time{font-size:11px;margin-left:auto}.ensemble{grid-template-columns:repeat(2,minmax(0,1fr))}.part i{width:76px}.part{padding:12px 4px 15px}.part:nth-child(4){border-left:1px solid #374941}.part:nth-child(odd){border-left:none}.part:nth-child(3){border-top:1px solid #374941}.part b{font-size:17px}.tools{gap:7px}.tools button{font-size:13px;padding:7px 9px}#play{min-width:94px}.tools label{margin:6px 0 0}.still{font-size:12px;text-align:left}.photos{gap:17px 9px}.dialogFoot{flex-wrap:wrap;gap:9px}.dctl{padding:6px 10px;flex:1;white-space:nowrap}#detail{width:75%;font-size:14px}footer{font-size:12px}.track{font-size:17px}section{margin-bottom:30px}}
@media(prefers-reduced-motion:reduce){html{scroll-behavior:auto}*{transition:none!important}}
</style>
</head>
<body id="top">
<header><a class="logo" href="#top"><svg width="27" height="36" viewBox="0 0 30 42" aria-hidden="true"><path d="M10 9V6L15 2l5 4v3M2 13h26L15 6ZM6 16v15h18V16M4 34h22M15 34v6M9 35v3m12-3v3" fill="none" stroke="currentColor" stroke-width="1.7"/><path d="m15 15 4 9-4 5-4-5z" fill="currentColor"/></svg>提灯旅人 <span>苍林之歌</span></a><nav><a href="#film">放映</a><a href="#concert">合奏</a><a href="#stills">图册</a></nav></header>
<main>
<section id="film">
<div class="head"><div><p class="eyebrow">第十章　/　旅人的来信</p><h1>第七封信</h1></div><p>游戏实录　·　@@LENGTH@@　·　1280 × 720　·　60 FPS</p></div>
<div class="stage">
<div class="film">
<div class="screen"><video controls playsinline preload="metadata" poster="../../docs/screenshots/v10/cover.png" src="@@VIDEO@@" aria-label="第七封信实机展示">请用支持 H.264 的浏览器打开。</video><button type="button" id="premiere">播放实录</button></div>
<div class="progress"><b id="reelTitle">第七封信</b><span id="caption"></span></div>
</div>
<aside class="chapters"><div class="track">沿邮路重看<span>15 段旅程</span></div><div id="cues" role="group" aria-label="选择片段"></div></aside>
</div>
</section>
<section id="concert">
<div class="head"><div><p class="eyebrow">琥珀湖畔　/　互动乐谱</p><h2>风寄归帆</h2></div>
<div class="tools"><button id="play">听合奏</button><button id="all">全选</button><button id="clear">全部休止</button><label>音量<input aria-label="合奏音量" type="range" min="0" max="100" value="62"></label></div>
</div>
<div role="group" aria-label="乐部开关" class="ensemble">@@PARTS@@</div>
<p class="fine"><span id="mixState" aria-live="polite">六件乐器已就位</span>点击乐手或按 1 至 6 开关声部。试试先只留短琴与雪铃，等你听到桥下的水声，再请竹笛回来。</p>
</section>
<section id="stills">
<div class="head"><div><p class="eyebrow">六地手记　/　原尺寸截图</p><h2>二十个瞬间</h2></div><p>点击放大　·　左右键翻页　·　Esc 收起</p></div>
<div class="photos">@@GALLERY@@</div></section>
</main>
<footer><p>提灯旅人　·　第七封信<br>影片按游戏原速剪辑，片段间切换了试玩进度。画面和声音都来自游戏。</p><a href="#top">回到页首 ↑</a></footer>
<dialog aria-labelledby="detail"><img id="large" alt=""><div class="dialogFoot"><span id="count"></span><b id="detail"></b><button id="prev" class="dctl">上一张</button><button id="next" class="dctl">下一张</button><button id="close" class="dctl">收起</button></div></dialog>
<script type="application/json" id="tracksData">@@STEMS@@</script>
<script>
'use strict'
const $=id=>document.getElementById(id)
const clips=@@CLIPS@@
const video=document.querySelector('video'), nav=$('cues')
let current=-1
function pad(n){return String(n).padStart(2,'0')}
function at(t){return pad(Math.floor(t/60))+':'+pad(Math.floor(t%60))}
const chapters=clips.map((clip,i)=>{
 const b=document.createElement('button')
 b.className='cue'
 b.innerHTML='<span>'+pad(i+1)+'</span>'+clip.title+'<time>'+at(clip.start)+'</time>'
 b.onclick=()=>{video.currentTime=clip.start; sync();video.play().catch(()=>{})}
 nav.append(b)
 return b
})
function sync(){
 let i=0
 while(i+1<clips.length && video.currentTime+.001>=clips[i+1].start)i++
 if(i===current)return
 current=i
 chapters.forEach((el,k)=>el.setAttribute('aria-pressed', String(i===k)))
 const active=chapters[i], box=nav.getBoundingClientRect(), hit=active.getBoundingClientRect()
 if(hit.top<box.top || hit.bottom>box.bottom)nav.scrollTop+=hit.top-box.top-box.height*.3
 $('reelTitle').textContent=clips[i].title
 $('caption').textContent=clips[i].line
}
video.addEventListener('timeupdate',sync)
video.addEventListener('seeked',sync)
sync()
const subs=video.addTextTrack('captions','旅途提示','zh')
clips.forEach((clip,i)=>{
 const cue=new VTTCue(clip.start,clips[i+1]?.start||clip.start+clip.title.length+4,clip.line)
 cue.line=1
 subs.addCue(cue)
})
subs.mode='disabled'
const photos=Array.from(document.querySelectorAll('.still img'))
const dialog=document.querySelector('dialog')
let shot=0
function reveal(n){
 shot=(n+photos.length)%photos.length
 const src=photos[shot]
 $('large').src=src.src
 $('large').alt=src.alt
 $('detail').textContent=src.alt
 $('count').textContent=pad(shot+1)+' / '+photos.length
 if(!dialog.open){video.pause();dialog.showModal();$('close').focus({preventScroll:true})}
}
photos.forEach((node,i)=>node.parentNode.onclick=()=>reveal(i))
$('next').onclick=()=>reveal(shot+1)
$('prev').onclick=()=>reveal(shot-1)
$('close').onclick=()=>dialog.close()
dialog.addEventListener('click',e=>{
 const r=dialog.getBoundingClientRect()
 if(e.target===dialog && (e.clientX<r.x || e.clientX>r.right || e.clientY<r.top || e.clientY>r.bottom))dialog.close()
})
const seats=Array.from(document.querySelectorAll('.part'))
const trim=[1.14,.97,1.17,1.,.72,1.12]
const reduce=matchMedia('(prefers-reduced-motion:reduce)').matches
const volume=document.querySelector('input')
let ctx, mix, lanes=[], band=[], selected=63, running=false, origin=0, pauseAt=0, animation=0
function update(){
 let count=0
 seats.forEach((el,i)=>{
  const active=!!(selected & (1<<i))
  if(active)count++
  el.setAttribute('aria-pressed',String(active))
  if(lanes.length)lanes[i].gain.setTargetAtTime(active?trim[i]:0,ctx.currentTime,.035)
 })
 $('mixState').textContent=(running?'演奏中':'已选')+'　'+count+' / 6　·　3/4 拍'
}
function choose(n){selected=n&63;update()}
seats.forEach((el,i)=>el.onclick=()=>choose(selected^(1<<i)))
$('clear').onclick=()=>choose(0)
$('all').onclick=()=>choose(63)
volume.oninput=()=>{if(mix)mix.gain.setTargetAtTime(Number(volume.value)/100,ctx.currentTime,.025)}
function meter(){
 if(!running)return
 const t=Math.max(ctx.currentTime-origin,0)
 seats.forEach((b,i)=>{
  const node=b.querySelector('i'), on=!!(selected&(1<<i))
  const frame=reduce||!on?0:[0,1,2,3,3,0,1,2,3,4,5,4][Math.floor((t+i*.087)*6)%12]
  node.style.backgroundPosition=(frame*100/11)+'% 0'
  const k=Math.floor(t*16)%1024
  b.querySelector('em').style.transform='scaleX('+(on?(reduce ? .45 : Math.max(.035,band[i].power[k])):0)+')'
 })
 animation=requestAnimationFrame(meter)
}
function stop(){
 if(!running)return
 running=false
 pauseAt=Math.max(0,ctx.currentTime-origin)%64
 for(const part of band){
  part.tap.gain.setTargetAtTime(0,ctx.currentTime,.015)
  part.node.stop(ctx.currentTime+.10)
 }
 cancelAnimationFrame(animation)
 for(const b of seats){
  b.querySelector('i').style.backgroundPosition='0 0'
  b.querySelector('em').style.transform='scaleX(.09)'
 }
 $('play').textContent='继续演奏'
 update()
}
async function prepare(){
 if(!ctx){
  ctx=new AudioContext()
  mix=ctx.createGain()
  mix.gain.value=Number(volume.value)/100
  mix.connect(ctx.destination)
 }
 await ctx.resume()
 if(band.length===6)return
 const inputs=JSON.parse($('tracksData').textContent)
 const decoded=await Promise.all(inputs.map(async data=>{
  const s=atob(data), bytes=new Uint8Array(s.length)
  for(let n=0;n<s.length;n++)bytes[n]=s.charCodeAt(n)
  const buf=await ctx.decodeAudioData(bytes.buffer)
  if(Math.abs(buf.duration-64)>.03)throw new Error('incomplete stem')
  const a=buf.getChannelData(0), power=new Float32Array(1024)
  for(let i=0;i<a.length;i+=8)power[Math.floor(i*1024/a.length)]+=a[i]*a[i]
  const top=Math.max(...power)
  power.forEach((v,i)=>power[i]=Math.pow(v/top,.34))
  return {buf,power}
 }))
 band=decoded
 lanes=seats.map(()=>{const g=ctx.createGain();g.connect(mix);return g})
}
$('premiere').onclick=()=>video.play().catch(()=>{})
video.addEventListener('play',()=>{$('premiere').hidden=true;stop()})
video.addEventListener('ended',()=>{$('premiere').hidden=false;$('premiere').textContent='重播实录'})
$('play').onclick=async()=>{
 if(running){stop();return}
 const btn=$('play')
 btn.disabled=true
 btn.textContent='乐手就位中'
 video.pause()
 try{
  await prepare()
  if(!video.paused){btn.textContent='听合奏';return}
  const start=ctx.currentTime+.15
  origin=start-pauseAt
  band.forEach((part,i)=>{
   const node=ctx.createBufferSource(),tap=ctx.createGain()
   node.buffer=part.buf
   node.loop=true
   node.loopEnd=64
   node.connect(tap);tap.connect(lanes[i])
   tap.gain.value=0
   tap.gain.setTargetAtTime(1,start,.026)
   lanes[i].gain.setValueAtTime((selected&(1<<i))?trim[i]:0,ctx.currentTime)
   node.start(start,pauseAt)
   node.onended=()=>{node.disconnect();tap.disconnect()}
   part.node=node
   part.tap=tap
  })
  running=true
  btn.textContent='暂停合奏'
  update()
  meter()
 }catch(err){
  btn.textContent='重新载入'
  $('mixState').textContent='浏览器未能解码音轨，请使用新版 Edge 或 Chrome。'
  console.error(err)
 }finally{btn.disabled=false}
}
document.addEventListener('keydown',event=>{
 if(event.altKey||event.ctrlKey||event.metaKey||event.repeat)return
 const k=event.key
 if(dialog.open){
  if(k==='ArrowRight'||k==='ArrowLeft'){event.preventDefault();reveal(shot+(k==='ArrowLeft'?-1:1))}
 }else if(k>='1' && k<='6' && k.length===1 && document.activeElement!==video){
  choose(selected^(1<<(Number(k)-1)))
 }
})
update()
</script>
</body>
</html>'''
