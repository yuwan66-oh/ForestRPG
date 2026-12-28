"""Compare both real-time presets, with maxima intact even at README width."""
import argparse
import csv
import html
import json
from math import ceil
from pathlib import Path
import statistics

ROOT=Path(__file__).resolve().parents[1]
CHART=ROOT/'docs/screenshots/v10/timing.svg'
REGIONS=['琥珀湖畔','森荫镇','荧光林道','微风高地','苍苔秘谷','霜星雪岭']
SITES=['投信口对话','信册四页','邮路棋','无址书库','六声部乐谱','湖岸首演','无界面观景','折夜战全程']
GOLD='#ffca79'
JADE='#81d6bd'
MUTED='#b9caca'
CREAM='#ffefd0'
INK='#0e222b'
RULE='#354c51'
BUDGET='#e68d7c'


def values(folder,key):
    with (folder/(key+'.csv')).open(encoding='utf-8-sig') as f:
        return list(csv.DictReader(f)),json.loads((folder/(key+'.json')).read_text('utf8'))


def draw(prefix='pixels-'):
    out=['<svg xmlns="http://www.w3.org/2000/svg" width="1340" height="862" viewBox="0 0 1340 862" role="img" aria-labelledby="title intro">',
         '<title id="title">第七封信 · 六地漫游和八处实景的帧时间</title>',
         '<desc id="intro">折线为每二百毫秒内帧时间的中位数，背景柱保留同组最大值。下方按场景比较两档画质的第九十五百分位。单位为毫秒，越短越流畅。</desc>',
         '<style>text{font-family:"Microsoft YaHei","PingFang SC","Noto Sans CJK SC",sans-serif;font-variant-numeric:tabular-nums}</style>']
    add=out.append

    def label(x,y,s,size=16,color=MUTED,align='start',bold=False):
        add(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" fill="{color}" text-anchor="{align}" font-weight="{650 if bold else 400}">{html.escape(str(s))}</text>')

    def line(x,y,u,v,color=RULE,extra=''):
        add(f'<path d="M{x:.2f} {y:.2f}L{u:.2f} {v:.2f}" stroke="{color}"{extra}/>')

    def block(x,y,width,height,fill,extra=''):
        add(f'<rect x="{x:.2f}" y="{y:.2f}" width="{width:.2f}" height="{height:.2f}" fill="{fill}"{extra}/>')

    data=[]
    for quality in ('high','standard'):
        field=ROOT/'checks/ten'/(prefix+'timing-'+quality)
        panel=ROOT/'checks/ten'/(prefix+'stations-'+quality)
        rows,perf=values(field,'performance_'+quality)
        views,sites=values(panel,'stations_'+quality)
        assert len(rows)==perf['frames'] and len(sites['order'])==len(SITES)
        assert perf['size']==sites['size']=='(1280, 720)' and not sites['vsync']
        # nine_perf predates ten_hotspots. Pair its CSV with an observation
        # of the live command, since its JSON lacks a vsync field.
        observed=json.loads((field/'observed-process.json').read_text('utf8'))
        assert observed['case']==field.name and observed['invocations']
        for cmd in observed['invocations']:
            assert '--disable-vsync' in cmd and '--fixed-fps' not in cmd
            assert 'res://checks/nine_perf.gd' in cmd and ('standard' in cmd)==(quality=='standard')
        assert perf['quality']==sites['profile']==(1 if quality=='standard' else 2)
        assert perf['device']==sites['device']
        bins=[]
        stops=[]
        ms=0
        old=None
        for row in rows:
            if row['region']!=old:
                old=row['region']
                stops.append(ms)
            i=int(ms/200)
            if i==len(bins):
                bins.append([])
            bins[i].append(float(row['ms']))
            ms+=bins[i][-1]
        assert len(stops)==len(REGIONS)
        assert abs(ms*1.e-3-perf['seconds'])<.001 and max(max(s) for s in bins)==perf['ms_max']
        assert abs(len(rows)*1000/ms-perf['fps'])<.001
        for k in sites['order']:
            a=sorted(float(r['ms']) for r in views if r['station']==k)
            ref=sites['timing'][k]
            assert ref['frames']==len(a) and a[ceil(.95*len(a))-1]==ref['p95']
            assert abs(1000*len(a)/sum(a)-ref['fps'])<.001
        data.append((perf,sites,bins,stops+[ms]))

    assert data[0][0]['device']==data[1][0]['device']
    block(0,0,1340,862,INK)
    block(0,0,1340,5,GOLD)
    label(38,54,'第七封信  /  六地漫游',30,CREAM,bold=True)
    label(1302,50,'1280 × 720    ·    '+data[0][0]['device']+'    ·    Vulkan Forward+    ·    关闭垂直同步',17,MUTED,'end')
    label(38,89,'帧时间越短越流畅。每 0.2 秒绘一组，细柱保留组内最慢帧，亮线表示中位数。')
    line(1048,83,1096,83,BUDGET,' stroke-dasharray="6 4" stroke-width="2"')
    label(1106,89,'60 FPS 参考线   16.67 ms',15,BUDGET)

    top=ceil(max(33.34,max(x[0]['ms_max'] for x in data))/5)*5
    for i,(perf,sites,bins,stops) in enumerate(data):
        y=140+i*174
        color=[GOLD,JADE][i]
        height=122
        left=247
        width=1050
        label(39,y+13,['精细','标准'][i],21,color,bold=True)
        label(39,y+52,f"{perf['fps']:.2f} FPS",26,CREAM,bold=True)
        label(39,y+84,f"P95    {perf['ms_p95']:.2f} ms")
        label(39,y+111,f"最慢   {perf['ms_max']:.2f} ms")
        for j,title in enumerate(REGIONS):
            x=left+width*stops[j]/stops[-1]
            end=left+width*stops[j+1]/stops[-1]
            block(x,y,end-x,height,'#132c33' if j%2==0 else '#18333b')
            label((x+end)/2,y-9,title,15,MUTED,'middle')
            if j:
                line(x,y,x,y+height,'#557070')
        for ms in (0,1000/60,top):
            ty=y+height-height*ms/top
            label(left-11,ty+4,'16.67' if ms==1000/60 else ms,13,MUTED,'end')
            line(left,ty,left+width,ty,BUDGET if ms==1000/60 else RULE,' stroke-dasharray="6 4"' if ms==1000/60 else '')
        pts=[]
        peaks=[]
        for j,s in enumerate(bins):
            mid=(j*200+min(stops[-1],(j+1)*200))/2
            x=left+width*mid/stops[-1]
            peak=y+height-height*max(s)/top
            pts.append(f'{x:.2f},{y+height-height*statistics.median(s)/top:.2f}')
            peaks.append(f'M{x:.2f} {y+height}V{peak:.2f}')
        add(f'<path d="{"".join(peaks)}" stroke="{color}" stroke-opacity=".53" stroke-width="1.65"/>')
        add(f'<polyline points="{" ".join(pts)}" fill="none" stroke="{color}" stroke-width="2.15" stroke-linejoin="round"/>')
        for j,off in enumerate(stops):
            label(left+width*off/stops[-1],y+height+17,f'{off/1000:.1f} s',13,MUTED,'start' if j==0 else ('middle' if j<6 else 'end'))

    line(39,476,1300,476)
    label(39,518,'八处实景  /  P95 帧时间',24,CREAM,bold=True)
    label(420,517,'95% 的帧在此时长内完成。左侧为毫秒，右侧为平均帧率。')
    for i,(name,color) in enumerate([('精细',GOLD),('标准',JADE)]):
        block(1111+103*i,502,20,14,color)
        label(1140+103*i,517,name,17,color)
    assert data[0][1]['order']==data[1][1]['order']
    for n,k in enumerate(data[0][1]['order']):
        col,row=divmod(n,4)
        x=39+col*655
        y=549+row*65
        label(x,y+23,SITES[n],17,CREAM,bold=True)
        for i,color in enumerate((GOLD,JADE)):
            value=data[i][1]['timing'][k]
            start=x+136
            pos=y+i*23
            block(start,pos,275,10,'#1f3c42')
            block(start,pos,value['p95']*275*60/1000,10,color)
            label(x+507,pos+11,f"{value['p95']:.2f} ms",15,color,'end')
            label(x+614,pos+11,f"{value['fps']:.2f} FPS",15,MUTED,'end')
        line(start+275,y-3,start+275,y+36,BUDGET)
    label(39,837,'提灯旅人     /     10.0',16,GOLD,bold=True)
    label(1299,837,'漫游计入五次跨区存档。独立场景在就绪后计时，折夜战测到胜利，截图读回在计时段外。',15,MUTED,'end')
    add('</svg>')
    return ('\n'.join(out)+'\n').encode('utf8')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true')
    args=parser.parse_args()
    if not __debug__:
        parser.error('Run with assertions enabled')
    blob=draw()
    if args.check:
        assert CHART.read_bytes()==blob
    else:
        CHART.write_bytes(blob)
    print('CHART PASS',CHART,len(blob))
