"""Build an offline, local FPS contact sheet.

After python -B checks/eight.py check_speed8 --display eight_perf --real-time
run python -B checks/eight_benchbook.py check_speed8. Use --delivery instead
on the acceptance machine to include the Windows executable and the slower runs.
All paths are relative to the report. It never launches the game.
"""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
from statistics import mean

ROOT=Path(__file__).resolve().parents[1]
HOME=ROOT/'checks/eight'
TEMPLATE=ROOT/'tools/eight_benchbook.html'
SITES={
    'square':'森荫镇 · 喷泉广场','mill':'森荫镇 · 风车小丘','bridge':'荧光林道 · 木桥',
    'wind':'微风高地 · 花田','overlook':'微风高地 · 晴空观星台','cave':'苍苔秘谷 · 潭水',
    'shop':'森荫镇 · 麦香工坊','inn':'森荫镇 · 炉火旅店','market':'琥珀湖畔 · 集市',
    'port':'琥珀湖畔 · 长栈桥','lamps':'琥珀湖畔 · 归帆灯会','ice':'霜星雪岭 · 冰湖',
    'tower':'霜星雪岭 · 古钟塔','keeper':'琥珀湖畔 · 守灯人的小屋','lodge':'霜星雪岭 · 雪松驿站',
    'crab':'野外战 · 潮钳寄蟹','owl':'首领战 · 霜冠古鸮','moth':'首领战 · 月潮羽蛾',
    'stag':'首领战 · 苍林鹿神','foundry':'森荫镇 · 锻造工坊','star_dial':'森荫镇 · 西桥星盘',
    'mantle':'湖畔精英 · 珀壳王蟹','crown':'雪岭精英 · 雪冕狐王','sentinel':'守望精英 · 雪冕狐王',
    'meteor':'深渊三层 · 星陨连击','starburst':'深渊四层 · 极光星爆',
}
STILL={'town':'森荫镇 · 喷泉广场','Harbor':'琥珀湖畔 · 进港小路','Ridge':'霜星雪岭 · 山口',
       'owl':'首领战 · 霜冠古鸮','vault':'深渊一层 · 晴空剑卫'}


def read(path):
    return json.loads(path.read_text('utf8'))


def link(path):
    if not path.is_file() or not path.resolve().is_relative_to(ROOT.parent):
        raise ValueError(path)
    return Path(os.path.relpath(path,HOME)).as_posix()


def route(label,caption):
    if not re.fullmatch(r'[\w-]+',label):
        raise ValueError(label)
    root=HOME/label
    source=root/'performance.json'
    data=read(source)
    assert data['duration']==4 and data['warmup']==96
    assert len(data['rows'])==len(SITES)*2
    rows=[]
    for site,title in SITES.items():
        samples=[]
        for q in (2,1):
            hit,=[x for x in data['rows'] if x['site']==site and x['quality']==q]
            assert hit['ms']>=4000
            view=root/f'bench_{site}{q}.png'
            ok=hit['fps']>=50 and hit['p95']<=26 and hit['over50']<=2
            samples.append(dict(hit,ok=ok,picture=link(view)))
        rows.append(dict(site=site,title=title,samples=samples))
    return dict(caption=caption,device=data['hardware'],file=link(source),points=rows,still=False)


def native(record,device):
    source=ROOT.parent/record['directory']
    raw=read(source)
    assert len(raw['rows'])==10 and raw['rows']==record['rows']
    rows=[]
    for site,title in STILL.items():
        samples=[]
        for q in (2,1):
            hit,=[x for x in raw['rows'] if x['site']==site and x['quality']==q]
            assert len(hit['fps'])==6 and hit['mean']==round(mean(hit['fps']),2)
            view=source.parent/f'{site}_{q}/warm.png'
            samples.append(dict(fps=hit['mean'],seconds=hit['fps'],quality=q,
                                picture=link(view),ok=min(hit['fps'])>=50))
        rows.append(dict(site=site,title=title,samples=samples))
    return dict(caption='解压版 · 5 个机位',device=device,file=link(source),points=rows,still=True)


def render(records):
    for rec in records:
        rec['averages']=[round(mean(x['samples'][n]['fps'] for x in rec['points']),2) for n in range(2)]
        rec['passed']=sum(s['ok'] for x in rec['points'] for s in x['samples'])
    payload=json.dumps(records,ensure_ascii=False,separators=(',',':')).replace('<',r'\u003c')
    raw=TEMPLATE.read_text('utf8')
    assert raw.count('@@DATA@@')==1
    return raw.replace('@@DATA@@',payload)


def write(records,output):
    output.write_text(render(records),encoding='utf8',newline='\n')
    print(output.name,[(r['caption'],r['passed'],len(r['points'])*2,r['averages']) for r in records])


