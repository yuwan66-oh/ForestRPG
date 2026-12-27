"""Optional offline presentation check with Microsoft Edge and Playwright.
Run after generating showcase.html. Use --layout to inspect only controls and
screenshots. A full run also plays every chapter from the start at normal speed.
"""
from __future__ import annotations
import json
from pathlib import Path
import sys

from playwright.sync_api import sync_playwright
from nine import runner
from nine_gallery import NAMES

WEB=runner.RESULTS/'showcase.html'
ART=runner.WORK/'browser/output/playwright'
SIZES=[(1440,940),(1280,720),(1024,768),(960,760),(930,800),(840,820),(700,900),
       (675,830),(480,800),(390,844),(360,780),(320,720)]


def inspect(page):
    issues=[]
    requests=[]
    page.set_default_timeout(9000)
    page.on('pageerror',lambda e:issues.append(str(e)))
    page.on('console',lambda m:issues.append(m.text) if m.type in ['warning','error'] else None)
    page.on('request',lambda r:requests.append(r.url))
    page.goto(WEB.as_uri(),wait_until='load')
    page.wait_for_function('document.querySelector("video").readyState>=1')
    assert page.url==WEB.as_uri() and len(page.get_by_role('button').all())==6
    page.screenshot(path=ART/'opening.png',animations='disabled')
    video=page.locator('video')
    stream=video.evaluate('v=>[v.videoWidth,v.videoHeight,v.duration,v.error]')
    assert stream[:2]==[1280,720] and 60<=stream[2]<=90 and not stream[3]
    # Trigger playback via the standard media controls before seeking.
    video.press('Space')
    page.wait_for_function('document.querySelector("video").currentTime>.65')
    video.evaluate('v=>v.pause()')
    stops=[]
    for name in NAMES.values():
        b=page.get_by_role('button',name=name)
        b.click()
        page.wait_for_function("n=>document.querySelector('#zone').textContent===n && !document.querySelector('video').seeking",arg=name)
        t=video.evaluate('v=>v.currentTime')
        coord=page.locator('#position').text_content()
        assert b.get_attribute('aria-pressed')=='true' and 'X ' in coord and 'Z ' in coord
        stops.append([name,t,coord])
    assert [row[1] for row in stops]==sorted(row[1] for row in stops)
    page.mouse.move(2,2)
    page.locator('#report').screenshot(path=ART/'frame-time.png',animations='disabled')
    seek=[]
    for i,name in enumerate(['精细','标准']):
        graph=page.locator('canvas').nth(i)
        graph.scroll_into_view_if_needed()
        point={'x':round(graph.bounding_box()['width']*(.55 if i==0 else .78)),'y':65}
        graph.hover(position=point)
        hint=page.locator('#detail').text_content()
        assert name in hint and 'ms' in hint,hint
        graph.click(position=point)
        page.wait_for_function("!document.querySelector('video').seeking")
        t=video.evaluate('v=>v.currentTime')
        region=page.locator('#zone').text_content()
        assert region==['微风高地','苍苔秘谷'][i],(t,region)
        seek.append([region,t,hint])
    graph.focus()
    graph.press('Home')
    graph.press('ArrowRight')
    assert graph.get_attribute('aria-valuenow')=='1'
    graph.press('Enter')
    page.wait_for_function("!document.querySelector('video').seeking")
    assert abs(video.evaluate('v=>v.currentTime')-4.2333)<.03
    print('CHAPTERS',stops,'SCRUB',seek,flush=True)
    for w,h in SIZES:
        page.set_viewport_size(dict(width=w,height=h))
        page.get_by_role('button',name='霜星雪岭').click()
        page.wait_for_function("!document.querySelector('video').seeking")
        page.locator('.stills a').last.scroll_into_view_if_needed()
        page.wait_for_function('[...document.images].every(i=>i.complete&&i.naturalWidth)')
        page.evaluate('window.scrollTo(0,0)')
        page.mouse.move(2,2)
        if w in (1440,960,700,390,320):
            page.screenshot(path=ART/f'full-{w}.png',full_page=True,animations='disabled')
        geom=page.evaluate("""() => [innerWidth,document.documentElement.scrollWidth,
          document.images.length,[...document.querySelectorAll('a,button,.metrics,#position,h2,h3,.stat,.read,.legend')]
          .filter(e=>e.clientWidth&&e.scrollWidth>e.clientWidth+1).map(e=>e.textContent.slice(0,25))]""")
        assert geom==[w,w,8,[]],geom
    assert not issues and all(s.startswith('file:///') for s in requests),(issues,requests)
    print('LAYOUT PASS',len(SIZES),'screens, 0 remote requests',flush=True)
    if '--layout' in sys.argv:return
    page.set_viewport_size(dict(width=1440,height=940))
    page.reload(wait_until='load')
    page.wait_for_function("document.querySelector('video').readyState>=1")
    video.evaluate("""v=>{
      window.seen=[];window.rates=[];window.timeJumps=0;
      v.addEventListener('seeking',()=>window.timeJumps++);
      v.addEventListener('timeupdate',()=>{
        const name=document.querySelector('#zone').textContent;
        if(window.seen.at(-1)!==name)window.seen.push(name);
        if(!window.rates.includes(v.playbackRate))window.rates.push(v.playbackRate);
      });
    }""")
    video.press('Space')
    page.wait_for_function('document.querySelector("video").ended',timeout=126000)
    check=video.evaluate("""v=>({chapters:window.seen,rates:window.rates,seeks:window.timeJumps,
      audio:v.webkitAudioDecodedByteCount,frames:v.getVideoPlaybackQuality().totalVideoFrames,
      dropped:v.getVideoPlaybackQuality().droppedVideoFrames})""")
    source=Path(video.get_attribute('src'))
    assert not source.is_absolute() and source.name=='one-take.mp4' and '..' not in source.parts
    film=WEB.parent/source
    meta=json.loads(film.with_name('proof.json').read_text('utf8'))
    assert runner.digest(film)==meta['sha256']
    assert check['chapters']==list(NAMES.values()) and check['seeks']==0 and check['rates']==[1],check
    assert abs(check['frames']-meta['frames'])<4 and check['audio']>100000,check
    assert not issues and all(s.startswith('file:///') for s in requests),(issues,requests)
    result=dict(page=runner.digest(WEB),video=meta['sha256'],layout=SIZES,stops=stops,curves=seek,
                remote=0,errors=issues,playback=check,graph=runner.digest(ART/'frame-time.png'))
    (runner.RESULTS/'browser.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n','utf8')
    print('OFFLINE PASS',check)


if __name__=='__main__':
    if not __debug__ or sys.argv[1:] not in ([],['--layout']):
        raise SystemExit('Use python -B checks/nine_pages.py [--layout]')
    ART.mkdir(exist_ok=True,parents=True)
    with sync_playwright() as pw:
        edge=pw.chromium.launch(channel='msedge',headless=True)
        try:
            tab=edge.new_page(viewport=dict(width=1440,height=940),offline=True,reduced_motion='reduce')
            inspect(tab)
        finally:
            edge.close()
