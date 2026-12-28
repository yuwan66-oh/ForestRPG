'use strict';
// Only bundled game assets and data. The optional file is read in this tab.
const $ = id => document.getElementById(id);
const data = JSON.parse($('source').textContent);
const {items,places,group,area,homes,doors,lens,trace} = data;
const regions = Object.keys(homes);
const reduced = matchMedia('(prefers-reduced-motion: reduce)');
const narrow = matchMedia('(max-width:835px)');
const manual = new Set();
let trip = null, selected = items[0], section = 0, link = '';
let shown = [], pins = [], notice = 0, reading = 0, pinScale = -1;
let preview = false, run = 0, walked = null;
let scale = 1, x = 0, z = 0, fit = 1, w = 0, h = 0;
const port = $('port');
const tracking = () => trip ? trip.marks : manual;
const done = row => tracking().has(row.k);
const pad = n => String(n).padStart(2,'0');
const clamp = (n,lo,hi) => Math.min(Math.max(n,lo),hi);
const loc = id => places[id];
const pack = point => [(point[0]-lens[0])*792/lens[2],(point[2]-lens[1])*478/lens[3]];
const world = point => [x+point[0]*scale,z+point[1]*scale];
const dot = (node,p) => {
  const [u,v] = world(pack(p));
  node.style.left = u+'px';
  node.style.top = v+'px';
};
function element(type, value, className) {
  const node = document.createElement(type);
  if (value) node.textContent = value;
  if (className) node.className = className;
  return node;
}
function control(label,fn) {
  const btn=element('button',label);
  btn.addEventListener('click',fn);
  return btn;
}
function say(msg) {
  clearTimeout(notice);
  $('status').textContent = msg;
  $('status').hidden = false;
  notice = setTimeout(() => { $('status').hidden=true; },4600);
}
function sync() {
  $('status').hidden=true;
  const n = items.filter(done).length;
  const status = trip ? (trip.old ? '旧旅程' : area[trip.place]) : '手动勾选';
  $('progress').textContent = !trip && !n ? '离线随行地图' : status+'　'+n+' / '+items.length;
  $('gauge').value = n;
  $('gauge').hidden = !n && !trip;
  $('forget').hidden = !trip;
  $('locate').hidden = $('saved').hidden = !trip;
  const search = $('search').value.trim().toLowerCase();
  const region = $('region').value;
  const todo = $('todo').checked;
  const pool = items.filter(r => {
    const p=loc(r.id);
    const text=[r.name,p.tag,area[p.area],r.act,group[r.g]].join(' ').toLowerCase();
    return (!region || p.area===region) && (!todo || !done(r)) &&
      (!search || search.split(/\s+/).every(k=>text.includes(k)));
  });
  group.forEach((name,i) => {
    const btn=$('cat'+i);
    const total=pool.filter(r=>r.g===i);
    btn.lastChild.textContent = (trip || n) && !todo && !search ?
      total.filter(done).length+'/'+total.length : total.length;
    btn.setAttribute('aria-pressed',!search && section===i);
  });
  shown=pool.filter(r=>search || r.g===section);
  if (!shown.includes(selected)) { selected=shown[0] || null; link=''; }
  $('count').textContent = (search?'全图搜索':group[section])+' · '+shown.length+' 项';
  renderList();
  panel();
  markers();
}
function renderList() {
  const list=$('list');
  const top=list.scrollTop;
  list.replaceChildren();
  if (!shown.length) {
    const empty=element('div','没有符合条件的地点。','empty');
    empty.append(document.createElement('br'),control('清除筛选',()=>{
      $('todo').checked=false; $('search').value=''; $('region').value=''; sync(); reset();
    }));
    list.append(empty);
  }
  shown.forEach((row,i)=>{
    const p=loc(row.id);
    const complete=done(row);
    const line=element('div','',row===selected?'row current':'row');
    const visit=control('',()=>choose(row,true));
    visit.id='visit-'+row.k;
    visit.setAttribute('aria-current',String(row===selected));
    visit.append(element('span',pad(i+1),'num'),element('b',row.name));
    const tag = row.id.startsWith('ten_mail') ? '漂流信笺' :
      p.tag.includes(' · ') ? p.tag.split(' · ')[1] : p.tag;
    const progress=!complete && tracking().has(row.start) ? ' · 已接触' : '';
    const kind=$('search').value.trim()?group[row.g]:tag;
    visit.append(element('span',area[p.area]+' · '+kind+progress));
    line.append(visit);
    if (trip) {
      const icon=element('span',complete?'✓':'·','stamped');
      icon.title=complete?'已完成':'尚未完成';
      icon.setAttribute('aria-label',icon.title);
      line.append(icon);
    } else {
      const label=element('label');
      const checkbox=element('input');
      checkbox.type='checkbox'; checkbox.checked=complete;
      checkbox.className='finished'; checkbox.id='tick-'+row.k;
      checkbox.setAttribute('aria-label','完成 '+row.name);
      checkbox.onchange=()=>{
        if (checkbox.checked) manual.add(row.k); else manual.delete(row.k);
        sync();
        const next=$('tick-'+row.k) || list.children[Math.min(i,shown.length-1)]?.querySelector('input') || $('todo');
        next.focus({preventScroll:true});
      };
      label.append(checkbox);
      line.append(label);
    }
    list.append(line);
  });
  list.scrollTop=top;
}
function panel() {
  const focus=$('focus'), more=$('more');
  focus.replaceChildren(); more.replaceChildren();
  if (!selected) {
    focus.append(element('p','试试其他地区，或查看全部进度。'));
    return;
  }
  const row=selected;
  const p=loc(link || row.id);
  const info=element('div','','info');
  const [a,b,c]=p.xy;
  const distance=trip?Math.round(Math.hypot(a-trip.p[0],c-trip.p[2])):0;
  const coord='X '+a.toFixed(1)+'　Z '+c.toFixed(1);
  const label=link || !p.tag.includes(' · ') ? area[p.area]+' · '+group[row.g] : area[p.area]+' · '+p.tag;
  info.append(element('span',label+(done(row)?'　✓':'')),element('span',coord,'coord'));
  const title=element('h2',link ? p.tag : row.name);
  const vista=element('div');
  vista.id='vista';vista.style.backgroundPositionY=(regions.indexOf(p.area)*20)+'%';
  const portrait=link && data.art[link] ? link : row.face;
  if (portrait) {
    const face=element('span','','face');
    face.style.backgroundImage='url("'+data.art[portrait]+'")';
    face.style.backgroundSize=(portrait.startsWith('ten_song')?1200:600)+'% 100%';
    vista.append(face);
  }
  const main=element('div');
  const counterpart=link && items.find(r=>r.id===link && (r.g===3 || r.g===4));
  main.append(info,title,element('p',counterpart ? counterpart.act : row.act));
  if (trip || b>homes[p.area][1]+.4) {
    const line=[];
    if (b>homes[p.area][1]+.4) line.push('高出台地 '+(b-homes[p.area][1]).toFixed(1)+' m');
    if (trip) line.push('距存档位置约 '+distance+' m（直线）');
    main.append(element('span',line.join('　·　'),'coord'));
  }
  focus.append(vista,main);
  const extended=element('details');
  extended.open=!!link;
  extended.append(element('summary','展开线索与解法'),element('p',row.hint));
  if (row.near.length) {
    for (const key of [row.id,...row.near]) {
      const btn=control((key===row.id?'起点 · ':'')+loc(key).tag,()=>{
        link=key===row.id?'':key;
        panel(); markers(); center(loc(key).xy,2.25);
        $('more').querySelector('details').open=true;
      });
      btn.disabled=(link || row.id)===key;
      extended.append(btn);
    }
  }
  more.append(extended);
}
function choose(row,fromList=false) {
  $('status').hidden=true;
  selected=row; link='';
  const last=document.activeElement;
  renderList(); panel(); markers();
  const btn=$('visit-'+row.k);
  if (fromList) {
    center(loc(row.id).xy,Math.max(scale/fit,narrow.matches?2.75:1.75));
    if (last?.id===btn.id) btn.focus({preventScroll:true});
    if (narrow.matches) port.scrollIntoView({block:'start',behavior:reduced.matches?'auto':'smooth'});
  } else {
    const list=$('list'),view=list.getBoundingClientRect(),rowBox=btn.getBoundingClientRect();
    if (rowBox.bottom>view.bottom) list.scrollTop+=rowBox.bottom-view.bottom;
    else if (rowBox.top<view.top) list.scrollTop+=rowBox.top-view.top;
  }
}
function markers() {
  const layer=$('marks');
  layer.replaceChildren(); pins=[];
  pinScale=scale;
  const clusters=[];
  const threshold=matchMedia('(max-width:1100px)').matches?34:37;
  // Anchor a cluster to a real destination. A group of nearby pins
  // zooms open. Entries at the very same postbox cycle on each click.
  const active=link?shown.find(r=>r.id===link):selected;
  const order=active?[active,...shown.filter(r=>r!==active)]:shown;
  for (const row of order) {
    const [a,b]=pack(loc(row.id).xy);
    const group=clusters.find(c=>Math.hypot(a-c.a,b-c.b)*scale<threshold);
    if (group) group.rows.push(row);
    else clusters.push({a,b,rows:[row]});
  }
  for (const {rows} of clusters) {
    rows.sort((a,b)=>shown.indexOf(a)-shown.indexOf(b));
    const current=rows.includes(active);
    const row=current ? active : rows[0];
    const spread=rows.some(r=>loc(r.id).xy.join()!==loc(row.id).xy.join()) && scale<fit*5.99;
    const pin=control(String(shown.indexOf(row)+1),()=>{
      if (spread) {
        center(loc(row.id).xy,Math.min(6,scale/fit*2.75));
        say('已放大相邻地点');
        return;
      }
      const index=current ? (rows.indexOf(row)+1)%rows.length : 0;
      choose(rows[index]);
      if (rows.length>1) say(rows[index].name+' · 再点轮换');
      else if (narrow.matches) say(rows[index].name);
      $('marks').querySelector('[aria-current=true]')?.focus({preventScroll:true});
    });
    pin.title=(spread?'放大 · ':'')+rows.map(r=>r.name).join(' / ');
    pin.setAttribute('aria-label',area[loc(row.id).area]+' · '+pin.title);
    pin.setAttribute('aria-current',String(current));
    pin.className='pin'+(done(row)?' done':'')+(rows.length>1?' cluster':'');
    pin.dataset.total=rows.length;
    layer.append(pin);
    pins.push([pin,loc(row.id).xy]);
  }
  if (link && !active) {
    const focus=element('span','✦','pin');
    focus.setAttribute('aria-current','true');
    layer.append(focus);pins.push([focus,loc(link).xy]);
  }
  position();
}
function position() {
  if (!w || !h) return;
  if (pinScale!==scale) {markers();return;}
  // Do not let a pan strand the user on a blank map.
  const bounds=(off,span,width)=>span<=width ? (width-span)/2 : clamp(off,width-span,0);
  x=bounds(x,792*scale,w); z=bounds(z,478*scale,h);
  $('paper').style.transform='translate('+x+'px,'+z+'px) scale('+scale+')';
  for (const [pin,p] of pins) dot(pin,p);
  if (trip) dot($('saved'),trip.p);
  if (walked) dot($('walker'),walked);
  $('minus').disabled=scale<fit*1.01;
  $('plus').disabled=scale>=fit*5.99;
}
function center(point,magnify) {
  const [a,b]=pack(point);
  scale=clamp(magnify,1,6)*fit;
  x=w/2-a*scale; z=h/2-b*scale;
  position();
}
function reset(){
  scale=fit; x=(w-792*scale)/2; z=(h-478*scale)/2; position();
}
function zoom(factor,u=w/2,v=h/2) {
  $('status').hidden=true;
  const next=clamp(scale*factor,fit,fit*6);
  x=u-(u-x)*next/scale; z=v-(v-z)*next/scale;
  scale=next;position();
}
new ResizeObserver(()=>{
  const u=(w/2-x)/scale, v=(h/2-z)/scale,ratio=scale/fit;
  const initial=!w;
  w=port.clientWidth; h=port.clientHeight; fit=Math.min(w/792,h/478);
  scale=fit*ratio; x=w/2-u*scale; z=h/2-v*scale;
  if (initial) reset(); else position();
}).observe(port);
$('plus').onclick=()=>zoom(1.45);
$('minus').onclick=()=>zoom(1/1.45);
$('fit').onclick=reset;
$('locate').onclick=()=>{
  if (trip) {
    center(trip.p,2.15);
    say(area[trip.place]+(doors[trip.place]?' · 门外':' · 上次存档'));
  }
};
port.onwheel=e=>{
  if (e.ctrlKey) return;
  e.preventDefault();
  const box=port.getBoundingClientRect();
  zoom(Math.exp(-clamp(e.deltaY,-210,210)*.002),e.clientX-box.left,e.clientY-box.top);
};
port.onkeydown=e=>{
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  switch(e.key){
    case '0': reset();break;
    case '=':case '+': zoom(1.4);break;
    case '-':zoom(1/1.4);break;
    case 'ArrowUp': z+=46;break;
    case 'ArrowDown': z-=46;break;
    case 'ArrowLeft': x+=46;break;
    case 'ArrowRight': x-=46;break;
    default:return;
  }
  e.preventDefault();position();
};
let drag=null;
port.addEventListener('pointerdown',e=>{
  if (e.target.closest('.pin') || e.button!==0 || !e.isPrimary) return;
  $('status').hidden=true;
  port.setPointerCapture(e.pointerId);
  drag={id:e.pointerId,x:e.clientX-x,y:e.clientY-z};
  port.classList.add('drag');
});
port.addEventListener('pointermove',e=>{
  if (drag && e.pointerId===drag.id) {
    x=e.clientX-drag.x; z=e.clientY-drag.y; position();
  }
});
port.addEventListener('lostpointercapture',e=>{
  if (drag?.id===e.pointerId) {drag=null;port.classList.remove('drag');}
});

