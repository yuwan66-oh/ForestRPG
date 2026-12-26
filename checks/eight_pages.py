"""Optional delivery audit for the local file:// handouts.

Use the installed Microsoft Edge and Playwright Python bindings on the delivery
machine. The game and the two static pages do not require this package.
"""
from pathlib import Path
import hashlib
import json
import sys
from playwright.sync_api import sync_playwright
from eight_planner import OUT, build

HERE = OUT.parent
BROWSER = HERE / 'output/playwright'


def digest(page):
    return hashlib.sha256(page.read_bytes()).hexdigest()


SIZES = [(1440,982),(1280,800),(1024,768),(971,780),(912,1100),(768,1024),(730,900),(390,844),(320,720)]


def audit_page(page, document):
    errors = []
    requests = []
    page.on("console", lambda msg: errors.append(msg.text) if msg.type in ['warning','error'] else None)
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on("request", lambda req: requests.append(req.url))
    page.goto(document.as_uri())
    assert page.url.startswith('file:///')
    return errors,requests


def proof(name, data):
    (BROWSER/(name+'.json')).write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n','utf8')
    print(name.upper(),'PASS',json.dumps(data,ensure_ascii=False))


def view(page, name, expand=False):
    page.screenshot(path=str(BROWSER/(name+'.png')), full_page=expand, animations='disabled')


def geometry(page):
    bounds=page.evaluate("""() => {
      const bad=[...document.querySelectorAll('button,[role=tab],select,th,td,h1,h2,h3,dd,dt')].filter(e=>{
        const r=e.getBoundingClientRect();
        return r.width && (r.x < -1 || r.right>innerWidth+1 || e.scrollWidth>e.clientWidth+2);
      });
      return [innerWidth, document.documentElement.scrollWidth, bad.map(el=>el.id||el.innerText.slice(0,60))];
    }""")
    assert bounds[1]<=bounds[0] and not bounds[2],bounds


