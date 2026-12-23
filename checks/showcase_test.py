"""Smoke test the local-file screening room. Uses installed Edge and Playwright."""
import argparse
import json
from pathlib import Path
from urllib.parse import unquote, urlparse

from playwright.sync_api import sync_playwright

ROOT=Path(__file__).resolve().parent/"journey"
OUT=ROOT/"output"/"playwright"
WIDTHS=[(1920,1080),(1280,720),(910,700),(390,844),(320,640)]

def playback(page,label,chapter,expected):
    if label!="preview":
        page.get_by_role("button",name="完整旅程" if label=="full" else "鹿神实战").click()
        page.wait_for_function("t=>Math.abs(document.querySelector('video').duration-t)<.05",arg=expected)
    video=page.locator("video")
    assert abs(video.evaluate("v=>v.duration")-expected)<.05
    items=page.locator("aside button")
    assert items.count()=={"full":14,"preview":13,"stag":12}[label]
    starts=items.evaluate_all("bs=>bs.map(b=>Number(b.dataset.start))")
    assert sorted(set(starts))==starts and starts[0]==0 and starts[-1]<expected
    button=page.get_by_role("button",name=chapter)
    time=float(button.get_attribute("data-start"))
    button.click()
    page.wait_for_function("""t=>{
        const v=document.querySelector('video')
        return v.readyState>=2 && v.currentTime>t+.52 && !v.paused
    }""",arg=time)
    video.evaluate("v=>v.pause()")
    assert button.get_attribute("aria-current")=="true"
    suffix={"preview":"","full":"-Full","stag":"-Stag"}[label]
    assert page.locator("#save").get_attribute("href").endswith("Lantern-Traveler"+suffix+".mp4")
    meta=video.evaluate("v=>[v.videoWidth,v.videoHeight,v.duration,v.currentTime,v.error?.code||0]")
    assert meta[:2]==[1280,720] and meta[4]==0
    print("PLAYBACK",chapter,meta)
    page.screenshot(path=OUT/{"full":"long.png","preview":"playback.png","stag":"stag.png"}[label])
    return meta

def inspect_stag(page,frames):
    assert page.locator("#steps").is_visible()
    page.locator("#slower").click()
    video=page.locator("video")
    rate=video.evaluate("v=>v.playbackRate")
    assert rate==.5
    actual=[]
    video.evaluate("""v=>{
        function shown(now,meta){
            window.decodedFrame=Math.round(meta.mediaTime*60)
            v.requestVideoFrameCallback(shown)
        }
        v.requestVideoFrameCallback(shown)
    }""")
    def check_frame(i):
        page.wait_for_function("""i=>{
            const v=document.querySelector('video')
            return v.paused && !v.seeking && v.readyState>=2 && Math.floor(v.currentTime*60+.00001)===i &&
                window.decodedFrame===i && document.getElementById('frame').textContent.startsWith((i+1)+' / ')
        }""",arg=i)
        actual.append(page.evaluate("window.decodedFrame"))
        assert page.locator("#frame").text_content()==f"{i+1} / {frames}"
    page.locator("video").evaluate("v=>v.currentTime=3.75")
    check_frame(225)
    page.locator("#nextFrame").click()
    check_frame(226)
    assert not video.evaluate("v=>v.controls")
    page.screenshot(path=OUT/"contact.png")
    page.locator("#backFrame").click()
    check_frame(225)
    page.locator("video").evaluate("v=>v.currentTime=0")
    check_frame(0)
    assert page.locator("#backFrame").is_disabled()
    page.locator("video").evaluate("v=>v.currentTime=v.duration-.003")
    check_frame(frames-1)
    assert page.locator("#nextFrame").is_disabled()
    video.evaluate("v=>v.currentTime=3.75")
    page.locator("#resume").click()
    page.wait_for_function("()=>{const v=document.querySelector('video');return v.controls && !v.paused && v.playbackRate===.5}")
    page.locator("#resume").click()
    assert video.evaluate("v=>v.paused")
    print("STAG STEPPING PASS",frames,actual)
    return {"actual_frames":actual,"rate":rate}

def images(page):
    thumbs=page.locator("#gallery a")
    assert thumbs.count()==30
    thumbs.first.click()
    assert page.locator("dialog").is_visible()
    page.keyboard.press("ArrowLeft")
    assert "30 / 30" in page.locator("#caption").inner_text()
    page.get_by_role("button",name="下一张").click()
    for i in range(1,31):
        page.wait_for_function("""()=>{
            const image=document.getElementById('still')
            return image.complete && image.naturalWidth===1280 && image.naturalHeight===720
        }""")
        assert page.locator("#caption").inner_text().startswith(str(i)+" / 30")
        assert page.locator("#still").get_attribute("src")==thumbs.nth(i-1).evaluate("e=>e.href")
        if i==16:page.screenshot(path=OUT/"zoom.png")
        page.keyboard.press("ArrowRight")
    page.keyboard.press("Escape")
    assert not page.locator("dialog").is_visible()