// Draw segments independently. Neither a battle return nor a loading interval
// becomes a fictitious stretch of passable terrain.
const lastTick=trace.paths.at(-1).at(-1)[0];
const legNames=['镇上','渔港','林道','高地','秘谷','雪岭','回信'];
const legs=trace.paths.map(segment=>segment.map(([tick,a,b])=>{
  const point=[a/100,0,b/100];
  const [u,v]=pack(point);
  return {tick,point,path:u.toFixed(2)+' '+v.toFixed(2)};
}));
function routeAt(value) {
  const t=(lastTick-trace.moments[0])*value/1000+trace.moments[0];
  let path='',current=legs[0][0].point;
  for (const leg of legs) {
    if (t<leg[0].tick) break;
    path+='M'+leg[0].path;
    current=leg[0].point;
    for (let i=1;i<leg.length;i++) {
      const a=leg[i-1],b=leg[i];
      if (b.tick<=t) {
        path+='L'+b.path;
        current=b.point;
      } else {
        const f=(t-a.tick)/(b.tick-a.tick);
        current=[a.point[0]+f*(b.point[0]-a.point[0]),0,a.point[2]+f*(b.point[2]-a.point[2])];
        path+='L'+pack(current).join(' ');
        break;
      }
    }
  }
  $('shade').setAttribute('d',path);
  $('trail').setAttribute('d',path);
  const stage=trace.moments.filter(mark=>t>=mark).length-1;
  const elapsed=Math.floor((t-trace.moments[0])/60);
  $('when').textContent=legNames[Math.max(stage,0)]+' · '+Math.floor(elapsed/60)+':'+pad(elapsed%60);
  walked=current; dot($('walker'),current);
}
function stop() {
  if (run) cancelAnimationFrame(run);
  run=0;
  $('play').textContent=Number($('scrub').value)===1000?'回放':'播放';
}
$('foot').onclick=()=>{
  preview=!preview;
  $('status').hidden=true;
  $('foot').setAttribute('aria-pressed',String(preview));
  $('playline').hidden=$('walker').hidden=!preview;
  if (!preview) { $('route').setAttribute('hidden','');stop();return; }
  $('route').removeAttribute('hidden');
  reset(); routeAt(Number($('scrub').value));
};
$('scrub').oninput=()=>{stop();routeAt(Number($('scrub').value));};
$('play').onclick=()=>{
  if (run) { stop(); return; }
  let start=Number($('scrub').value);
  if (start>=1000) start=0;
  const from=performance.now();
  $('play').textContent='暂停';
  reset();
  function next(now) {
    const value=Math.min(start+(now-from)/45,1000);
    $('scrub').value=value;
    routeAt(value);
    if (value<1000) run=requestAnimationFrame(next); else stop();
  }
  run=requestAnimationFrame(next);
};
document.addEventListener('visibilitychange',()=>{ if (document.hidden) stop(); });

