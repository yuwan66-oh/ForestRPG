"""Verify the offline Chapter 10 gallery in locally installed Edge.
Requires the optional Python playwright package. Never serves or fetches URLs.
"""
import argparse
from playwright.sync_api import sync_playwright
from ten_gallery import GALLERY, SCENES, OUT, read, save, runner

PAGE=OUT/'showcase.html'


def load(browser, width, height, url=PAGE):
    page=browser.new_page(viewport=dict(width=width,height=height))
    errors=[]
    external=[]
    def guard(route):
        uri=route.request.url
        if uri.startswith(('file:','data:','blob:')):
            route.continue_()
        else:
            external.append(uri)
            route.abort()
    page.route('**/*',guard)
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.on('console',lambda m:errors.append(m.text) if m.type=='error' else None)
    page.set_default_timeout(30000)
    page.goto(url.as_uri(),wait_until='load')
    assert page.url==url.as_uri()
    return page,errors,external


def layout(page, folder):
    views=[]
    for width,height in [(1440,935),(1280,880),(1024,768),(999,730),(840,905),
                         (815,920),(740,980),(551,860),(500,820),(412,898),(375,828),(320,740)]:
        page.set_viewport_size(dict(width=width,height=height))
        page.evaluate('document.documentElement.style.scrollBehavior="auto";window.scrollTo(0,0)')
        page.wait_for_timeout(80)
        info=page.evaluate('''()=>{const bad=[];
         for(const e of document.querySelectorAll('.cue,.part,.head,.still,header,nav,.tools,.progress')){
           const b=e.getBoundingClientRect();
           if(b.left<-.1 || b.right>innerWidth+.1 || e.scrollWidth>e.clientWidth+1)bad.push([e.className,e.textContent.trim().slice(0,22),b.left,b.right,e.clientWidth,e.scrollWidth]);
         }
         return [innerWidth,document.documentElement.scrollWidth,document.querySelectorAll('.cue').length,document.querySelectorAll('.part').length,document.querySelectorAll('.still').length,bad]
        }''')
        assert info==[width,width,len(SCENES),6,len(GALLERY),[]],info
        if width in (1440,1280,375):
            page.screenshot(path=folder/(str(width)+'.png'))
        views.append([width,height])
    return views


def interact(page,folder,watch=True):
    checks=[]
    if watch:
        page.wait_for_function("document.querySelector('video').readyState>0")
        video=page.locator('video')
        # Disabled HTML tracks expose a null cue list. Turn captions on just
        # like a viewer, then also check their text and restoration below.
        prior=video.evaluate("v=>v.textTracks[0].mode")
        assert prior=='disabled'
        video.evaluate("v=>{v.textTracks[0].mode='showing'}")
        meta=video.evaluate("v=>[v.videoWidth,v.videoHeight,v.duration,!!v.error,v.textTracks[0].cues.length]")
        cues=video.evaluate("v=>Array.from(v.textTracks[0].cues,c=>[c.text,c.startTime,c.endTime])")
        assert [c[0] for c in cues]==[s[1] for s in SCENES.values()]
        assert all(b[1]==a[2] for a,b in zip(cues,cues[1:])) and cues[-1][2]>=meta[2]
        assert meta[:2]==[1280,720] and 60<=meta[2]<=90 and meta[3:]==[False,15],meta
        for i,title in enumerate(SCENES.values()):
            button=page.locator('.cue').nth(i)
            button.click()
            page.wait_for_function('(i)=>current===i && !video.paused && video.readyState>1',arg=i)
            page.wait_for_function('(i)=>!video.seeking && subs.activeCues?.[0]?.text===clips[i].line',arg=i)
            tip=page.locator('#reelTitle').inner_text()
            assert tip==title[0]
            page.evaluate('video.pause()')
            assert button.get_attribute('aria-pressed')=='true'
            checks.append([tip,page.evaluate('video.currentTime')])
        assert [t for _,t in checks]==sorted(t for _,t in checks)
        video.evaluate("(v,mode)=>v.textTracks[0].mode=mode",prior)
    page.set_viewport_size({'width':1280,'height':820})
    page.locator('#clear').click()
    page.locator('.part').first.click()
    page.keyboard.press('6')
    assert page.evaluate('selected')==33
    # Exercise actual Vorbis decoding and scheduled AudioBufferSourceNodes.
    page.locator('#play').click()
    page.wait_for_function("running || document.querySelector('#play').textContent==='重新载入'")
    assert page.evaluate('running && video.paused')
    page.wait_for_timeout(560)
    phase=page.evaluate('origin')
    quiet=page.evaluate("lanes.map(n=>n.gain.value)")
    assert quiet[0]>.9 and quiet[-1]>.9 and max(quiet[1:5])<.01,quiet
    page.locator('#all').click()
    page.wait_for_timeout(460)
    assert page.evaluate('origin')==phase and page.evaluate('selected')==63
    parts=page.evaluate('band.map(p=>[p.buf.duration,p.buf.numberOfChannels,p.node.loop,p.node.loopEnd])')
    assert all(abs(d-64)<.03 and c==2 and loop and length==64 for d,c,loop,length in parts)
    page.locator('#concert').screenshot(path=folder/'voices.png')
    page.keyboard.press('5')
    page.wait_for_timeout(590)
    assert page.evaluate('selected===47 && lanes[4].gain.value<.01 && origin')==phase
    page.locator('.part').nth(4).click()
    page.wait_for_timeout(560)
    assert page.evaluate('lanes[4].gain.value>.68 && selected===63')
    page.locator('#play').click()
    assert page.evaluate('!running && pauseAt>1.')
    page.locator('#play').click()
    page.wait_for_function('running')
    if watch:
        page.locator('.cue').first.click()
        page.wait_for_function('!running && !video.paused')
        page.evaluate('video.pause()')
    else:page.locator('#play').click()
    page.set_viewport_size(dict(width=375,height=830))
    page.locator('.still').first.click()
    page.keyboard.press('ArrowLeft')
    assert page.locator('#detail').inner_text()==GALLERY[-1][-1]
    for i,(_,_,_,title) in enumerate(GALLERY):
        page.keyboard.press('ArrowRight')
        page.wait_for_function("document.querySelector('#large').naturalWidth===1280 && document.querySelector('#large').complete")
        assert page.locator('#detail').inner_text()==title
        if i==1:page.screenshot(path=folder/'detail.png')
    page.keyboard.press('Escape')
    assert not page.locator('dialog').is_visible()
    return dict(chapters=checks,stems=parts,manual_gain=quiet,stills=len(GALLERY))


