"""Open the standalone post road in Edge, with networking blocked.

Only QA saves are read. Run with --proof on the delivery machine to check
the archived v9 journey and all v10 mounted test cases as well.
"""
import argparse
import hashlib
import json
import re
import time

from playwright.sync_api import sync_playwright

from ten_atlas import OUTPUT,ROOT,render,compact,content,SRC
from ten_pages import load

OUT=ROOT/'checks/ten'
COUNTS=[9,6,12,13,4,7]


def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def wait_until(page,expr):
    # Browser-side eval on the next frame is intentionally forbidden by
    # the standalone page's CSP. Poll via the debugging protocol instead.
    end=time.monotonic()+5
    while time.monotonic()<end:
        if page.evaluate(expr):
            return
        page.wait_for_timeout(32)
    raise TimeoutError(expr)


def safe(page,width):
    result=page.evaluate('''()=>{
      const bad=[];
      for (const node of document.querySelectorAll('main,.title,.tools,#progress,nav,.detail,.work,.scope,#focus,#more,.info,.row,.row button,.filters,summary,#playline,#groups button')) {
        const box=node.getBoundingClientRect();
        if (box.width===0) continue;
        if (box.right>innerWidth+.25 || box.left<-.25 || node.scrollWidth>node.clientWidth+2)
          bad.push([node.tagName,node.id,node.className,node.textContent.slice(0,22),box.left,box.right,node.scrollWidth,node.clientWidth]);
      }
      return [innerWidth,document.documentElement.scrollWidth,bad];
    }''')
    assert result==[width,width,[]],result


def geometry(page,folder):
    sizes=[(1660,950),(1440,900),(1366,768),(1280,720),(1110,865),(1024,768),
           (890,660),(836,900),(835,900),(744,880),(606,760),(575,820),
           (477,757),(412,880),(375,816),(360,800),(320,690)]
    for width,height in sizes:
        page.set_viewport_size(dict(width=width,height=height))
        page.evaluate('scrollTo(0,0)')
        page.wait_for_timeout(50)
        safe(page,width)
        if width in (1440,1280,835,375,320):
            page.screenshot(path=folder/f'atlas_{width}.png',full_page=True)
    return sizes


def targets(page,views):
    """Every button must actually receive pointer events, even in the harbour."""
    results=[]
    for width,height in views:
        page.set_viewport_size(dict(width=width,height=height))
        page.wait_for_timeout(75)
        facts=page.evaluate("""()=>{
          let n=0,visible=0;
          const errors=[];
          for(const button of document.querySelector('#groups').children) {
            button.click();
            window.scrollTo(0,0);
            for(const [icon] of pins) {
              const r=icon.getBoundingClientRect(), a=r.left+r.width/2,b=r.top+r.height/2;
              if(document.elementFromPoint(a,b)!==icon) errors.push(['blocked',icon.title,a,b]);
              if(pins.some(([other])=>{
                if(other===icon)return false;
                const t=other.getBoundingClientRect();
                return Math.hypot(t.left-r.left,t.top-r.top)<r.width;
              })) errors.push(['collision',icon.title]);
              n+=Number(icon.dataset.total);
              visible++;
            }
          }
          document.querySelector('#cat0').click();
          window.scrollTo(0,0);
          return {n,visible,errors};
        }""")
        assert facts['n']==51 and facts['visible']>20 and not facts['errors'],(width,facts)
        results.append([width,facts['visible']])
    return results


