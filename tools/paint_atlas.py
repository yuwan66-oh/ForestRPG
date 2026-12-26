"""Pixel cartography from the playable shoreline, terraces and lane data."""
from pathlib import Path
import ast,sys,re,random,math
from PIL import Image,ImageDraw
import numpy as np
from scipy.ndimage import gaussian_filter
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'blender'))
from paint_frontier import LANDS,col,tone
from paint_seven import roads
LANDS.update(Harbor=(6,20,roads(False)),Ridge=(-3,11,roads(True)))
OUT=ROOT/'assets/ui/frontier'
OUT.mkdir(exist_ok=True)
config=(ROOT/'scripts/overland/atlas.gd').read_text('utf8')
ledges=ast.literal_eval(config.split('const LEDGES=')[1].split('const SIZE=')[0])
docks=ast.literal_eval(config.split('const DOCKS=')[1].split('# Node name')[0])
types={'beacon':(4.96,4.96),'step':(3,2.6),'cliff':(8.4,6.4),'bank':(5.6,4.2),'crate':(1.47,1.47),'stump':(1.24,1.24),'stone':(1.96,1.96)}
W,H=352,239
areas=[
 ('Main','Vale',40,31,3.31,'243f35 2c513e 365e45 476946 5c7748','8b794b d0ac61 f8d789'),
 ('ForestTrail','Stream',36,27,3.76,'152b35 173941 204848 305752 3d6c61','63765d a6a46b e5ca8d'),
 ('Windward','Breeze',44,34,3.04,'483927 59492e 775d34 866d3d 968044','896038 cca54d f7d788'),
 ('Tidevault','Grotto',40,30,3.38,'1d283e 252d49 2a3856 354868 415777','5f607e a19895 e5cda6'),
 ('Harbor','Harbor',42,32,3.17,'492d37 663e38 835032 9a6d3d b78647','925342 e4a34f f9cc8d'),
 ('Ridge','Ridge',44,34,3.04,'22354c 354963 54688a 7599b7 92b9c8','4d5b74 cdc6b3 f1e9db')]
extra=[
 [[(0,-14),(0,0),(0,14)],[(-12,0),(0,0),(10,3)],[(0,5),(-10,9)],[(-9,-5),(-9,-1)],[(0,0),(8,-4)],[(0,-14),(-8,-19)]],
 [[(0,20),(.3,10),(0,0),(1.4,-6),(0,-16)]],[],[],[],[]]
