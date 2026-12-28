"""Rebuild the single-file, offline post road companion from the game.

Run checks/ten.py paper-track --headless ten_track to record a fresh journey.
Use --trace path/to/footprints.json only to replace the checked-in track.
No copies of a player's trip or personal information are bundled.
"""
import argparse
import base64
import html
import json
import re
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
SRC=ROOT/'tools/postal'
OUTPUT=ROOT/'docs/mailmap.html'
GROUPS=['主线','委托','信笺','采风','秘境','棋友']


def source(k):
    return (ROOT/'scripts'/k).read_text('utf8')


def encoded(obj):
    return json.dumps(obj,ensure_ascii=False,separators=(',',':')).replace('<',r'\u003c')


def image(k):
    raw=(ROOT/'assets'/(k+'.png')).read_bytes()
    return 'data:image/png;base64,'+base64.b64encode(raw).decode('ascii')


def compact(track):
    """Retain path endpoints, corners and timestamps. Units are cm and ticks."""
    assert 1600<track['length']<1950
    paths=[]
    for seg in track['segments']:
        if len(seg)<2:
            continue
        assert all(0<b[0]-a[0] and (a[1]-b[1])**2+(a[2]-b[2])**2<=112**2
                   for a,b in zip(seg,seg[1:]))
        indices={0,len(seg)-1}
        stack=[(0,len(seg)-1)]
        while stack:
            i,j=stack.pop()
            if i+1==j:
                continue
            t,x,z=seg[i]
            t1,x1,z1=seg[j]
            # Compare positions at the actual sample time, so a pause in a
            # long straight road doesn't turn into a slow walk through a wall.
            delta=0
            for k in range(i+1,j):
                now,u,v=seg[k]
                f=(now-t)/(t1-t)
                d=(x+f*(x1-x)-u)**2+(z+f*(z1-z)-v)**2
                if d>delta:
                    delta=d
                    split=k
            if delta>18**2:
                indices.add(split)
                stack.extend([(i,split),(split,j)])
        paths.append([seg[i] for i in sorted(indices)])
    stops=['town','port','trail','cliff','valley','frost','home']
    moments=[x[0] for x in track['timeline'] if x[2] in stops]
    assert len(moments)==7 and len(paths)>2
    return dict(paths=paths,moments=moments,length=round(track['length']))