def music(page):
    for i,duration in enumerate([64,90,60]):
        song=page.locator(".songs button").nth(i)
        song.click()
        page.wait_for_function("""n=>{
            const a=document.querySelector('audio')
            return !a.paused && a.currentTime>.13 && Math.abs(a.duration-n)<.05
        }""",arg=duration)
        assert song.get_attribute("aria-pressed")=="true" and page.locator("video").evaluate("v=>v.paused")
    page.locator("audio").evaluate("a=>a.currentTime=30")
    page.wait_for_function("document.querySelector('audio').currentTime>30.2")
    page.locator("#album").evaluate("a=>a.scrollIntoView()")
    page.screenshot(path=OUT/"album.png")
    page.locator("aside button").first.click()
    page.wait_for_function("document.querySelector('audio').paused && !document.querySelector('video').paused")
    page.locator("video").evaluate("v=>v.pause()")
    print("FLAC PLAYBACK PASS")

def main(channel):
    OUT.mkdir(exist_ok=True,parents=True)
    errors=[]
    streams=[]
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel=channel,headless=True,args=["--mute-audio","--disable-background-networking"])
        context=browser.new_context(locale="zh-CN",viewport={"width":1360,"height":860},offline=True)
        page=context.new_page()
        page.set_default_timeout(14000)
        page.on("pageerror",lambda e:errors.append(str(e)))
        page.on("requestfailed",lambda r:errors.append(str(r.url)+" "+str(r.failure))
                if "ABORTED" not in str(r.failure) else None)
        page.on("console",lambda m:errors.append(m.text) if m.type=="error" else None)
        page.goto((ROOT/"showcase.html").as_uri())
        page.wait_for_selector("aside button")
        print(page.locator("aside").aria_snapshot())
        page.wait_for_function("document.querySelector('video').readyState>=1")
        page.screenshot(path=OUT/"desktop.png")
        probe=json.loads((ROOT/"reel.json").read_text("utf8"))
        probe["stag"]=json.loads((ROOT.parent/"stag/clip.json").read_text("utf8"))
        for label,chapter in [("preview","晨曦提灯"),("full","旧歌重圆"),("stag","觉醒咆哮")]:
            streams.append(playback(page,label,chapter,float(probe[label]["duration"])))
        stag=inspect_stag(page,int(probe["stag"]["nb_frames"]))
        page.get_by_role("button",name="展示片").click()
        page.wait_for_function("document.querySelector('video').duration>60 && document.querySelector('video').duration<100")
        stag["restored"]=page.locator("video").evaluate("v=>v.playbackRate")
        assert page.locator("#steps").is_hidden() and stag["restored"]==1
        music(page)
        images(page)
        for w,h in WIDTHS:
            page.set_viewport_size({"width":w,"height":h})
            page.evaluate("window.scrollTo(0,0)")
            page.wait_for_timeout(140)
            assert page.evaluate("document.documentElement.scrollWidth")<=w
            if w==390:page.screenshot(path=OUT/"narrow.png")
        for url in page.locator("a[download]").evaluate_all("refs=>refs.map(a=>a.href)"):
            parsed=urlparse(url)
            assert parsed.scheme=="file" and (ROOT/unquote(parsed.path).split("/journey/")[-1]).is_file()
        page.goto((ROOT/"showcase.html").as_uri()+"#stag")
        page.wait_for_function("document.querySelector('video').duration<40 && document.querySelector('video').readyState>=1")
        assert page.locator("#deer").get_attribute("aria-pressed")=="true"
        for w,h in WIDTHS:
            page.set_viewport_size({"width":w,"height":h})
            assert page.evaluate("document.documentElement.scrollWidth")<=w
            if w==390:page.screenshot(path=OUT/"stag_narrow.png")
        assert not errors,errors
        context.close()
        browser.close()
    summary={"videos":streams,"shots":30,"songs":3,"errors":errors,"widths":[w for w,_ in WIDTHS],
             "stag":stag}
    (OUT/"test.json").write_text(json.dumps(summary,indent=2),encoding="utf8")
    print("LOCAL SHOWCASE PASS")

if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("--channel",default="msedge")
    main(cli.parse_args().channel)
