"""Original limited palette pixel sheets. Each wing panel rotates about its own hinge."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import math,random
from math import sin,cos,tau
OUT=Path(__file__).resolve().parents[1]/'assets/characters/frontier'
OUT.mkdir(exist_ok=True)
def rgba(c):return tuple(bytes.fromhex(c))+(255,)
def ink(img,c='111930'):
    outline=Image.new('RGBA',img.size,rgba(c))
    outline.putalpha(img.getchannel('A').filter(ImageFilter.MaxFilter(3)))
    return Image.alpha_composite(outline,img)
def sprite(tick,mode):
    # Midnight, in flight, and dazed. The masks and lunar spots are separate geometry.
    f=tick*tau/8
    bright=mode==1
    sleepy=mode==2
    pal=['121530','202048','303067','464699','6b74c4','a5a7e3','cfdeee','fff7df',
         '146176','219593','58d9be','a8ffe6','f0ffbf','e4a453','ac613f','68334e',
         '76549f','bd6eae','f5b4c6','fffbb1','241932','4b253d','8d4439','ec9853']
    if bright:
        pal[2:6]=['542d70','873e97','c656b0','f090c2']
        pal[8:13]=['934270','db5a70','ff9b53','ffe06d','ffffb2']
    if sleepy:
        pal[9:13]=['4c6781','7b859c','a3b1bb','cac4c9']
    pal=list(map(rgba,pal))
    im=Image.new('RGBA',(160,144))
    d=ImageDraw.Draw(im)
    def poly(ps,c,edge=None):
        d.polygon(ps,pal[c],None if edge is None else pal[edge])
    def line(ps,c,w=1):d.line(ps,pal[c],w)
    def spot(pt,r,c):
        x,y=pt
        d.ellipse((x-r,y-r,x+r,y+r),pal[c])
    def gem(pt,r,c):
        x,y=pt
        poly([(x,y-r-1),(x+r,y),(x,y+r+1),(x-r,y)],c)
    hover=round((1.5 if not sleepy else .6)*cos(f))
    def torso(x,y):return (80+x,68+y+hover+(6 if sleepy else 0))
    def tail(side):
        def at(x,y):
            a=(y-12.)*.019
            return torso(side*round(x+(y/7)*sin(f-a)*.46),y)
        def seg(ps,c,e=None):poly([at(*p) for p in ps],c,e)
        seg([(3,8),(12,11),(27,36),(32,53),(40,57),(34,57),(26,52),(25,55),(18,36),(12,32)],2,1)
        seg([(9,17),(20,32),(19,28),(24,38),(27,48),(30,53),(21,46)],4)
        seg([(9,17),(14,24),(26,42),(27,47),(21,40)],10)
        line([at(x,y) for x,y in [(10,12),(26,36),(31,51),(38,56)]],11)
        gem(at(32,54),3,13)
        gem(at(38,61),2,11)
    for side in [-1,1]:tail(side)
    for side in [-1,1]:
        mult=1 if side<0 else .945
        th=(-.088+.129*sin(f)) if not sleepy else .277+.017*sin(f)
        flap=(.851+.177*cos(f)) if not sleepy else .638+.014*cos(f)
        def hinge(x,y):
            w=flap*mult
            q=x*w
            return torso(round((q*cos(th)-y*sin(th))*side),round(q*sin(th)+y*cos(th)))
        def part(coords,c,e=None):poly([hinge(x,y) for x,y in coords],c,e)
        def path(coords,c,w=1):line([hinge(x,y) for x,y in coords],c,w)
        # Hindwing and paired sickle tails.
        part([(5,-2),(47,-4),(53,11),(52,20),(49,28),(45,30),(43,36),(35,39),(31,45),(27,39),(23,41),(18,31),(14,29)],2,0)
        part([(11,2),(49,4),(47,17),(43,23),(41,31),(35,31),(29,38),(23,29),(19,29)],8,3)
        part([(16,7),(45,4),(43,15),(40,22),(36,23),(31,30),(27,28)],9)
        part([(8,8),(25,17),(14,17),(19,27),(30,18),(30,6)],3)
        for x,y in [(49,15),(43,26),(36,33),(29,38),(20,32)]:gem(hinge(x,y),2,10)
        for x,y in [(36,16),(30,24)]:
            q=hinge(x,y)
            for r,k in [(5,1),(4,13),(3,2),(1,11)]:spot(q,r,k)
        path([(16,7),(49,9),(46,19),(38,24),(34,29)],11)
        # Upper wing outline, scallops and fine veining.
        part([(4,-4),(14,-27),(28,-40),(47,-45),(59,-44),(66,-46),(72,-50),(71,-38),(68,-30),(69,-25),(65,-17),(61,-12),(60,-6),(57,-1),(50,0),(49,4),(41,7),(33,7),(28,11),(22,9),(15,15)],2,0)
        part([(10,-8),(17,-26),(29,-38),(44,-42),(61,-41),(69,-46),(65,-30),(61,-22),(63,-21),(58,-13),(55,-6),(49,-5),(46,1),(32,2),(24,7)],4,1)
        part([(11,-5),(22,-26),(32,-34),(47,-38),(63,-39),(56,-25),(56,-18),(51,-12),(43,-4),(31,-2),(22,3)],8)
        part([(14,-4),(26,-26),(41,-35),(53,-35),(48,-20),(53,-22),(44,-9),(29,-8),(21,1)],9)
        part([(18,-8),(28,-28),(41,-34),(37,-18),(52,-29),(46,-15),(38,-6),(28,-9)],10)
        path([(7,1),(21,-24),(31,-32),(46,-37),(63,-38),(69,-43)],11,2)
        path([(19,-1),(35,-7),(45,-4),(52,-12),(57,-12),(60,-25),(67,-35)],12)
        for vein in [[(10,1),(30,-16),(52,-30),(67,-43)],[(14,5),(31,-6),(50,-4)],[(10,-1),(20,-24),(29,-37)],[(12,-3),(30,-16),(37,-36),(45,-40)],[(34,-6),(51,-16),(64,-24)],[(20,-18),(27,-14)]]:
            path(vein,2)
        for vein in [[(15,-2),(30,-14),(50,-28)],[(18,-20),(30,-35),(41,-39)],[(39,-7),(52,-17)],[(31,-1),(43,-2)]]:
            path(vein,11)
        for x,y in [(62,-36),(65,-29),(61,-20),(56,-10),(49,-2),(39,3),(25,6),(27,-29),(38,-36),(51,-40)]:
            gem(hinge(x,y),1 if x%2 else 2,12)
        q=hinge(36,-21)
        for r,c in [(11,1),(10,13),(9,2),(8,3),(6,1)]:
            spot(q,r,c)
        spot((q[0]-1,q[1]),5,11)
        spot((q[0]+2,q[1]-2),5,1)
        gem((q[0]+1,q[1]),2,12)
        for x,y,r in [(24,-11,3),(52,-29,2),(49,-15,1),(27,-2,1),(60,-34,1)]:
            gem(hinge(x,y),r,4 if x<35 else 11)
        for x,y in [(14,5),(18,9),(21,13),(22,17)]:
            gem(hinge(x,y),3,1);gem(hinge(x,y),2,13)
    def p(coords,k,e=None):poly([torso(x,y) for x,y in coords],k,e)
    def l(coords,k,w=1):line([torso(x,y) for x,y in coords],k,w)
    # Feathered abdomen and the travelling lantern in its claws.
    p([(-12,1),(8,5),(12,20),(8,29),(7,32),(-2,39),(-3,33),(-8,31),(-11,22),(-15,19)],1,0)
    for j in range(3):
        r=9-j*2;y=11+j*6
        p([(-r-3,y),(r,y),(r-2,y+5),(-1,y+11),(-r,y+5)],4,1)
        l([(-r-2,y+2),(-1,y+8),(r,y+3)],5)
    for s in (-1,1):
        for j in range(2):
            l([(s*6,12),(s*(12+j*2),15+j*5),(s*(15+j*3),20+j*5),(s*(12+j*3),20+j*6)],1,2)
            gem(torso(s*(12+j*3),20+j*6),1,13)
    p([(-10,9),(2,4),(13,9),(6,21),(1,26),(-5,21)],13,1)
    gem(torso(1,17),6,1);gem(torso(1,17),4,10);gem(torso(1,16),2,7)
    p([(-13,-10),(-19,0),(-14,1),(-19,9),(-14,9),(-14,16),(-9,13),(-6,18),(0,13),(6,16),(15,13),(14,9),(19,9),(16,3),(19,1),(11,-9)],5,1)
    p([(-9,-10),(-16,-1),(-9,-2),(-15,6),(-9,4),(-10,12),(-4,8),(0,12),(4,8),(9,12),(10,8),(16,7),(12,-6)],6)
    p([(-13,-6),(-10,-2),(-12,2),(-5,5),(-6,9),(1,6),(6,11),(6,5),(14,5),(10,-7)],7)
    for s in [-1,1]:
        df=round(3*sin(f+1.3*s))
        l([(s*6,-13),(s*8,-24),(s*16,-34+df),(s*20,-35+df)],1,3)
        l([(s*6,-13),(s*8,-24),(s*16,-34+df),(s*20,-35+df)],13)
        for i in range(4):
            x=s*(10+i*2);y=-26-i*2+df
            l([(x,y),(x-s*2,y-4)],10,2)
        gem(torso(20*s,-35+df),2,12)
    p([(-12,-12),(-12,-19),(-6,-16),(-2,-21),(2,-17),(9,-20),(8,-15),(14,-13),(17,-6),(13,0),(5,3),(-6,0),(-15,-2)],4,1)
    p([(-9,-12),(-11,-18),(-4,-14),(0,-19),(3,-15),(7,-18),(8,-11),(14,-12),(12,-6),(15,-5),(9,-1),(0,-1),(-9,-5)],6)
    p([(-10,-6),(-4,-10),(0,-8),(5,-9),(13,-12),(15,-7),(17,-3),(12,2),(3,5),(-7,1)],1,0)
    if not sleepy and tick!=5:
        for x in [-3,10]:
            spot(torso(x,-4),3,8)
            gem(torso(x,-4),2,10)
            spot(torso(x+1,-5),1,12)
    else:
        for x in [-3,10]:l([(x-2,-3),(x,-2),(x+2,-3)],11)
    gem(torso(4,-13),4,13);gem(torso(4,-13),2,12)
    p([(1,-1),(6,-1),(4,2)],13)
    for x,y in [(-12,-7),(-8,-1),(10,1),(-8,8),(0,9),(15,6)]:gem(torso(x,y),1,19)
    return ink(im)
sheet=Image.new('RGBA',(160*8,144*3))
for i in range(8):
    for j in range(3):
        im=sprite(i,j)
        assert im.getbbox()[0]>0 and im.getbbox()[2]<160 and im.getbbox()[1]>0 and im.getbbox()[3]<144,(i,j,im.getbbox())
        sheet.paste(im,(i*160,j*144))
sheet.save(OUT/'luna.png')

def chipmunk(i):
    im=Image.new('RGBA',(32,32))
    p=ImageDraw.Draw(im)
    t=i*tau/6
    x=round(2*sin(t))
    y=round(cos(t)) if i<3 else -3
    red='#b64b2b';s='#6e322b';brown='#d87736';l='#ffbd65';cream='#fff1b7';inked='#301c27'
    # plume, tail curl, haunch, light belly and striped back
    p.ellipse((3+x,6,12+x,15),red)
    p.ellipse((2+x,10,10+x,23),red)
    p.ellipse((4+x,7,11+x,11),l)
    p.ellipse((7+x,11,12+x,14),s)
    p.ellipse((8+x,12,13+x,16),s)
    p.line([(4+x,14),(5+x,20),(9+x,23),(12,25)],brown,3)
    p.line([(4+x,14),(5+x,19),(9+x,22),(12,23)],l)
    p.ellipse((9,18+y,23,28),brown,s)
    p.ellipse((15,18+y,24,27),cream)
    p.line([(11,24),(13,21+y),(18,20+y)],s,2)
    p.line([(11,26),(14,22+y),(18,22+y)],l)
    p.polygon([(15,14+y),(15,7+y),(19,10+y),(22,10+y),(24,7+y),(24,16+y)],brown)
    p.rectangle((16,9+y,17,13+y),s)
    p.ellipse((14,11+y,26,20+y),brown)
    p.ellipse((15,14+y,19,18+y),l)
    p.ellipse((19,16+y,28,20+y),cream)
    p.rectangle((21,13+y,23,16+y),inked)
    p.point((22,13+y),cream)
    p.rectangle((26,16+y,28,17+y),s)
    for a in [10,19]:
        b=round(2*sin(t)) if i>=3 else 0
        p.rectangle((a+b,27,a+4+b,28),s)
    p.line((22,22+y,25,24+y),red,2)
    p.rectangle((23,23+y,25,25+y),s)
    return ink(im,'39212b')
def frog(i):
    im=Image.new('RGBA',(32,32))
    p=ImageDraw.Draw(im)
    leap=i>=3
    y=-7 if leap else i%2
    p.ellipse((5,19+y,24,28+y),'#488862')
    p.ellipse((12,21+y,25,28+y),'#fff3b2')
    p.ellipse((10,14+y,28,24+y),'#93cb5b')
    p.line((20,22+y,27,21+y),'#24545a')
    for x in [15,24]:
        p.ellipse((x-3,12+y,x+2,19+y),'#9bc85f')
        p.rectangle((x-1,14+y,x+1,17+y),'#122436')
        p.point((x,14+y),'#fff5bf')
    p.ellipse((4,21+y,13,27+y),'#73b34e')
    p.line((9,26+y,3 if leap else 12,28),'#4b8a45',3)
    p.line((18,22+y,21,27+y),'#7ba147',2)
    return ink(im,'243441')
def butterfly(i):
    im=Image.new('RGBA',(24,24))
    p=ImageDraw.Draw(im)
    n=[9,6,3,2,5,8][i]
    for s in [-1,1]:
        u=12+s*n
        p.polygon([(12,10),(u,3),(u,11),(12,14)],'#68f0d7')
        p.line((12,11,u,6),'#e8ffac',2)
        p.polygon([(12,12),(u,13),(u-s,18),(12,14)],'#6bacef')
        p.point((u-s,15),'#faffac')
    p.rectangle((11,8,12,16),'#725ddd')
    return ink(im,'253450')
for fn in [chipmunk,frog,butterfly]:
    w,h=fn(0).size
    out=Image.new('RGBA',(w*6,h))
    for i in range(6):out.paste(fn(i),(i*w,0))
    out.save(OUT/(fn.__name__+'.png'))
print('24 lunar wing cels, 18 wildlife cels')