def content():
    roads=source('post/roads.gd')
    band=source('post/company.gd')
    geography=source('overworld/geography.gd')
    chart=source('ui/cartography.gd')
    atlas=source('overland/atlas.gd')
    homes={k:list(map(float,v.split(','))) for k,v in
           re.findall(r'"(\w+)":Vector3\(([^)]*)\)',geography.split('const BOUNDS')[0])}
    assert list(homes)==['Main','ForestTrail','Windward','Tidevault','Harbor','Ridge']
    lens=list(map(float,re.search(r'PAPER_METRES=Rect2\((.*?)\)',chart)[1].split(',')))
    towns=dict(re.findall(r'"(\w+)":"([^"]+)"',atlas.split('const PATH')[0]))
    people=dict(re.findall(r'"(ten_\w+)":"([^"]+)"',roads.split('const CAST')[0]))
    def coords(zone,values):
        return [round(a+float(b),3) for a,b in zip(homes[zone],values.split(','))]
    places={}
    for key,town,label,pos in re.findall(r'"(ten_\w+)":\["(\w+)","([^"]+)",Vector3\(([^)]*)\)\]',roads):
        places[key]=dict(area=town,xy=coords(town,pos),tag=people.get(key,label))
    assert len(places)==51 and len(people)==20
    indoor={'Archive':places['ten_folio']['xy']}
    for door,pos in re.findall(r'"(\w+)":Vector3\((.*?)\)',chart.split('const DOORS=')[1].split('\n')[0]):
        indoor[door]=coords({'Watchroom':'Harbor','SnowInn':'Ridge'}.get(door,'Main'),pos)
    assert len(indoor)==5 and (homes.keys()|indoor.keys())<=towns.keys()
    def arr(key,text=roads):
        return json.loads(re.search('const '+key+r'=(\[.*\])',text)[1])
    items=[]
    def add(group,flag,who,title,directions,hint='',near=(),start='',face=''):
        dest=places[who]
        assert all(places[k]['area']==dest['area'] for k in near)
        items.append(dict(g=group,k=flag,id=who,name=title,act=directions,hint=hint,
                          near=list(near),start=start,face=face or (who if who in people else '')))
    add(0,'letter','ten_scribe','红邮筒的约定','从喷泉向西南走，在红邮筒前按 E 接信。','按 L 翻开信册，选中旧邮路，按 E 追踪收信人。')
    add(0,'boat','ten_boat','最后一趟渡船','带着笺禾的信一路南下，到渔港西岸找芦婆。','见过芦婆后，三枚邮印可以按任意顺序收集。')
    for i,(who,name,cue,tip,goal) in enumerate(zip(arr('WITNESS'),
            ['桥上的邮印','风中的邮印','潮下的邮印'],
            ['去林道木桥的西面见砚青。','穿过花坡，在高地的风车旁寻找栖风。','沿东峡谷进秘谷，向澈打听空舟的下落。'],
            ['走过北侧石拱门，战胜苍林鹿神后回来。','去西北风车旁拾起「先行者」的记忆，再回来取印。','到北岸石壁寻回「空舟」的记忆，再回来取印。'],
            ['ten_arch','ten_find_wind','ten_find_tide'])):
        add(0,'seal'+str(i),who,name,cue,tip,[goal],'ask'+str(i))
    add(0,'bell','ten_warden','写在雪里的名字','集齐三枚邮印，在雪岭的钟声里找到冬弦。','灯台在西北高处。建议 Lv.12，带些烤鱼。')
    add(0,'wing','ten_wing','灯台守夜','整备后登上雪岭西北的夜航灯台。','用光、敲击、火依次应答。每个行动至多送达一枚。至少送到三枚再获胜，可邀请小夜航。')
    add(0,'end','ten_scribe','谁来拆信','从灯台回到森荫镇，向笺禾复命。','最后的决定会留下来。作出承诺前仍可以取消。')
    add(0,'postlude','ten_scribe','一封回信','主线结束后，再去红邮筒前看看。','六份委托和十二封漂流信笺都完成后，向笺禾收取回信。')
    tips=['帮小桃寻找跑出门的黑猫。','替海盐备好一顿末班船上的饭。','青栎想收起一场雨，先去听听雨铃。','帮阿朔找回飘到云上的风筝尾穗。','和昙聊一聊镜子与月亮。','先和北枝谈谈，再去冰坡寻找霜狐。']
    help_text=['依次找面包香、木栅、旧信堆前的煤球。','交出一条符合要求的普通鱼，或两块暖麦面包。','用提灯照亮雨铃庭，完成两轮合奏。','在云笺渡按 G，向北助跑跳到最后一艘小船。','转动镜面，将光送入井底。','接下委托后击败霜狐，或交出两份霜狐绒毛。']
    jobs=[['ten_soot0','ten_soot1','ten_soot2'],['ten_rod'],['ten_lyre'],['ten_kite','ten_tail'],['ten_lens'],['ten_fox']]
    for i,who in enumerate(arr('SIDES')):
        add(1,'done'+str(i),who,arr('TALES')[i],tips[i],help_text[i]+'回礼为「'+arr('BOONS')[i]+'」。',jobs[i],'start'+str(i))
        add(5,'won'+str(i),who,people[who].split(' · ')[1]+'的棋局','完成当地委托后，再次交谈邀请对方下棋。','开局前按 F 选四枚邮票。对方先走，最后一手留给能翻转最多窗格的邮票。',start='done'+str(i))
    stamps=json.loads(roads.split('const STAMPS=')[1].split('const INKS')[0])
    for i,(name,_,clue) in enumerate(stamps):
        add(2,'mail'+str(i),'ten_mail'+str(i),name,'靠近时按 G 照亮邮戳，按 E 拆信。',clue+'。',start='seen'+str(i))
    for i,who in enumerate(arr('JOBS',band)):
        cue=arr('CUES',band)[i]
        sound=arr('ROOM',band)[i]
        add(3,'air'+str(i),sound,'采集 · '+cue,arr('HINT',band)[i]+'。在金色音符旁站稳，按 G 录下声音。','录好后，再交给'+people[who].split(' · ')[1]+'。可以先录后见。',[who])
        add(3,'part'+str(i),who,arr('NAMES',band)[i]+'的'+arr('ROLES',band)[i],arr('ROAD',band)[i]+'。带来「'+cue+'」，按 E 交给乐手。','图标标在散步路线的中心。乐手会在你靠近时停下来。',[sound],'air'+str(i))
    add(3,'encore','ten_stage','风寄归帆','集齐六声部，到渔港南岸的琴台按 E。','让六件乐器一同奏满两小节。按 V 藏起面板，P 拍照。')
    add(4,'chords','ten_lyre','雨铃庭','林道木桥西南，在雨铃旁按 G，再按 E。','按 R 重听。两轮依次为 1 3 2 和 3 1 2 1 3。',start='grove')
    add(4,'flight','ten_kite','云笺渡','高地西南，按 G 照出风里的船。','向北助跑，在浮舟之间接力跳跃。上到最高处拾起尾穗。',['ten_tail'],'mooring')
    add(4,'mirror','ten_lens','潜月镜厅','秘谷西北，按 G 寻找通往月井的光。','按 R 复位，依次转动 1、3、5、6 号镜。',start='hollow')
    add(4,'bound','ten_folio','无址书库','读过三封信后，到镇东南照亮合上的书。','西侧取雨页，东侧取钟页。登上星钟台，依次排入雨滴、钟声、纸船。',start='library',face='ten_binder')
    add(5,'lampgift','ten_folio','岚页的回礼','赢过六位棋友，回无址书库拜访岚页。','领取星墨灯色后，按 L、B 打开书签，按 C 切换。',face='ten_binder')
    items.sort(key=lambda r:r['g'])
    assert len(set(row['k'] for row in items))==len(items)==51
    art={k:image('characters/folk/'+k) for k in sorted(people) if k!='ten_cat'}
    return dict(items=items,places=places,group=GROUPS,area=towns,doors=indoor,homes=homes,
                lens=lens,art=art,trace=json.loads((SRC/'footsteps.json').read_text('utf8')))