def series(d,labels=()):
    if d is not None:
        latest=next(reversed(d['performance_runs']))
        initial=route(latest,'工程 · 默认同步')
        records=[initial,native(d['retail'],d['device'])]
        for label,run in d['performance_runs'].items():
            if label!=latest:
                caption='工程 · 默认同步' if run['vsync'] else '工程 · 关闭垂直同步'
                records.append(route(label,caption))
        for i,group in enumerate(d['diagnostics'],1):
            run=route(group['folder'],f'过程记录 {i} · 26 站')
            assert sum(not x['ok'] for row in run['points'] for x in row['samples'])==len(group['exceptions'])
            records.append(run)
        records.append(route('framerate','首轮 · 奖励提示修正前'))
    else:
        records=[route(label,label) for label in labels]
    return records


def build(delivery,labels):
    records=series(read(HOME/'acceptance.json') if delivery else None,labels)
    target=HOME/('performance.html' if delivery else 'timings.html')
    write(records,target)
    return target,records


def test(path,records):
    from playwright.sync_api import sync_playwright
    out=HOME/'output/playwright'
    out.mkdir(exist_ok=True,parents=True)
    if not path.name.isascii():
        raise ValueError(path)
    seen=[]
    requests=[]
    errors=[]
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel='msedge',headless=True,args=['--disable-gpu'])
        page=browser.new_page(viewport={'width':1366,'height':840})
        page.set_default_timeout(7000)
        page.on('pageerror',lambda exc:errors.append(str(exc)))
        page.on('console',lambda evt:errors.append(evt.text) if evt.type in ('warning','error') else None)
        page.on('request',lambda req:requests.append(req.url))
        page.goto(path.as_uri())
        def geometry():
            hidden=page.evaluate("""() => Array.from(document.querySelectorAll('button,h1,h2,h3,dd,td,th')).filter(e=>{
                const r=e.getBoundingClientRect();
                return r.width && (e.scrollWidth>e.clientWidth+1 || r.x< -1 || r.right>innerWidth+1)
            }).map(e=>e.innerText)""")
            assert not hidden,hidden
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
        for i,batch in enumerate(records):
            page.select_option('#series',str(i))
            assert page.locator('.place').count()==len(batch['points'])
            for j,place in enumerate(batch['points']):
                page.locator('.place').nth(j).click()
                for n,v in enumerate(place['samples']):
                    page.locator('#mode'+str(n)).click()
                    page.evaluate("() => document.querySelector('#scene').decode()")
                    got=page.locator('#scene').get_attribute('src')
                    assert got==v['picture'] and page.locator('#original').get_attribute('href')==got
                    assert page.evaluate("document.querySelector('#scene').naturalWidth===1280")
                    assert page.locator('#where').inner_text()==place['title']
                    assert page.locator('#fps').inner_text()==format(v['fps'],'.2f')
                    assert page.locator('#quality').inner_text()==('精细' if n==0 else '标准')
                    assert page.locator('#state').inner_text()==('通过' if v['ok'] else '未达标')
                    if batch['still']:
                        assert [int(x) for x in page.locator('.seconds strong').all_inner_texts()]==v['seconds']
                    else:
                        assert page.locator('#p95').inner_text()==format(v['p95'],'.3f')
                    seen.append([i,place['site'],v['quality']])
            page.locator('#sort').click()
            first=page.locator('.place').first.get_attribute('data-site')
            assert first==min(batch['points'],key=lambda x:min(v['fps'] for v in x['samples']))['site']
            page.locator('#sort').click()
            page.locator('.place').first.focus()
            page.keyboard.press('ArrowDown')
            assert page.locator('#where').inner_text()==batch['points'][1]['title']
            page.keyboard.press('ArrowUp')
            assert page.locator('#where').inner_text()==batch['points'][0]['title']
            page.keyboard.press('ArrowRight')
            assert page.locator('#quality').inner_text()=='标准'
            page.keyboard.press('ArrowLeft')
            assert page.locator('#quality').inner_text()=='精细'
            page.locator('#mode0').click()
        sizes=[(1440,900),(1280,720),(1024,768),(901,900),(811,872),(768,1024),(414,896),(390,844),(320,640)]
        for w,h in sizes:
            page.set_viewport_size(dict(width=w,height=h))
            for i,item in enumerate(records):
                page.select_option('#series',str(i))
                page.evaluate("window.scrollTo(0,0)")
                page.evaluate("() => document.querySelector('#scene').decode()")
                geometry()
                if w in (1280,390) and i<3:
                    page.screenshot(path=str(out/f'{path.stem}_{w}_{i}.png'))
        browser.close()
    assert not errors and all(url.startswith('file:///') for url in requests),(errors,requests[:2])
    result=dict(html=hashlib.sha256(path.read_bytes()).hexdigest(),sizes=sizes,
                views=len(seen),variants=len(records),files=len(requests),errors=errors,network=0)
    (out/(path.stem+'.json')).write_text(json.dumps(result,indent=2),'utf8')
    print('PAGE PASS',result)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('labels',nargs='*')
    parser.add_argument('--delivery',action='store_true')
    parser.add_argument('--test',action='store_true',help='verify in Edge with Playwright')
    args=parser.parse_args()
    if not __debug__ or args.delivery==bool(args.labels):
        parser.error('Supply one or more completed benchmark labels OR --delivery, without -O')
    output,records=build(args.delivery,args.labels)
    if args.test:test(output,records)


if __name__=='__main__':
    main()