for i,(key,land,bx,bz,m,c0,c1) in enumerate(areas):
    if '--seven' in sys.argv and i<4:continue
    rng=random.Random(373+i)
    pal=list(map(col,c0.split()))
    road=list(map(col,c1.split()))
    def pos(x,z):return round(W*.5+x*m),round(H*.5+z*m)
    x0,z0=pos(-bx,-bz);x1,z1=pos(bx,bz)
    gen=np.random.default_rng(112+i)
    def noise(sig):
        a=gaussian_filter(gen.normal(size=(H,W)),sig)
        return a/a.std()
    yy,xx=np.indices((H,W))
    base=noise(6.3)*.64+noise(1.41)*.22+noise(21.)*.92
    edge=np.minimum(np.minimum(xx-x0,x1-xx),np.minimum(yy-z0,z1-yy))+noise(3.4)*2.2
    data=np.array(pal)[np.clip(np.floor(2.58+base+np.clip(edge*.11,-1.9,0)),0,4).astype(int)]
    aqua=col('18526a' if i!=3 else '204574')
    if i==5:aqua=col('3a7798')
    if i==4:aqua=col('35566a')
    data[edge<0]=np.array(col('122632'))
    data[(edge>-1.2)&(edge<.94)]=pal[3]
    data[(edge>1.04)&(edge<2.3)]=pal[0]
    im=Image.fromarray(data.astype('uint8'))
    d=ImageDraw.Draw(im)
    for j in range(2400):
        x,y=rng.randrange(W),rng.randrange(H)
        if edge[y,x]>3:d.point((x,y),tone(im.getpixel((x,y)),rng.choice([-13,12])))
        else:d.line((x,y,x+rng.randrange(1,5),y),rng.choice(['#182e36','#1a2d38','#172b34']))
    # miniature pen-and-ink trees and hatched mountain ridges
    def tree(x,y,c,r):
        d.line((x,y,x,y-r),tone(c,-24))
        d.polygon([(x,y-r-3),(x-r,y-2),(x+r,y-2)],tone(c,-16))
        d.line((x-r,y-3,x,y-r-4,x+r,y-3),tone(c,20))
        d.line((x-1,y-3,x,y-r-3),c)
    def peak(x,y,r,c):
        d.polygon([(x-r,y),(x-1,y-r-2),(x+r,y)],tone(c,-26))
        for off in range(0,r,3):d.line((x+off,y,x+off//2,y-r+off),c)
        d.line((x-r,y,x-1,y-r-2,x+r,y),tone(c,32))
        d.line((x-r//2,y-r//2-1,x-2,y-r//2-2,x,y-r//2,x+2,y-r//2-3),tone(c,42))
    for j in range(349):
        x,y=rng.randrange(6,W-6),rng.randrange(9,H-6)
        dst=edge[y,x]
        if dst<3 or (dst>16 and rng.random()>.27):continue
        if i==3 or (i==2 and j%2):peak(x,y,rng.randrange(3,9),pal[2])
        else:tree(x,y,pal[2],rng.randrange(2,5))
    for side in [-1,1]:
        for j in range(7):
            peak(x0-19 if side<0 else x1+19,39+j*25+rng.randrange(9),rng.randrange(5,12),col('25414a'))
    paths=LANDS[land][-1]+extra[i]
    for w,c in [(6,pal[1]),(4,road[0]),(2,road[1])]:
        for line in paths:d.line([pos(*p) for p in line],c,w,joint='curve')
    for line in paths:
        for x,z in line:
            a,b=pos(x,z);d.point((a,b),road[2])
    a,b=LANDS[land][:2]
    t0,t1=pos(0,a)[1],pos(0,b)[1]
    for dx,c in [(3,road[0]),(2,pal[0]),(1,'#47807c'),(0,aqua)]:
        d.rectangle((0,t0-dx,W-1,t1+dx),c)
    for j in range(420):
        x,y=rng.randrange(W),rng.randint(t0,t1)
        d.line((x,y,x+rng.randrange(2,7),y),tone(aqua,rng.randrange(-13,25)))
    for x,z in docks[key]:
        u,v=pos(x,z)
        for t in range(t0-1,t1+1,3):d.rectangle((u-5,t,u+5,t+2),road[1],'#6a492e')
        d.line((u-5,t0-2,u-5,t1+1),road[2]);d.line((u+5,t0-2,u+5,t1+1),road[2])
    for x,z in ([(-24,0),(24,0)] if i==3 else [(31,-7)] if i==2 else []):
        u,v=pos(x,z)
        if x>0:
            for t in [t0,t0+3,t1-3,t1]:d.rectangle((u-4,t-1,u+4,t+1),road[1],'#6a492e')
    for x,z,h,kind in ledges[key]:
        w,depth=types[kind]
        x0,y0=pos(x-w/2,z-depth/2);x1,y1=pos(x+w/2,z+depth/2)
        if kind in ('stone','stump'):d.ellipse((x0,y0,x1,y1),road[1],'#373f42')
        else:
            d.rounded_rectangle((x0,y0+1,x1,y1+2),2,pal[0])
            d.rounded_rectangle((x0,y0,x1,y1),2,tone(pal[4],4),road[1])
            d.line((x0+1,y0,x1-1,y0),road[2])
    def hut(x,z,accent='#ba5732',mill=False):
        a,b=pos(x,z)
        d.rectangle((a-6,b-3,a+6,b+4),'#cc9e60','#3d3228')
        d.polygon([(a-8,b-2),(a-4,b-9),(a+5,b-9),(a+8,b-2)],accent,'#402d28')
        d.line((a-5,b-8,a+4,b-8),'#e99c5a')
        d.rectangle((a-2,b,a,b+4),'#3f3734')
        d.point((a+3,b+1),'#fff4a1')
        if mill:
            for dx in [-1,1]:d.line((a+dx*7,b-12,a-dx*7,b+1),'#eed199',2)
            d.point((a,b-5),'#493520')
    if i==0:
        for house in [(-10,6,'#267986'),(-9,-5,'#8c4143'),(8,-6,'#bc5631')]:hut(*house)
        hut(25,-16,mill=True)
        u,v=pos(0,0);d.ellipse((u-7,v-6,u+7,v+6),'#437887','#baad7c')
    if i==2:
        for p in [(-27,-1),(-33,-21),(33,14)]:hut(*p,mill=True)
    if i==4:
        hut(-19,-14,'#397f81')
        hut(-5,-6,'#b73827')
        hut(5,-6,'#5a9a9c')
        for x,end in [(0,14),(26,9)]:
            u,v=pos(x,end)
            for t in range(t0-1,v,3):d.rectangle((u-5,t,u+5,t+2),road[1],'#6a492e')
        for z in (10,13,16,19):
            u,v=pos(26,z)
            d.polygon([(u,v-3),(u+3,v),(u,v+3),(u-3,v)],'#e0d699')
        x,y=pos(16.47,25.65)
        for n in range(4):d.rectangle((x-4,y-4*n-4,x+4,y-4*n),'#bd5336' if n%2 else '#fff3cc')
        d.polygon([(x-7,y-16),(x,y-23),(x+7,y-16)],'#f7993e')
    if i==5:
        hut(-7,15.7,'#afccdd')
        for x,z in ((0,-26),(-22,-16),(22,-16)):
            u,v=pos(x,z)
            d.rectangle((u-6,v-14,u+6,v+1),'#23375b','#f4d386')
            d.ellipse((u-5,v-13,u+5,v-3),'#263453','#fce5ac')
            d.line((u-2,v-10,u,v-8,u+3,v-10),'#f6c882')
    folder=OUT if i<4 else OUT.parent/'seven'
    folder.mkdir(exist_ok=True)
    im.save(folder/f'{key}.png')
print('2 new charts written' if '--seven' in sys.argv else '6 native-pixel maps written')