def render():
    def read(name):
        return (SRC/name).read_text('utf8').rstrip()
    parts={
        'font':read('font.css'),
        'css':read('atlas.css'),
        'ofl':html.escape(read('OFL.txt')),
        'map':image('ui/nine/mainland'),
        'cards':image('ui/ten_cards'),
        'lamp':image('ui/lamp'),
        'meta':encoded(content()),
        'code':read('atlas.js')
    }
    source_html=read('atlas.html')
    assert set(re.findall(r'@@(\w+)@@',source_html))==parts.keys()
    result=re.sub(r'@@(\w+)@@',lambda m:parts[m[1]],source_html)
    return ('\n'.join(s.rstrip() for s in result.splitlines())+'\n').encode('utf8')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--trace',type=Path,help='use footprints.json from ten_track')
    parser.add_argument('--check',action='store_true',help='compare to committed build')
    args=parser.parse_args()
    if not __debug__:
        raise SystemExit('Assertions must be enabled')
    if args.trace:
        line=(encoded(compact(json.loads(args.trace.read_text('utf8'))))+'\n').encode('utf8')
        if args.check:
            assert (SRC/'footsteps.json').read_bytes()==line
        else:
            (SRC/'footsteps.json').write_bytes(line)
    blob=render()
    if args.check:
        assert OUTPUT.read_bytes()==blob,'Run python checks/ten_atlas.py and review the map'
    else:
        OUTPUT.write_bytes(blob)
    print(OUTPUT,len(blob),'bytes · 51 entries')