def planner(page):
    assert OUT.read_bytes()==build().encode('utf8')
    errors,requests = audit_page(page,OUT)
    page.wait_for_selector('.band')
    assert len(page.locator('.node').all())==18
    page.locator('#level').select_option("20")
    page.locator('#clear').click()
    keys=page.locator('.node')
    for i in [0,2,3,4,5,1,2]:
        keys.nth(i).click()
    # Learning the second arm after the final node must sustain the whole path.
    assert page.evaluate("item.stars")==[0,1,3,4,5]
    page.locator('#undo').click()
    assert page.evaluate("item.stars")==[0,2,3,4,5,1]
    page.locator('#clear').click()
    keys.nth(5).click()
    assert page.evaluate("item.stars")==[] and '先点亮' in page.locator('#notice').inner_text()
    page.locator('#preset').select_option("6")
    assert page.locator('#balance').inner_text()=='0 / 19'
    keys.nth(1).click()
    assert '不够' in page.locator('#notice').inner_text()
    assert page.evaluate('values(item)')==[738,132,310,317,127,57,115,343,350,12]
    page.locator('#keep').click()
    page.locator('#level').select_option("1")
    assert page.evaluate('item.stars')==[]
    page.locator('#undo').click()
    page.locator('#share').click()
    code=page.locator('#code').input_value()
    for invalid in ['LT8-0155411-X','LT8-2055436-0A','LT8-2055436-01B','LT8-0155400-0',
                    'LT8-2055436-00','LT8-2055436-0123456789AB','LT8-0055436-X','</script>']:
        page.locator('#code').fill(invalid)
        assert page.locator('#apply').is_disabled() and page.evaluate('serialize(item)')==code
    page.keyboard.press('Escape')
    assert page.evaluate('document.activeElement.id')=='share'
    page.locator('#preset').select_option("0")
    assert page.evaluate('values(item)')==[220,60,100,100,10,10,34,58,77,26]
    page.locator('#share').click()
    page.locator('#code').fill(code.lower())
    page.locator('#apply').click()
    assert page.evaluate('serialize(item)')==code
    page.locator('#t0').focus()
    page.keyboard.press('ArrowRight')
    page.locator('#slot0').select_option("cinder")
    assert page.evaluate('item.slots')==['cinder','amber']
    page.locator('#slot0').select_option("shell")
    page.locator('#options0 button').nth(3).click()
    assert page.evaluate("item.rod")==4
    page.locator('#preset').select_option('6')
    page.locator('#t1').focus()
    page.keyboard.press('ArrowRight')
    assert page.locator('#cost').inner_text()=='735 林币'
    page.locator('#base0').select_option('4')
    page.locator('#base1').select_option('4')
    page.locator('#cash').fill("180")
    stock=page.locator('#ledger input')
    stock.nth(10).fill("3")
    assert page.locator('#cost').inner_text()=='330 林币'
    assert page.locator('#bill').inner_text()=='还差 150 林币。'
    assert page.locator('#ledger tr').nth(10).locator('td').nth(3).inner_text()=='1'
    page.locator('#zero').click()
    assert page.locator('#cost').inner_text()=='735 林币'
    page.locator('#undo').click()
    assert page.locator('#cash').input_value()=='180' and stock.nth(10).input_value()=='3'
    page.locator('#reset').click()
    page.locator('#preset').select_option('6')
    # Check the serialized path space independently of the game's save files.
    result=page.evaluate("""() => {
      const cuts=[];
      for(let k=0;k<64;k++){
        const c=[0,1,2,3,4,5].filter(j=>k&(1<<j));
        if(c.every(j=>!j||j<3&&c.includes(0)||j===3&&(c.includes(1)||c.includes(2))||j>3&&c.includes(j-1))) cuts.push(c);
      }
      const codes=new Set(); let dual=0, over=0;
      for(const a of cuts)for(const b of cuts)for(const c of cuts){
        const v={...fresh(),lv:20, stars:[...a,...b.map(i=>6+i),...c.map(i=>12+i)]};
        const word=serialize(v); let accepted;
        try{accepted=decode(word)}catch(e){accepted=null}
        if(!accepted){
          if(remain(v)>=0)throw Error(word);
          over++;continue;
        }
        if(serialize(accepted)!==word||remain(v)<0)throw Error(word);
        codes.add(word);
        if(a.includes(5)&&b.includes(5))dual++;
      }
      return {valid:codes.size,duet:dual,over};
    }""")
    assert result==dict(valid=2245,duet=12,over=499)
    tabs=0
    for w,h in SIZES:
        page.set_viewport_size({'width':w,'height':h})
        for index in range(3):
            page.locator('#t'+str(index)).click()
            geometry(page)
            tabs+=1
            if w in (320,390,1280,1440):
                page.evaluate('scrollTo(0,0)')
                view(page,'manual_%d_%d'%(w,index),True)
        if w<=970:
            page.locator('#quickLevel').select_option("20")
            page.locator('#peek').click()
            assert page.evaluate('document.activeElement.id')=='level'
    assert not errors,errors
    assert all(x.startswith('file:///') for x in requests),requests
    assert all(x==OUT.as_uri() for x in requests),requests
    # An invalid link or an internal jump must not replace a working plan.
    for fragment in ['LT8-0155400-0','LT8-2055436-0A','LT8-2055436-0123456789AB','LT8-<div>']:
        page.goto(OUT.as_uri()+'#'+fragment)
        page.reload()
        assert page.evaluate('serialize(item)===serialize(preset(1))')
        assert '默认配法' in page.locator('#notice').inner_text()
    for fragment in dict.fromkeys(STOPS):
        page.goto(OUT.as_uri()+'#'+fragment)
        page.reload()
        assert page.evaluate('serialize(item)')==fragment
        page.evaluate("location.hash='LT8-0955400-X'")
        assert page.evaluate('serialize(item)')==fragment
    assert not errors,errors
    assert all(x.split('#')[0]==OUT.as_uri() for x in requests),requests
    proof('planner',dict(file=OUT.name,sha256=digest(OUT),tabs=tabs,duet=code,codes=result,
                         links=len(set(STOPS)),network_requests=0,issues=errors))