def operate(page,folder):
    page.set_viewport_size(dict(width=1320,height=840))
    page.wait_for_timeout(80)
    page.locator('#openHelp').click()
    assert page.locator('#help').is_visible()
    page.keyboard.press('Escape')
    assert not page.locator('#help').is_visible()
    assert page.evaluate('document.fonts.check("15px Figtree")')
    page.locator('#port').focus()
    page.keyboard.press('+')
    before=page.evaluate('x')
    page.keyboard.press('ArrowRight')
    assert page.evaluate('x')<before
    page.keyboard.press('0')
    assert page.evaluate('scale===fit')
    box=page.locator('#port').bounding_box()
    ax,ay=box['x']+box['width']*.5,box['y']+box['height']*.77
    page.mouse.move(ax,ay)
    page.mouse.wheel(0,-180)
    wait_until(page,'scale>fit')
    here=page.evaluate('x')
    page.mouse.down()
    page.mouse.move(ax-82,ay,steps=4)
    page.mouse.up()
    assert page.evaluate('x')<here-20
    page.locator('#fit').click()
    page.locator('.pin.cluster').click()
    assert page.evaluate('selected.k')=='end'
    page.locator('.pin.cluster').click()
    assert page.evaluate('selected.k')=='postlude'
    # Validate the projection of all list entries against the image itself,
    # including three tasks at a single postbox and NPCs shown twice.
    visited=[]
    for i,count in enumerate(COUNTS):
        page.locator('#cat'+str(i)).click()
        assert page.locator('.row').count()==count
        for row in page.evaluate('shown.map(r=>r.k)'):
            page.locator('#visit-'+row).click()
            assert page.evaluate('selected.k')==row
            assert not page.locator('#more details').evaluate('e=>e.open')
            err=page.evaluate('''()=>{
              const image=document.querySelector('#world').getBoundingClientRect();
              const icon=document.querySelector('.pin[aria-current=true]').getBoundingClientRect();
              const point=places[selected.id].xy;
              const dx=icon.x+icon.width/2-image.x-image.width*(point[0]+56)/288;
              const dz=icon.y+icon.height/2-image.y-image.height*(point[2]+123)/236;
              return Math.hypot(dx,dz);
            }''')
            assert err<.12,(row,err)
            if row=='part3':
                page.screenshot(path=folder/'player.png')
            visited.append(row)
    assert len(visited)==len(set(visited))==51
    page.locator('#search').fill('小桃')
    assert page.locator('.row').count()==2
    page.locator('#visit-done0').click()
    page.locator('#more summary').click()
    page.locator('#more button').last.click()
    assert page.evaluate('link')=='ten_soot2'
    assert page.locator('#focus h2').inner_text().endswith('旧信堆')
    page.locator('#cat2').click()
    page.locator('#tick-mail6').check()
    assert page.locator('#progress').inner_text().endswith('1 / 51')
    page.locator('#region').select_option('Tidevault')
    page.locator('#todo').check()
    assert page.locator('.row').count()==1 and page.evaluate('selected.k')=='mail7'
    page.locator('#search').fill('找不到')
    assert page.locator('.row').count()==0
    page.locator('.empty button').click()
    assert page.locator('.row').count()==12
    page.locator('#foot').click()
    assert page.locator('#route').is_visible()
    page.locator('#scrub').focus()
    page.keyboard.press('Home')
    assert '镇上' in page.locator('#when').inner_text()
    page.locator('#play').click()
    wait_until(page,'document.getElementById("scrub").valueAsNumber>3')
    page.locator('#play').click()
    assert page.evaluate('run===0')
    page.locator('#scrub').focus()
    page.keyboard.press('End')
    assert '回信' in page.locator('#when').inner_text()
    segments=page.locator('#trail').get_attribute('d').count('M')
    assert segments==len(content()['trace']['paths'])
    page.screenshot(path=folder/'tracks.png')
    page.locator('#foot').click()
    return dict(visited=visited,segments=segments)


def put(page,p):
    page.locator('#file').set_input_files(p)
    wait_until(page,'trip!==null')


def proof(page,folder):
    # Every source is a QA fixture under a test root, never a player profile.
    root=ROOT.parent/'ForestRPG-Win64-10/work/mounted'
    old=ROOT.parent/'ForestRPG-Win64-9/work/mounted/eight_journey/LanternTraveler9/route8_ascended.cfg'
    after=root/'ten_afterword/LanternTraveler10/afterword.cfg'
    fresh=root/'ten_journey/LanternTraveler10/journey10_final.cfg'
    inputs=[old,*sorted(root.glob('*/LanternTraveler10/*.cfg'))]
    assert all(p.resolve()==p and p.is_file() for p in inputs)
    assert digest(old)=='4eab2458e5a5c8ebb03127dd8347bfc5d1d8cc92be155db682b979413a9acb4d'
    original={p.relative_to(ROOT.parent).as_posix():digest(p) for p in inputs}
    received=page.evaluate('''texts=>texts.map(text=>{
      const s=readTrip(text);return [s.place,s.old,s.p,items.filter(i=>s.marks.has(i.k)).length];
    })''',[p.read_text('utf-8-sig') for p in inputs])
    base=content()
    assert len(inputs)==len(received)
    for f,got in zip(inputs,received):
        camp=f.read_text('utf8').split('camp=')[1].replace('&"','"')
        values=json.loads(re.sub(r'^(\d+):',r'"\1":',camp,flags=re.M))
        expected=values['place']
        pos=base['doors'][expected] if expected in base['doors'] else [values['world_'+k] for k in 'xyz']
        completed=sum(i['k'] in values.get('letters',{}).get('marks',[]) for i in base['items'])
        assert got==[expected,'letters' not in values,pos,completed],(f,got)
    put(page,old)
    assert page.evaluate('trip.old && items.filter(done).length===0')
    page.locator('#forget').click()
    put(page,fresh)
    assert page.evaluate('items.filter(done).length')==30
    page.locator('#locate').click()
    page.locator('#todo').check()
    page.locator('#cat3').click()
    assert page.locator('.row').count()==13
    page.screenshot(path=folder/'journey.png')
    page.locator('#forget').click()
    put(page,after)
    assert page.evaluate('items.filter(done).length===51')
    broken=[
        b'foo','[adventure]\nversion=4\ncamp={'.encode(),
        after.read_bytes().replace(b'"edition": 1',b'"edition": 11'),
        after.read_bytes().replace(b'"world_z": 6.58',b'"world_z": 2000'),
        after.read_bytes().replace(b'"place": "Main"',b'"place": "__proto__"'),
        b'x'*1048577,b'[adventure]\nversion=4\ncamp={}\n<script>window.HACK=1</script>']
    for bad in broken:
        page.evaluate('document.querySelector("#status").hidden=true')
        page.locator('#file').set_input_files(dict(name='test.cfg',mimeType='text/plain',buffer=bad))
        wait_until(page,'!document.getElementById("status").hidden')
        assert '无法读取' in page.locator('#status').inner_text()
        assert page.evaluate('items.filter(done).length===51 && !window.HACK')
    page.locator('#forget').click()
    assert page.evaluate('manual.has("mail6")')
    page.locator('#file').set_input_files(dict(name='lantern_trip_v1.cfg.bak',mimeType='text/plain',buffer=after.read_bytes()))
    wait_until(page,'items.filter(done).length===51')
    page.locator('#cat3').click()
    for width in [1024,836,747,575,390,320]:
        page.set_viewport_size(dict(width=width,height=828))
        page.wait_for_timeout(65)
        safe(page,width)
    page.locator('#forget').click()
    assert all(digest(p)==original[p.relative_to(ROOT.parent).as_posix()] for p in inputs)
    steps=OUT/'paper-track/ten_track'
    observed=json.loads((steps/'footprints.json').read_text('utf8'))
    assert compact(observed)==base['trace']
    assert 'POSTROAD PASS' in (steps/'run.log').read_text('utf8')
    for name in ('landings','fights','borders','letters','events','frames'):
        assert json.loads((steps/'postroad.json').read_text('utf8'))[name]==json.loads(
            (OUT/'pixels-full/postroad.json').read_text('utf8'))[name]
    return dict(checked=original,positions=received,damaged=len(broken),counts=[0,30,51],
                trace=digest(steps/'footprints.json'),line=digest(SRC/'footsteps.json'))