def play(browser,folder,proof):
    page,errors,outside=load(browser,1280,900)
    page.wait_for_function("video.readyState>0")
    page.evaluate("""()=>{
      window.measure={seen:[],rates:[],seeks:0,stalls:0};
      video.addEventListener('timeupdate',()=>{
        if(!measure.seen.includes(current))measure.seen.push(current)
        if(!measure.rates.includes(video.playbackRate))measure.rates.push(video.playbackRate)
      });
      video.addEventListener('seeking',()=>measure.seeks++);
      video.addEventListener('waiting',()=>{if(video.currentTime>.2)measure.stalls++});
      document.querySelector('video').play()
    }""")
    page.wait_for_function('video.ended',timeout=190000)
    stats=page.evaluate('''()=>({...measure,seconds:video.duration,frames:video.getVideoPlaybackQuality().totalVideoFrames,dropped:video.getVideoPlaybackQuality().droppedVideoFrames,decoded_audio:video.webkitAudioDecodedByteCount})''')
    assert not errors and not outside,(errors,outside)
    assert stats['rates']==[1] and stats['seeks']==0 and stats['seen']==list(range(15)),stats
    assert abs(stats['frames']-proof['frames'])<4 and stats['decoded_audio']>100000,stats
    page.close()
    return stats


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--playback',action='store_true')
    a=parser.parse_args()
    if not __debug__ or not a.label.replace('-','').isalnum():parser.error('Enable assertions and choose a new label')
    page_data=read(OUT/'exhibition.json')
    assert page_data['page']==runner.digest(PAGE)
    proof=read(OUT/page_data['film']/'proof.json')
    assert page_data['video']==proof['sha256']==runner.digest(OUT/page_data['film']/'chapter.mp4')
    folder=OUT/a.label
    folder.mkdir(exist_ok=False)
    with sync_playwright() as driver:
        browser=driver.chromium.launch(channel='msedge',headless=True,args=['--autoplay-policy=no-user-gesture-required'])
        page,errors,outside=load(browser,1440,935)
        views=layout(page,folder)
        controls=interact(page,folder)
        assert not errors and not outside,(errors,outside)
        page.close()
        movie=play(browser,folder,proof) if a.playback else None
        browser.close()
    save(folder/'result.json',dict(errors=errors,remote=outside,layout=views,controls=controls,playback=movie,**{k:page_data[k] for k in ('video','page')}))
    print('OFFLINE EXHIBITION PASS',len(views),'window sizes',len(controls['stems']),'instruments',movie,flush=True)

if __name__=='__main__':main()