// A deliberately small subset of ConfigFile. Numeric dictionary keys and
// StringName prefixes are the only Godot extensions in the game's camp data.
// Never parse arbitrary Variant expressions or render user-provided HTML.
function readTrip(text) {
  if (!/^\[adventure\]\s*$/m.test(text) || !/^version=4\s*$/m.test(text)) throw Error();
  const field=/^camp=(\{[\s\S]*\})\s*$/m.exec(text);
  if (!field || field.index+field[0].length !== text.length) throw Error();
  const camp=JSON.parse(field[1].replace(/^(\s*)&"/gm,'$1"').replace(/^(\s*)(\d+):/gm,'$1"$2":'));
  const city=camp.place;
  if (typeof city!=='string' || !Object.hasOwn(area,city) || !Number.isInteger(camp.hp) || !camp.flags) throw Error();
  const position=doors[city] || [camp.world_x,camp.world_y,camp.world_z];
  if (!position.every(Number.isFinite) || pack(position).some((v,i)=>v<0 || v>[792,478][i])) throw Error();
  const book=camp.letters;
  if (book!==undefined && (!book || book.edition!==1 || !Array.isArray(book.marks)
    || book.marks.length>200 || !book.marks.every(k=>typeof k==='string' && /^[a-z0-9_]{1,40}$/.test(k)))) throw Error();
  return {place:city,p:position,marks:new Set(book?.marks || []),old:book===undefined};
}
$('openFile').onclick=()=> $('file').click();
$('file').onchange=async()=>{
  const f=$('file').files[0];
  if (!f) return;
  const seq=++reading;
  $('file').value='';
  try {
    if (f.size>1048576 || !/\.(cfg|bak)$/i.test(f.name)) throw Error();
    const next=readTrip(await f.text());
    if (seq!==reading) return;
    trip=next;
    $('search').value=$('region').value='';
    $('todo').checked=false;
    selected=items.find(r=>!done(r)) || items[0];
    section=selected.g; link='';
    sync();reset();
    say(next.old?'已定位旧旅程，尚无第十章记录。':'已读取旅程。蓝点是上次存档位置。');
  } catch {
    if (seq===reading) say('无法读取。请选择第九或十章的旅程存档或备份。');
  }
};
$('forget').onclick=()=>{
  reading++; trip=null; $('todo').checked=false;
  sync(); say('已卸下存档，返回手动清单。');
};
$('openHelp').onclick=()=> $('help').showModal();
$('closeHelp').onclick=()=> $('help').close();
$('help').onclick=e=>{
  if (e.target!==$('help')) return;
  const rect=$('help').getBoundingClientRect();
  if (e.clientX<rect.left || e.clientX>rect.right || e.clientY<rect.top || e.clientY>rect.bottom) $('help').close();
};
$('search').oninput=()=>{link='';sync();reset();$('list').scrollTop=0;};
$('region').onchange=()=>{
  link=''; sync();
  const home=homes[$('region').value];
  if (home) center(home,1.98); else reset();
};
$('todo').onchange=()=>{link='';sync();};
for (const id of regions) $('region').append(new Option(area[id],id));
group.forEach((name,i)=>{
  const btn=control(name,()=>{
    section=i; $('search').value=''; link=''; sync(); $('list').scrollTop=0;
    const home=homes[$('region').value];
    if (home) center(home,1.98); else reset();
    if (narrow.matches && selected) port.scrollIntoView({block:'start',behavior:reduced.matches?'auto':'smooth'});
  });
  btn.id='cat'+i;
  btn.append(element('small'));
  $('groups').append(btn);
});
sync();