def mobile(browser,folder):
    page=browser.new_page(viewport=dict(width=390,height=844),is_mobile=True,
                          reduced_motion='reduce',has_touch=True,device_scale_factor=1)
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.on('request',lambda r:errors.append(r.url[:90]) if not r.url.startswith(('file:','data:')) else None)
    page.route('https://**/*',lambda r:r.abort())
    page.route('http://**/*',lambda r:r.abort())
    page.goto(OUTPUT.as_uri())
    page.set_default_timeout(5000)
    page.locator('#cat3').tap()
    spot=page.locator('.pin[title^="放大"]').first
    assert spot.is_visible()
    count=page.locator('.pin').count()
    spot.tap()
    assert page.locator('.pin').count()>count
    page.locator('#fit').tap()
    page.locator('#visit-part5').tap()
    assert page.evaluate('selected.k')=='part5'
    page.locator('#more summary').tap()
    page.locator('#more button').last.tap()
    assert page.evaluate('link')=='ten_air5'
    safe(page,390)
    page.evaluate('scrollTo(0,0)')
    page.wait_for_timeout(150)
    assert page.locator('.pin[aria-current=true]').inner_text()=='11'
    page.screenshot(path=folder/'phone.png',full_page=True)
    page.locator('#fit').tap()
    page.locator('#foot').tap()
    assert page.locator('#playline').is_visible()
    page.locator('#plus').tap()
    assert page.evaluate('scale>fit')
    page.locator('#openHelp').tap()
    assert page.locator('#help').is_visible()
    page.locator('#closeHelp').tap()
    assert not errors,errors
    page.close()
    return True


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--proof',action='store_true')
    args=parser.parse_args()
    if not __debug__ or not re.fullmatch(r'[a-z0-9-]+',args.label):
        parser.error('Use a fresh lowercase test label with assertions enabled')
    assert render()==OUTPUT.read_bytes()
    folder=OUT/args.label
    folder.mkdir(parents=True,exist_ok=False)
    result={'atlas':digest(OUTPUT)}
    with sync_playwright() as p:
        browser=p.chromium.launch(channel='msedge',headless=True)
        page,errors,web=load(browser,1440,900,OUTPUT)
        page.emulate_media(reduced_motion='reduce')
        page.set_default_timeout(5000)
        try:
            wait_until(page,'document.querySelectorAll(".row").length===9')
            result['views']=geometry(page,folder)
            result['hits']=targets(page,result['views'])
            result['map']=operate(page,folder)
            if args.proof:
                result['proof']=proof(page,folder)
            result['mobile']=mobile(browser,folder)
            assert not errors and not web,(errors,web)
            result.update(errors=errors,network=web,engine=browser.version)
        except Exception:
            page.screenshot(path=folder/'failure.png',full_page=True)
            print('Browser reports',errors,web)
            raise
        finally:
            browser.close()
    result['shots']={f.name:digest(f) for f in folder.glob('*.png')}
    (folder/'result.json').write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n','utf8')
    print('PAPER MAP PASS',len(result['views']),'viewports',len(result['map']['visited']),'entries',
          len(result.get('proof',{}).get('checked',{})),'profiles')


if __name__=='__main__':
    main()