# Level, staff, coat, lamp, accessories and ordered talent picks from the
# archived campaign. The summit keeps the build prepared in the inn.
STOPS = [
    "LT8-0111100-X","LT8-0212100-X","LT8-1822423-X","LT8-2033463-CDFGHE0678",
    "LT8-2055463-02345689AB7","LT8-2055463-02345689AB7",
]


def try_build(page, index):
    stamp = page.locator('#snapshot').inner_text()
    assert stamp and stamp in page.locator('#try').get_attribute('aria-label')
    code = STOPS[index]
    stats = page.locator('#stats b').all_text_contents()
    with page.expect_popup() as child:
        page.locator('#try').click()
    popup = child.value
    try:
        popup.wait_for_selector('.band')
        assert popup.url==OUT.as_uri()+'#'+code and page.evaluate('film.paused')
        assert popup.evaluate('!window.opener && serialize(item)')==code
        assert popup.evaluate('values(item).slice(0,6)')==list(map(int,stats))
        assert '已载入方案' in popup.locator('#notice').inner_text()
        geometry(popup)
        popup.locator('#t1').click()
        assert popup.evaluate('[item.slots[0],item.slots[1]]')==[
            popup.locator('#slot'+str(i)).input_value() for i in range(2)]
        if index==5:
            view(popup,'loadout_summit',True)
            assert popup.evaluate('item.slots')==['cinder','amber']
        if index==2:
            view(popup,'loadout_world',True)
            assert popup.evaluate('item.slots')==['moon','amber']
        popup.locator('#share').click()
        assert popup.locator('#code').input_value()==code
    finally:
        popup.close()
    return code


def gallery(page):
    document=HERE/'showcase.html'
    errors,requests=audit_page(page,document)
    page.wait_for_function('document.querySelector("video").readyState>=1')
    q=json.loads((HERE/'cinema/quality.json').read_text('utf8'))
    clips=json.loads((HERE/'cinema/chapters.json').read_text('utf8'))
    page.context.on('request',lambda req:requests.append(req.url))
    page.context.on('weberror',lambda e:errors.append(str(e.error)))
    buttons=page.locator('.chapter')
    photos=page.locator('.still')
    assert buttons.count()==6 and photos.count()==16
    starts=page.evaluate('parts.map(x=>x.at)')
    assert starts==sorted(starts)
    assert set(starts)<={x['first']/60 for x in clips}
    moments=page.locator('.beat')
    assert moments.count()==len(clips)==30
    assert page.evaluate('shots.map(x=>[x[0],x[2]])')==[[s['first']/60,s['label']] for s in clips]
    guide=page.locator('details.guide summary')
    assert abs(page.evaluate('film.duration')-q['seconds'])<.04
    assert page.evaluate('film.volume>0 && !film.muted && film.controls===false && trigger.offsetWidth>0')
    for w,h in SIZES:
        page.set_viewport_size({'width':w,'height':h})
        geometry(page)
        page.evaluate('scrollTo(0,0)')
        if w in (1440,390,320):
            view(page,'film_%d'%w)
        guide.click()
        geometry(page)
        guide.click()
        photos.nth(0).focus()
        page.keyboard.press('Enter')
        page.wait_for_function('gallery.open&&document.querySelector("#big").naturalWidth===1280')
        assert page.evaluate("""()=>{const r=gallery.getBoundingClientRect();return r.left>=0&&r.right<=innerWidth
            &&r.top>=0&&r.bottom<=innerHeight&&gallery.scrollWidth<=gallery.clientWidth+1}"""),w
        if w in (1440,390,320):
            view(page,'lightbox_%d'%w)
        page.keyboard.press('ArrowLeft')
        assert page.locator('#number').inner_text()=='16 / 16'
        page.keyboard.press('ArrowRight')
        page.keyboard.press('Escape')
        assert page.evaluate('!gallery.open && document.activeElement===stills[0]')
    page.set_viewport_size({'width':1440,'height':982})
    for i in range(16):
        photos.nth(i).click()
        page.wait_for_function('document.querySelector("#big").complete && document.querySelector("#big").naturalWidth===1280')
        assert page.evaluate('document.querySelector("#big").naturalHeight')==720
        assert page.locator('#caption').inner_text()==photos.nth(i).locator('img').get_attribute('alt')
        page.locator('#close').click()
    page.evaluate('scrollTo(0,0)')
    page.locator('#start').click()
    page.wait_for_function('!film.paused && film.currentTime>.2 && film.controls')
    builds=[None]*6
    for i in [2,1,4,3,5,0]:
        buttons.nth(i).click()
        page.wait_for_function('(i)=>!film.seeking&&!film.paused&&active===i&&film.currentTime>=parts[i].at+.08',arg=i)
        t=page.evaluate('film.currentTime')
        assert 0<t-starts[i]<2.5
        assert buttons.nth(i).get_attribute('aria-current')=='true'
        assert page.locator('#level').inner_text()==page.evaluate('"Lv. "+parts[active].level')
        assert page.evaluate('!film.error && info.hidden && !film.muted && film.videoWidth===1280 && film.videoHeight===720')
        builds[i]=try_build(page,i)
    assert builds==STOPS
    guide.click()
    for i,shot in enumerate(clips):
        moments.nth(i).click()
        page.wait_for_function('(i)=>!film.seeking&&!film.paused&&beat===i&&film.currentTime>=shots[i][0]+.04',arg=i)
        assert moments.nth(i).get_attribute('aria-current')=='true'
        assert page.locator('#sub').inner_text()==moments.nth(i).locator('span').inner_text()
        assert 0<page.evaluate('film.currentTime')-shot['first']/60<shot['length']/60
        page.evaluate('film.pause()')
    guide.click()
    # Keep playback counters independent of decoder work after the 36 seeks.
    page.reload()
    page.wait_for_function('film.readyState>=1 && film.paused && !film.currentTime')
    page.evaluate("""()=>{
        window.progressLog={seen:[],moments:[],rates:[]};
        film.addEventListener('timeupdate',()=>{
            const log=progressLog;
            if (log.seen.at(-1)!==active) log.seen.push(active);
            if (log.moments.at(-1)!==beat) log.moments.push(beat);
            if (log.rates.at(-1)!==film.playbackRate) log.rates.push(film.playbackRate);
        });
    }""")
    page.locator('#start').click()
    page.wait_for_function('!film.paused && active===0 && film.currentTime>.2')
    # Follow without seeking, at the natural rate. No network or player save.
    page.wait_for_function('film.ended && !trigger.hidden', timeout=160000)
    assert '再看一次' in page.locator('#start').inner_text()
    assert page.evaluate('beat===29 && active===5 && !film.error && film.playbackRate===1')
    progress=page.evaluate('progressLog')
    audio=page.evaluate('film.webkitAudioDecodedByteCount')
    video=page.evaluate('film.getVideoPlaybackQuality().totalVideoFrames')
    dropped=page.evaluate('film.getVideoPlaybackQuality().droppedVideoFrames')
    print('Playback',video,'frames',dropped,'dropped',audio,'bytes',progress)
    assert progress==dict(seen=list(range(6)),moments=list(range(30)),rates=[1])
    assert audio and audio>100000 and video>=q['frames']-3
    assert not errors,errors
    assert all(x.startswith('file:///') for x in requests),requests
    proof('gallery',dict(file=document.name,sha256=digest(document),mp4=q['sha256'],
          chapter_starts=starts,views=len(SIZES),stills=16,shot_jumps=len(clips),chapter_codes=builds,decoded_frames=video,
          decoded_audio_bytes=audio,playback=progress,dropped=dropped,network_requests=0,issues=errors))


def main():
    if sys.argv[1:] not in ([],['--planner'],['--gallery']):
        raise SystemExit('Use --planner or --gallery')
    if not __debug__:
        raise RuntimeError("Run without -O")
    BROWSER.mkdir(parents=True,exist_ok=True)
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel='msedge',headless=True)
        page=browser.new_page(viewport={"width":1440,"height":982},reduced_motion='reduce')
        try:
            if "--gallery" in sys.argv:
                gallery(page)
            else:
                planner(page)
        finally:
            browser.close()


if __name__=='__main__':
    main()
